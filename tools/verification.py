"""Embed the Japanese verification notes and actual Web captures. Needs pandoc, Pillow."""
import argparse
import base64
from html import escape
from io import BytesIO
from pathlib import Path
import re
import subprocess

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
DOC = ROOT/'docs'
RECORDS = DOC/'revision'
TITLES = {
    'start':'雨の店先', 'friend':'友人の呼びかけ', 'wave':'手を振って別れる',
    'bench':'二台目のベンチ', 'rising':'腰が浮く', 'miss':'手が空を切る',
    'footsteps':'余分な足音', 'averted':'目を伏せる追手',
    'stall':'空室の前', 'past':'男が通り過ぎる', 'empty-seat':'空席を選ぶ',
    'neighbor':'隣に座る男', 'bath':'水音を聞く', 'occupied':'ベッドに人がいる',
    'vacant':'ベッドが空く', 'mirror':'鏡だけが遅れる', 'last-train':'あと一駅',
    'black':'景色が消える', 'hands':'走り出す', 'last-title':'最後の題字',
    'again':'再開の案内', 'returned':'店先へ戻る', 'second-friend':'二度目の別れ',
}
CAUSES = ('bench', 'gaze', 'late', 'early', 'row', 'room', 'hands')
CHAPTERS = ('通しプレイ', '所要時間と再開', '人物と背景', '起動環境', '映像と資料', '残る課題')


def image(path):
    kind = 'jpeg'
    if path.suffix == '.jpg':
        data = path.read_bytes()
    elif path.suffix == '.webp':
        kind, data = 'webp', path.read_bytes()
    else:
        with Image.open(path) as im:
            out = BytesIO()
            im.convert('RGB').save(out, format='JPEG', quality=94, optimize=True)
            data = out.getvalue()
    return 'data:image/'+kind+';base64,' + base64.b64encode(data).decode()


def markdown(source):
    return subprocess.check_output(
        ['pandoc','-f','gfm','-t','html5','--wrap=none'], input=source, text=True)


def still(path, title, when, key):
    return (f'<button type="button" id="{key}" class="still" aria-haspopup="dialog">'
            f'<img src="{image(path)}" alt="{escape(title)}">'
            f'<span><b>{escape(when)}</b>{escape(title)}</span></button>')


def gallery():
    lines = (RECORDS/'browsers.txt').read_text().splitlines()
    stamps = {row.split()[1]: float(row.split()[2]) for row in lines if row.startswith('saw ')}
    assert list(stamps) == list(TITLES)
    frames = []
    for name, label in TITLES.items():
        seconds = stamps[name]
        mmss = '%02d:%05.2f' % divmod(seconds, 60)
        frames.append(still(RECORDS/'touch'/(name+'.jpg'), label, mmss, name))
    return ('<h3 id="shots">タッチ操作の記録　23枚</h3>'
            '<p>読み込み後の時間順です。画面を選ぶと拡大できます。前後の画面へは矢印キーでも移れます。</p>'
            '<div class="shots">' + ''.join(frames) + '</div>')


def recovery(folder):
    raw = (ROOT/'DIALOGUE.md').read_text().split('## 失敗の見出しとヒント')[1]
    rows = [[c.strip() for c in row.strip('|').split('|')]
            for row in raw.splitlines() if row.startswith('|')][2:]
    assert len(rows) == len(CAUSES)
    result = ['<h3>失敗した瞬間と、やり直す場所</h3>'
              '<p>同じプレイで7種類すべての失敗を経てクリアした記録です。個室の直進と早出は同じ入口に戻ります。</p>']
    for name, (what, title, hint, where) in zip(CAUSES, rows):
        result.append('<section class="recovery"><h4>'+escape(what)+'　<span>'+escape(hint)+'</span></h4>')
        result.append('<div class="pair">')
        for prefix, label, step in [('lost_', title, '失敗'), ('retry_', where, '再開')]:
            key = prefix + name
            result.append(still(folder/(key+'.png'), label, step, key))
        result.append('</div></section>')
    return ''.join(result)


