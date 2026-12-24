"""Prepare the revision art. Usage: python3 tools/night_art.py PATH_TO_NEW_SHEETS.
The game only needs the resulting WebP/PNG assets shipped in game/art.
"""
from pathlib import Path
from PIL import Image,ImageOps
from scipy import ndimage
import numpy as np,sys
import cutouts
src=cutouts.src
art=Path(__file__).resolve().parents[1]/'game/art'
NEAR=Image.Resampling.LANCZOS
walls='front bar foyer alley crossing konbini pond wc hotelhall hotel station station_b train coach shutters fence'.split()
def normalize():
    for name in walls:
        target=art/'back'/(name+'.webp')
        img=ImageOps.fit(cutouts.sheet(name),(1280,720),method=NEAR)
        img.save(target,quality=92,method=6)
        target.with_suffix('.webp.import').write_text('[remap]\n\nimporter="keep"\n')
        print(name,target.stat().st_size)
def parts(file,names,widths,nx,ny,folder='actor',threshold=174,slices=None):
    img=cutouts.sheet(file)
    cutouts.out=art/folder
    for i,(name,w) in enumerate(zip(names.split(),widths)):
        if name=='-':continue
        x,y=i%nx,i//nx
        wx,wy=img.width/nx,img.height/ny
        b=[round(n) for n in (x*wx,y*wy,(x+1)*wx,(y+1)*wy)]
        if slices is not None: b=slices[i]
        cutouts.part(img,b,name,w,threshold)
def heroine():
    parts('ward','office office_f office_hold office_swing robe robe_f robe_hold robe_swing',[172,216,176,87]*2,4,2)
    parts('short','short0 short1 short2 short3 short4 short5',[194]*6,3,2)
    parts('salute','terry pencil wig slipper wave palm loose foot',[248,231,193,151,92,90,72,155],4,2)
    # Separate and taper the sleeve from the hand. This lets the elbow bend
    # fully for the salute, door reach and running without warping fingers.
    for jacket,end in [('blouse',.786),('sailor',.76),('office',.744),('robe',.704)]:
        im=Image.open(art/'actor'/(jacket+'_swing.png')).convert('RGBA')
        rows=np.array(im)
        new=np.zeros((int(im.height*end),90,4),dtype='uint8')
        for j,row in enumerate(rows[:len(new)]):
            q=np.where(row[:,3]>64)[0]
            if len(q)<1:continue
            a,b=q[0],q[-1]
            center=(a+b)/2
            radius=(b-a)/2
            res=np.linspace(center-42,center+42,90).round().astype(int)
            ok=(res>=0)&(res<im.width)
            new[j,ok]=row[res[ok]]
        Image.fromarray(new).save(art/'actor'/(jacket+'_cuff.png'))
def details():
    parts('sit','ruby_seated pencil_seated - run_fist lap ankle',[249,249,1,123,135,138],3,2)
    parts('sit','- - stool',[1,1,181],3,2,'props',slices=[None,None,(1000,0,1536,600)])
    for name in ['filmnight','filmtaxi','filmrow']:
        path=src/(name+'.png')
        if path.exists():
            im=ImageOps.fit(Image.open(path).convert('RGB'),(812,340),method=NEAR)
            im.save(art/'props'/(name+'.png'))
    # A lighter strip from the same painted skin as the foot for the robe.
    ankle=Image.open(art/'actor'/'ankle.png')
    ankle.crop((18,3,42,43)).convert('RGB').resize((60,123),NEAR).save(art/'actor'/'calf.png')
def scenes():
    def regions(values):
        return list((a,0,b,1024) for a,b in zip(values,values[1:]))
    parts('friend','friend0 friend1 friend2',[194]*3,3,1,'people')
    parts('street','hawk0 hawk1 hawk2 red',[203,158,138,154],4,1,'people',slices=regions([0,430,790,1150,1536]))
    parts('guest','guest0 guest1 guest2',[156,178,334],3,1,'people',slices=regions([0,450,845,1536]))
    parts('audience','crowd0 crowd1 crowd2 crowd3 crowd4',[166,188,157,199,168],5,1,'people',slices=regions([0,310,632,899,1233,1536]))
    parts('flood','hand0 hand1 hand2 hand3 hand4 hand5',[435]*6,2,3,'people')
    parts('trunk','trunk_front',[684],1,1,'props',165)
    parts('taxi','taxi0 taxi1',[917,681],1,2,'props',175,[(0,0,1536,509),(0,509,1536,1024)])
    # Keep holes at the elbow and the brass foot rest transparent.
    for name in ['friend0','friend1','friend2','red','guest0','guest1','guest2']:
        target=art/'people'/(name+'.png')
        a=np.array(Image.open(target))
        clear=(a[:,:,:3].min(2)>189)&(np.ptp(a[:,:,:3],axis=2)<12)
        a[clear,3]=0
        Image.fromarray(a).save(target)
    # The bark must completely cover a clothing swap. Keep its center solid.
    a=np.array(Image.open(art/'props'/'trunk_front.png'))
    print('cherry',len(a),np.where((a[int(len(a)*.25):int(len(a)*.91),:,3].min(0)==255))[0][[0,-1]])

