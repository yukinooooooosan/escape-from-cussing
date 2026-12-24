"""Local launcher for the multi-file release. Only the web folder is served."""
import argparse
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
import webbrowser

def main():
    ap=argparse.ArgumentParser()
    ap.add_argument('--dir',type=Path,default=Path(__file__).resolve().parent/'web')
    ap.add_argument('--no-browser',action='store_true')
    ap.add_argument('--port',type=int,default=0)
    a=ap.parse_args()
    if not (a.dir/'index.html').is_file() or not (a.dir/'index.pck').is_file():
        raise SystemExit("First extract the whole zip including the web directory.")
    class Content(SimpleHTTPRequestHandler):
        extensions_map={**SimpleHTTPRequestHandler.extensions_map,
            '.wasm':'application/wasm','.pck':'application/octet-stream','.js':'text/javascript'}
    handler=partial(Content,directory=str(a.dir.resolve()))
    with ThreadingHTTPServer(('127.0.0.1',a.port),handler) as server:
        url='http://127.0.0.1:%d/index.html'%server.server_port
        print(url+'   Ctrl+C to stop',flush=True)
        if not a.no_browser:
            webbrowser.open_new_tab(url)
        try: server.serve_forever()
        except KeyboardInterrupt: pass

if __name__=='__main__': main()
