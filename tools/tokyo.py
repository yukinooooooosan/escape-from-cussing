"""Register the Tokyo paintings and cut paper parts. Run after night_art.py.
Usage: python3 tools/tokyo.py PATH_TO_TOKYO_PNGS
Positions for registration are in source pixels; output marks are in plate pixels.
"""
from pathlib import Path
import sys
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageOps, ImageFilter
from scipy.interpolate import CubicSpline

SRC=Path(sys.argv[1])
ART=Path(__file__).resolve().parents[1]/'game/art'
L=Image.Resampling.LANCZOS

def source(name):
    return Image.open(SRC/(name+'.png')).convert('RGB')

def mask(img,pts,box):
    # Trace the silhouette only. No landmark processing inside either B portrait.
    x,y,w,h=box
    path=np.array(pts+[pts[0]])
    dist=np.r_[0,np.cumsum(np.linalg.norm(np.diff(path,axis=0),axis=1))]
    curve=CubicSpline(dist,path,bc_type='periodic')
    shape=(curve(np.linspace(0,dist[-1],1500))-[x,y])*3
    alpha=Image.new('L',((w-x)*3,(h-y)*3))
    ImageDraw.Draw(alpha).polygon(list(map(tuple,shape)),255)
    crop=img.crop(box)
    crop.putalpha(alpha.resize(crop.size,L))
    return crop

def key(img,n):
    x=n%3*512
    y=0 if n<3 else 501
    p=img.crop((x,y,x+512,493 if n<3 else 1024))
    data=np.asarray(p).astype(float)
    matte=np.clip((246-data.min(axis=2))/83,0,1)
    rgb=255-(255-data)/np.maximum(.035,matte[:,:,None])
    out=Image.fromarray(np.clip(np.dstack((rgb,255*matte)),0,255).astype('uint8'))
    return out.crop(out.getbbox())

def heads():
    orig=source('portrait')
    profile=mask(orig,[(256,142),(264,119),(275,98),(290,85),(310,78),(330,77),(348,83),(365,93),(377,105),(384,119),(384,133),(381,141),(377,148),(374,156),(376,165),(380,174),(379,177),(373,180),(372,184),(372,187),(369,189),(368,192),(364,196),(362,203),(358,207),(353,208),(338,203),(332,208),(325,215),(310,215),(295,216),(275,216),(255,211),(242,203),(234,189),(235,175),(243,159)],(230,76,386,218))
    quarter=mask(orig,[(735,558),(781,469),(816,369),(863,279),(916,161),(978,88),(1054,39),(1149,5),(1238,4),(1318,35),(1367,99),(1410,213),(1428,351),(1457,488),(1443,598),(1368,689),(1283,714),(1203,695),(1193,665),(1154,656),(1079,610),(1020,626),(971,658),(923,662),(889,685),(814,663),(758,628)],(710,0,1468,722))
    profile=profile.resize((438,426),L)
    turns=source('heads')
    short=source('short')
    def save(name,img):
        img.resize((round(img.width*240/img.height),240),L).save(ART/'actor'/(name+'.png'))
    blink=profile.copy()
    eyelid=turns.crop((366,214,448,280)).resize((53,38),L)
    alpha=Image.new('L',eyelid.size)
    ImageDraw.Draw(alpha).ellipse((5,4,48,34),255)
    blink.paste(eyelid,(355,210),alpha.filter(ImageFilter.GaussianBlur(3)))
    for name,img in [('head0' ,profile),('head1',key(turns,1)),('head2',quarter),('head3',key(turns,3)),
                     ('blink0',blink),('shock0',key(turns,5)),('smile',key(short,4)),
                     *[('short'+str(n),key(short,n)) for n in range(4)]]:
        save(name,img)
        opposite={'head0':'head5','head1':'head4','head2':'leftquarter','blink0':'blink5',
                  'shock0':'shock5','short0':'short5','short1':'short4'}.get(name)
        if opposite:save(opposite,ImageOps.mirror(img))
    # The still on the cinema screen is the original over-shoulder portrait.
    still=orig.crop((0,66,1536,795))
    still.paste(still.crop((464,0,687,729)).resize((455,729),L))
    gray=ImageOps.colorize(still.convert('L'),(12,10,10),(255,243,226),blackpoint=25,whitepoint=204)
    gray.resize((704,334),L).save(ART/'props/film_a.png')

