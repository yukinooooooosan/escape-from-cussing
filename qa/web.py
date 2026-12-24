"""Exercise the unmodified Web release via local HTTP or an offline file."""
import argparse
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
import shutil
import threading
import time

from PIL import Image, ImageChops, ImageStat
from playwright.sync_api import sync_playwright

ROOT=Path(__file__).resolve().parents[1]


def check(a, url):
    errors=[]
    with sync_playwright() as p:
        browser=p.chromium.launch(executable_path=shutil.which('chromium'),headless=True,
             args=['--enable-unsafe-swiftshader','--use-gl=angle','--use-angle=swiftshader'])
        dims=dict(width=844,height=390) if a.mobile else dict(width=1280,height=720)
        context=browser.new_context(viewport=dims,has_touch=a.mobile,is_mobile=a.mobile,device_scale_factor=1)
        # Managed Chromium may prohibit file navigation. In this mode the
        # loopback server serves only our HTML, then we go offline.
        page=context.new_page()
        cdp=context.new_cdp_session(page)
        def console(m):
            print(m.type,m.text[:260],flush=True)
            if m.type=='error' or 'SCRIPT ERROR' in m.text: errors.append(m.text[:260])
        page.on('pageerror',lambda e: errors.append(str(e)[:250]))
        page.on('console',console)
        page.on('request',lambda r: errors.append('HTTP from offline '+r.url[:100])
                if a.file and r.url!=url and r.url.startswith(('https:','http:')) else None)
        def snap(label):
            path=a.out/(label+'.png')
            page.screenshot(path=path,timeout=20000)
            im=Image.open(path).convert('RGB')
            w,h=im.size
            box=im.crop(((w-h*16/9)*.5,0,(w+h*16/9)*.5,h)).resize((320,180)).convert('L')
            light=lambda x: round(ImageStat.Stat(box.crop((x,18,x+90,154))).mean[0],1)
            print(label,im.size,'left',light(0),'right',light(230),flush=True)
            return box
        def touch(down):
            cdp.send('Input.dispatchTouchEvent',dict(type='touchStart' if down else 'touchEnd',
                touchPoints=[dict(x=365,y=162,id=1)] if down else []))
        def press(down):
            if a.mobile: touch(down)
            elif down: page.keyboard.down('Space')
            else: page.keyboard.up('Space')
        def tap():
            if a.mobile: page.touchscreen.tap(381,233)
            else: page.mouse.click(992,601)
        def diff(x,y):
            return round(ImageStat.Stat(ImageChops.difference(x,y)).mean[0],1)
        t0=time.monotonic()
        page.goto(url,wait_until='domcontentloaded',timeout=45000)
        if a.file: context.set_offline(True)
        page.wait_for_selector('#status[hidden]',state='attached',timeout=45000)
        print('Ready after',round(time.monotonic()-t0,3),'s',flush=True)
        page.wait_for_timeout(1750)
        title=snap('title')
        assert ImageStat.Stat(title).stddev[0]>10
        tap()
        page.wait_for_timeout(1900)
        walk=snap('walk')
        assert diff(title,walk)>7,'Title input failed'
        press(True)
        page.wait_for_timeout(1500)
        look=snap('look')
        assert diff(walk,look)>4,'Hold failed'
        press(False)
        page.wait_for_timeout(1300)
        again=snap('release')
        assert diff(again,look)>4,'Release failed'
        if a.mobile:
            page.set_viewport_size(dict(width=390,height=844))
            page.wait_for_timeout(1300)
            assert page.is_visible('#turn')
            snap('portrait')
            page.set_viewport_size(dims)
            page.wait_for_timeout(1300)
            assert not page.is_visible('#turn')
            frozen=snap('pause')
            page.wait_for_timeout(700)
            frozen2=snap('pause2')
            print('Pause drift',diff(frozen,frozen2))
            assert diff(frozen,frozen2)<1.0,'Still moving under pause'
            tap()
            page.wait_for_timeout(1500)
            assert diff(frozen,snap('resume'))>4,'Resume failed'
        if a.retry:
            page.wait_for_timeout(18000)
            lost=snap('lost')
            tap()
            page.wait_for_timeout(1700)
            retry=snap('retry')
            assert diff(lost,retry)>4, 'Retry failed'
        browser.close()
    if errors:
        raise RuntimeError(errors[:8])
    print('PASS')


def main():
    ap=argparse.ArgumentParser()
    ap.add_argument('--build',type=Path,default=ROOT/'build/web')
    ap.add_argument('--file',type=Path)
    ap.add_argument('--out',type=Path,default=ROOT/'outputs')
    ap.add_argument('--mobile',action='store_true')
    ap.add_argument('--retry',action='store_true')
    a=ap.parse_args()
    a.out.mkdir(parents=True,exist_ok=True)
    class OnePage(SimpleHTTPRequestHandler):
        def do_GET(self):
            if self.path!='/index.html':
                self.send_error(404)
                return
            self.send_response(200)
            self.send_header('Content-type','text/html; charset=UTF-8')
            self.send_header('Content-Length',str(a.file.stat().st_size))
            self.end_headers()
            with a.file.open('rb') as f:
                shutil.copyfileobj(f,self.wfile)
    handler=OnePage if a.file else partial(SimpleHTTPRequestHandler,directory=str(a.build))
    server=ThreadingHTTPServer(('127.0.0.1',0),handler)
    threading.Thread(target=server.serve_forever,daemon=True).start()
    try:
        check(a,'http://127.0.0.1:%d/index.html'%server.server_port)
    finally:
        server.shutdown()

if __name__=='__main__': main()
