extends RefCounted
## The second heel lands just after the first, three strides behind.
## Looking back cuts them off.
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

func advance(r,_dt:float,use:bool):
	# The footsteps break off as soon as she looks. Nobody is there.
	if x<0:x=r.x-GAP
	var before:=x
	x=r.x-GAP
	if use or r.x>=LAST:return
	if floori(T.phase(x))!=floori(T.phase(before)):
		r.cue("heel2",x,-5.)

func present()->bool:
	return false
