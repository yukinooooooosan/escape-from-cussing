"""New layered costumes on exactly the same puppet joint anchors."""
import cutouts
im = cutouts.sheet('jackets')
for i,base in enumerate(('velvet','knit')):
    for j,(suffix,w) in enumerate([('',175),('_f',222),('_hold',168),('_swing',85)]):
        y=512*i; x=384*j
        cutouts.part(im,(x,y,x+384,y+512),base+suffix,w,162)
im = cutouts.sheet('skirts')
for i,(name,w) in enumerate([('plaid',332),('lace',340),('floral',340),('clasp',132),('bow',132),('pin',109)]):
    x=i%3*512; top=i<3
    cutouts.part(im,(x,0 if top else 601,x+512,601 if top else 1024),name,w,161)
