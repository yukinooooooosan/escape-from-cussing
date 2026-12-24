"""Check the private build archives and the loopback launcher from a clean folder."""
import argparse
import base64
import gzip
from pathlib import Path
import re
import signal
import subprocess
import sys
import tempfile
from urllib.request import urlopen
from zipfile import ZipFile


def check(output):
    with tempfile.TemporaryDirectory() as tmp:
        for name in ('Hatten-web','Hatten-linux'):
            with ZipFile(output/(name+'.zip')) as package:
                assert package.testzip() is None
                assert all(item.startswith(name+'/') and '..' not in Path(item).parts for item in package.namelist())
                package.extractall(tmp)
            root=Path(tmp)/name
            assert '女装ハッテン場からの脱出 〜Escape from Cruising〜' in (root/'README.txt').read_text(encoding='utf8')
            for license in ['GODOT.txt','OFL.txt']:
                assert (root/'licenses'/license).stat().st_size>1000
        linux=Path(tmp)/'Hatten-linux/Hatten.x86_64'
        with linux.open('rb') as stream:
            assert stream.read(4)==b'\x7fELF'
        launch=Path(tmp)/'Hatten-web'
        web=launch/'web'
        single=(output/'Hatten.html').read_bytes()
        assert b'id="licenses"' in single
        for key in ['index.wasm','index.pck']:
            payload=re.search(rb'offlineData\["'+re.escape(key.encode())+rb'"\]="([^"]+)"',single)
            assert payload and gzip.decompress(base64.b64decode(payload[1],validate=True))==(web/key).read_bytes()
        print("Archives, manual, licenses and embedded PCK/WASM verified.",flush=True)
        child=subprocess.Popen([sys.executable,'play_web.py','--no-browser'],cwd=launch,
                               stdout=subprocess.PIPE,stderr=subprocess.PIPE,text=True)
        try:
            address=child.stdout.readline().split(' ')[0]
            assert address.startswith('http://127.0.0.1:') and address.endswith('/index.html')
            for item in sorted(web.iterdir()):
                with urlopen(address.removesuffix('index.html')+item.name,timeout=25) as response:
                    mime=response.headers['Content-Type']
                    print(item.name,mime,item.stat().st_size)
                    if item.name.endswith('.wasm'):assert mime=='application/wasm'
                    if item.name.endswith('.js'):assert mime=='text/javascript'
                    assert response.status==200 and response.read()==item.read_bytes()
        finally:
            if child.poll() is None:
                if sys.platform=='win32':child.terminate()
                else:child.send_signal(signal.SIGINT)
            child.wait(timeout=10)
        print('Loopback launcher verified.')

if __name__=='__main__':
    ap=argparse.ArgumentParser()
    ap.add_argument('folder',type=Path)
    check(ap.parse_args().folder)
