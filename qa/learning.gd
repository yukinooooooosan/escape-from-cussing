extends SceneTree
## Recovery in one uninterrupted attempt, including time waiting on each
## retry screen. This scripted timing is not a measurement of human play.
const Run=preload("res://scripts/journey.gd")
const Controls=preload("controls.gd")
const DT:=1./60
var errors:=0

func simulate(omissions:Array):
	var r:=Run.new()
	r.begin()
	var deaths:=0
	var total:=0
	for i in 60*570:
		total=i+1
		var skip:String=omissions[deaths] if deaths<omissions.size() else ""
		r.tick(DT,Controls.hold(r,15.5,.345,skip))
		if r.mode==Run.Mode.LOST and r.mode_time>2.5:
			if r.cause!=skip or deaths>=omissions.size():
				errors+=1
				printerr("unexpected loss ",r.cause," at ",r.x)
				return
			deaths+=1
			r.retry()
		if r.mode==Run.Mode.LIGHT and r.mode_time>=2.33: break
	print("recovered from ",omissions," deaths=",r.retries," seconds=",snappedf(total*DT,.01)," end=",Run.Mode.keys()[r.mode])
	if deaths!=omissions.size() or r.retries!=deaths or r.mode!=Run.Mode.LIGHT: errors+=1

func _init():
	simulate([])
	simulate(["bench"])
	simulate(["late","room"])
	simulate(["bench","early","room"])
	simulate(["bench","gaze","early","row","room"])
	simulate(["bench","gaze","late","early","row","room","glass","cab","hands"])
	print("recovery errors=",errors)
	quit(int(errors>0))
