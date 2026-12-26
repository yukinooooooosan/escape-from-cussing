"""Check touch and dragging from the letterbox areas in emulated Chromium."""
import argparse
import io
from pathlib import Path
import shutil
from http.server import ThreadingHTTPServer
import sys
import threading
import time

from PIL import Image, ImageStat, ImageChops
from playwright.sync_api import sync_playwright

ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT/'tools'))
from play_web import game_handler


def inside(data):
    with Image.open(io.BytesIO(data)) as picture:
        w, h = picture.size
        view = min(w/16, h/9)
        return picture.crop(((w-16*view)/2, (h-9*view)/2,
                             (w+16*view)/2, (h+9*view)/2)).convert("L").resize((320,180))


def mean(image, x):
    return ImageStat.Stat(image.crop((x,18,x+90,154))).mean[0]


def direction(image):
    return mean(image,230) - mean(image,0)


def play(browser, url, out, width, height, factor):
    name = '%dx%d-%d' % (width, height, factor)
    print('Touch viewport', name, flush=True)
    page = browser.new_page(viewport={'width':width, 'height':height},
                            has_touch=True, is_mobile=True, device_scale_factor=factor)
    cdp = page.context.new_cdp_session(page)
    errors = []
    page.on('pageerror', lambda e: errors.append(str(e)))
    page.on('console', lambda m: errors.append(m.text[:200]) if m.type == 'error'
            or 'SCRIPT ERROR' in m.text else None)
    page.goto(url, wait_until='domcontentloaded', timeout=90000)
    page.wait_for_selector('#status[hidden]', state='attached',timeout=90000)
    page.wait_for_timeout(1200)
    def match(step, predicate, timeout=22):
        start=time.monotonic()
        while True:
            assert not errors, errors[:3]
            pic=page.screenshot(timeout=20000)
            view=inside(pic)
            delta=direction(view)
            if predicate(view):
                (out/(name+'-'+step+'.png')).write_bytes(pic)
                print(step, 'right minus left', round(delta,2), flush=True)
                return view
            if time.monotonic()-start>timeout:
                (out/(name+'-'+step+'-failure.png')).write_bytes(pic)
                raise AssertionError((step,name,delta))
            page.wait_for_timeout(360)
    x,y=width-28,height-28
    print('Edges', [(x,y),(28,28)],flush=True)
    waiting=Image.open(ROOT/'docs/unread/bye.webp').convert('L').resize((320,180))
    phone=Image.open(ROOT/'docs/looks/read.webp').convert('L').resize((320,180))
    match('ready',lambda im:ImageStat.Stat(im).stddev[0]>14)
    page.touchscreen.tap(x,y)
    # The same close-up is already visible before the first request. Check
    # the actual instruction, not just the character behind it.
    prompt=(106,158,214,175)
    match('read',lambda im:ImageStat.Stat(ImageChops.difference(im,phone).crop(prompt)).mean[0]<17)
    page.touchscreen.tap(28,28)
    match('friend',lambda im:direction(im)>5 and ImageStat.Stat(ImageChops.difference(im,waiting)).mean[0]<8,timeout=75)
    def send(kind,points):
        cdp.send('Input.dispatchTouchEvent',dict(type=kind,
                   touchPoints=[dict(x=a, y=b, id=1) for a,b in points]))
    send('touchStart',[(28,28)])
    page.wait_for_timeout(1450)
    match('stop',lambda im:direction(im)<-15)
    send('touchMove',[(width//2,height//2)])
    send('touchMove',[(x,y)])
    page.wait_for_timeout(620)
    match('drag',lambda im:direction(im)<-15)
    send('touchEnd',[])
    page.wait_for_timeout(1350)
    match('resume',lambda im:direction(im)>8)
    assert not errors,errors[:2]
    assert page.evaluate('window.scrollX === 0 && window.scrollY === 0')
    assert page.evaluate('document.querySelector("canvas").matches(":focus")')
    page.close()
    print('PASS',name,flush=True)


def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--build',type=Path,default=ROOT/'build/web')
    ap.add_argument('--out',type=Path,default=ROOT/'outputs/thumb')
    args=ap.parse_args()
    args.out.mkdir(parents=True,exist_ok=True)
    with ThreadingHTTPServer(('127.0.0.1',0),game_handler(args.build)) as server, sync_playwright() as driver:
        thread=threading.Thread(target=server.serve_forever,daemon=True)
        thread.start()
        browser=driver.chromium.launch(executable_path=shutil.which("chromium"),headless=True,
                        args=['--enable-unsafe-swiftshader','--use-gl=angle','--use-angle=swiftshader'])
        try:
            url='http://127.0.0.1:%d/index.html' % server.server_port
            for dims in [(960,412,1),(568,320,1),(1024,768,1),(932,430,3)]:
                play(browser,url,args.out,*dims)
        finally:
            browser.close()
            server.shutdown()

if __name__=='__main__':
    main()
