"""Open the standalone evidence file over a one-page loopback response."""
import argparse
import shutil
from pathlib import Path
from playwright.sync_api import sync_playwright


def main():
    ap=argparse.ArgumentParser()
    ap.add_argument("report",type=Path)
    ap.add_argument("--out",type=Path,default=Path("outputs/report"))
    args=ap.parse_args()
    args.out.mkdir(exist_ok=True,parents=True)
    errors=[]
    with sync_playwright() as p:
        browser=p.chromium.launch(executable_path=shutil.which("chromium"),headless=True)
        for name,w,h in [('desktop',1440,930),('phone',390,844),('horizontal',844,390)]:
            ctx=browser.new_context(viewport=dict(width=w,height=h),has_touch=w<900)
            page=ctx.new_page()
            page.on('pageerror',lambda e:errors.append(str(e)))
            addr='http://127.0.0.1/review'
            def serve(route):
                if route.request.url==addr:
                    route.fulfill(path=args.report,content_type='text/html; charset=utf-8')
                else:
                    errors.append(route.request.url[:100])
                    route.abort()
            page.route('**/*',serve)
            page.goto(addr,timeout=45000)
            assert page.get_by_role('button',name="名画座").count()==1
            page.screenshot(path=args.out/(name+'-top.png'))
            page.locator('#acting').scroll_into_view_if_needed()
            page.locator('button[data-frame="37"]').click()
            assert page.locator('#scrub').input_value()=='37'
            page.locator('#play').click()
            page.wait_for_function("Number(document.querySelector('#scrub').value)>40")
            page.locator('#play').click()
            page.locator('button[data-frame="42"]').click()
            page.locator('#next').click()
            page.locator('#back').click()
            assert page.locator('#scrub').input_value()=='42'
            page.locator('#acting').screenshot(path=args.out/(name+'-pose.png'))
            page.get_by_role('button',name='名画座').click()
            assert page.locator('#place').inner_text()=='名画座'
            page.locator('#places').screenshot(path=args.out/(name+'-theater.png'))
            for section in ['reference','loss','ends']:
                page.locator('#'+section+' summary').click()
                assert page.locator('#'+section+' img').first.is_visible()
            page.wait_for_function("Array.from(document.images).every(img=>img.complete && img.naturalWidth>0)")
            n=page.locator('img').count()
            assert n==22,n
            cells=page.locator('.web-turn img')
            assert cells.count()==8
            assert cells.first.evaluate("el => el.naturalWidth===174 && el.naturalHeight===228")
            per_row=4 if w<731 else 8
            assert cells.evaluate_all("cells => cells.filter(c=>c.offsetTop===cells[0].offsetTop).length")==per_row
            page.locator('.web-turn').screenshot(path=args.out/(name+'-turn.png'))
            dimensions=page.evaluate('({w:document.body.scrollWidth,h:document.body.scrollHeight,frames:media.poses.length})')
            assert dimensions['w']==w and dimensions['frames']==121
            print(name,n,dimensions,flush=True)
            ctx.close()
        browser.close()
    assert not errors,errors
    print('Interactive report PASS')


if __name__=='__main__':main()