heads()
def panel(sheet,n):
    x,y=n%2*836,n//2*470
    return source(sheet).crop((x,y,x+836,y+470))

def register(img,xs=(),ys=()):
    # Affine per strip. Preserve the floor, hinge and handle reference lines
    # even when a replacement painting has a different aspect ratio.
    def scale(axis,points,end):
        nonlocal img
        if axis:img=img.transpose(Image.Transpose.TRANSPOSE)
        out=Image.new("RGB",(end,img.height))
        old,new=3,0
        for cut,to in [*points,(img.width-3,end)]:
            out.paste(img.crop((old,0,cut,img.height)).resize((to-new,img.height),L),(new,0))
            old,new=cut,to
        img=out.transpose(Image.Transpose.TRANSPOSE) if axis else out
    scale(0,xs,1280)
    scale(1,ys,720)
    return img

def paint(name,img,xs=(),ys=(),gain=(1,1,1)):
    pic=register(img,xs,ys)
    data=np.asarray(pic)*gain
    noise=np.random.default_rng(354).normal(0,1.9,(720,1280,1))
    pic=Image.fromarray(np.clip(data+noise,0,255).astype('uint8'))
    pic=pic.filter(ImageFilter.UnsharpMask(1.1,48,3))
    pic.save(ART/'back'/(name+'.webp'),quality=90,method=5)

def notice(im,box,lines,fg,bg,pt,weight="Regular"):
    canvas=ImageDraw.Draw(im)
    x,y,r,b=box
    canvas.rectangle(box,fill=bg)
    font=ImageFont.truetype(str(fonts/('NotoSansCJK-'+weight+'.ttc')),pt)
    for i,text in enumerate(lines):
        canvas.text(((x+r)/2,y+(i+.45)*(b-y)/len(lines)),text,fg,font,anchor='mm')

