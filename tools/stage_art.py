"""Prepare original layered scenery. Keep art and hit areas independent."""
from pathlib import Path
import sys, math
from PIL import Image,ImageDraw,ImageFilter,ImageOps,ImageEnhance
import numpy as np
import cutouts
src = cutouts.src
art = Path(__file__).resolve().parents[1]/'game/art'
props = art/'props'
actors = art/'people'
walls = art/'back'
for path in (props,actors,walls): path.mkdir(parents=True,exist_ok=True)
refs=src/'hand/hatten-escape/reference'
def matte(im,name,polys=(),holes=(),path=props,blur=.46):
    scl=3
    mask=Image.new('L',(im.width*scl,im.height*scl))
    pen=ImageDraw.Draw(mask)
    for group,v in [(polys,255),(holes,0)]:
        for poly in group: pen.polygon([i*scl for i in poly],v)
    cut=im.convert('RGBA')
    cut.putalpha(mask.resize(im.size,Image.Resampling.LANCZOS).filter(ImageFilter.GaussianBlur(blur)))
    cut.save(path/(name+'.png'))
    return cut

def park():
    im=Image.open(refs/'park.png')
    piece=im.crop((900,475,1276,729))
    planks=[]
    for y0,y1 in [(54,74),(77,95),(99,115),(119,135)]:
        planks.append([39,y0,53,y0,54,y1,39,y1])
        planks.append([321,y0,337,y0,337,y1,321,y1])
        planks.append([26,y0,351,y0,353,y1,26,y1])
    matte(piece,'bench',planks+[
        [39,84,50,86,52,148,39,149],[321,86,334,91,339,152,327,151],
        [16,156,27,147,347,146,370,155,371,168,15,168],
        [35,167,103,167,67,173,49,189,45,244,49,245,49,249,28,249,29,244,32,243],
        [299,167,354,167,355,242,359,244,360,249,340,249,340,245,344,243,341,188,336,173]])
    chair=im.crop((1263,490,1420,730))
    matte(chair,'seat',[
        [12,90,11,32,15,20,25,10,49,7,90,6,104,10,114,19,117,29,119,84,145,84,145,189,141,190,140,214,154,225,154,232,130,232,106,219,106,212,135,211,132,177,124,180,113,181,43,181,33,177,32,211,45,212,46,232,18,232,3,222,4,214,18,213,18,178,7,173,6,89]])
    trunk=im.crop((38,0,636,806))
    matte(trunk,'trunk',[
        [20,789,74,755,143,741,182,664,197,582,222,510,247,421,274,341,244,231,208,153,189,99,153,30,98,0,183,0,242,73,266,122,287,58,292,0,350,0,327,93,330,134,425,96,550,0,598,0,580,57,520,125,439,162,401,220,360,273,351,378,309,492,275,599,256,656,250,729,279,763,311,786,330,796,257,790,221,798,176,782,144,792,109,793,68,791]])
    # With parallax a foreground canopy obscures only the top of the frame.
    canopy=im.crop((256,0,880,250))
    matte(canopy,'branch',[
        [45,0,621,0,566,31,547,49,520,25,456,49,400,86,382,76,370,111,341,135,295,143,267,165,245,158,191,199,140,226,63,249,19,232,10,111]])
    # A tile taken from the old bench supplies grain for rust and wood.
    im.crop((977,575,1209,588)).save(props/'grain.png')
    cutouts.out=actors
    man=cutouts.sheet('man')
    for i,(r,w) in enumerate([((155,21,556,512),313),((922,0,1322,512),301),((3,512,630,1024),520),((655,515,1536,1024),777)]):
        cutouts.part(man,r,'reach'+str(i),w,threshold=164)
    ghost=cutouts.sheet('watcher')
    for n,r,w in [('face',(70,0,574,465),220),('mask',(599,0,966,471),198),('shirt',(1054,0,1430,496),196),('arm',(126,470,428,1024),123),('leg',(564,471,888,1024),121),('boot',(998,687,1536,1024),140)]:
        cutouts.part(ghost,r,'shade_'+n,w,threshold=142)

