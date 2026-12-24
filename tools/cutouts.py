"""Extract hand-aligned paper puppet parts from the grey studio sheets.

Usage: python tools/cutouts.py ../sources. Only needed when changing art.
All gameplay textures are stored in the project already.
"""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter, ImageEnhance
from scipy import ndimage
import numpy as np, sys
src=Path(sys.argv[1])
out=Path(__file__).resolve().parents[1]/'game/art/actor'
out.mkdir(parents=True,exist_ok=True)
def sheet(n):
    return Image.open(src/(n+'.png')).convert("RGB")
def part(img,box,name,w=0,threshold=182,extra=0,alpha=None):
    a=img.crop(box)
    g=np.asarray(a).astype(float)
    bg=np.percentile(g.reshape(-1,3),94,axis=0)
    if alpha is None:
        nearbg=(g.min(2)>threshold)&(np.ptp(g,axis=2)<26)
        ids,n=ndimage.label(nearbg)
        edges=np.unique(np.concatenate((ids[0],ids[-1],ids[:,0],ids[:,-1])))
        mask=~np.isin(ids,edges[edges!=0])
        if name.startswith(('reach','shade','trunk','leaves')): mask &= ~nearbg
        lbl,n=ndimage.label(mask)
        mask=np.isin(lbl,np.argsort(np.bincount(lbl.ravel())[1:])[-1-extra:]+1)
        alpha=ndimage.gaussian_filter(mask.astype(float),.60)
        alpha=np.clip((alpha-.20)*1.25,0,1)
        # Pull edge colours inward to avoid a pale line under subpixel motion.
        inner=ndimage.binary_erosion(mask,iterations=1)
        nearest=ndimage.distance_transform_edt(~inner,return_distances=False,return_indices=True)
        g[~inner]=g[nearest[0],nearest[1]][~inner]
    a=Image.fromarray(np.uint8(np.dstack([g,alpha*255])))
    bbox=a.getbbox()
    a=a.crop(bbox)
    if w: a=a.resize((w,round(w*a.height/a.width)),Image.Resampling.LANCZOS)
    a.save(out/(name+".png"),optimize=True)
    print(name,np.array(bbox)+np.tile(box[:2],2),a.size)
    return a
if __name__=='__main__':
    im=sheet("heads")
    for i in range(6):
        x=i%3*512; y=i//3*512
        h=part(im,(x,y,x+512,y+512),'head'+str(i),256,180)
    im=sheet("paperdoll")
    for b,n,w in [((0,0,435,480),'blouse',165),((450,0,830,475),'sailor',190),
        ((850,100,1190,415),'bag',145),((1210,0,1536,485),'scarf',105),
        ((0,480,416,1024),'ruby',340), ((416,480,852,1024),'navy',340),
        ((855,665,1195,1024),'pump',152),((1200,680,1536,1024),'shoe',152)]:
        part(im,b,n,w)
    im=sheet("arms")
    for b,n,w in [((0,0,400,443),'blouse_f',228),((413,0,820,447),'sailor_f',231),
        ((820,0,1130,438),'blouse_hold',174),((1130,0,1536,438),'sailor_hold',174),
        ((0,452,350,1024),'blouse_swing',85),((360,452,673,1024),'sailor_swing',85),
        ((700,450,921,1024),'stocking',86),((1170,523,1450,930),'bag_f',92)]:
        part(im,b,n,w)
    # Straighten the painted stocking into a UV strip. Its contour in game
    # follows the thigh, patella, calf and Achilles landmarks instead.
    stocking=sheet("arms").crop((754,487,900,895))
    g=np.asarray(stocking)
    rows=[]
    for row in g:
        idx=np.where(row.min(1)<120)[0]
        a,b=idx[0]+1,idx[-1]-1
        rows.append(row[np.linspace(a,b,72).astype(int)])
    Image.fromarray(np.array(rows)).resize((68,298)).save(out/'silk.png')
    # Shut eyelid on the two long-held poses. Skin gradients are cloned
    # from the same face and recombined with the lash line.
    for idx,(x,y,end) in [(0,(203,135,226)),(5,(26,131,54))]:
        head=Image.open(out/f'head{idx}.png')
        swatch=head.crop((x,y+19,end+1,y+39))
        mask=Image.new('L',swatch.size)
        ImageDraw.Draw(mask).rounded_rectangle((1,1,mask.width-2,18),4,255)
        mask=mask.filter(ImageFilter.GaussianBlur(1.8))
        head.paste(swatch,(x,y-3),mask)
        brush=ImageDraw.Draw(head)
        coords=[(203,134),(210,142),(218,145),(225,145)] if idx==0 else [(27,141),(35,142),(44,140),(54,134)]
        brush.line(coords,fill=(52,33,28,255),width=3)
        brush.line([coords[0],(213,144)] if idx==0 else [coords[-1],(43,143)],fill=(74,42,30,255),width=1)
        head.save(out/f'blink{idx}.png')
