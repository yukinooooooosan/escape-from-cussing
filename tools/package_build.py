"""Assemble tested single-user builds. This script does not upload files."""
import argparse
import shutil
from pathlib import Path
from zipfile import ZipFile,ZIP_DEFLATED

ROOT=Path(__file__).resolve().parents[1]
TITLE="女装ハッテン場からの脱出（仮）"
CONTROLS="""
タイトル画面で一度押して離すと、右へ歩き始めます。
マウスの左ボタン、タッチ、スペース、Enter のどれか一つを使います。
押している間は止まって後ろを見ます。離すと前を向き直って進みます。
捕まったらヒントを読んでから、もう一度押して離すと少し手前から再開できます。
制限時間はありません。セーブはその回のプレイ中だけ有効です。

ゲーム内の登場人物は全員成人です。
暗い場面、局所的な明滅、突然の物音や接近、短い画面の揺れを含みます。
音量を控えめにしてからお遊びください。
エンジンとフォントのライセンスは licenses フォルダにあります。
"""
WEB="""
このフォルダを丸ごと展開してください。WebGL 2 が必要です。
Python 3 のある PC で play_web.py を起動すると、
この PC だけから接続できるサーバーで web フォルダを開きます。

    python3 play_web.py

Windows での実行例
    py play_web.py

終了は端末で Ctrl+C。コマンドを手動で実行する場合は、次のとおりです。
    python3 -m http.server 8765 --bind 127.0.0.1 --directory web
    ブラウザで http://127.0.0.1:8765/ を開きます。

web/index.html は HTTP 経由で読み込んでください。
別途用意した Hatten.html は単体で開く形式です。
スマートフォンでは横向きにして、画面全体をタッチ入力に使えます。
この PC 上で起動した 127.0.0.1 の URL は別の端末からは開けません。
"""
LINUX="""
Linux x86-64 / OpenGL 3.3 以上
フォルダを展開して、その中で実行してください。Godot のインストールは不要です。

    chmod +x Hatten.x86_64
    ./Hatten.x86_64
"""

def package(a,name,manual,files):
    filename=a.output/(name+'.zip')
    with ZipFile(filename,'w',compression=ZIP_DEFLATED,compresslevel=6) as z:
        z.writestr(name+'/README.txt',TITLE+'\n'+manual+'\n'+CONTROLS)
        for source,dest in files:
            z.write(source,name+'/'+dest)
        for path in sorted((ROOT/'licenses').glob('*.txt')):
            z.write(path,name+'/licenses/'+path.name)
    with ZipFile(filename) as z:
        assert z.testzip() is None
        print(filename,filename.stat().st_size)

def main():
    ap=argparse.ArgumentParser()
    ap.add_argument('build',type=Path)
    ap.add_argument('output',type=Path)
    a=ap.parse_args()
    a.output.mkdir(exist_ok=True,parents=True)
    web=a.build/'web'
    files=['index.'+suffix for suffix in ('html','js','pck','wasm','png','apple-touch-icon.png','icon.png',
                'audio.position.worklet.js','audio.worklet.js')]
    package(a,'Hatten-web',WEB,[(ROOT/'tools/play_web.py','play_web.py')]+[(web/n,'web/'+n) for n in files])
    package(a,'Hatten-linux',LINUX,[(a.build/'linux/Hatten.x86_64','Hatten.x86_64')])
    shutil.copyfile(a.build/'Hatten.html',a.output/'Hatten.html')

if __name__=='__main__': main()
