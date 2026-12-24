"""Build the standalone picture book from saved Godot and WebGL frames.

Requires a standard qa/movie.gd run at 30 Hz and the galleries documented
in docs/TESTS.md. No in-game rendering or assets are substituted here.
"""
import argparse
import base64
import csv
import io
import json
from pathlib import Path
import subprocess
from zipfile import ZIP_STORED, ZipFile

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]

# 'd/' denotes a separate retake using qa/changes.gd. Others share one run.
TOUR = [
    ('00','女装バー','「もう帰っちゃうの？」','充電中のスマホが光る。背後に友人がいる。長押しで手を振り、指を離して帰る。',[
        ('title','雨の店先'),('STOOL_0057','帰り支度'),('x00052','立ち上がる'),
        ('BYE_0032','呼び声'),('BYE_0189','またね'),('x01740','店の扉')]),
    ('01','繁華街','「ねえ、お姉さん。ひとり？」','声の主は少し面食らう。無視しても追ってこない。大通りを渡り、夜桜の幹が画面を横切る。',[
        ('x02670','小料理屋'),('hawk_0160','振り向く'),('d/ignore_alone','通り過ぎる'),
        ('x03860','大通り'),('x05280','白い灯り'),('x05920','幹の向こう')]),
    ('02','夜桜の公園','……足音が、ひとつ多い。','一人目は何もしない。二人目が腰を浮かせたら止まる。橋の先では、相手が目をそらすまで振り向く。',[
        ('x06610','最初の人'),('bench_0047','伸びる腕'),('bench_0217','空振り'),
        ('x08820','池の橋'),('gaze_0162','視線'),('x11290','低い枝')]),
    ('03','公衆トイレ','息、止めなきゃ。','空いている個室の前で長押し。通り過ぎる男の両脚が靴を隠す。遠ざかったら指を離す。',[
        ('x12942','空室'),('STALL_0184','ドアの隙間'),('STALL_0273','足元'),
        ('STALL_0395','遠ざかる'),('STALL_0489','外へ'),('x13144','パンプス')]),
    ('04','成人映画館','あの席から、誰が撮ってたの？','座り続けると、最初の店が別の席から映る。隣の列、後ろの列。もう誰も映画を観ていない。',[
        ('standing','空席'),('d/film_instant','即退席'),('SEAT_0459','あの店'),
        ('SEAT_0938','隣の人'),('SEAT_1592','満席'),('x15660','席を立つ')]),
    ('05','ラブホテル','まだ、沈んでる。','浴室のガラス越しにベッドを見る。明かりが翳っただけでは、まだ人がいる。離した瞬間だけで決まる。',[
        ('x18120','フロント'),('BATH_0260','暗いまま在席'),('BATH_0443','くぼみ'),
        ('d/hotel_release','指を離す'),('d/hotel_return','戻った男'),('x19633','もう一つの302')]),
    ('06','女装サロン','この鏡、知ってる。','白いローブで入る。バッグに手を伸ばし、明かりが戻ると、バーを出たときの服。鏡の中だけが着替えていない。',[
        ('x20341','鏡台へ'),('VANITY_0134','取っ手'),('VANITY_0331','私服'),
        ('d/salon_caught','撮影中'),('d/case_snow','砂嵐'),('d/case_reflection','最後の一体')]),
    ('07','郊外の駅','向かいのホームにも、ひとり。','止まると、男も止まる。線路を隔てて歩みを合わせた男は、電車が通った後にはもういない。',[
        ('x22680','服の向こう'),('x22928','歩調'),('d/platform_stopped','立ち止まる'),
        ('x23580','通過列車'),('x24420','時計'),('BOARD_0148','乗車')]),
    ('08','終電','……あと一駅。','向かいの男と目が合った夜だけ、窓の奥に人の顔がもう一つ現れる。電車を降りるまで服は変わらない。',[
        ('BOARD_0251','車内へ'),('x25730','窓の顔'),('x26390','連結部'),
        ('x26730','もう一人'),('ARRIVE_0147','降車'),('x28122','ホーム')]),
    ('09','帰り道','街灯がひとつずつ消える。','屋根、家の壁、濡れた道路。最後に消えるのは足元の照り返し。真っ暗な道を、ひとりで少し歩く。',[
        ('x28510','駅の出口'),('x29400','商店街'),('x29930','住宅街'),
        ('x30760','街灯'),('x31328','最後の反射'),('x31891','黒の中')]),
    ('終幕','暗闇と光','「もう帰っちゃうの？」','初めて走る。片方の靴に続き、もう片方とウィッグを落とす。手が追うことを諦めると、呼吸と光が戻る。',[
        ('CHASE_0142','走り出す'),('CHASE_0618','片方の靴'),('CHASE_0858','声'),
        ('CHASE_1076','短い髪'),('CHASE_1854','朝の光'),('LIGHT_0250','タイトル')])
]
# Native frame times refer to the AVI's clock, including the opening.
MOTION = [
    ('歩行と振り向き','足を止めた後、視線、肩、腰の順で背後を向く。手を振り終えるころ、髪と裾が遅れてついてくる。',
     4.50,116,(540,466,277,185),[(6,'歩く'),(53,'止まる'),(59,'振り向く'),(70,'手を振る'),(96,'踏み出す')]),
    ('バーの扉','指がノブを捉えてから開く。身体が通り抜ける前に手を離す。',
     18.00,46,(400,460,375,187),[(10,'腕を上げる'),(17,'触れる'),(21,'開ける'),(37,'通り抜ける')]),
    ('桜の幹','幹が画面をふさぐ前後で、バッグの揺れ、前に出す足、スカートの色を見比べる。',
     44.50,48,(540,462,228,178),[(3,'私服'),(12,'重なる'),(22,'幹の裏'),(36,'紺の襟'),(45,'ローファー')]),
    ('ベンチ','伸びた手が袖をつかみ損ねる。男は座り直し、何事もなかったように携帯を開く。',
     57.35,46,(774,466,318,178),[(1,'腰を浮かす'),(12,'手を伸ばす'),(17,'空振り'),(34,'座り直す'),(43,'携帯')]),
    ('橋を上る','足裏で段を捉え、先に出した脚へ腰を移す。後から上がる足のつま先に注目。',
     65.00,49,(386,566,310,76),[(1,'踏み込む'),(15,'後ろの足'),(27,'膝'),(44,'真上へ')]),
    ('橋を下りる','重心を前へ送り、次の段を探る。着地した足の上で膝を曲げ、身体を支える。',
     74.12,49,(386,566,310,76),[(3,'下り始め'),(13,'着地'),(28,'次の一歩'),(44,'荷重')]),
    ('背後の人','振り向いた先に別の足音の主がいる。顔をそらし、手の力が抜けるまで。',
     81.86,40,(756,502,40,142),[(2,'足音'),(10,'振り向く'),(19,'目が合う'),(27,'顔をそらす'),(38,'歩き出す')]),
    ('低い枝','首を引き、腰を落とす。指先でバランスを取って枝をくぐり、元の歩幅に戻る。',
     90.48,57,(450,524,290,118),[(3,'枝の先'),(17,'かがむ'),(30,'くぐる'),(48,'顔を上げる')]),
    ('個室','ドア下のローファーが隠れ、次に見えるとパンプスになっている。男の足元に注目。',
     104.60,60,(430,218,530,428),[(2,'隙間'),(14,'近づく'),(23,'隠れる'),(35,'去った後'),(53,'出る')]),
    ('空席','片足をついて膝を曲げる。腰が落ちるとスカートの裾が太ももに掛かる。',
     123.80,40,(362,464,449,187),[(3,'立ち見'),(14,'踏み替え'),(21,'腰掛ける'),(32,'上映中')]),
    ('浴室','男が消えて指を離した後。曇りガラスが開き、スリッパで敷居をまたぐ。',
     167.85,41,(454,492,75,155),[(1,'湯気'),(11,'引き戸'),(20,'一歩目'),(31,'前へ')]),
    ('鏡台','馴染みのバッグへ指を掛ける。照明が戻った後も鏡は過去を映す。',
     180.50,70,(462,472,352,174),[(6,'止まる'),(17,'指先'),(24,'持ち上げる'),(34,'消灯'),(52,'鏡の中')]),
    ('片方の靴','パンプスが後ろへ抜ける。軸足を残して膝を折り、踏み直す。',
     258.40,45,(530,478,356,169),[(1,'疾走'),(10,'外れる'),(15,'よろめく'),(28,'もう片方'),(36,'走り直す')]),
    ('ウィッグ','走り続ける主人公の頭から、髪が遅れて後ろへ外れる。手を伸ばせば、もう届きそうだ。',
     262.85,32,(538,474,328,167),[(4,'疾走'),(11,'滑る'),(15,'離れる'),(21,'落ちる'),(30,'短い髪')]),
    ('スマホ相当','Chromium の 844×390 相当の画面から、小さな主人公を原寸で連続採取。実機の映像ではない。',
     None,39,(174,228,0,0),[(2,'歩く'),(7,'押す'),(12,'振り向く'),(21,'離す'),(35,'復帰')])
]
LOSS = [
    ('bench','袖に、指がかかった','腰が浮いたら止まる'),
    ('gaze','背中に、息がかかる','ひるむまで振り向く'),
    ('late','通せんぼ','空室に入る'),
    ('early','まだ、そこにいた','通り過ぎるまで待つ'),
    ('row','もう、席を立てない','囲まれる前に立つ'),
    ('room','タオルが落ちた','男が消えた隙に離す'),
    ('hands','振り向いてしまった','走り出したらそのまま')
]


