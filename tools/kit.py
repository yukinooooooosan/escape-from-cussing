"""Package only the painted sheets, reference pair and Sound WAVs for editing."""
from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED, ZIP_STORED
import argparse
from rebuild import PLATES, SHEETS, FOLEY, CRUISING_ART, CRUISING_FOLEY, TOKYO_ART

def main():
    ap=argparse.ArgumentParser()
    ap.add_argument("originals",type=Path)
    ap.add_argument("output",type=Path)
    ap.add_argument("--revision",type=Path,help="By default, originals/revision")
    a=ap.parse_args()
    files=[Path(n+'.png') for n in PLATES+SHEETS]
    files.extend(Path("tokyo")/(n+".png") for n in TOKYO_ART)
    files.extend(Path("hand/hatten-escape/reference")/(n+".png") for n in ("salon","park"))
    files.extend(Path("sound")/(n+".wav") for n in FOLEY)
    revision=a.revision or a.originals/'revision'
    files={n:a.originals/n for n in files}
    for folder,names,ext in [('art',CRUISING_ART,'.png'),('sound',CRUISING_FOLEY,'.wav')]:
        for n in names:
            path=Path(folder)/(n+ext)
            files[Path("revision")/path]=revision/path
    for path in files.values():
        if not path.is_file():raise FileNotFoundError(path)
    a.output.parent.mkdir(parents=True,exist_ok=True)
    with ZipFile(a.output,'w') as z:
        for n in files:
            z.write(files[n],'Hatten-originals/'+n.as_posix(),
                    compress_type=ZIP_STORED if n.suffix=='.png' else ZIP_DEFLATED)
        z.writestr('Hatten-originals/README.txt',"""女装ハッテン場からの脱出 〜Escape from Cruising〜　制作素材

編集用です。ゲームの実行、Godot での編集やエクスポートには不要です。
画像生成で制作した原画と Sound の未編集の効果音・環境音に加え、
hand 以下には提供されたサロンと夜の公園の基準画像が入っています。
tokyo に東京版の追加原画、revision/art と revision/sound に前回の追加素材が入っています。
旧版の素材も、元の部品や過去の検査に使うため収録しています。
制作素材、基準画像を第三者へ無断で提供しないでください。

別途ソース一式を展開し、作業用コピーのルートで次を実行してください。
    python3 tools/rebuild.py ../Hatten-originals
加工済みの絵と音を上書きするので、先に変更を保存してください。
依存関係や個別の再加工手順はソース側の ASSETS.md を参照してください。
""")
    with ZipFile(a.output) as z:
        assert z.testzip() is None
        print(a.output,len(z.namelist()),a.output.stat().st_size)

if __name__=='__main__': main()
