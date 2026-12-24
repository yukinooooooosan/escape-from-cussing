"""Package only the painted sheets, reference pair and Sound WAVs for editing."""
from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED, ZIP_STORED
import argparse
from rebuild import PLATES, SHEETS

def main():
    ap=argparse.ArgumentParser()
    ap.add_argument("originals",type=Path)
    ap.add_argument("output",type=Path)
    a=ap.parse_args()
    files=[Path(n+'.png') for n in PLATES+SHEETS]
    files.extend(Path("hand/hatten-escape/reference")/(n+".png") for n in ("salon","park"))
    files.extend(Path("sound")/(n+".wav") for n in
        "shoes pursuer metal wood creak bang scrape bell buzz swing sting heartbeat hall park reel dawn".split())
    for n in files:
        if not (a.originals/n).is_file(): raise FileNotFoundError(n)
    a.output.parent.mkdir(parents=True,exist_ok=True)
    with ZipFile(a.output,'w') as z:
        for n in files:
            z.write(a.originals/n,'Hatten-originals/'+n.as_posix(),
                    compress_type=ZIP_STORED if n.suffix=='.png' else ZIP_DEFLATED)
        z.writestr('Hatten-originals/README.txt',"""女装ハッテン場からの脱出（仮）　制作素材

編集用です。ゲームの実行、Godot での編集やエクスポートには不要です。
画像生成で制作した原画と Sound の未編集の効果音・環境音に加え、
hand 以下には提供されたサロンと夜の公園の基準画像が入っています。
制作素材、基準画像を第三者へ無断で提供しないでください。

別途ソース一式を展開し、作業用コピーのルートで次を実行してください。
    python tools/rebuild.py ../Hatten-originals
加工済みの絵と音を上書きするので、先に変更を保存してください。
依存関係や個別の再加工手順はソース側の ASSETS.md を参照してください。
""")
    with ZipFile(a.output) as z:
        assert z.testzip() is None
        print(a.output,len(z.namelist()),a.output.stat().st_size)

if __name__=='__main__': main()