def encoded(image, quality=89, target=None):
    if target:
        image = image.resize(target,Image.Resampling.LANCZOS)
    handle=io.BytesIO()
    image.convert('RGB').save(handle,'WEBP',quality=quality,method=3)
    return 'data:image/webp;base64,'+base64.b64encode(handle.getvalue()).decode()


def sequence(movie, poses, memo, cache):
    name,caption,at,n,(w,h,x,y),markers=memo
    key=None
    if cache and at is not None:
        source=movie.stat()
        key=cache/f'{at}-{n}-{w}-{h}-{x}-{y}-{source.st_size}-{source.st_mtime_ns}.json'
    if key and key.is_file():
        frames=json.loads(key.read_text())
    elif at is None:
        frames=[]
        for i in range(80,80+n):
            with Image.open(poses/(str(i)+'.png')) as im:
                assert im.size==(w,h)
                frames.append(encoded(im,96))
    else:
        raw=subprocess.check_output(['ffmpeg','-loglevel','error','-threads','1','-filter_threads','1',
            '-ss',str(at),'-i',str(movie),'-frames:v',str(n),
            '-vf',f'fps=15,crop={w}:{h}:{x}:{y}','-f','rawvideo','-pix_fmt','rgb24','pipe:1'])
        span=w*h*3
        assert len(raw)==n*span,(name,len(raw),n*span)
        frames=[encoded(Image.frombytes('RGB',(w,h),raw[b:b+span]),85) for b in range(0,len(raw),span)]
    data=dict(name=name,caption=caption,time=at,frames=frames,stops=markers)
    if key and not key.is_file():
        key.write_text(json.dumps(frames))
    return data


