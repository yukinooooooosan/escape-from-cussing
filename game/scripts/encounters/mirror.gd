extends "res://scripts/encounters/positions.gd"
## The fitting room doubles back on itself until the two faces meet.
## The route and the double share one clock, independent of rendering.
const GLASS_X:=22022.0
const OPEN:=GLASS_X+113
const WAIT:=22354.0
const EDGE:=22456.0
const SEAM:=22544.0
const SPAN:=1248.0 # Twelve whole steps, so the planted heel never jumps.
const GRACE:=3.14
var laps:=0
var stopped:=-1.0
var contact:=-1.0
var retreat:=-1.0
var held:=0.0
var appeared:=false
var passed:=false
var knock:=-1.0
var greeting:=-1.0

func _init(at:float):
	passed=at>=EDGE

func waiting()->bool:
	return stopped>=0 and not passed

func prompt(r)->String:
	if waiting() and stopped>2.3 and contact<0 and not r.pressed:
		return "長押しで、鏡を振り返る"
	return ""

func step(r,old:float):
	if passed:return
	if r.cross_at(old,GLASS_X-217):
		r.cue("cloth",GLASS_X,-6)
	if r.cross_at(old,21870.) and (r.memory.watched>=13.3 or r.thoughts.again):greeting=0.
	if r.cross_at(old,GLASS_X+119):
		knock=0
		r.cue("knock",GLASS_X,-2)
		if not r.thoughts.again:r.say("call",2.11)
	if laps>0 and r.cross_at(old,WAIT):
		r.x=WAIT
		stopped=0
	if r.cross_at(old,SEAM):
		r.x-=SPAN
		r.last_step-=12
		laps+=1
		knock=-1
		greeting=-1
		r.cue("key",r.x+60,-4)
		r.say("loop",2.16)

func advance(r,dt:float,use:bool):
	if retreat>=0:
		retreat+=dt
		return
	if greeting>=0:greeting+=dt
	if waiting():stopped+=dt
	if knock>=0:knock+=dt
	if not passed and r.x>=OPEN and r.x<EDGE:
		if r.motion.sight>.76 and r.motion.look>.93 and use:
			held+=dt
			if held>=.18 and contact<0:
				contact=0
				if not r.thoughts.again:r.phone.show("mirror",true)
				stopped=-1
				r.speech=""
				r.cue("bell",SEAM,-3)
		else:held=0
		if contact>=0:
			if not use:
				retreat=0
				passed=true
				r.speech=""
				r.cue("cloth",GLASS_X,-2)
				return
			contact+=dt
			if contact>=.84 and not appeared:
				appeared=true
				r.cue("heel",GLASS_X,1)
				r.say("closer",1.79)
			if contact>=2.05 and r.once("tap_glass"):r.cue("knock",GLASS_X+81,0)
			if contact>=GRACE:r.lose("glass")

func pressure()->float:
	return smoothstep(.25,GRACE,contact)*(1-smoothstep(0,.67,retreat))

func door()->float:
	if passed and retreat<0:return 1
	return smoothstep(.04,.71,contact+maxf(0,retreat))
