"""Cut a short sequence of real gameplay from the default qa/movie.gd run.
All edits keep the original sound. Do not add music or narration.
"""
import argparse
from pathlib import Path
from subprocess import run
import json
from subprocess import check_output

def main():
    ap=argparse.ArgumentParser()
    ap.add_argument('movie',type=Path)
    ap.add_argument('out',type=Path)
    a=ap.parse_args()
    # 30 fps. Let the silence before the chase play, then cut before the ending.
    cuts=[
        (5.5,6.0),    # the first wave
        (18.3,3.9),   # open the door
        (31.7,2.7),   # crossing
        (44.0,4.5),   # the trunk, then a different step
        (57.0,3.9),   # bench
        (68.1,2.9),   # steps
        (103.2,4.6),  # stall
        (126.7,4.5),  # the man changes seats
        (137.3,2.5),  # the watching crowd
        (163.8,3.0),  # the other side of the glass
        (180.2,5.2),  # robe, mirror, bag
        (199.8,2.5),  # station
        (214.8,2.7),  # last train
        (251.7,5.2),  # black, breath and hands
    ]
    shots=[(a.movie,round(start*30),round(duration*30)) for start,duration in cuts]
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
    filters.append('[mix]anull[audio]')
    args+=['-filter_complex',';'.join(filters),'-map','[video]','-map','[audio]',
           '-threads','2','-c:v','libx264','-preset','veryfast','-crf','19',
           '-maxrate','4400k','-bufsize','8800k','-r','30','-pix_fmt','yuv420p',
           '-c:a','aac','-b:a','160k','-movflags','+faststart',
           '-metadata','title=女装ハッテン場からの脱出 〜Escape from Cruising〜　ダイジェスト',str(a.out)]
    run(args,check=True)
    meta=json.loads(check_output(['ffprobe','-v','error','-of','json','-show_streams',a.out]))
    v,s=meta['streams']
    print(a.out,v['nb_frames'],v['duration'],s['duration'])
    assert v['width']==1280 and v['height']==720
    assert v['codec_name']=='h264' and s['codec_name']=='aac' and s['channels']==2
    assert abs(int(v['nb_frames'])-sum(c[2] for c in shots))<=2
    assert abs(float(v['duration'])-float(s['duration']))<.06

if __name__=='__main__':main()
