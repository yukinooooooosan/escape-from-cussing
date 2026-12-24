"""Local-only Web export harness. The default port is dynamically allocated."""
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
import argparse, threading, os, shutil
from playwright.sync_api import sync_playwright

root=Path(__file__).resolve().parents[1]
ap=argparse.ArgumentParser()
ap.add_argument('--build',type=Path,default=root/'build/web')
ap.add_argument('--out',type=Path,default=root/'outputs')
args=ap.parse_args()
args.out.mkdir(parents=True,exist_ok=True)
server=ThreadingHTTPServer(('127.0.0.1',0),partial(SimpleHTTPRequestHandler,directory=str(args.build)))
threading.Thread(target=server.serve_forever,daemon=True).start()
try:
 with sync_playwright() as p:
    browser=p.chromium.launch(executable_path=shutil.which('chromium'),headless=True,args=['--enable-unsafe-swiftshader','--use-gl=angle','--use-angle=swiftshader'])
    page=browser.new_page(viewport=dict(width=1280,height=720))
    page.on('pageerror',lambda e: print("ERROR",e))
    page.on('console',lambda m: print(m.type,m.text[:240]))
    page.goto('http://127.0.0.1:%d/index.html'%server.server_port)
    page.wait_for_timeout(3500)
    page.screenshot(path=args.out/'web.png')
    browser.close()
finally: server.shutdown()
