"""Assemble tested single-user builds. This script does not upload files."""
import argparse
import shutil
from pathlib import Path
from zipfile import ZipFile,ZIP_DEFLATED

ROOT=Path(__file__).resolve().parents[1]
TITLE="女装ハッテン場からの脱出 〜Escape from Cruising〜"
CONTROLS="""
雨の店先で一度押して離すと、バーの中から始まります。
マウスの左ボタン、タッチ、スペース、Enter のどれか一つを使います。
押している間は止まって後ろを見ます。離すと前を向き直って進みます。
友人が声を掛けてきたら、そのまま長押しで手を振り、離して帰りましょう。
個室、座席、シャワーでは長押し中にその場所を使い、離すと出ます。
捕まったらヒントを読んでから、もう一度押して離すと少し手前から再開できます。
別のタブに移る、縦に持ち替えるなどで中断した場合は、画面の案内で再開できます。
所要時間は4〜5分が目安です。再開地点はブラウザやアプリを閉じると消えます。
最後に白地の題名が出たらクリアです。「はじめに戻る」で一晩を繰り返せます。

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
別途用意した Hatten.html は、最近のPCブラウザでファイルから開く形式です。
端末のファイル閲覧アプリではJavaScriptが動かないことがあります。
このWeb版は Godot 4.8 のスレッドなし出力です。WebGL 2 が必要です。
スマートフォンでは横向きにして、画面全体をタッチ入力に使えます。
この PC 上で起動した 127.0.0.1 の URL は別の端末からは開けません。
スマホ自身にPython 3がある場合、同じコマンドでその端末内で遊べます。
Android 端末を USB で接続して試す場合は、ご自身の PC と端末で USB デバッグと
adb の使用を許可している場合に限り、次の方法もあります。実機では未検証です。

    PC で python3 play_web.py --port 8765 --no-browser
    PC の別の端末で adb reverse tcp:8765 tcp:8765
    Android のブラウザで http://127.0.0.1:8765/index.html を開きます。
    終了後は adb reverse --remove tcp:8765 でこの転送を解除し、
    PC で Ctrl+C を押してゲームのサーバーを停止します。

ほかの用途で 8765 番が使われている場合は空いている番号を使ってください。
この配布物にウェブ上での公開操作は含まれません。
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
