"""Replay a fixed input trace against a released Godot Web pack.

Only the HTML launch arguments are changed for this test. Physics still runs
at 60 Hz. Each browser presentation covers 60/fps physics ticks. No game
state is inspected or patched. Screenshots and logs are the evidence.
"""
from functools import partial
from http.server import SimpleHTTPRequestHandler,ThreadingHTTPServer
import argparse,base64,json,shutil,subprocess,threading,time
from pathlib import Path
from playwright.sync_api import sync_playwright
from PIL import Image, ImageChops, ImageStat

ROOT=Path(__file__).resolve().parents[1]
HARNESS="""
(plan => {
  const raf=window.requestAnimationFrame.bind(window);
  const inputs = new Map(plan.input.map(([frame,down,action])=>[frame,{down,action}]));
  const output = window.playtest={frame:0,count:0,done:false,elapsed:0};
  if (plan.poses) window.poses = {};
  window.cues = {};
  let t0;
  function button(down) {
    const canvas=document.getElementById('canvas');
    if (plan.touch) {
      const pt=new Touch({identifier:0,target:canvas,clientX:328,clientY:180,
                         pageX:328,pageY:180,screenX:328,screenY:180,force:1});
      const points=down?[pt]:[];
      canvas.dispatchEvent(new TouchEvent(down?'touchstart':'touchend',
          {touches:points,targetTouches:points,changedTouches:[pt],bubbles:true,cancelable:true}));
    } else {
      const event=new KeyboardEvent(down?'keydown':'keyup',
         {key:' ',code:'Space',keyCode:32,which:32,repeat:false,bubbles:true,cancelable:true});
      canvas.dispatchEvent(event);
    }
    output.count++;
  }
  window.requestAnimationFrame=function(cb) {
     if(cb.name!=='MainLoop_runner') return raf(cb);
     return raf(function(t) {
        const status=document.getElementById('status');
        if(!status || !status.hidden || output.done) return cb(t);
        if(!t0) t0=t;
        let index=output.frame;
        const edge=inputs.get(index);
        if(edge) {button(edge.down); console.log('key',index,edge.down,edge.action)}
        cb(t);
        const target=plan.samples[index];
        if (target && (/^(lost|retry|line)_/.test(target) || target==="wake")) {
          // Freeze the actual frame before a compositor or screenshot delay.
          const c=document.getElementById('canvas');
          const dst=document.createElement('canvas');
          dst.width=640;
          dst.height=360;
          const h=Math.min(c.height,c.width*9/16),w=h*16/9;
          dst.getContext('2d').drawImage(c,(c.width-w)/2,(c.height-h)/2,w,h,0,0,640,360);
          window.cues[target]=dst.toDataURL().split(',')[1];
        }
        if (plan.poses && index >= plan.shift+80 && index <= plan.shift+118) {
          // Copy a fixed crop before the browser releases the WebGL buffer.
          const c=document.getElementById('canvas');
          const dst=document.createElement('canvas');
          dst.width=174;
          dst.height=228;
          dst.getContext('2d').drawImage(c,328,117,174,228,0,0,174,228);
          window.poses[index-plan.shift]=dst.toDataURL().split(',')[1];
        }
        output.frame++;
        output.elapsed=t-t0;
        if(index>=plan.last) output.done=true;
     });
  };
})(PLAN)
"""

