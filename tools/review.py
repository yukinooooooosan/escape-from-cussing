"""Prepare a self-contained Japanese development report from gameplay frames.

Use qa/gallery.gd --selected and qa/movie.gd --section 15 850 --turn at
30 fps. This exports evidence only and has no dependency on the game runtime.
"""
import argparse
from base64 import b64encode
from io import BytesIO
import json
from pathlib import Path
import shutil
import subprocess
from zipfile import ZipFile, ZIP_STORED

from PIL import Image

ROOT=Path(__file__).resolve().parents[1]
# The first images are also checked into the source for its README and tests.
PUBLICATIONS={
    'title':'title', 'salon':'x00491', 'park':'x07520', 'bench':'07695_bench_029',
    'cover':'15367_beam_188','stairs':'x19740',
    'dawn':'dawn', 'mirror':'mirror303',
}
TOUR=[
    ('x00491','サロン','赤い電灯と、古びた鏡。最初の部屋で、足を止めて後ろを見ることができます。'),
    ('x04690','ロッカー室','どこかの扉に、返したはずの番号札が下がっています。'),
    ('x07520','夜桜の公園','街灯の下にうつむく男。ベンチの右隣に、ここにあるはずのない椅子が一脚。'),
    ('x08630','遊具の前','花びらが流れる夜。誰の足も届かないところで鎖が鳴ります。'),
    ('x13680','名画座','客席の奥で上映中の映画。こちらと同じ顔が先に振り向きます。'),
    ('15367_beam_188','光の通り道','背もたれが主人公の手前に来ます。腰と膝を曲げ、光が過ぎるのを待ちます。'),
    ('17860_lift_058','雑居ビル','白い蛍光灯。エレベーターの中から、こちらを見ている人たちがいます。'),
    ('x19740','非常階段','左右の足が一段ずつ床を捉えます。背景の街と踊り場が違う速さで動きます。'),
    ('x22850','あの部屋','目を離した隙に、別々の場所にあったものが同じ部屋に戻ってきます。'),
]
BENCH=[
    ('07695_bench_007','身を起こす'),('07695_bench_029','腕を伸ばす'),
    ('07695_bench_058','手を落とす'),('07695_bench_082','気配が消える')
]

def compressed(im,quality=91):
    data=BytesIO()
    im.convert('RGB').save(data,format='WEBP',quality=quality,method=4)
    return data.getvalue()

def src(data):
    return 'data:image/webp;base64,'+b64encode(data).decode('ascii')

def motion_sequence(avi):
    # Every other frame is preserved. No interpolation, retouching or rig
    # output is used to make this strip.
    w,h=336,464
    frames=subprocess.check_output(['ffmpeg','-v','error','-threads','1','-i',str(avi),
        '-vf',r'select=not(mod(n\,2)),crop=336:464:332:172','-frames:v','121',
        '-fps_mode','passthrough','-pix_fmt','rgb24','-f','rawvideo','pipe:1'])
    size=w*h*3
    assert len(frames)==121*size
    return [src(compressed(Image.frombytes('RGB',(w,h),frames[i:i+size]),89))
            for i in range(0,len(frames),size)]

def screenshots(source,output):
    docs=ROOT/'docs/screens'
    docs.mkdir(exist_ok=True,parents=True)
    for dest,stem in PUBLICATIONS.items():
        with Image.open(source/(stem+'.png')) as im:
            assert im.size==(1280,720)
            (docs/(dest+'.webp')).write_bytes(compressed(im,94))
    print(docs,flush=True)
    if not output:return
    files=sorted(source.glob('*.png'))
    assert len(files)==49,'Expected a fresh capture directory with 49 frames.'
    with ZipFile(output/'Hatten-screens.zip','w',compression=ZIP_STORED) as z:
        for f in files:
            z.write(f,'Hatten-screens/'+f.name)
        z.writestr('Hatten-screens/README.txt','''女装ハッテン場からの脱出（仮）　ゲーム画面 49 枚

Godot 4.8 の実行画面。1280 × 720 の PNG 形式です。
x の後の数字は主人公の進行位置を表し、数字の小さい順に並びます。
数字と英単語が続くファイルは、イベント発生位置、種類、60 分の 1 秒単位の経過時間を表します。
07695_bench の 4 枚がベンチの男の空振りです。hit、retry、retried は失敗から再開までの流れです。
morning、dawn、mirror には結末が含まれます。
''')
    shutil.copyfile(source/'x07520.png',output/'Park.png')

def main():
    ap=argparse.ArgumentParser()
    ap.add_argument('stills',type=Path)
    ap.add_argument('--turn',type=Path)
    ap.add_argument('--reference',type=Path)
    ap.add_argument('--output',type=Path)
    ap.add_argument('--use-existing',action='store_true')
    a=ap.parse_args()
    if a.output:a.output.mkdir(exist_ok=True,parents=True)
    if not a.use_existing:screenshots(a.stills,a.output)
    if not a.turn:return
    if not a.output or not a.reference:ap.error("Expected --output and --reference for a full report.")
    path=a.output/'Hatten-report.html'
    document=(ROOT/'tools/review.html').read_text(encoding='utf8')
    pictures={}
    for name in sorted({row[0] for row in TOUR+BENCH}|{'title','dawn','mirror303','retry'}):
        with Image.open(a.stills/(name+'.png')) as im:
            pictures[name]=src(compressed(im))
    for name in ['park','salon']:
        with Image.open(a.reference/(name+'.png')) as im:
            im.thumbnail((1280,720),Image.Resampling.LANCZOS)
            pictures['ref_'+name]=src(compressed(im))
    # Extract the eight real, evenly sized screen crops captured by
    # qa/web_replay.py --poses. Allow the report to wrap them on phones.
    with Image.open(ROOT/'docs/screens/mobile.webp') as strip:
        assert strip.size==(1408,230)
        for n in range(8):
            left=1+n*176
            pictures['mobile'+str(n)]=src(compressed(strip.crop((left,1,left+174,229)),94))
    data={'pictures':pictures,'poses':motion_sequence(a.turn),'tour':TOUR,'bench':BENCH}
    document=document.replace('/*EVIDENCE*/{}',json.dumps(data,ensure_ascii=False,separators=(',',':')))
    path.write_text(document,encoding='utf8')
    print(path,path.stat().st_size)

if __name__=='__main__':main()