def acting():
    cutouts.out=actors
    poses=cutouts.sheet('reachB')
    for idx in range(4):
        x=768*(idx%2)
        y=512*(idx//2)
        cutouts.part(poses,(x,y,x+768,y+512),'reach'+str(idx+4),threshold=163)

def interior():
    im=Image.open(src/'locker_a.png')
    key=im.crop((851,474,882,537))
    # The key's pivot stays inside the recess. Behind it the same door
    # provides an uninterrupted strip of hammered metal.
    matte(key,'key',[[12,1,19,3,20,13,28,29,26,52,19,60,9,58,4,51,4,28,11,11]],
        [[15,27,19,31,21,41,20,47,17,51,13,50,11,41,12,32]])
    im.paste(im.crop((883,476,914,537)),(851,476))
    door=im.crop((842,241,937,743))
    door.save(props/'door.png')
    im.crop((645,232,1036,758)).save(props/'bank.png')
    im=Image.open(src/'tower_a.png')
    im.crop((712,298,1014,742)).save(props/'lift.png')
    im=Image.open(src/'gate.png')
    im.crop((645,305,1028,739)).save(props/'gate.png')
    im=Image.open(src/'tower_b.png')
    im.crop((920,751,1364,837)).save(props/'tread.png')
    im=Image.open(src/'cinema_b.png')
    cutouts.out=actors
    hand=cutouts.sheet("hands")
    for n,r,w in [('claw',(0,0,760,504),395),('welcome',(771,0,1536,505),382),
                  ('fingers',(0,522,701,1024),166),('fist',(705,540,1536,1024),390)]:
        cutouts.part(hand,r,n,w,154)
    im=Image.open(src/'dream_c.png')
    matte(im.crop((846,340,1010,731)),'frock',[
        [81,4,90,11,87,27,93,38,124,50,130,62,141,131,138,151,133,161,142,177,132,183,117,166,122,157,116,127,111,103,105,126,126,203,139,279,149,319,117,333,87,336,87,359,112,372,112,383,50,383,51,376,73,365,77,333,52,331,10,320,23,245,42,125,42,101,34,137,33,163,29,182,18,178,19,157,20,149,17,133,23,63,26,54,42,49,63,43,68,36,74,36,74,21,72,15]])
    matte(im.crop((37,46,261,257)),'reel',[
        [9,110,15,75,31,42,51,23,90,9,132,11,166,22,194,51,207,76,211,120,201,154,187,173,161,193,124,206,86,203,51,186,27,162,14,137]])
def film():
    # The inner frame of the theater is 650 x 279 world pixels. Leave
    # about 3% of the film around the edges for drift in the projector.
    image=Image.open(src/'projection.png').convert('RGB')
    for key,y in [('film_a',5),('film_b',632)]:
        cel=image.crop((6,y,1248,y+595))
        cel=cel.resize((700,333),Image.Resampling.LANCZOS)
        cel.save(props/(key+'.png'),optimize=True)

def makewall(name):
    image=Image.open(src/(name+'.png')).convert("RGB")
    if name=='dawn': image=image.crop((0,0,int(image.width*.90),image.height))
    # Horizontal ends on each plate fade only into adjacent scenery.
    # Godot draws foreground tree trunks or moving drapery over the joints.
    image=image.resize((1280,720),Image.Resampling.LANCZOS)
    image.save(walls/(name+'.webp'),quality=92,method=6)
def borders():
    cutouts.out=props
    art=cutouts.sheet("frames")
    for name,rect,w in [('curtain',(40,0,512,1024),336),('pillar',(590,0,867,1024),149),('trunk',(880,0,1536,1024),590)]:
        cutouts.part(art,rect,name,w,threshold=170)
    im=Image.open(refs/'park.png').crop((0,791,360,941))
    matte(im,'leaves',[[0,66,21,69,39,56,60,65,84,89,65,55,35,44,57,33,81,39,99,80,103,39,114,29,125,41,119,59,100,92,116,99,134,78,168,58,192,58,218,72,226,63,251,49,276,50,287,59,259,75,252,84,266,105,298,96,327,76,360,86,360,150,0,150]],blur=4.2)

def gradients():
    yy,xx=np.mgrid[-1:1:256j,-1:1:256j]
    rr=xx*xx+yy*yy
    for name,mask in [('glow',np.exp(-4.5*rr)*np.clip((1-rr)*2,0,1)),('pool',np.clip(1-rr,0,1)**1.5),('haze',np.exp(-7*rr)),('grad',np.clip((1-xx)*.5,0,1))]:
        g=Image.new('RGBA',(256,256),'white')
        g.putalpha(Image.fromarray(np.uint8(mask*255)))
        g.save(props/(name+'.png'))
    # Fractal steam sheet derived from independent noise layers.
    rng=np.random.default_rng(76)
    v=sum(np.asarray(Image.fromarray(np.float32(rng.normal(0,1,(i,i*2)))).resize((512,256),Image.Resampling.BICUBIC))*((4/i)**.46) for i in [4,8,16,32,64,128])
    g=Image.new('RGBA',(512,256),'white')
    g.putalpha(Image.fromarray(np.uint8(np.clip(v*.22+.5,0,1)*np.tile(np.sin(np.arange(256)/256*math.pi)**1.8,(512,1)).T*255)))
    g.save(props/'mist.png')
if __name__=='__main__':
    for arg in sys.argv[2:]:
        if arg=='props': park();gradients();borders()
        elif arg=='interior': interior()
        elif arg=='acting': acting()
        elif arg=='film': film()
        else: makewall(arg)
