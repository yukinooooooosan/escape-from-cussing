"""Headless checks of the production project and control traces."""
import argparse
from pathlib import Path
import re
import subprocess

ROOT=Path(__file__).resolve().parents[1]

def main():
    ap=argparse.ArgumentParser()
    ap.add_argument('--godot',default='godot')
    ap.add_argument('--import-project',action='store_true',help='Import assets first (for fresh checkouts).')
    ap.add_argument('--log',type=Path)
    args=ap.parse_args()
    saved=[]
    def test(label,argv,silent=False):
        print('==',label,'==',flush=True)
        res=subprocess.run([args.godot,'--headless',*argv],cwd=ROOT,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True,timeout=240)
        log=res.stdout
        bad=re.search(r'(^|\n)(SCRIPT ERROR|ERROR|FAIL |WARNING:.*leaked)',log)
        if not silent or res.returncode or bad:
            print(log.rstrip(),flush=True)
        if not silent: saved.append(label+'\n'+log)
        if res.returncode or bad: raise SystemExit(1)
    if args.import_project:
        test('Godot asset import',['--path','game','--import'],True)
    test('First launch',['--path','game','--quit-after','5'])
    test('AnimationPlayer',['--path','qa/turn_smoke'])
    for name in ('compare','pose_checks','gestures','contacts','stair_checks','motion_limits','bench','swaps','follower','input','menu','after_input','windows','run','dream','choices','story_v02','glances','learning','cadence','trace'):
        test(name,['--path','game','--script',str(ROOT/'qa'/(name+'.gd'))])
    test('Immediate departure',['--path','game','--script',str(ROOT/'qa/trace.gd'),'--','--quick'])
    test('Eight retries',['--path','game','--script',str(ROOT/'qa/trace.gd'),'--','--failures'])
    if args.log:
        args.log.parent.mkdir(parents=True,exist_ok=True)
        args.log.write_text('\n'.join(saved),encoding='utf-8')
    print('All headless checks passed.')

if __name__=='__main__': main()
