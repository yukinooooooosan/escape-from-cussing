"""Play the actual release using screenshots as cues, with ordinary touchscreen input.

This test drives unmodified Chromium on loopback. No engine inspection, fixed FPS,
time-based input schedule or changes to the game. It reads only visible canvas
pixels. Needs the JPG output of qa/gallery.gd as a dictionary of prompt images.
All seconds here are real wait/processing times.
"""
import argparse
import base64
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
import io
from pathlib import Path
import shutil
import threading
from time import monotonic

import numpy as np
from PIL import Image
from playwright.sync_api import sync_playwright

ROOT = Path(__file__).resolve().parents[1]
PROMPT = np.s_[159:173, 95:225]
BED = np.s_[72:150, 215:249]
ENDING = np.s_[67:110, 50:270]
WHITE = np.s_[0:56, 0:300]


# Reading the WebGL canvas avoids the extra compositor frames introduced
# by page.screenshot(). This is the visible game only, including black bars.
READ = """() => {
    const canvas = document.getElementById('canvas');
    return canvas.toDataURL('image/jpeg', 0.93).split(',')[1];
}"""


def luminance(im):
    w, h = im.size
    side = (w - h * 16 / 9) / 2
    return np.array(im.crop((side, 0, w - side, h)).convert('L').resize(
        (320, 180), Image.Resampling.BILINEAR), dtype=np.float32)


def diff(a, b, box=np.s_[:, :]):
    return float(np.abs(a[box] - b[box]).mean())


def match(a, b, box=PROMPT):
    first = a[box] - a[box].mean()
    other = b[box] - b[box].mean()
    return float((first * other).sum() /
                 max(1., np.sqrt(np.square(first).sum() * np.square(other).sum())))


def swarm(image):
    # There is no common running pose across all playthroughs. The left
    # edge must be full of hands at several heights, with a gap before
    # the isolated moving figure and complete darkness beyond her.
    left = image[:, :70].reshape(3, 60, 70).mean(axis=(1, 2))
    person = image[36:169, 143:235]
    return min(float(left.min()) - 21, 1.5 - image[:, 245:].mean(),
               float((person > 42).sum()) / 100 - 2.6,
               8 - image[12:160, 141:151].mean(),
               1.5 - image[:32, 161:238].mean())


