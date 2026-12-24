"""Check the Web release in secure and ordinary HTTP browser contexts.

The simulated HTTP URL is intercepted and resolved with the extracted files.
The local one is served on loopback so AudioWorklet can load its own modules.
No LAN, camera, physical phone, microphone or real hardware output is
used. The probe reads only audio already produced by this game's mixer.
"""
import argparse
from http.server import ThreadingHTTPServer
import threading
from pathlib import Path
import shutil
import sys
from urllib.parse import urlsplit

from playwright.sync_api import sync_playwright

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'tools'))
from play_web import FILES, game_handler

# Observe samples passed to the hardware output. Leave each of Godot's
# connections intact, attach an unconnected analyser to each final node.
PROBE = r"""() => {
    const sinks = new Map();
    const connect = AudioNode.prototype.connect;
    AudioNode.prototype.connect = function(...args) {
        const result = connect.apply(this, args);
        if (args[0] === this.context.destination && !sinks.has(this)) {
            const meter = this.context.createAnalyser();
            meter.fftSize = 2048;
            connect.call(this, meter);
            sinks.set(this, meter);
        }
        return result;
    };
    window.outputProbe = () => {
        let peak = 0;
        const info = [];
        for (const [node, meter] of sinks) {
            const samples = new Float32Array(meter.fftSize);
            meter.getFloatTimeDomainData(samples);
            for (const value of samples) peak = Math.max(peak, Math.abs(value));
            info.push([node.constructor.name, meter.context.state, !!meter.context.audioWorklet]);
        }
        return {peak, info};
    };
}"""
MEASURE = """async ms => {
    const start=performance.now();
    let max=0, count=0, active=0;
    let last;
    while (performance.now()-start<ms) {
        last = window.outputProbe();
        count++;
        if (last.peak > 0.001) active++;
        max = Math.max(last.peak, max);
        await new Promise(r => setTimeout(r,55));
    }
    return {max, count, active, nodes:last.info};
}"""


def test(args, browser, local_port=None):
    secure = local_port is not None
    domain = '127.0.0.1' if secure else 'night.test'
    origin = 'http://' + domain + ((':%d' % local_port) if secure else '')
    page = browser.new_page(viewport={'width': args.width, 'height': args.height},
        is_mobile=True, has_touch=True, device_scale_factor=args.dpr, service_workers='block')
    errors = []
    served = set()

    def intercept(route):
        url = urlsplit(route.request.url)
        name = url.path.removeprefix('/')
        if url.hostname != domain or name not in FILES:
            errors.append('Unexpected request ' + name)
            route.abort()
            return
        served.add(name)
        route.fulfill(path=args.build / name, content_type=FILES[name])

    if secure:
        page.on('response', lambda response: served.add(urlsplit(response.url).path[1:])
                if response.url.startswith(origin + '/') else None)
    else:
        page.context.route('**/*', intercept)
    page.on('pageerror', lambda e: errors.append(str(e)[:300]))
    page.on('console', lambda m: errors.append(m.text[:240]) if m.type == 'error' or
            'SCRIPT ERROR' in m.text else None)
    page.add_init_script(script='(' + PROBE + ')()')
    page.goto(origin+'/index.html', wait_until='domcontentloaded', timeout=90000)
    status = page.evaluate('() => [isSecureContext, innerWidth, innerHeight, devicePixelRatio]')
    print('Context', status, flush=True)
    assert status == [secure, args.width, args.height, args.dpr]
    try:
        page.wait_for_selector('#status[hidden]', state='attached', timeout=90000)
    except Exception:
        print(errors[:3])
        raise
    tag = args.engine + ('-local' if secure else '-http')
    title = page.evaluate(MEASURE, 1400)
    page.screenshot(path=args.out/(tag+'-title.png'))
    print('Opening', title, flush=True)
    assert title['max'] < 0.0005
    page.touchscreen.tap(args.width//2, args.height//2)
    moving = page.evaluate(MEASURE, 7200)
    page.screenshot(path=args.out/(tag+'-walk.png'))
    print('Walking', moving, flush=True)
    print('Visible page requests', sorted(served), flush=True)
    print('Errors', errors[:3], flush=True)
    assert moving['active'] > 2 and 0.006 < moving['max'] < 1
    assert any(item[1]=='running' for item in moving['nodes'])
    assert not errors, errors[:4]
    assert {'index.js', 'index.pck', 'index.wasm'} <= served
    page.close()


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--build', type=Path, default=ROOT/'build/web')
    ap.add_argument('--engine', choices=['chromium', 'webkit'], default='chromium')
    ap.add_argument('--out', type=Path, default=ROOT/'outputs/audio')
    ap.add_argument('--width', type=int, default=667)
    ap.add_argument('--height', type=int, default=375)
    ap.add_argument('--dpr', type=int, default=2)
    args = ap.parse_args()
    args.out.mkdir(exist_ok=True, parents=True)
    with sync_playwright() as p:
        if args.engine == 'chromium':
            browser = p.chromium.launch(executable_path=shutil.which('chromium'), headless=True,
                args=['--enable-unsafe-swiftshader','--use-gl=angle','--use-angle=swiftshader'])
        else:
            browser = p.webkit.launch(headless=False, executable_path=p.webkit.executable_path)
        print(args.engine, browser.version, flush=True)
        test(args, browser)
        with ThreadingHTTPServer(('127.0.0.1', 0), game_handler(args.build)) as local:
            threading.Thread(target=local.serve_forever, daemon=True).start()
            try:
                test(args, browser, local.server_port)
            finally:
                local.shutdown()
        browser.close()
    print('PASS')


if __name__ == '__main__':
    main()
