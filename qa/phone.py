"""Read the optional phone card and launch the exported game on loopback only."""
import argparse
import ctypes as c
from ctypes.util import find_library
from contextlib import contextmanager, ExitStack
from http.server import ThreadingHTTPServer
from pathlib import Path
import io
import shutil
import sys
import threading
from urllib.error import HTTPError
from urllib.request import urlopen

from PIL import Image, ImageChops, ImageStat
from playwright.sync_api import sync_playwright


def scan(image):
    # Read the screenshot with an independent standard decoder.
    lib = c.CDLL(find_library('zbar') or 'libzbar.so.0')
    ptr, uint = c.c_void_p, c.c_uint

    def fn(label, out, *args):
        v = getattr(lib, 'zbar_'+label)
        v.restype, v.argtypes = out, args
        return v

    pic = Image.open(io.BytesIO(image)).convert('L')
    sample = pic.tobytes()
    scanner = fn('image_scanner_create', ptr)()
    im = fn('image_create', ptr)()
    try:
        fn('image_set_format', None, ptr, c.c_ulong)(im, int.from_bytes(b'Y800', 'little'))
        fn('image_set_size', None, ptr, uint, uint)(im, *pic.size)
        fn('image_set_data', None, ptr, ptr, c.c_ulong, ptr)(im, sample, len(sample), None)
        n = fn('scan_image', c.c_int, ptr, ptr)(scanner, im)
        assert n == 1, ('Could not decode QR', n)
        symbol = fn('image_first_symbol', ptr, ptr)(im)
        return fn('symbol_get_data', c.c_char_p, ptr)(symbol).decode('ascii')
    finally:
        fn('image_destroy', None, ptr)(im)
        fn('image_scanner_destroy', None, ptr)(scanner)


@contextmanager
def serve(handler):
    with ThreadingHTTPServer(('127.0.0.1', 0), handler) as http:
        worker = threading.Thread(target=http.serve_forever, daemon=True)
        worker.start()
        try:
            yield 'http://127.0.0.1:%d/' % http.server_port
        finally:
            http.shutdown()
            worker.join()


def snap_canvas(page, path):
    result = page.screenshot(path=path)
    return Image.open(io.BytesIO(result)).convert('L').resize((320, 180))


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument('package', type=Path, help='Extracted Hatten-web directory')
    ap.add_argument('--out', type=Path, default=Path('outputs/phone'))
    a = ap.parse_args()
    a.out.mkdir(exist_ok=True, parents=True)
    sys.path.insert(0, str(a.package.resolve()))
    import play_web as launch
    from vendor import qrencoder
    assert Path(launch.__file__).resolve().parent == a.package.resolve()
    assert Path(qrencoder.__file__).resolve().parent == a.package.resolve()/'vendor'
    private = ['192.168.88.48', '10.0.0.8', '172.16.2.11', '172.31.255.254']
    assert all(launch.choose_address(ip)==ip for ip in private)
    for bad in ('', '0.0.0.0', '127.0.0.1', '192.0.2.2', '172.32.0.2', 'localhost', '::1'):
        assert not launch.private(bad)
    print('Local address selection and installed modules verified.')
    # Use the same shape as the session path without exposing a working link.
    prefix = 'playthrough-check-2026__/'
    with ExitStack() as stack:
        served = []
        class Observed(launch.game_handler(a.package/'web', '/'+prefix)):
            def send_item(self, length, kind):
                served.append(self.path)
                super().send_item(length, kind)
        base = stack.enter_context(serve(Observed))
        target = base+prefix+'index.html'
        show = stack.enter_context(serve(launch.invite_handler(target)))
        for suffix in ('', 'index.html', 'README.txt', prefix+'phone.html', prefix+'vendor/qrencoder.py'):
            try:
                with urlopen(base+suffix, timeout=10):
                    raise AssertionError(suffix)
            except HTTPError as exc:
                assert exc.code==404, (suffix, exc)
        print('PC-only invitation and separate allowlist, 5 unrelated requests rejected.')
        p = stack.enter_context(sync_playwright())
        browser = p.chromium.launch(executable_path=shutil.which('chromium'), headless=True,
                         args=['--enable-unsafe-swiftshader','--use-gl=angle','--use-angle=swiftshader'])
        card = browser.new_page(viewport={'width':1152,'height':850})
        errors = []
        card.on('pageerror', lambda e:errors.append(str(e)))
        card.on('request', lambda r: errors.append('external invite resource') if r.url!=show else None)
        card.goto(show)
        decoded = None
        for name, w, h in [('pc',1152,850), ('laptop',1366,768), ('narrow',560,860)]:
            card.set_viewport_size({'width':w,'height':h})
            assert card.evaluate('document.documentElement.scrollWidth') == w
            path = a.out / ('invite-'+name+'.png')
            decoded = scan(card.screenshot(path=path, full_page=True))
            assert decoded == target
            print('Decoded screenshot', w, h)
        assert not errors, errors
        assert decoded and decoded==target
        mobile = browser.new_page(viewport={'width':844,'height':390}, has_touch=True, is_mobile=True)
        requests = []
        mobile.on('request',lambda r: requests.append(r.url))
        mobile.on('console',lambda m: errors.append(m.text[:200])
                  if m.type=='error' or 'SCRIPT ERROR' in m.text else None)
        mobile.on('pageerror',lambda e:errors.append(str(e)))
        mobile.goto(decoded,wait_until='domcontentloaded',timeout=90000)
        mobile.wait_for_selector('#status[hidden]',state='attached',timeout=90000)
        mobile.wait_for_timeout(1200)
        title = snap_canvas(mobile,a.out/'title.png')
        mobile.touchscreen.tap(429,171)
        mobile.wait_for_timeout(5400)
        bar = snap_canvas(mobile,a.out/'inside.png')
        delta = ImageStat.Stat(ImageChops.difference(title,bar)).mean[0]
        print('From the QR code to the bar, changed brightness',round(delta,2))
        assert delta > 8 and ImageStat.Stat(title).stddev[0]>10 and ImageStat.Stat(bar).stddev[0]>10
        # Godot opens temporary blob URLs on the same origin. Worklets may
        # be loaded outside the page's request events. Verify both ends.
        local = [r for r in requests if r.startswith('blob:'+base)]
        print('In-memory blob requests',len(local))
        assert all(r in local or (r.startswith(base+prefix) and
                   r.removeprefix(base+prefix) in launch.FILES) for r in requests)
        files = {name.removeprefix('/'+prefix) for name in served}
        print('Served',sorted(files))
        assert all(n.startswith('/'+prefix) for n in served) and files<=launch.FILES.keys()
        assert {'index.js','index.pck','index.wasm','index.audio.worklet.js',
                'index.audio.position.worklet.js'} <= files
        assert not errors, errors
        browser.close()
    print('Launcher and offline QR on loopback PASS. Physical camera and Wi-Fi untested.')


if __name__=='__main__':
    main()
