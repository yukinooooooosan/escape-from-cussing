"""Run a Godot Web export on this PC, or opt in to a private home Wi-Fi link."""
import argparse
import html
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
import ipaddress
from pathlib import Path
import re
import secrets
import shutil
import socket
import subprocess
import sys
import threading
import webbrowser

HERE = Path(__file__).resolve().parent
LOCAL = '127.0.0.1'
FILES = {
    'index.html': 'text/html; charset=utf-8', 'index.js': 'text/javascript',
    'index.wasm': 'application/wasm', 'index.pck': 'application/octet-stream',
    'index.icon.png': 'image/png', 'index.apple-touch-icon.png': 'image/png',
    'index.png': 'image/png', 'index.audio.worklet.js': 'text/javascript',
    'index.audio.position.worklet.js': 'text/javascript',
}
PRIVATE = tuple(map(ipaddress.ip_network, ('10.0.0.0/8', '172.16.0.0/12', '192.168.0.0/16')))


def private(value):
    try:
        addr = ipaddress.IPv4Address(value)
    except (ipaddress.AddressValueError, ValueError):
        return False
    return str(addr) == value and any(addr in net for net in PRIVATE)


def home_addresses():
    """Read local interface configuration. No Internet connection or probe."""
    command = 'ipconfig' if sys.platform == 'win32' else 'ifconfig' if sys.platform == 'darwin' else 'ip'
    argv = {'ip': ['-o', '-4', 'addr', 'show', 'up'], 'ipconfig': [], 'ifconfig': ['-a']}
    found = []
    if shutil.which(command):
        try:
            raw = subprocess.check_output([command, *argv[command]], timeout=6,
                                          stderr=subprocess.DEVNULL).decode('ascii', errors='replace')
            pattern = r'IPv4[^\n]*?:\s*([.\d]+)' if command == 'ipconfig' else r'\binet\s+([.\d]+)'
            found = re.findall(pattern, raw, flags=re.I)
        except (OSError, subprocess.SubprocessError):
            pass
    if not found:
        try:
            found = [r[4][0] for r in socket.getaddrinfo(socket.gethostname(), 0, socket.AF_INET)]
        except OSError:
            pass
    return list(dict.fromkeys(addr for addr in found if private(addr)))


def choose_address(given):
    if given:
        if not private(given):
            raise ValueError('家庭内 Wi-Fi のプライベート IPv4 アドレスを指定してください。')
        return given
    candidates = home_addresses()
    if not candidates:
        raise ValueError('Wi-Fi のアドレスが見つかりません。--phone --address の後にPCのプライベート IPv4 を指定してください。')
    if len(candidates) == 1:
        return candidates[0]
    print('スマホと同じ Wi-Fi の PC アドレスを選んでください。')
    for n, addr in enumerate(candidates, start=1):
        print(f'  {n}   {addr}')
    selected = input('番号を入力。空欄で中止 > ').strip()
    if not selected.isdigit() or not 1 <= int(selected) <= len(candidates):
        raise ValueError('アドレスを選択しなかったため中止しました。')
    return candidates[int(selected)-1]


class SessionHandler(BaseHTTPRequestHandler):
    def log_message(self, *args):
        pass  # Keep temporary addresses and link components out of logs.

    def do_GET(self):
        self.render(True)

    def do_HEAD(self):
        self.render(False)

    def permitted(self):
        local = self.server.server_address
        if self.headers.get('Host', '') != '%s:%d' % local:
            return False
        if local[0] == LOCAL:
            return self.client_address[0] == LOCAL
        return private(self.client_address[0]) or self.client_address[0] == LOCAL

    def send_item(self, length, kind):
        self.send_response(200)
        self.send_header('Content-Type', kind)
        self.send_header('Content-Length', str(length))
        self.send_header('X-Content-Type-Options', 'nosniff')
        self.send_header('X-Frame-Options', 'DENY')
        self.send_header('Cross-Origin-Resource-Policy', 'same-origin')
        self.send_header('Referrer-Policy', 'no-referrer')
        self.send_header('Cache-Control', 'no-store')
        self.end_headers()