def verify_ending(path,quick=False):
    # A delivered key sequence alone cannot prove the character reached the
    # ending. Compare both the full plate and the two centered text lines.
    def normalize(p):
        with Image.open(p) as im:
            w,h=im.size
            return im.crop(((w-h*16/9)*.5,0,(w+h*16/9)*.5,h)).convert("L").resize((320,180))
    name='again' if quick else 'light'
    if quick:
        # A restart alone could also be a reset. Check the waking face
        # independently, then the waiting pose at the current counter.
        wake=normalize(path.with_name("wake.png"))
        ref=normalize(ROOT / 'docs/sumire/wake.webp')
        face=ImageStat.Stat(ImageChops.difference(ref,wake).crop((0,3,320,108))).mean[0]
        print("Waking portrait error %.2f"%face)
        assert face<8, 'Missing the waking still before the second night'
    expected=normalize(ROOT / ('docs/unread/bye.webp' if quick else 'docs/rain/ending.webp'))
    actual=normalize(path)
    diff=ImageChops.difference(expected,actual)
    image_error=ImageStat.Stat(diff).mean[0]
    text_error=ImageStat.Stat(diff.crop((76,154,244,178) if quick else (43,62,277,119))).mean[0]
    print("Ending",name,"image error %.2f, lettering error %.2f"%(image_error,text_error))
    assert image_error<8 and text_error<12,'Ending does not match the Godot capture'

def replay(a,server):
    argv=['godot','--headless','--path',str(ROOT/'game'),'--script',str(ROOT/'qa/trace.gd'),'--','--fps',str(a.fps)]
    if a.reseat: argv+=['--reseat']
    if a.quick: argv+=['--quick']
    if a.failures: argv+=['--failures']
    if a.sustain: argv+=['--sustain']
    if a.glances: argv+=['--glances']
    if a.poses:
        shift=round(14.35*a.fps)
        trace={'input': [[4,True,'title'],[9,False,'go'],[70,True,'phone'],[73,False,'read'],[shift+87,True,'stop'],[shift+101,False,'release']],
               'samples':{},'last':shift+119,'poses':True,'shift':shift}
    else:
        trace=json.loads(subprocess.check_output(argv,text=True).strip().splitlines()[-1])
    trace['touch']=a.mobile
    trace['failures']=a.failures
    print('trace',trace,flush=True)
    errors=[]
    moments=sorted((int(t),k) for t,k in trace['samples'].items()
                   if not k.startswith(('lost_','retry_','line_')) and k!='wake')
    with sync_playwright() as p:
        if a.engine=='chromium':
            browser=p.chromium.launch(executable_path=shutil.which('chromium'),headless=not a.headed,
               args=['--ignore-gpu-blocklist','--enable-unsafe-swiftshader','--use-gl=angle','--use-angle=swiftshader'])
        else:
            engine=getattr(p,a.engine)
            browser=engine.launch(executable_path=engine.executable_path,headless=not a.headed)
        print(a.engine,browser.version,flush=True)
        viewport={'width':844,'height':390} if a.mobile else {'width':1280,'height':720}
        page=browser.new_page(viewport=viewport,is_mobile=a.mobile,has_touch=a.mobile)
        def console(m):
            if m.type=='error' or 'SCRIPT ERROR' in m.text: errors.append(m.text[:300])
            print(m.type,m.text[:260],flush=True)
        page.on('pageerror',lambda e:errors.append(str(e)))
        page.on('console',console)
        page.add_init_script(script=HARNESS.replace('PLAN',json.dumps(trace)))
        page.goto('http://127.0.0.1:%d/index.html'%server.server_port,wait_until='domcontentloaded',timeout=90000)
        page.wait_for_selector('#status[hidden]',state='attached',timeout=90000)
        last=-1
        bound=time.monotonic()+a.timeout
        while time.monotonic()<bound:
            page.wait_for_timeout(290)
            if errors: raise RuntimeError(errors[:5])
            info=page.evaluate('window.playtest')
            n=info['frame']
            if n<1 and time.monotonic()+a.timeout-bound>90:
                raise RuntimeError('No Godot animation frames observed')
            if last<0 or n-last>=100:
                print('progress',info,flush=True)
                last=n
            while moments and n>=moments[0][0]:
                wanted,name=moments.pop(0)
                page.screenshot(path=a.out/(name+'.png'),timeout=30000)
                print('capture',name,wanted,n,flush=True)
            if info['done'] or (a.stop and n>a.stop):break
        page.screenshot(path=a.out/'last.png')
        print('finish',info,flush=True)
        if a.poses:
            poses=page.evaluate('window.poses')
            assert info['done'] and len(poses)==39 and info['count']==len(trace['input'])
            for name, data in poses.items():
                (a.out/(name+'.png')).write_bytes(base64.b64decode(data,validate=True))
            # Eight frames for the handoff document. The 39 originals remain
            # in the output directory for inspection at 15 Hz.
            strip=Image.new('RGB',(8*176,230),(12,7,12))
            for n, frame in enumerate([82,87,89,91,93,99,106,116]):
                with Image.open(a.out/(str(frame)+'.png')) as image:
                    assert ImageStat.Stat(image.convert('L')).stddev[0]>16
                    strip.paste(image,(1+n*176,1))
            strip.save(a.out/'mobile.webp',lossless=True)
            print('39 browser frames and strip verified')
        # The desktop compositor can lag a whole line under software GL.
        # Inspect what the game actually drew on that animation frame.
        captures=page.evaluate('window.cues')
        names={v for v in trace['samples'].values() if v.startswith(('lost_','retry_','line_')) or v=='wake'}
        for name, data in captures.items():
            assert name in names
            file=a.out/(name+'.png')
            file.write_bytes(base64.b64decode(data,validate=True))
            with Image.open(file) as shot:
                assert ImageStat.Stat(shot.convert('L')).stddev[0]>3,(name,'blank')
        print('Timed captures',list(captures))
        if not a.stop:
            assert names==set(captures)
            if a.failures: assert sum(v.startswith(('lost_','retry_')) for v in names)==18
        browser.close()
    if not a.stop and not a.poses:
        assert info['done'] and info['count']==len(trace['input'])
        verify_ending(a.out/'last.png',a.quick)
    assert n>0


