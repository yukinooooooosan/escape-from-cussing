"""Edit existing Sound takes only. Expects an originals directory.
Seam crossfades happen before Ogg encoding. No synth and no score.
"""
from pathlib import Path
from scipy.io import wavfile
from scipy.signal import resample_poly
import numpy as np, sys, subprocess
source=Path(sys.argv[1])
out=Path(__file__).resolve().parents[1]/'game/audio'
out.mkdir(exist_ok=True)
cuts={
 'heel':('shoes',.80,1.40),'heel2':('shoes',1.5,2.16),
 'loafer':('shoes',4.48,5.22),'loafer2':('shoes',5.23,5.99),
 'heavy':('pursuer',.16,1.0),'heavy2':('pursuer',1.23,2.13),
 'key':('metal',.60,2.49),'cloth':('wood',2.86,4.02),
 'creak':('creak',.44,1.98),'bang':('bang',.67,2.7),
 'scrape':('scrape',.31,1.52),'close':('bell',3.13,4.4),
 'buzz':('buzz',1.64,2.67),'chain':('swing',.43,2.88),
 'bell':('bell',0,3.05),'sting':('sting',.01,4.55),
 'pulse':('heartbeat',.76,1.48)}
def read(n):
    rate,d=wavfile.read(source/(n+'.wav'))
    return rate,d.astype(float)/32768
def emit(n,rate,d,loop=False):
    if loop:
        # Overlap the tail with the start and rotate the loop point.
        l=int(rate*.67)
        a=np.linspace(0,1,l)[:,None]
        d=np.vstack((d[l:-l],d[-l:]*(1-a)+d[:l]*a))
    else:
        d=d.mean(axis=1)
        d[:int(rate*.006)]*=np.linspace(0,1,int(rate*.006))
        d[-int(rate*.059):]*=np.linspace(1,0,int(rate*.059))
    d=resample_poly(d,32000,rate,axis=0)
    peak=np.max(np.abs(d))
    peak_target=.70 if not loop else min(.67,.097*peak/np.sqrt(np.mean(d*d)))
    d*=peak_target/peak
    print(n, 'duration',round(len(d)/32000,2),'rms dB',round(10*np.log10((d*d).mean()),1))
    path=out/(n+'.wav')
    wavfile.write(path,32000,np.int16(d*32767))
    if loop:
        subprocess.run(['ffmpeg','-loglevel','error','-y','-i',str(path),'-c:a','libvorbis','-q:a','5',str(path.with_suffix('.ogg'))],check=True)
        path.unlink()
if '--cruising' in sys.argv:
    cuts={
      'chair':('chair',.45,1.41),'chair_up':('chair',1.92,2.91),
      'latch':('latch',1.47,2.59),'knock':('latch',4.52,5.78),
      'taxi':('night',2.11,6.97),'pass':('pass',3.25,8),
      'softstep':('rush',.275,.53),'softstep2':('rush',.55,.82),
      'exhale':('exhale',.10,7.96)}
for name,(take,start,end) in cuts.items():
    rate,d=read(take)
    emit(name,rate,d[round(rate*start):round(rate*end)])
beds=('pub','night','runningwater','platform','inside') if '--cruising' in sys.argv else ('hall','park','reel','dawn')
for name in beds:
    rate,d=read(name)
    emit(name,rate,d,True)
