"""Contact sheet for qa/actor.gd."""
from PIL import Image, ImageDraw
import sys
from pathlib import Path
src=Path(sys.argv[1])
runs=[(list(range(0,90,6)),5),(list(range(96,186,6)),5),(list(range(156,246,6)),5)]
for j,(frames,n) in enumerate(runs):
    result=Image.new('RGB',(n*244,((len(frames)+n-1)//n)*424))
    for i,k in enumerate(frames):
        p=src/f'{k:04}.png'
        if not p.exists(): continue
        x=155+int(sys.argv[2])*311
        im=Image.open(p).crop((x-122,16,x+122,440))
        ImageDraw.Draw(im).text((2,4),str(k),'white')
        result.paste(im,(i%n*244,i//n*424))
    result.save(src/f'sheet{j}_{sys.argv[2]}.png')