def package(args):
    path=args.output/'Cruising-screens.zip'
    rosters=[('01-story',args.stills,257,'.jpg'),('02-prints',args.prints,48,'.png'),
             ('03-gestures',args.details,73,'.jpg')]
    with ZipFile(path,'w',compression=ZIP_STORED) as z:
        z.writestr('Cruising-screens/README.txt','''女装ハッテン場からの脱出 〜Escape from Cruising〜　実画面集

01-story      257枚。初めの236枚は通し、続く21枚は失敗7通りと復帰。
02-prints     48枚。代表シーンの PNG。個室や映画館、サロンの画面を含む。
03-gestures   73枚。各地点から再開した演技の比較。標準経路とは別撮り。
04-shoes      27枚。遮蔽のピクセル検査。床や鏡を含む部分拡大。
05-browser    39枚。844×390相当の Chromium の WebGL バッファから、15fpsで採った振り向き。実機の計測値ではありません。

画像は Godot 4.8 の実描画とブラウザ出力です。結末を含みます。
各 frames.tsv の列は連番、場面名、座標、ゲーム内秒、衣装、動作、台詞、操作案内、現在の動作に入ってからの秒数。場面名の数字は採取目標で、実際の時刻は表の値です。
衣装の 0 は私服、1 はセーラー服、2 はスーツ、3 はバスローブ。開始前の 0 は未使用です。
''')
        for folder,source,total,suffix in rosters:
            with (source/'frames.tsv').open(encoding='utf8') as f:
                rows=list(csv.reader(f,delimiter='\t'))
            assert len(rows)==total
            dest='Cruising-screens/'+folder+'/'
            z.write(source/'frames.tsv',dest+'frames.tsv')
            for i,row in enumerate(rows):
                assert int(row[0])==i
                key=row[1]+suffix
                with Image.open(source/key) as im:
                    assert im.size==(1280,720)
                    im.verify()
                z.write(source/key,dest+('%03d-'%i)+key)
        cover=list(args.cover.glob('*.png'))
        assert len(cover)==27
        for p in sorted(cover)+[args.cover/'cover.tsv']:
            z.write(p,'Cruising-screens/04-shoes/'+p.name)
        for i in range(80,119):
            z.write(args.poses/(str(i)+'.png'),'Cruising-screens/05-browser/%03d.png'%i)
    with ZipFile(path) as z: assert z.testzip() is None
    print(path,path.stat().st_size,flush=True)


