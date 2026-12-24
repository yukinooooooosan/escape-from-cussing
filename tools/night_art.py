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

if __name__=='__main__':
    if 'details' in sys.argv or len(sys.argv)==2: details()
    if 'heroine' in sys.argv or len(sys.argv)==2: heroine()
    if 'walls' in sys.argv or len(sys.argv)==2: normalize()
    if 'scenes' in sys.argv or len(sys.argv)==2: scenes()
