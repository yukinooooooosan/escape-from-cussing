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
FOOTSTEPS = np.s_[14:26, 99:221]
BED = np.s_[72:150, 215:249]
ENDING = np.s_[62:118, 43:277]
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


def seated_man(image, ref):
    # As the camera pans, match the face, hands and bright slats across a
    # short horizontal span. A single fixed crop only matches for one frame.
    patch = ref[62:151, 183:265]
    return max(match(image[62:151, x:x+82], patch, np.s_[:, :])
               for x in range(151, 196, 2))


def swarm(image):
    # After the swing the pale hands are at lower left, below a black
    # void. A sliver of light spills from the door at the top right.
    return min(image[98:179, :70].mean() - 38, 3 - image[:62, :89].mean(),
               3 - image[:50, 130:206].mean(), image[42:85, 226:293].mean() - 13,
               image[63:156, 130:188].mean() - 18)


def key_on_screen(im):
    # Reject the pink feature and its skin tones by checking green over
    # blue as well as red. Exclude the spectators and the brass
    # on the much smaller doorknob in the previous shot.
    w, h = im.size
    side = (w - h * 16 / 9) / 2
    screen = im.crop((side, 0, w-side, h)).convert('RGB').resize((320, 180))
    rgb = np.asarray(screen, dtype=np.float32)[10:76, 112:208]
    r, g, b = rgb.transpose(2, 0, 1)
    return int(((r - b > 70) & (r > 125) & (g - b > 28) & (g > 80)).sum()) - 160


def miss(image):
    # The fallen phone lights up on the pavement. Its horizontal position
    # depends on how soon the player stopped. If we missed the brief flash,
    # the delayed instruction to let go is also a valid visible cue.
    path = image[146:152, 145:201]
    glint = (path[:, 4:-4] - (path[:, :-8] + path[:, 8:]) * .5).max()
    left = image[20:140, :86].mean() - image[20:140, 234:].mean()
    return min(left - 1, max(glint - 47, image[PROMPT].std() - 24))


def check(args, url):
    templates = {}
    for name in ('title', 'start_read', 'BYE_0032', 'BYE_0189', 'wait_bar', 'wait_street',
                 'confirm_red', 'x07440', 'x07610', 'bench_0119',
                 'x09830', 'gaze_0162', 'x12942', 'STALL_0395', 'standing',
                 'SEAT_0139', 'SEAT_0459', 'SEAT_0938', 'SEAT_1419', 'wait_dinner',
                 'wait_panel', 'vacant', 'BATH_0260', 'BATH_0421', 'BATH_0661',
                 'VANITY_0331', 'mirror_help', 'glass_0106', 'wait_clock', 'confirm_clock',
                 'x25730', 'wait_receive', 'x31891', 'CHASE_0618', 'lost_hands', 'LIGHT_1591'):
        with Image.open(args.gallery / (name + '.jpg')) as im:
            templates[name] = luminance(im)
            if name.startswith("SEAT_"):
                assert (key_on_screen(im) >= 0) == (name == "SEAT_1419"), name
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

        def wait(name, criterion, timeout=25, interval=290, color=False):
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
                    score = criterion(pic if color else image)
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

        def cue(name, key, timeout=70, interval=240):
            return wait(name, lambda im: match(im, templates[key]) - .69, timeout, interval)

        def react(down):
            page.wait_for_timeout(args.reaction)
            event(down)

        def tap_when_prompted(key):
            cue(key, key)
            page.wait_for_timeout(args.reaction)
            page.touchscreen.tap(337, 187)

        wait('start', lambda a: 7 - diff(a, templates['title']))
        page.touchscreen.tap(341, 180)
        tap_when_prompted('start_read')
        cue('friend', 'BYE_0032')
        react(True)
        cue('wave', 'BYE_0189', 12, 70)
        react(False)
        tap_when_prompted('wait_bar')
        cue('red-coat', 'wait_street', 100)
        react(True)
        cue('the-other-one', 'confirm_red', 12, 90)
        react(False)
        # The first encounter no longer gives a textual hint. Match the
        # man's raised chin and dark phone against the bench and lamp.
        wait('bench', lambda a: seated_man(a, templates['x07610']) - .60, 100, 95)
        react(True)
        wait('miss', miss, 18, 70)
        react(False)
        wait('footsteps', lambda a: match(a, templates['x09830'], FOOTSTEPS) - .69, 76)
        react(True)
        cue('averted', 'gaze_0162', 14, 70)
        react(False)
        cue('stall', 'x12942', 62, 120)
        react(True)
        # Both the visitor's retreat and the light under the door are visible.
        wait('past', lambda a: min(9 - diff(a, templates['STALL_0395'],
             np.s_[41:158, 116:246]), a[139:148, 170:211].mean() - 47), 25, 85)
        react(False)
        cue('empty-seat', 'standing', 48)
        react(True)
        wait('film-key', key_on_screen, 65, 180, color=True)
        react(False)
        tap_when_prompted('wait_dinner')
        tap_when_prompted('wait_panel')
        cue('bath', 'vacant', 75)
        react(True)
        wait('occupied', lambda a: 12 - diff(a, templates['BATH_0421'], BED), 30, 90)
        wait('vacant', lambda a: 12 - diff(a, templates['BATH_0661'], BED), 30, 70)
        react(False)
        cue('mirror', 'VANITY_0331', 55)
        cue('second-fitting', 'mirror_help', 75)
        react(True)
        # Ignore the rack and the new patch of platform light. The
        # moving double's line arrives after the two faces meet.
        wait('other-side', lambda a:
             match(a, templates['glass_0106'], np.s_[159:173, 123:197]) - .69, 18, 70)
        react(False)
        cue('platform-clock', 'wait_clock', 90)
        react(True)
        # Keep the passing legs and moving platform lights outside this
        # particularly short line of type.
        wait('eleven', lambda a: match(a, templates['confirm_clock'],
             np.s_[158:174, 131:189]) - .69, 12, 90)
        react(False)
        cue('last-train', 'x25730')
        tap_when_prompted('wait_receive')
        wait('black', lambda a: 5 - diff(a, templates['x31891']), 95)
        wait('hands', swarm, 32, 130)
        wait('last-title', lambda a: min(a[WHITE].mean() - 241,
                                        12 - diff(a, templates['LIGHT_1591'], ENDING)), 70)
        print('Played to title on visible cues in %.2f wall seconds' % (monotonic() - start))
        # Wait for the replay caption, replay and confirm the first instruction.
        wait('again', lambda a: a[159:170, 125:195].std() - 12, 24)
        page.touchscreen.tap(340, 184)
        # The heels lie on the wet pavement beneath the sign.
        wait('returned', lambda a: min(8 - diff(a, templates['title']),
             diff(a, templates['title'], np.s_[141:153, 137:160]) - 8))
        page.touchscreen.tap(340, 184)
        cue('second-friend', 'start_read')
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