def game_handler(root, prefix='/'):
    root = Path(root).resolve()
    table = {}
    for name in FILES:
        path = root / name
        if path.is_symlink() or not path.is_file() or path.resolve().parent != root:
            raise ValueError('ZIP 全体を展開してください。見つからないファイル  ' + name)
        table[prefix+name] = path
    table[prefix] = root / 'index.html'

    class Game(SessionHandler):
        def render(self, send):
            path = table.get(self.path)
            if not self.permitted() or not path or path.is_symlink() or path.resolve().parent != root:
                self.send_error(404)
                return
            try:
                with path.open('rb') as stream:
                    self.send_item(path.stat().st_size, FILES[path.name])
                    if send:
                        shutil.copyfileobj(stream, self.wfile, length=256*1024)
            except (BrokenPipeError, ConnectionResetError):
                return
            except FileNotFoundError:
                self.send_error(404)
    return Game


def qr_svg(address):
    from vendor import qrencoder as qr
    code = qr.QRCode(5, qr.QRErrorCorrectLevel.M)
    code.addData(address)
    code.make()
    count = code.getModuleCount()
    side = count + 8
    modules = ''.join(f'M{x+4},{y+4}h1v1h-1z'
                      for y in range(count) for x in range(count) if code.isDark(y, x))
    return (f'<svg role="img" aria-label="ゲームを開くQRコード" xmlns="http://www.w3.org/2000/svg" '
            f'viewBox="0 0 {side} {side}" shape-rendering="crispEdges">'
            f'<rect width="{side}" height="{side}" fill="white"/><path d="{modules}"/></svg>')


def invite_handler(address):
    # Only the PC sees the invitation. It has no third-party resources.
    page = (HERE/'phone.html').read_text(encoding='utf8')
    body = page.replace('{{QR}}', qr_svg(address)).replace('{{URL}}', html.escape(address)).encode('utf8')

    class Invitation(SessionHandler):
        def render(self, send):
            if not self.permitted() or self.path != '/':
                self.send_error(404)
                return
            self.send_item(len(body), 'text/html; charset=utf-8')
            if send:
                self.wfile.write(body)
    return Invitation


def serve(root, port, bind, open_browser):
    prefix = '/' if bind == LOCAL else '/'+secrets.token_urlsafe(18)+'/'
    with ThreadingHTTPServer((bind, port), game_handler(root, prefix)) as game:
        address = f'http://{bind}:{game.server_port}{prefix}index.html'
        if bind == LOCAL:
            print(address+'   Ctrl+C to stop', flush=True)
            if open_browser:
                webbrowser.open_new_tab(address)
            game.serve_forever()
        else:
            with ThreadingHTTPServer((LOCAL, 0), invite_handler(address)) as card:
                show = f'http://{LOCAL}:{card.server_port}/'
                worker = threading.Thread(target=card.serve_forever, daemon=True)
                worker.start()
                try:
                    print('PC で QR コードを表示  '+show, flush=True)
                    print('同じ Wi-Fi のスマホで開く  '+address, flush=True)
                    print('接続は暗号化されません。信頼できる家庭内回線でのみ使い、遊び終えたら Ctrl+C で終了してください。', flush=True)
                    if open_browser:
                        webbrowser.open_new_tab(show)
                    game.serve_forever()
                finally:
                    card.shutdown()
                    worker.join()


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--dir', type=Path, default=HERE/'web')
    ap.add_argument('--no-browser', action='store_true')
    ap.add_argument('--port', type=int, default=0)
    ap.add_argument('--phone', action='store_true', help='Share only the exported game on a trusted home Wi-Fi network.')
    ap.add_argument('--address', help='Local private IPv4 address of the PC. Requires --phone.')
    args = ap.parse_args()
    if args.address and not args.phone:
        ap.error('--address requires --phone')
    if not 0 <= args.port <= 65535:
        ap.error('port must be between 0 and 65535')
    try:
        bind = choose_address(args.address) if args.phone else LOCAL
        serve(args.dir, args.port, bind, not args.no_browser)
    except (ValueError, OSError, EOFError) as e:
        raise SystemExit(str(e))
    except KeyboardInterrupt:
        pass


if __name__ == '__main__':
    main()
