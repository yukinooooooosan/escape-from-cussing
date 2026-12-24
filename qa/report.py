"""Exercise the complete offline review in three Chromium viewports."""
import argparse
from contextlib import contextmanager
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
import threading
from pathlib import Path
import shutil

from playwright.sync_api import expect, sync_playwright


@contextmanager
def serve(report):
    class Reader(BaseHTTPRequestHandler):
        def do_GET(self):
            if self.path != '/review':
                self.send_error(404)
                return
            self.send_response(200)
            self.send_header('Content-Type','text/html; charset=utf-8')
            self.send_header('Content-Length',str(report.stat().st_size))
            self.end_headers()
            with report.open('rb') as f:
                shutil.copyfileobj(f,self.wfile)

    with ThreadingHTTPServer(('127.0.0.1',0), Reader) as http:
        worker=threading.Thread(target=http.serve_forever,daemon=True)
        worker.start()
        try:
            yield f'http://127.0.0.1:{http.server_port}/review'
        finally:
            http.shutdown()
            worker.join()


def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument('report',type=Path)
    ap.add_argument('--out',type=Path,default=Path('outputs/report'))
    args=ap.parse_args()
    args.out.mkdir(exist_ok=True,parents=True)
    errors=[]
    with serve(args.report) as addr, sync_playwright() as p:
        browser=p.chromium.launch(executable_path=shutil.which('chromium'),headless=True)
        for name,w,h in [('desktop',1440,930),('phone',390,844),('horizontal',844,390)]:
            ctx=browser.new_context(viewport=dict(width=w,height=h),has_touch=w<900)
            page=ctx.new_page()
            page.on('pageerror',lambda e:errors.append(str(e)))
            page.on('console',lambda m:errors.append(m.text[:150]) if m.type=='error' else None)
            page.on('request',lambda r:errors.append(r.url[:100]) if r.url!=addr else None)
            page.goto(addr,timeout=85000)
            if errors: raise ValueError(errors)
            def shot(label,selector=''):
                target=page.locator(selector) if selector else page
                target.screenshot(path=args.out/(name+'-'+label+'.png'))
            def click(css):
                el=page.locator(css)
                el.tap() if w<900 else el.click()
            def decode(css):
                return page.locator(css).evaluate('async el => {await el.decode();return el.naturalWidth}')
            assert decode('#still')==1280
            assert page.locator('#place').inner_text()=='女装サロン'
            shot('top')
            click('#enlarge')
            assert page.locator('#viewer').is_visible()
            click('#vnext')
            assert '撮影中' in page.locator('#fulltitle').inner_text()
            page.keyboard.press('ArrowLeft')
            assert '私服' in page.locator('#fulltitle').inner_text()
            click('#close')
            assert page.locator('#viewer').is_hidden()
            click('#chapters button:nth-child(5)')
            assert page.locator('#place').inner_text()=='成人映画館'
            click('#cuts button:nth-child(3)')
            shot('theater','#places')
            click('#chapters button:last-child')
            click('#cuts button:last-child')
            click('#next')
            assert page.locator('#place').inner_text()=='女装バー'
            click('#prev')
            assert page.locator('#place').inner_text()=='暗闇と光'
            click('#motionlist button:text-is("鏡台")')
            click('#marks button:nth-child(2)')
            assert page.locator('#scrub').input_value()=='17'
            click('#speed')
            assert '0.5' in page.locator('#speed').inner_text()
            click('#play')
            expect(page.locator('#scrub')).not_to_have_value('17')
            click('#play')
            click('#marks button:nth-child(3)')
            click('#back')
            assert page.locator('#scrub').input_value()=='23'
            click('#forward')
            assert page.locator('#scrub').input_value()=='24'
            shot('gesture','#acting')
            click('#motionlist button:last-child')
            assert decode('#pose')==174
            click('#comparechoices button:nth-child(2)')
            click('button[data-mix="100"]')
            assert page.locator('#mix').input_value()=='100' and page.locator('#livecap').is_hidden()
            click('button[data-mix="50"]')
            shot('compare','#comparison-section')
            click('#compare')
            box=page.locator('#compare').bounding_box()
            center=box['y']+.5*box['height']
            assert 0<center<h,(box,center,h)
            page.mouse.move(box['x']+.1*box['width'],center)
            page.mouse.down()
            page.mouse.move(box['x']+.8*box['width'],center,steps=5)
            page.mouse.up()
            dragged=float(page.locator('#mix').input_value())
            assert abs(dragged-80)<2,(dragged,box,errors)
            click('#loss summary')
            click('#losses button:last-child')
            assert '振り向いてしまった' in page.locator('#hint').inner_text()
            shot('loss','#loss')
            page.evaluate("() => Promise.all([...document.images].map(img=>img.decode()))")
            dimensions=page.evaluate("""() => ({
                width:document.documentElement.scrollWidth,
                chapters:data.tour.length,
                shots:data.tour.flatMap(row=>row[4]).length,
                motion:data.poses.length, mistakes:data.loss.length,
                frames:data.poses.reduce((v,a)=>v+a.frames.length,0),
                bad:[...document.images].filter(a=>a.naturalWidth===0).length
            })""")
            print(name,dimensions,flush=True)
            assert dimensions==dict(width=w,chapters=11,shots=66,motion=15,mistakes=7,frames=778,bad=0)
            if name=='desktop':
                page.set_default_timeout(60000)
                checked=page.evaluate("""async () => {
                    let n=0;
                    const src=[...Object.values(data.pics),...data.poses.flatMap(a=>a.frames)];
                    for(let i=0;i<src.length;i+=10){
                        await Promise.all(src.slice(i,i+10).map(async function (v){
                            const f=new Image();f.src=v;await f.decode();n+=f.naturalHeight>0?1:0;
                        }));
                    }
                    return n
                }""")
                assert checked==len(set(page.evaluate("Object.keys(data.pics)")))+dimensions['frames']
                print('Decoded',checked,'images')
            ctx.close()
        browser.close()
    assert not errors,errors
    print('Interactive review PASS')


if __name__=='__main__':
    main()
