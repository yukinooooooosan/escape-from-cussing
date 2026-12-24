"""Pack Godot 4.8's non-threaded Web output into a self-contained page.

The loader's two worklets need blob URLs, and its two preloads need Responses.
No other code uses a special network path. Abort if Godot changes the loader.
"""
import argparse
import base64
import gzip
import html
import json
from pathlib import Path
import re


def once(source, old, new):
    if source.count(old) != 1:
        raise RuntimeError(f"Unexpected Godot template, expected one {old!r}")
    return source.replace(old, new)


def as64(data):
    return base64.b64encode(data).decode("ascii")


DECODER = """
const offlineAudio = Object.create(null);
const offlineData = Object.create(null);
function unpack64(encoded) {
  if (Uint8Array.fromBase64) return Uint8Array.fromBase64(encoded);
  const len=encoded.length;
  const result=new Uint8Array(len*3/4 - (encoded.endsWith("==") ? 2 : encoded.endsWith("=") ? 1 : 0));
  for (let begin=0;begin<len;begin+=262144) {
    const chunk=atob(encoded.slice(begin,begin+262144));
    for (let i=0;i<chunk.length;i++) result[begin*3/4+i]=chunk.charCodeAt(i);
  }
  return result;
}
function makeWorklet(source) {
  return URL.createObjectURL(new Blob([unpack64(source)],{type:'application/javascript'}));
}
async function packedFile(name) {
  const type=name.endsWith('.wasm') ? 'application/wasm' : 'application/octet-stream';
  const data=offlineData[name];
  if (!data) throw Error('Unknown resource '+name);
  const stream=new Blob([unpack64(data)]).stream().pipeThrough(new DecompressionStream("gzip"));
  return new Response(stream,{headers:{'Content-Type':type}});
}
"""


def convert(folder, dest):
    page=(folder/'index.html').read_text(encoding='utf-8')
    js=(folder/'index.js').read_text(encoding='utf-8')
    for name in ('index.png','index.apple-touch-icon.png','index.icon.png'):
        page=once(page,'"'+name+'"','"data:image/png;base64,'+as64((folder/name).read_bytes())+'"')
    js=once(js,'return fetch(file).then','return packedFile(file).then')
    pre=DECODER
    for worklet in ('audio.worklet.js','audio.position.worklet.js'):
        js=once(js,'return `$'+'{loadPath}.'+worklet+'`;','return offlineAudio["'+worklet+'"];')
        pre+=f'offlineAudio["{worklet}"]=makeWorklet("{as64((folder/("index."+worklet)).read_bytes())}");\n'
    for name in ('index.wasm','index.pck'):
        raw=(folder/name).read_bytes()
        data=as64(gzip.compress(raw,compresslevel=8,mtime=0))
        pre+=f'offlineData["{name}"]="{data}";\n'
    js=re.sub(r'</script',lambda _:r'<\/script',js,flags=re.I)
    page=once(page,'<script src="index.js"></script>',f'<script>\n{pre}\n{js}\n</script>')
    notices=Path(__file__).resolve().parents[1]/'licenses'
    credits='\n'.join(n.name+'\n'+n.read_text(encoding='utf-8') for n in sorted(notices.glob('*.txt')))
    page=once(page,'</body>','<pre hidden id="licenses">'+html.escape(credits)+'</pre>\n</body>')
    dest.parent.mkdir(exist_ok=True,parents=True)
    dest.write_text(page,encoding='utf-8')
    print(f"{dest} {dest.stat().st_size:,} bytes")


if __name__=='__main__':
    ap=argparse.ArgumentParser()
    ap.add_argument('build',type=Path)
    ap.add_argument('out',type=Path)
    a=ap.parse_args()
    convert(a.build,a.out)
