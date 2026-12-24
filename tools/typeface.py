"""Create a small OFL subset for the Web edition. Run after script edits."""
from fontTools import subset
from fontTools.ttLib import TTFont
from pathlib import Path
import sys
root=Path(__file__).resolve().parents[1]
texts=''.join(g.read_text() for g in (root/'game/scripts').rglob('*.gd'))
texts+=''.join(chr(i) for i in range(32,127))+'　、。「」『』……（仮）※0123456789一二三四五六七八九十〇：―／　⁂　〜！？？'
texts+=''.join(chr(i) for i in range(0x3041,0x3097))+''.join(chr(i) for i in range(0x30a1,0x30ff))
source=Path(sys.argv[1] if len(sys.argv)>1 else '/usr/share/fonts/opentype/noto')
for weight,name in [('Regular','mincho'),('Bold','inscription')]:
    font=TTFont(source/f'NotoSerifCJK-{weight}.ttc',fontNumber=0,recalcTimestamp=False)
    codes=font.getBestCmap()
    missing={s for s in texts if ord(s)>127 and ord(s) not in codes}
    print(name,'missing',sorted(missing))
    opts=subset.Options()
    opts.layout_features=['kern','liga']
    opts.name_IDs=[0,1,2,3,4,5,6,13,14]
    opts.drop_tables+=['vhea','vmtx','VORG','BASE']
    process=subset.Subsetter(options=opts)
    process.populate(text=texts)
    process.subset(font)
    family='Rouge JP'
    for n in font['name'].names:
        if n.nameID in (1,3,4,6):
            label={1:family,3:family+' '+weight,4:family+' '+weight,6:'RougeJP-'+weight}[n.nameID]
            n.string=label.encode(n.getEncoding())
    font.save(root/'game/ui'/f'{name}.otf')
    print(font['name'].getDebugName(0))
