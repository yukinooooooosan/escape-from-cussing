"""Linux/X11 release test. All input goes to a disposable Xvfb instance."""
import argparse
import ctypes as ct
import os
from pathlib import Path
import re
import subprocess
import time
from PIL import ImageGrab, ImageChops, ImageStat


def main():
    ap=argparse.ArgumentParser()
    ap.add_argument("binary",type=Path)
    ap.add_argument("--xvfb",default="Xvfb")
    ap.add_argument("--out",type=Path,default=Path("outputs/native"))
    a=ap.parse_args()
    a.out.mkdir(exist_ok=True,parents=True)
    read,write=os.pipe()
    screen=subprocess.Popen([a.xvfb,'-displayfd',str(write),'-screen','0','1280x720x24',
        '-nolisten','tcp','-noreset'],pass_fds=(write,))
    os.close(write)
    with os.fdopen(read,'rb') as stream:
        display=stream.readline().strip()
    if not display.isdigit():
        raise RuntimeError("Could not allocate a new virtual display")
    name=':'+display.decode()
    env=dict(os.environ,DISPLAY=name,LIBGL_ALWAYS_SOFTWARE='1')
    app=None
    try:
        x=ct.CDLL('libX11.so.6')
        test=ct.CDLL('libXtst.so.6')
        x.XOpenDisplay.restype=ct.c_void_p
        d=ct.c_void_p(x.XOpenDisplay(name.encode()))
        if not d.value: raise RuntimeError("No test display")
        # A desktop normally has a window manager owning the ICCCM atoms.
        for atom in (b'WM_DELETE_WINDOW',b'WM_PROTOCOLS',b'WM_TAKE_FOCUS'):
            x.XInternAtom(d,atom,0)
        app=subprocess.Popen([str(a.binary.resolve()),'--audio-driver','Dummy','--print-fps',
                              '--verbose'],cwd=a.binary.resolve().parent,env=env)
        until=time.monotonic()+25
        win=None
        while time.monotonic()<until:
            info=subprocess.check_output(['xwininfo','-root','-tree'],env=env,text=True)
            win=re.search(r'(0x[0-9a-f]+).*?Godot_Engine.*?1280x720',info)
            if win:
                details=subprocess.check_output(['xwininfo','-id',win[1]],env=env,text=True)
                if 'IsViewable' in details: break
            time.sleep(.12)
        else:
            raise TimeoutError('Release did not create a visible test window')
        wid=int(win[1],16)
        x.XSetInputFocus(d,ct.c_ulong(wid),2,0)
        code=x.XKeysymToKeycode(d,0x20)
        def press(down):
            test.XTestFakeKeyEvent(d,code,int(down),0)
            x.XFlush(d)
        def snap(label):
            im=ImageGrab.grab(xdisplay=name).convert('RGB')
            assert im.size==(1280,720)
            im.save(a.out/(label+'.png'),compress_level=1)
            return im.convert('L').resize((320,180))
        def change(before,after):
            val=ImageStat.Stat(ImageChops.difference(before,after)).mean[0]
            print("difference",round(val,2),flush=True)
            assert val>5
        time.sleep(2.0)
        title=snap('title')
        press(True)
        time.sleep(.19)
        press(False)
        time.sleep(2)
        walking=snap('walk')
        change(title,walking)
        press(True)
        time.sleep(1.3)
        looking=snap('turn')
        change(walking,looking)
        press(False)
        time.sleep(1.5)
        change(looking,snap('back'))
        # Send a regular window close request on this private display.
        event=(ct.c_long*24)()
        event[0]=33 # ClientMessage
        event[2]=1
        event[3]=d.value
        event[4]=wid
        event[5]=x.XInternAtom(d,b'WM_PROTOCOLS',0)
        event[6]=32
        event[7]=x.XInternAtom(d,b'WM_DELETE_WINDOW',0)
        print(subprocess.check_output(['xprop','-id',win[1],'WM_PROTOCOLS','_NET_WM_PID'],env=env,text=True),flush=True)
        assert x.XSendEvent(d,ct.c_ulong(wid),0,ct.c_long(0),ct.byref(event))
        x.XSync(d,0)
        assert app.wait(timeout=12)==0
        print("Native keyboard and close PASS")
    finally:
        if app and app.poll() is None:
            app.terminate()
            app.wait(timeout=10)
        screen.terminate()
        screen.wait(timeout=10)


if __name__=="__main__": main()
