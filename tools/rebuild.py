"""Regenerate the art and Foley for editing. Back up modifications first.

Input is the optional production art kit. Originals are NEVER required for
running the game or exporting a new build. Godot .import settings are tracked.
"""
import argparse
from pathlib import Path
import subprocess,sys

ROOT=Path(__file__).resolve().parents[1]
PLATES=("salon_a salon_b salon_c locker_a locker_b park_a park_b park_c park_d "
        "cinema_a cinema_b cinema_c tower_a tower_b tower_c dream_a dream_b "
        "dream_c gate dawn dawn_b title mirror").split()
SHEETS="paperdoll heads arms expressions man reachB watcher frames hands jackets skirts crest projection".split()

def execute(*command):
    subprocess.run(command,check=True,cwd=ROOT)

def main():
    ap=argparse.ArgumentParser()
    ap.add_argument('sources',type=Path)
    ap.add_argument('--fonts',type=Path,default=Path('/usr/share/fonts/opentype/noto'))
    ap.add_argument('--skip-audio',action='store_true')
    args=ap.parse_args()
    src=args.sources.resolve()
    required=[src/(n+'.png') for n in PLATES+SHEETS]
    required+=[src/'hand/hatten-escape/reference/park.png']
    required+=[args.fonts/f'NotoSerifCJK-{weight}.ttc' for weight in ('Regular','Bold')]
    if not args.skip_audio:
        required+=[src/'sound'/(n+'.wav') for n in
            'shoes pursuer metal wood creak bang scrape bell buzz swing sting heartbeat hall park reel dawn'.split()]
    missing=[str(p) for p in required if not p.is_file()]
    if missing:
        ap.error('Missing source files: '+' '.join(missing))
    for code in ['cutouts','expressions','wardrobe']:
        execute(sys.executable,'tools/'+code+'.py',src)
    execute(sys.executable,'tools/stage_art.py',src,'props','interior','acting','film',*PLATES)
    execute('magick',src/'crest.png','-resize','256x256','-depth','8','-strip','game/ui/key.png')
    execute(sys.executable,'tools/typeface.py',args.fonts.resolve())
    if not args.skip_audio:
        execute(sys.executable,'tools/foley.py',src/'sound')

if __name__=='__main__': main()
