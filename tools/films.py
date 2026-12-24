"""Export a chaptered playthrough and an uninterrupted hotel–salon–station excerpt.

Only accepts the default 30 fps qa/movie.gd recording. Start times are rounded
to a frame. Use preview.py for the short, non-spoiler montage.
"""
import argparse
import json
from pathlib import Path
import subprocess
import tempfile

NAME = '女装ハッテン場からの脱出 〜Escape from Cruising〜'
SCENES = [
    (0, '店の外'), (2.30, '女装バー'), (20.05, '深夜の繁華街'), (46.10, '夜桜の公園'),
    (98.93, '公衆トイレ'), (112.08, '成人映画館'), (152.95, 'ラブホテル'),
    (177.12, '女装サロン'), (198.32, '郊外の駅'), (211.42, '終電'),
    (225.60, '帰り道'), (248.27, '暗闇と光'), (275.43, 'タイトル')
]


def inspect(path):
    raw = subprocess.check_output(['ffprobe', '-v', 'error', '-show_streams',
                                   '-show_chapters', '-of', 'json', path])
    meta = json.loads(raw)
    v, a = meta['streams'][:2]
    assert v['width'] == 1280 and v['height'] == 720 and v['r_frame_rate'] == '30/1'
    assert a['channels'] == 2
    return v, a, meta['chapters']


def encode(source, output, part):
    video, _, _ = inspect(source)
    total = int(video['nb_frames'])
    assert abs(total - 8458) <= 2, 'Record the complete default 30 Hz route first.'
    vf = 'scale=in_range=full:out_range=tv,format=yuv420p'
    argv = ['ffmpeg', '-nostdin', '-loglevel', 'error', '-threads', '1', '-filter_threads', '1']
    audio = []
    if part == 'salon':
        at, length = 166.5, 34.6
        title = 'ラブホテルから女装サロン、駅へ'
        chapters = [(0, 'ラブホテル'), (177.12-at, '女装サロン'), (198.32-at, '郊外の駅')]
        argv += ['-ss', str(at), '-t', str(length)]
        vf += ',fade=t=in:d=0.28,fade=t=out:st=34.2:d=0.4'
        audio += ['-af', 'afade=t=in:d=0.25,afade=t=out:st=34.1:d=0.47']
        crf, rate = 18, 4500
        frames = round(30*length)
    else:
        title = 'プレイ映像'
        chapters = SCENES
        crf, rate = 19, 2890
        frames = total
    path = output / ('Cruising-' + part + '.mp4')
    with tempfile.TemporaryDirectory() as tmp:
        metadata = Path(tmp) / 'times.ffmeta'
        marks = [round(t*30) for t, _ in chapters] + [frames]
        meta = ';FFMETADATA1\n'
        for i, (_, name) in enumerate(chapters):
            meta += f'[CHAPTER]\nTIMEBASE=1/30\nSTART={marks[i]}\nEND={marks[i+1]}\ntitle={name}\n'
        metadata.write_text(meta, encoding='utf8')
        argv += ['-i', str(source), '-f', 'ffmetadata', '-i', str(metadata),
                 '-map', '0:v:0', '-map', '0:a:0', '-map_chapters', '1', '-vf', vf, *audio,
                 '-c:v', 'libx264', '-threads', '2', '-preset', 'veryfast', '-crf', str(crf),
                 '-maxrate', f'{rate}k', '-bufsize', f'{rate*2}k', '-c:a', 'aac', '-b:a', '160k',
                 '-movflags', '+faststart', '-metadata', 'title=' + NAME + '　' + title, '-y', str(path)]
        subprocess.run(argv, check=True)
    v, a, actual = inspect(path)
    assert v['codec_name'] == 'h264' and a['codec_name'] == 'aac'
    assert abs(int(v['nb_frames']) - frames) <= 1
    assert abs(float(v['duration']) - float(a['duration'])) < .06
    assert len(actual) == len(chapters)
    for c, (t, name) in zip(actual, chapters):
        assert c['tags']['title'] == name and abs(float(c['start_time']) - t) < .04, c
    print(path, v['nb_frames'], v['duration'], a['duration'], len(actual), path.stat().st_size, flush=True)


if __name__ == '__main__':
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument('movie', type=Path)
    ap.add_argument('output', type=Path)
    ap.add_argument('--part', choices=['salon', 'playthrough'])
    args = ap.parse_args()
    args.output.mkdir(exist_ok=True, parents=True)
    for part in ([args.part] if args.part else ['salon', 'playthrough']):
        encode(args.movie, args.output, part)
