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

CRUISING_ART=("alley audience bar bridge coach cross crossing crowdB fence filmnight "
              "filmrow filmtaxi flood foyer friend front guest hotel hotelhall jamb "
              "konbini pond portals salute short shutters sit stand station station_b "
              "street taxi train trunk ward wc").split()
FOLEY="shoes pursuer metal wood creak bang scrape bell buzz swing sting heartbeat hall park reel dawn".split()
CRUISING_FOLEY="chair exhale inside latch night pass platform pub runningwater rush".split()

TOKYO_ART="portrait heads short 01-sumire 02-outside 03-nightlife city inside suite commute home park film bridge".split()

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
    required += [src/"tokyo"/(s+".png") for s in TOKYO_ART]
    revision=src/'revision'
    required+=[revision/'art'/(n+'.png') for n in CRUISING_ART]
    required+=[src/'hand/hatten-escape/reference/park.png']
    required+=[args.fonts/f'NotoSerifCJK-{weight}.ttc' for weight in ('Regular','Bold')]
    required.append(args.fonts/"NotoSansCJK-Regular.ttc")
    if not args.skip_audio:
        required+=[src/'sound'/(n+'.wav') for n in FOLEY]
        required+=[revision/'sound'/(n+'.wav') for n in CRUISING_FOLEY]
    missing=[str(p) for p in required if not p.is_file()]
    if missing:
        ap.error('Missing source files: '+' '.join(missing))
    (ROOT/'game/ui').mkdir(exist_ok=True,parents=True)
    for code in ['cutouts','expressions','wardrobe']:
        execute(sys.executable,'tools/'+code+'.py',src)
    execute(sys.executable,'tools/stage_art.py',src,'props','interior','acting','film',*PLATES)
    execute(sys.executable,'tools/night_art.py',revision/'art')
    execute(sys.executable,"tools/tokyo.py",src/"tokyo",args.fonts.resolve())
    execute('magick',src/'crest.png','-resize','256x256','-depth','8','-strip','game/ui/key.png')
    execute(sys.executable,'tools/typeface.py',args.fonts.resolve())
    if not args.skip_audio:
        execute(sys.executable,'tools/foley.py',src/'sound')
        execute(sys.executable,'tools/foley.py',revision/'sound','--cruising')

if __name__=='__main__': main()
