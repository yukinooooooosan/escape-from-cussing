"""Alternate drawings. Match the closed eyelids to the original face
landmarks so neither the silhouette nor the earrings jump when blinking.
"""
from PIL import Image, ImageDraw, ImageFilter
import cutouts

im=cutouts.sheet('expressions')
for i,name in enumerate(['leftquarter','shock5','shock0','eyes0','eyes5','smile']):
    x=i%3*512; y=i//3*512
    blink=name.startswith('eyes')
    drawing=cutouts.part(im,(x,y,x+512,y+512),name,256,180,save=not blink)
    if not blink:
        continue
    idx=name[-1]
    face=Image.open(cutouts.out/f'head{idx}.png').convert('RGBA')
    if idx=='0':
        patch=drawing.crop((191,127,233,162)).resize((35,29))
        where=(195,129)
    else:
        patch=drawing.crop((29,125,75,159)).resize((38,30))
        where=(21,127)
    edge=Image.new('L',patch.size)
    ImageDraw.Draw(edge).rounded_rectangle((1,1,patch.width-2,patch.height-2),5,255)
    edge=edge.filter(ImageFilter.GaussianBlur(1.7))
    face.paste(patch,where,edge)
    face.save(cutouts.out/f'blink{idx}.png',optimize=True)