def carriage():
    # Cut the grips loose so the train's pendular motion is visible. Patch
    # the small slits left in the window from adjacent pixels of this plate.
    im=ImageOps.fit(cutouts.sheet('train'),(1280,720),method=NEAR)
    a=np.array(im).astype(float)
    b=a.copy()
    for i,x in enumerate([125,235,345,456,566,675,788]):
        for y in range(113,203):
            w=9 if y<165 else 21
            b[y,x-w:x+w]=a[y,x+23:x+23+w*2] if i in [0,2] else a[y,x-23-2*w:x-23]
        if i in [1,4]:
            b[164:203,x-18:x+21]=a[164:203,x-58:x-19]
    b[164:207,321:345]=a[164:207,578:602]
    b[164:207,573:604]=a[164:207,837:868]
    slot=a[103:205,99:151].copy()
    y,x=np.mgrid[0:102,0:52]
    rim=np.hypot(x-26,y-79.25)
    mask=((abs(x-26)<5.9)&(y<69))|((rim>13)&(rim<19)&(slot.min(2)>37))|((y<14)&(abs(x-26)<6.2))
    alpha=ndimage.gaussian_filter(mask.astype(float),.56)
    Image.fromarray(np.uint8(np.dstack((slot,alpha*255)))).save(art/'props'/'strap.png')
    Image.fromarray(np.uint8(b)).save(art/'back'/'train.webp',quality=92,method=6)

def patrons():
    edges=[0,351,718,1175,1536]
    parts('portals','sconce hotel_door cloaks',[205,253,195],3,1,'props')
    parts('stand','rise0 rise1 rise2 rise3',[172,177,196,171],4,1,'people',slices=[(a,21,b,950) for a,b in zip(edges,edges[1:])])
def scenery():
    parts('cross','cross_face cross_mask cross_shirt cross_arm cross_leg cross_boot',[145,126,112,73,74,85],3,2,'people')
    parts('jamb','lintel pole partition girder',[162,118,161,152],4,1,'props')
    edges=[0,325,619,918,1231,1536]
    parts('crowdB','rear0 rear1 rear2 rear3 rear4',[214]*5,5,1,'people',slices=[(a,300,b,750) for a,b in zip(edges,edges[1:])])
    # Align both irregular flights in the illustration to the fixed step
    # geometry. Preserve the two stone landings and the curved balustrade.
    im=cutouts.sheet('bridge')
    g=np.asarray(im).astype(float)
    mask=(g.min(2)<161)|(np.ptp(g,axis=2)>24)
    lbl,n=ndimage.label(mask)
    mask=lbl==1+np.argmax(np.bincount(lbl.ravel())[1:])
    alpha=np.clip((ndimage.gaussian_filter(mask.astype(float),.65)-.1)*1.22,0,1)
    inner=ndimage.binary_erosion(mask)
    nearest=ndimage.distance_transform_edt(~inner,return_distances=False,return_indices=True)
    g[~inner]=g[nearest[0],nearest[1]][~inner]
    xs=[0,211,252,326,361,425,456,519,551,616,661,718,967]
    px=[0,183,235,287,339,391,443,495,547,599,635,683,781]
    # world x=8345..9907. y=142..844. The *next* step after the
    # plateau is one tread past the beginning of the descending flight.
    xs+=list(1939-n for n in xs[-2::-1])
    px+=list(1562-n for n in px[-2::-1])
    ys=[0,106,361,374,394,418,438,457,477,498,521,544,570,689,810]
    py=[0,63,274,293,317,341,365,389,413,437,461,485,507,608,700]
    dsty=np.interp(np.arange(700),py,ys)
    dstx=np.interp(np.arange(1562),px,xs)
    grid=np.meshgrid(dsty,dstx,indexing='ij')
    rgba=np.dstack([g,255*alpha])
    sampled=np.dstack([ndimage.map_coordinates(plane,grid,order=1) for plane in rgba.transpose(2,0,1)])
    Image.fromarray(np.uint8(sampled)).save(art/'props'/'bridge.png',optimize=True)


if __name__=='__main__':
    if 'patrons' in sys.argv or len(sys.argv)==2: patrons()
    if 'extra' in sys.argv or len(sys.argv)==2: scenery()
    if 'details' in sys.argv or len(sys.argv)==2: details()
    if 'heroine' in sys.argv or len(sys.argv)==2: heroine()
    if 'walls' in sys.argv or len(sys.argv)==2: normalize()
    if 'train' in sys.argv or 'walls' in sys.argv or len(sys.argv)==2: carriage()
    if 'scenes' in sys.argv or len(sys.argv)==2: scenes()
