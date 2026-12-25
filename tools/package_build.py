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
白地の題名が出たらクリアです。バーで目を覚ましたら、そのまま次の夜が始まります。「はじめに戻る」で一晩を繰り返せます。

ゲーム内の登場人物は全員成人です。
暗い場面、局所的な明滅、突然の物音や接近、短い画面の揺れを含みます。
音量を控えめにしてからお遊びください。
エンジンとフォントのライセンスは licenses フォルダにあります。
"""
WEB="""
このフォルダを丸ごと展開してください。WebGL 2 と PC の Python 3.9 以降を使います。
Python の追加パッケージは不要です。展開したフォルダで実行してください。

◆ スマホで遊ぶ

1. PC とスマホを同じ信頼できる家庭内 Wi-Fi に接続。
2. Windows は Play-Phone.cmd または py -3 play_web.py --phone
   Mac / Linux は python3 play_web.py --phone
3. PC に表示された QR コードをスマホのカメラで読み、ブラウザを横向きにする。
   アドレスの候補が複数なら、使用する Wi-Fi の IPv4 アドレスを選んでください。
4. 終了は PC の起動用ターミナルで Ctrl+C。毎回リンクが変わります。

--phone のときのみ PC のプライベート IPv4 でゲーム用ファイルを配信します。
リンクはそのネットワークの人に渡さないでください。通信は暗号化されません。
公衆 Wi-Fi や共有回線での利用、ルーターのポート開放は避けてください。
端末間の接続が制限されている環境では PC でのプレイを利用できます。
アドレスを明示する例
    python3 play_web.py --phone --address 192.168.1.25
例の番号は実際に PC が使う Wi-Fi のプライベート IPv4 に置き換えてください。
スマホの実機、Wi-Fi 経由の転送は未検証です。
ブラウザによっては家庭内 HTTP で音声が制限されることがあります。

◆ PC で遊ぶ

PC からだけ接続できるサーバーでゲームを開きます。
    python3 play_web.py

Windows は Play-PC.cmd または
    py -3 play_web.py

終了は端末で Ctrl+C。コマンドを手動で実行する場合は、次のとおりです。
    python3 -m http.server 8765 --bind 127.0.0.1 --directory web
    ブラウザで http://127.0.0.1:8765/ を開きます。

web/index.html は HTTP 経由で読み込んでください。
別途用意した Hatten.html は、最近のPCブラウザでファイルから開く形式です。
端末のファイル閲覧アプリではJavaScriptが動かないことがあります。
このWeb版は Godot 4.8 のスレッドなし出力です。WebGL 2 が必要です。
スマートフォンでは横向きにして、画面全体をタッチ入力に使えます。
通常モードの 127.0.0.1 の URL は別の端末からは開けません。
スマホ内に Python 3.9 以上があれば通常モードでその端末内でも起動可能です。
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
        if name=='Hatten-web':
            for mode,options in [('PC',''),('Phone',' --phone')]:
                run = ('@echo off\r\ncd /d "%~dp0"\r\n'
                       'where py >nul 2>&1\r\n'
                       f'if errorlevel 1 (python play_web.py{options}) else (py -3 play_web.py{options})\r\n'
                       'if errorlevel 1 pause\r\n')
                z.writestr(name+'/Play-'+mode+'.cmd',run)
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
    scripts=['play_web.py','phone.html','vendor/__init__.py','vendor/qrencoder.py']
    package(a,'Hatten-web',WEB,[(ROOT/'tools'/n,n) for n in scripts]+[(web/n,'web/'+n) for n in files])
    package(a,'Hatten-linux',LINUX,[(a.build/'linux/Hatten.x86_64','Hatten.x86_64')])
    shutil.copyfile(a.build/'Hatten.html',a.output/'Hatten.html')

if __name__=='__main__': main()
