"""Measure browser animation callback cadence on an unmodified local Web build.

This checks the machine running Chromium, not the speed of a physical phone.
Run separately from export, movie encoding and other replays.
"""
import argparse
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
import shutil
import statistics
import threading
import time

from playwright.sync_api import sync_playwright

ROOT = Path(__file__).resolve().parents[1]
SAMPLE = """duration => new Promise(resolve => {
    const deltas = [];
    let t0, prev;
    function observe(now) {
        if (t0 === undefined) t0 = now;
        if (prev !== undefined) deltas.push(now - prev);
        if (now - t0 >= duration) resolve(deltas);
        else {
            prev = now;
            requestAnimationFrame(observe);
        }
    }
    requestAnimationFrame(observe);
})"""


def test(url):
    errors = []
    with sync_playwright() as p:
        browser = p.chromium.launch(
            executable_path=shutil.which('chromium'), headless=True,
            args=['--enable-unsafe-swiftshader', '--use-gl=angle', '--use-angle=swiftshader'])
        page = browser.new_page(has_touch=True, is_mobile=True, device_scale_factor=1,
                                viewport={'width': 844, 'height': 390})
        page.on('pageerror', lambda e: errors.append(str(e)))
        page.on('console', lambda m: errors.append(m.text) if m.type == 'error' or
                'SCRIPT ERROR' in m.text else None)
        t0 = time.monotonic()
        page.goto(url, wait_until='domcontentloaded', timeout=90000)
        page.wait_for_selector('#status[hidden]', state='attached', timeout=90000)
        print('Chromium', browser.version, 'ready in', round(time.monotonic()-t0, 2), 's', flush=True)
        page.wait_for_timeout(1000)
        page.touchscreen.tap(384, 184)
        page.wait_for_timeout(1100)
        delays = page.evaluate(SAMPLE, 8500)
        browser.close()
    if errors:
        raise RuntimeError(errors[:5])
    assert len(delays) > 1
    tail = statistics.quantiles(delays, n=100, method='inclusive')[94]
    print('WebGL2 SwiftShader landscape, 844x390 CSS px at 1x')
    print('%d intervals, %.2f callbacks/s, median %.1f ms, p95 %.1f ms, max %.1f ms' %
          (len(delays), 1000/statistics.mean(delays), statistics.median(delays), tail, max(delays)))


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('--build', type=Path, default=ROOT/'build/web')
    args = parser.parse_args()
    handler = partial(SimpleHTTPRequestHandler, directory=str(args.build))
    with ThreadingHTTPServer(('127.0.0.1', 0), handler) as server:
        threading.Thread(target=server.serve_forever, daemon=True).start()
        try:
            test('http://127.0.0.1:%d/index.html' % server.server_port)
        finally:
            server.shutdown()
