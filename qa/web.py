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
        if a.engine=='chromium':
            browser=p.chromium.launch(executable_path=shutil.which('chromium'),headless=not a.headed,
                ignore_default_args=['--disable-backgrounding-occluded-windows','--disable-renderer-backgrounding','--disable-background-timer-throttling'],
                args=['--ignore-gpu-blocklist','--enable-unsafe-swiftshader','--use-gl=angle','--use-angle=swiftshader'])
        else:
            engine=getattr(p,a.engine)
            browser=engine.launch(headless=not a.headed,executable_path=engine.executable_path)
        print(a.engine,browser.version,flush=True)
        dims=dict(width=844,height=390) if a.mobile else dict(width=1280,height=720)
        portrait_dims=dict(width=390,height=844)
        context=browser.new_context(viewport=portrait_dims if a.start_portrait else dims,
                                    has_touch=a.mobile,is_mobile=a.mobile,device_scale_factor=a.dpr)
        # Managed Chromium may prohibit file navigation. In this mode the
        # loopback server serves only our HTML, then we go offline.
        page=context.new_page()
        cdp=context.new_cdp_session(page) if a.mobile else None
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
        def direction(im):
            left=ImageStat.Stat(im.crop((0,18,90,154))).mean[0]
            right=ImageStat.Stat(im.crop((230,18,320,154))).mean[0]
            return right-left
        def loss_card(im):
            # Bright strokes of the first headline against the dimmed plate.
            glyphs=im.crop((110,56,210,74))
            return sum(glyphs.histogram()[181:])>65 and ImageStat.Stat(im).mean[0]<20
        def wait_scene(label, valid, timeout=14):
            deadline=time.monotonic()+timeout
            while True:
                current=snap(label)
                if valid(current):
                    return current
                if time.monotonic()>deadline:
                    raise AssertionError('Timed out waiting for '+label)
                page.wait_for_timeout(830)
        def challenge(points,mode):
            cdp.send('Input.dispatchTouchEvent',dict(type=mode,
                touchPoints=[dict(x=365+128*(i-1),y=162+24*(i-1),id=i) for i in points]))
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
        def expected(name):
            source='unread' if name=='bye' else 'looks'
            return Image.open(ROOT/'docs'/source/(name+'.webp')).convert("L").resize((320,180))
        def diff(x,y):
            return round(ImageStat.Stat(ImageChops.difference(x,y)).mean[0],1)
        t0=time.monotonic()
        page.goto(url,wait_until='domcontentloaded',timeout=45000)
        if a.file: context.set_offline(True)
        page.wait_for_function("""() => document.querySelector('#status').hidden ||
                              document.querySelector('#rail').hidden""",timeout=65000)
        if page.locator('#status').is_visible():
            raise RuntimeError(page.locator('#notice').inner_text(),errors)
        print('Ready after',round(time.monotonic()-t0,3),'s',flush=True)
        if a.start_portrait:
            page.wait_for_selector('#turn',state='visible',timeout=8000)
            snap('portrait-start')
            page.touchscreen.tap(192,360)
            page.set_viewport_size(dims)
            page.wait_for_selector('#turn',state='hidden',timeout=8000)
        page.wait_for_timeout(1750)
        info=page.locator('#canvas').evaluate("""e => ({
            width:e.width, height:e.height, dpr:window.devicePixelRatio,
            vendor:navigator.vendor,
            preserved:e.getContext('webgl2').getContextAttributes().preserveDrawingBuffer
        })""")
        print('canvas',info,flush=True)
        if info['vendor']=='Apple Computer, Inc.':
            assert not info['preserved'],'WebKit should present a new drawing buffer'
        title=snap('title')
        assert ImageStat.Stat(title).stddev[0]>10
        tap()
        page.wait_for_timeout(5250)
        snap('reply')
        tap()
        walk=wait_scene('walk',lambda im: direction(im)>5 and diff(im,expected('bye'))<8,timeout=75)
        assert diff(title,walk)>7,'Title input failed'
        press(True)
        page.wait_for_timeout(1500)
        look=wait_scene('look',lambda im: direction(im)<-5)
        assert diff(walk,look)>4,'Hold failed'
        if a.mobile:
            if a.rotate_hold:
                page.set_viewport_size(portrait_dims)
                page.wait_for_selector('#turn',state='visible',timeout=8000)
                challenge([],'touchEnd')
                page.wait_for_timeout(760)
                page.set_viewport_size(dims)
                page.wait_for_selector('#turn',state='hidden',timeout=8000)
                page.wait_for_timeout(920)
                pause_look=snap('pause-look')
                page.wait_for_timeout(600)
                assert diff(pause_look,snap('pause-look-still'))<1
                press(True)
                page.wait_for_timeout(680)
                look=wait_scene('resume-look',lambda im: direction(im)<-5 and diff(im,pause_look)>4)
                print('Resumed the interrupted hold')
            challenge([1,2],'touchStart')
            page.wait_for_timeout(420)
            challenge([2],'touchEnd')
            page.wait_for_timeout(1200)
            second=snap('second-finger')
            assert direction(second)<-8,'First finger release lost hold'
            challenge([],'touchEnd')
            print("Multitouch held until last finger")
        else:
            press(False)
        page.wait_for_timeout(1300)
        again=wait_scene('release',lambda im: direction(im)>5)
        assert diff(again,look)>4,'Release failed'
        if a.mobile:
            page.set_viewport_size(portrait_dims)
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
            wait_scene('resume',lambda im: diff(frozen,im)>4)
            page.evaluate("window.dispatchEvent(new Event('blur'))")
            page.wait_for_timeout(860)
            paused=snap('blurred')
            page.evaluate("window.dispatchEvent(new Event('focus'))")
            page.wait_for_timeout(1120)
            after=snap('focused')
            print('Focus drift',diff(paused,after))
            assert diff(paused,after)<1.0,'Still moving after focus change'
            tap()
            page.wait_for_timeout(800)
            wait_scene('resumed-focus',lambda im: diff(paused,im)>4)
            # Playwright normally keeps each page focused. Give a second
            # real page focus before requesting a native freeze/resume.
            cdp.send('Emulation.setFocusEmulationEnabled', {'enabled':False})
            before=page.evaluate('document.cruisingPause')
            other=context.new_page()
            other.bring_to_front()
            page.wait_for_timeout(650)
            flags=page.evaluate('[document.hidden,document.hasFocus()]')
            print('Other tab',flags)
            assert flags[1] is False
            cdp.send('Page.setWebLifecycleState',{'state':'frozen'})
            page.wait_for_timeout(1250)
            cdp.send('Page.setWebLifecycleState',{'state':'active'})
            page.bring_to_front()
            other.close()
            page.wait_for_timeout(900)
            both=page.evaluate('[document.cruisingPause,document.hidden]')
            print('Pause signals before / after tab switch',before,both)
            assert both[0]>before and not both[1]
            tab=snap('tab')
            page.wait_for_timeout(1000)
            drift=diff(tab,snap('tab-still'))
            print('Tab drift',drift)
            assert drift<1.
            tap()
            page.wait_for_timeout(1000)
            wait_scene('tab-resumed',lambda im: diff(tab,im)>4)
        if a.retry:
            # The first missed lunge now comes after the bar door and
            # the woman in the red dress. Their waits have no time limit.
            for name in ['door','street']:
                ref=expected(name)
                wait_scene(name,lambda im: diff(im,ref)<9,timeout=115)
                if name=='door': tap()
                else:
                    press(True)
                    page.wait_for_timeout(1450)
                    press(False)
            lost=wait_scene('lost',loss_card,timeout=220)
            page.wait_for_timeout(650)
            tap()
            page.wait_for_timeout(1700)
            retry=wait_scene('retry',lambda im: not loss_card(im) and direction(im)>5 and ImageStat.Stat(im).mean[0]>23)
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
    ap.add_argument('--start-portrait',action='store_true')
    ap.add_argument('--rotate-hold',action='store_true')
    ap.add_argument('--dpr',type=float,default=1.0)
    ap.add_argument('--engine',choices=['chromium','firefox','webkit'],default='chromium')
    ap.add_argument('--headed',action='store_true',help='Use a real display or Xvfb')
    a=ap.parse_args()
    if a.start_portrait or a.rotate_hold:
        a.mobile=True
    if a.mobile and a.engine!='chromium':
        ap.error('Touch event emulation requires Chromium CDP. Other engines use keyboard and mouse.')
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