def check(args, url):
    templates = {}
    for name in ('title', 'BYE_0032', 'BYE_0189', 'x07610', 'bench_0001', 'bench_0081',
                 'x09830', 'gaze_0162', 'x12942', 'STALL_0395', 'standing',
                 'SEAT_1095', 'vacant', 'BATH_0260', 'BATH_0421', 'BATH_0443',
                 'VANITY_0331', 'x25730', 'x31891', 'CHASE_0618', 'lost_hands', 'LIGHT_0250'):
        with Image.open(args.gallery / (name + '.jpg')) as im:
            templates[name] = luminance(im)
    # Negative controls include black, the other park scenes, the opening, all the
    # action prompts and an actual failure card. The sampled airborne pose
    # is a positive control. This does not alter the final title comparison.
    for label, image in templates.items():
        assert (swarm(image) >= 0) == (label == 'CHASE_0618'), label
    errors = []
    with sync_playwright() as p:
        browser = p.chromium.launch(executable_path=shutil.which('chromium'), headless=True,
            args=['--enable-unsafe-swiftshader', '--use-gl=angle', '--use-angle=swiftshader'])
        print('Chromium', browser.version, '844x390, screenshot feedback', flush=True)
        page = browser.new_page(viewport={'width': 844, 'height': 390}, has_touch=True, is_mobile=True)
        page.on('pageerror', lambda error: errors.append(str(error)[:230]))
        page.on('console', lambda m: errors.append(m.text[:230]) if m.type == 'error'
                or 'SCRIPT ERROR' in m.text else None)
        cdp = page.context.new_cdp_session(page)
        page.goto(url, wait_until='domcontentloaded', timeout=90000)
        page.wait_for_selector('#status[hidden]', state='attached', timeout=90000)
        start = monotonic()
        arg_out = args.out
        captures = 0

        def event(down):
            cdp.send('Input.dispatchTouchEvent', dict(
                type='touchStart' if down else 'touchEnd',
                touchPoints=[dict(x=335, y=184, id=1)] if down else []))
            print('touch', 'press' if down else 'release', round(monotonic() - start, 2), flush=True)

        def wait(name, criterion, timeout=25, interval=290):
            nonlocal captures
            stop = monotonic() + timeout
            best = -10000
            while True:
                if errors:
                    raise RuntimeError(errors)
                snap = base64.b64decode(page.evaluate(READ), validate=True)
                captures += 1
                with Image.open(io.BytesIO(snap)) as pic:
                    image = luminance(pic)
                score = criterion(image)
                if score > best:
                    best = score
                    best_pic = snap
                if score >= 0:
                    (arg_out / (name + '.jpg')).write_bytes(snap)
                    print('saw', name, round(monotonic() - start, 2), round(score, 3), flush=True)
                    return image
                if monotonic() > stop:
                    (arg_out / ('best-' + name + '.jpg')).write_bytes(best_pic)
                    (arg_out / ('failed-' + name + '.jpg')).write_bytes(snap)
                    raise AssertionError((name, round(best, 4), captures))
                if interval:
                    page.wait_for_timeout(interval)

        def cue(name, key, timeout=30, interval=240):
            return wait(name, lambda im: match(im, templates[key]) - .69, timeout, interval)

        def react(down):
            page.wait_for_timeout(args.reaction)
            event(down)

        wait('start', lambda a: 7 - diff(a, templates['title']))
        page.touchscreen.tap(341, 180)
        cue('friend', 'BYE_0032')
        react(True)
        cue('wave', 'BYE_0189', 12, 70)
        react(False)
        cue('bench', 'x07610', 150, 400)
        # Detect the crouch before the lunge, with or without the guide.
        # Match the man's posture and position between the two references.
        wait('rising', lambda a:
             diff(a, templates['x07610']) - diff(a, templates['bench_0001']), 16, 0)
        react(True)
        cue('miss', 'bench_0081', 12, 70)
        react(False)
        cue('footsteps', 'x09830', 76)
        react(True)
        cue('averted', 'gaze_0162', 14, 70)
        react(False)
        cue('stall', 'x12942', 62, 120)
        react(True)
        cue('past', 'STALL_0395', 25, 85)
        react(False)
        cue('empty-seat', 'standing', 48)
        react(True)
        cue('neighbor', 'SEAT_1095', 40, 180)
        react(False)
        cue('bath', 'vacant', 70)
        react(True)
        wait('occupied', lambda a: 6 - diff(a, templates['BATH_0421'], BED), 30, 90)
        wait('vacant', lambda a: 6 - diff(a, templates['BATH_0443'], BED), 30, 70)
        react(False)
        cue('mirror', 'VANITY_0331', 55)
        cue('last-train', 'x25730', 90)
        wait('black', lambda a: 3 - diff(a, templates['x31891']), 95)
        wait('hands', swarm, 32, 130)
        wait('last-title', lambda a: min(a[WHITE].mean() - 241,
                                        11 - diff(a, templates['LIGHT_0250'], ENDING)), 60)
        print('Played to title on visible cues in %.2f wall seconds' % (monotonic() - start))
        # Wait for the replay caption, replay and confirm the first instruction.
        wait('again', lambda a: a[159:170, 125:195].std() - 12, 24)
        page.touchscreen.tap(340, 184)
        wait('returned', lambda a: 7 - diff(a, templates['title']))
        page.touchscreen.tap(340, 184)
        cue('second-friend', 'BYE_0032')
        browser.close()
    assert not errors, errors
    print('Screen-only input and second start PASS', captures, 'observations')


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--gallery', type=Path, default=ROOT/'outputs/gallery')
    parser.add_argument('--build', type=Path, default=ROOT/'build/web')
    parser.add_argument('--out', type=Path, default=ROOT/'outputs/visual')
    parser.add_argument('--reaction', type=int, default=180, help='Delay after recognizing a cue (ms)')
    args = parser.parse_args()
    args.out.mkdir(parents=True, exist_ok=True)
    handler = partial(SimpleHTTPRequestHandler, directory=str(args.build.resolve()))
    with ThreadingHTTPServer(('127.0.0.1', 0), handler) as site:
        threading.Thread(target=site.serve_forever, daemon=True).start()
        try:
            check(args, 'http://127.0.0.1:%d/index.html' % site.server_port)
        finally:
            site.shutdown()
