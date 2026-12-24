"""Check the stand-alone visual QA log at phone and desktop widths."""
import argparse
from pathlib import Path
import shutil
from playwright.sync_api import sync_playwright

from report import serve


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('html', type=Path)
    p.add_argument('--out', type=Path, default=Path('outputs/verification'))
    args = p.parse_args()
    args.out.mkdir(parents=True, exist_ok=True)
    errors = []
    with serve(args.html) as url, sync_playwright() as driver:
        browser = driver.chromium.launch(headless=True, executable_path=shutil.which('chromium'))
        for w,h in [(1366,768),(390,844),(844,390),(320,568),(568,320)]:
            page = browser.new_page(viewport=dict(width=w, height=h), has_touch=w<1000)
            def click(css):
                el=page.locator(css)
                el.tap() if w<1000 else el.click()
            def shot(slug):
                if w in (1366,390,844):
                    page.screenshot(path=args.out/(str(w)+'-'+slug+'.png'))
            page.on('pageerror',lambda exc: errors.append(str(exc)))
            page.on('request',lambda r: errors.append(r.url[:140]) if r.url!=url else None)
            page.goto(url)
            page.context.set_offline(True)
            report = page.evaluate("""async () => {
                const photos=[...document.querySelectorAll('main img')];
                await Promise.all(photos.map(im => im.decode()));
                const bad=[...document.links].filter(a=>!a.hash || !document.getElementById(a.hash.substring(1)));
                return [document.documentElement.scrollWidth, photos.length, bad.length];
            }""")
            print(w,h,report,flush=True)
            assert report == [w,42,0]
            shot('start')
            click('a[href="#part1"]')
            click('a[href="#mirror"]')
            assert page.locator('dialog').is_visible()
            assert '鏡だけが遅れる' in page.locator('#caption').inner_text()
            shot('mirror')
            click('#next')
            assert 'あと一駅' in page.locator('#caption').inner_text()
            page.keyboard.press('ArrowLeft')
            assert '鏡だけが遅れる' in page.locator('#caption').inner_text()
            page.keyboard.press('Escape')
            assert not page.locator('dialog').is_visible()
            page.evaluate("document.querySelector('#shots').scrollIntoView()")
            shot('shots')
            click('#lost_hands')
            click('#next')
            assert '何もない暗闇' in page.locator('#caption').inner_text()
            click('#prev')
            click('#close')
            assert not page.locator('dialog').is_visible()
            page.evaluate("document.querySelector('.recovery').scrollIntoView()")
            shot('loss')
            click('#issues summary')
            assert page.locator('#issues h3').first.is_visible()
            dimensions=page.evaluate("""async () => {
                document.querySelectorAll('details').forEach(item=>item.open=true);
                const result=[];
                for(const b of document.querySelectorAll('.still')){
                    b.click();
                    const d=document.getElementById('viewer');
                    await document.getElementById('photo').decode();
                    if(d.scrollWidth>d.clientWidth+1||d.scrollHeight>d.clientHeight+1) result.push(b.id);
                    d.close();
                }
                return [document.documentElement.scrollWidth, result]
            }""")
            print('All views',dimensions,flush=True)
            assert dimensions==[w,[]]
            assert not errors, errors[:2]
            page.close()
        browser.close()
    print('PASS')


if __name__ == '__main__':
    main()