def link_label(match):
    name, path = match.groups()
    if path.endswith('.jpg'):
        return f'[{name}](#{Path(path).stem})'
    return name


def document(folder):
    source = (DOC/'VERIFICATION.md').read_text()
    chunks = re.split('^## ', source, flags=re.M)[1:]
    assert len(chunks) == 7
    cover = ('<header><div><small>ESCAPE FROM CRUISING　 /　 2026.12.24</small>'
             '<h1>女装ハッテン場からの脱出</h1><p>改訂版のプレイ記録と動作検証</p></div>'
             '<span>攻略・結末を含みます</span></header>'
             f'<div class="hero"><img src="{image(DOC/"screens"/"salon.webp")}" '
             'alt="私服に戻った主人公と、ローブが残る鏡"><div>'
             '<div><b>4分30秒</b><span>自動タッチで最後の題字へ</span></div>'
             '<div><b>11区間</b><span>女装バーから暗闇と光まで</span></div>'
             '<div><b>7種類</b><span>失敗と再開を通しで確認</span></div>'
             '</div></div>')
    nav = '<nav>'+''.join(f'<a href="#part{i}">{t}</a>' for i,t in enumerate(CHAPTERS,1))+'</nav>'
    content = []
    for i,chunk in enumerate(chunks):
        first, body = chunk.strip().split('\n', 1)
        if i:
            content.append(f'<h2 id="part{i}">{first}</h2>')
        else:
            body = body.split('試験手順は')[0] + (
                '詳しい手順はソース ZIP の docs/TESTS.md と README.md にあります。'
                '台詞の原文と表示条件は DIALOGUE.md にまとめています。')
        body = '\n'.join(row for row in body.splitlines() if not row.startswith('['))
        body = re.sub(r'\[(.*?)\]\((.*?)\)', link_label, body)
        body = body.replace('詳しくは 残る課題 を参照してください。','下に未確認の環境と制約をまとめました。')
        content.append(markdown(body))
        if i == 1:
            content.append(gallery())
        if i == 2:
            content.append(recovery(folder))
        if i == 3:
            duo = ''
            for name, caption in [('robe','鏡台に着く'),('salon','鏡の中だけローブが残る'),
                                  ('bench','手が届く直前'),('stairs','月明かりの橋')]:
                duo += still(DOC/'screens'/(name+'.webp'), caption, 'Godot', name+'-godot')
            content.append('<div class="pair">'+duo+'</div>')
        if i == 6:
            issues = (ROOT/'KNOWN_ISSUES.md').read_text().split('\n',1)[1]
            issues = re.sub(r'\[(.*?)\]\((.*?)\)',r'\1',issues).replace('## ','### ')
            content.append('<details id="issues"><summary>未確認の環境と制約を読む</summary>'
                           + markdown(issues) + '</details>')
    evidence = ['<h3>検証ログ</h3>']
    for file,label in [('browsers.txt','ブラウザと起動用 QR'),('thumb.txt','画面端の操作'),('recovery.txt','失敗画面と復帰先'),
                       ('checks.txt','Godot の進行、姿勢、境界'),('occlusion.tsv','靴と衣装の遮蔽'),
                       ('materials.txt','素材の再生成'),('subtitles.txt','字幕と書体'),
                       ('rebuild.txt','ソースからの再出力'),('audio.txt','タッチ後の音声信号'),
                       ('media.txt','動画の尺と音量'),('movie.txt','通し録画'),('mp4-levels.txt','場面別の音量')]:
        evidence.append('<details><summary>'+label+'</summary><pre>'+
                        escape((RECORDS/file).read_text())+'</pre></details>')
    return cover + nav + '<article>' + ''.join(content + evidence) + '</article>'


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('failures', type=Path, help='Output of the seven-retry browser replay')
    parser.add_argument('output', type=Path)
    args = parser.parse_args()
    template = Path(__file__).with_suffix('.html').read_text()
    args.output.parent.mkdir(exist_ok=True, parents=True)
    args.output.write_text(template.replace('<!--CONTENT-->', document(args.failures)))
    print(args.output, args.output.stat().st_size, 'bytes')


if __name__ == '__main__':
    main()