def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument('stills',type=Path)
    for name in ('details','poses','reference','movie','output'):
        ap.add_argument('--'+name,type=Path,required=True)
    for name in ('prints','cover','cache'):
        ap.add_argument('--'+name,type=Path)
    args=ap.parse_args()
    args.output.mkdir(exist_ok=True,parents=True)
    if args.cache:
        args.cache.mkdir(exist_ok=True,parents=True)
    if args.prints and args.cover:package(args)
    doc=(ROOT/'tools/review.html').read_text()
    times={}
    with (args.stills/'frames.tsv').open(encoding='utf8') as f:
        for row in csv.reader(f,delimiter='\t'):
            times[row[1]]=float(row[3])
    pics={}
    def picture(key):
        if key in pics:return
        ref=key.startswith('r/')
        path=args.reference/(key[2:]+'.png') if ref else (args.details/(key[2:]+'.jpg') if key.startswith('d/') else args.stills/(key+'.jpg'))
        with Image.open(path) as im:
            pics[key]=encoded(im,89,(1280,720) if ref else None)
    for _,_,_,_,cuts in TOUR:
        for key,_ in cuts:picture(key)
    for key in ('r/salon','r/park','x07610','STALL_0272','STALL_0313'):
        picture(key)
    for code,_,_ in LOSS:
        for prefix in ('hit_','lost_','retry_'):picture(prefix+code)
    print('pictures',len(pics),flush=True)
    motions=[sequence(args.movie,args.poses,memo,args.cache) for memo in MOTION]
    data=dict(pics=pics,times=times,tour=TOUR,poses=motions,loss=LOSS)
    assert doc.count('/*GAME_DATA*/')==1
    doc=doc.replace('/*GAME_DATA*/',json.dumps(data,ensure_ascii=False,separators=(',',':')))
    path=args.output/'Cruising-review.html'
    path.write_text(doc,encoding='utf8')
    print(path,path.stat().st_size,'poses',sum(len(m['frames']) for m in motions))

if __name__=='__main__':main()
