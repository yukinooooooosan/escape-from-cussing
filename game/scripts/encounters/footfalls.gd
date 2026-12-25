extends RefCounted
## The second heel lands just after the first, three strides behind.
## While she can see them the other steps no longer wait for hers.
const T=preload("res://scripts/terrain.gd")
const START:=29870.
const LAST:=31210.
const GAP:=3*T.STEP+32
const GRAB:=161.
var x:=-1.
var walk:=0.
var taken:=-1.
var reach:=0.
var lag:=0.

func advance(r,dt:float,use:bool):
	if r.x<START or r.x>=r.DARK:return
	if x<0:x=r.x-GAP
	var before:=x
	if taken>=0:
		taken+=dt
	else:
		var sees:bool=use and r.motion.sight>=.69 and r.x>START+241 and r.x<LAST
		if sees:
			x=minf(r.x-GRAB,x+dt*lerpf(88,58,smoothstep(0,.8,reach)))
			if r.x-x<=GRAB+.001 and reach>.98:
				r.shedding.emit(&"snatch",r)
				r.cue("key",x,1)
				taken=0
				r.memory.stolen=true
				r.no_bag=true
		else:
			x=maxf(x,r.x-GAP)
		reach=move_toward(reach,1-smoothstep(GRAB,GRAB+83,r.x-x) if sees else 0.,dt*3.2)
		if reach>.4 and r.once("clasp"):r.cue("cloth",x,-2)
		if floori(T.phase(x))!=floori(T.phase(before)) and r.x<LAST:
			r.cue("heel2",x,-6.8+5.6*smoothstep(0,.6,r.motion.sight))
	walk=move_toward(walk,clampf((x-before)/dt/108,0,1),dt*4.5)
	lag=lerpf(lag,walk,1-exp(-dt*6))

func present()->bool:
	return x>=0 and taken<2.7
