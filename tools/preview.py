"""Cut a 38-second spoiler-free reel from two Godot Movie Maker captures.

The source clips must come from qa/movie.gd (30 fps, 1280x720).
Keep the original audio and do not add music or narration.
"""
import argparse
from pathlib import Path
from subprocess import run
import json
from subprocess import check_output

def main():
    ap=argparse.ArgumentParser()
    ap.add_argument('dawn',type=Path)
    ap.add_argument('turn',type=Path)
    ap.add_argument('out',type=Path)
    a=ap.parse_args()
    # Source, first frame, length in frames.
    shots=[
        (a.dawn,0,56),              # title, before the first touch
        (a.turn,1,245),             # stride, stop, reversal, interrupted turn
        (a.dawn,1695,245),          # the bench
        (a.dawn,3132,177),          # the film
        (a.dawn,3582,132),          # hiding behind a seat
        (a.dawn,4608,278),          # climbing, reaching the landing, returning a gaze
    ]
    args=['ffmpeg','-hide_banner','-loglevel','error','-y','-filter_complex_threads','1']
    filters=[]
    inputs=''
    for i,(path,start,length) in enumerate(shots):
        args+=['-threads','1','-ss',str(start/30),'-t',str(length/30),'-i',str(path)]
        visual='setpts=PTS-STARTPTS,scale=in_range=full:out_range=tv,format=yuv420p'
        out_sec=0.52 if i==len(shots)-1 else 0.085
        if i==len(shots)-1:
            visual+=',fade=t=out:s=%d:n=15'%(length-15)
        filters.append('[%d:v]%s[v%d]'%(i,visual,i))
        filters.append('[%d:a]asetpts=PTS-STARTPTS,afade=t=in:d=0.055,afade=t=out:st=%.7f:d=%.7f[a%d]'%
                       (i,length/30-out_sec,out_sec,i))
        inputs+='[v%d][a%d]'%(i,i)
    filters.append(inputs+'concat=n=%d:v=1:a=1[video][mix]'%len(shots))
    filters.append('[mix]volume=4dB[audio]')
    args+=['-filter_complex',';'.join(filters),'-map','[video]','-map','[audio]',
           '-threads','2','-c:v','libx264','-preset','veryfast','-crf','19',
           '-maxrate','4400k','-bufsize','8800k','-r','30','-pix_fmt','yuv420p',
           '-c:a','aac','-b:a','160k','-movflags','+faststart',
           '-metadata','title=女装ハッテン場からの脱出（仮）　プレイ映像',str(a.out)]
    run(args,check=True)
    meta=json.loads(check_output(['ffprobe','-v','error','-of','json','-show_streams',a.out]))
    v,s=meta['streams']
    print(a.out,v['nb_frames'],v['duration'],s['duration'])
    assert v['width']==1280 and v['height']==720
    assert v['codec_name']=='h264' and s['codec_name']=='aac' and s['channels']==2
    assert abs(int(v['nb_frames'])-sum(c[2] for c in shots))<=2
    assert abs(float(v['duration'])-float(s['duration']))<.06

if __name__=='__main__':main()