def main():
    ap=argparse.ArgumentParser()
    ap.add_argument('--build',type=Path,default=ROOT/'build/web')
    ap.add_argument('--out',type=Path,default=ROOT/'outputs/replay-web')
    ap.add_argument('--reseat',action='store_true',help='Release twice for 400 ms in the cinema before taking the key.')
    ap.add_argument('--quick',action='store_true')
    ap.add_argument('--sustain',action='store_true',help='Hold the train window from the prompt until arrival.')
    ap.add_argument('--failures',action='store_true',help='Fail once for each reason, tap to retry, then escape.')
    ap.add_argument('--glances',action='store_true',help='Turn toward the swing, wigs, laundry and extra heels.')
    ap.add_argument('--mobile',action='store_true')
    ap.add_argument('--fps',type=int,default=10)
    ap.add_argument('--engine',choices=['chromium','firefox','webkit'],default='chromium')
    ap.add_argument('--headed',action='store_true')
    ap.add_argument('--poses',action='store_true',help='Capture the first turn on the compact Web stage.')
    ap.add_argument('--stop',type=int,default=0)
    ap.add_argument('--timeout',type=int,default=1600)
    a=ap.parse_args()
    if a.poses:
        if a.stop or a.quick or a.failures or a.sustain or a.glances: ap.error('--poses uses a short dedicated replay')
        a.mobile=True
        a.fps=15
    if a.mobile and a.engine=='firefox': ap.error('Firefox does not emulate mobile viewports')
    if a.fps<10 or 60%a.fps: ap.error('fps must be 10 or higher and divide 60')
    a.out.mkdir(parents=True,exist_ok=True)
    class Local(SimpleHTTPRequestHandler):
        def do_GET(self):
            if self.path!='/index.html': return super().do_GET()
            page=(a.build/'index.html').read_text()
            assert page.count('"args":[]')==1
            page=page.replace('"args":[]','"args":["--fixed-fps","%d"]'%a.fps).encode('utf-8')
            self.send_response(200)
            self.send_header('Content-Type','text/html')
            self.send_header('Content-Length',str(len(page)))
            self.end_headers()
            self.wfile.write(page)
    server=ThreadingHTTPServer(('127.0.0.1',0),partial(Local,directory=str(a.build)))
    threading.Thread(target=server.serve_forever,daemon=True).start()
    try: replay(a,server)
    finally: server.shutdown()


if __name__=='__main__': main()