def backgrounds():
    bar=source("01-sumire").crop((0,0,1196,941))
    paint('bar',bar,ys=[(789,573)])
    foyer=panel("city",0)
    # Meet the bar counter at the join. Put the knob in reach of the hand.
    paint("foyer",foyer,[(653,951),(783,1099)],[(97,149),(250,383),(383,597),(415,626)])
    paint("front",panel("city",3),gain=(.77,.78,.84))
    paint("alley",source("02-outside"))
    paint("crossing",source("03-nightlife"))
    paint("konbini",panel("city",1))
    for i,name in enumerate(["park_b","park_a","pond","park_d"]):
        paint(name,panel("park",i),ys=[(366,567)] if i==0 else [(49,127),(366,588)] if i==1 else [(34,120),(366,588)] if i==3 else [(366,588)])
    paint("park_c",panel("city",2),gain=(.86,.91,1))
    wc=panel("inside",0)
    paint("wc",wc,[(306,393),(425,579),(475,663),(594,849),(645,933),(764,1119)],
          [(99,180),(230,351),(352,547),(382,589)],(.88,.98,1))
    lobby=panel('inside',1)
    notice(lobby,(572,127,666,226),["料 金 表","一般　1,800円","会員　1,200円","深夜　1,500円","十八歳未満","入場禁止"],'#242024','#d2c7b5',11)
    paint("cinema_c",lobby,gain=(.98,.94,.90))
    paint("cinema_b",panel("inside",2),[(226,325),(634,949)],[(64,84),(253,359),(384,560)],(.8,.74,.82))
    paint("cinema_a",panel("inside",3),gain=(.84,.77,.82))
    paint("hotelhall",panel("suite",0))
    paint("hotel",panel("suite",1),[(151,295),(312,527),(586,915),(784,1161)],
          [(73,101),(301,440),(374,539),(406,580)],(.91,.89,.98))
    paint("salon_a",panel("suite",2),[(350,561),(514,706)],[(119,236),(229,368),(381,584)],(.97,.99,1.0))
    paint("salon_b",panel("suite",3))
    # Use fictional station names on both platforms.
    rail=panel('commute',0)
    notice(rail,(402,110,624,180),["桜丘線　　　　下り","普通　桜　丘　　0:32","終電　桜　丘　　0:46"],'#e9e7dd','#202736',16)
    notice(rail,(94,144,116,239),list('すみれ台'),'#223445','#ded8ce',14)
    rail.paste(rail.crop((667,168,704,187)),(776,164))
    paint("station",rail)
    exit=panel("commute",1)
    notice(exit,(401,99,764,138),["２　桜丘線　　桜丘・すみれ台方面"],'#f3f2ea','#203864',19)
    notice(exit,(45,266,102,286),["つめたい"],'#395166','#c3c6c5',10)
    paint("station_b",exit)
    # The next platform has its own name. Don't mirror signage with geometry.
    notice(exit,(401,99,764,138),["１　桜丘駅　　　　北口　　出口 →"],'#e9efee','#324044',19)
    paint("arrival",exit,gain=(.84,.86,.89))
    train=panel("commute",2)
    # The second half is mirrored in the renderer. Pre-flip the poster
    # in a separate plate so that both sides of the car remain readable.
    second=train.copy()
    for box in [(5,88,110,174),(665,174,697,200),(744,173,797,199)]:
        second.paste(ImageOps.mirror(train.crop(box)),box)
    paint("return",second,[(124,87),(567,801)],[(81,143),(223,356),(374,570)])
    paint("train",train,[(124,87),(567,801)],[(81,143),(223,356),(374,570)])
    coach=panel("commute",3).crop((0,27,836,395))
    paint("coach",coach)
    shop=panel('home',0)
    notice(shop,(284,105,623,151),['定 食　　松　月　　牛 め し'],'#533324','#f6ba63',25,'Bold')
    # Condense the last two blocks by cropping at the building lines.
    for name,im1,im2,cut,offset in [('shutters',shop,panel('home',1),685,141),('fence',panel('home',2),panel('home',3),722,16)]:
        road=Image.new('RGB',(cut+836-offset,470))
        road.paste(im1)
        road.paste(im2.crop((offset,0,836,470)),(cut,0))
        paint(name,road)

fonts=Path(sys.argv[2] if len(sys.argv)>2 else '/usr/share/fonts/opentype/noto')

def props():
    for i,name in enumerate(['filmnight','filmtaxi','filmpark','filmrow']):
        x,y=i%2*952,i//2*413
        raw=source("film").crop((x+4,y+4,x+947,y+409))
        raw=ImageOps.colorize(raw.convert('L'),(7,6,7),(255,245,234),blackpoint=17,whitepoint=193)
        raw.resize((760,326),L).save(ART/'props'/(name+'.png'))
    # Preserve the tread coordinates of terrain.gd. Account for the top
    # landing and the slightly asymmetric rise of the painted steps.
    raw=source('bridge')
    p=np.asarray(raw).astype(float)
    matte=np.clip((243-p.min(axis=2))/103,0,1)
    for x,y in [(108,431),(833,170),(1049,170),(1768,430)]:
        matte[y-17:y+20,x-18:x+18]=1
    rgb=255-(255-p)/np.maximum(.035,matte[:,:,None])
    rgba=Image.fromarray(np.clip(np.dstack((rgb,255*matte)),0,255).astype('uint8'))
    steps=[0,137,212,274,330,398,460,524,581,651,714,1151,1222,1287,1351,1412,1473,1531,1595,1661,1740,1873]
    dest=[0,110]+[183+52*i for i in range(9)]+[963+52*i for i in range(9)]+[1452,1562]
    bridge=Image.new('RGBA',(1562,700))
    for x0,x1,a,b in zip(steps,steps[1:],dest,dest[1:]):
        bridge.paste(rgba.crop((x0,0,x1,840)).resize((b-a,700),L),(a,0))
    bridge.save(ART/'props/bridge.png')

props()
backgrounds()
