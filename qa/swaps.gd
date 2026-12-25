extends SceneTree
const Run=preload("res://scripts/journey.gd")
const Text=preload("res://scripts/dialogue.gd")
const CUT={"seat":preload("res://scripts/encounters/optional_seat.gd"),"bench":preload("res://scripts/encounters/quiet_bench.gd")}
const DT=1./60
var failures:=0

func check(ok:bool,label:String):
	if not ok:
		printerr("FAIL ",label)
		failures+=1

func _init():
	var a:=Run.new(CUT)
	var b:=Run.new()
	for r in [a,b]:
		r.begin(7310)
		for i in 390:r.tick(DT,false)
	check(a.x>Run.BENCH and a.mode==Run.Mode.WALK and a.misses==0,"quiet")
	check(b.cause=="bench","default independent")
	for r in [a,b]:
		r.begin(15000)
		# Measure the line from reaching the seat, independent of approach speed.
		for i in 286:
			r.tick(DT,false)
			if r.x>=Run.SEAT:break
		check(r.x>=Run.SEAT,"reached seat")
		for i in 100:r.tick(DT,false)
	check(b.waiting() and b.speech=="stand","mandatory seat")
	check(a.x>Run.SEAT and a.speech=="" and Text.guide(a)=="","pass through")
	a.retry()
	while a.x<Run.SEAT-120:a.tick(DT,false)
	check(Text.guide(a)=="長押しで空席に座る","optional prompt")
	for i in 1060:a.tick(DT,true)
	check(a.cause=="row","optional seat still dangerous")
	a.retry()
	for i in 350:a.tick(DT,false)
	check(a.x>Run.SEAT and not a.waiting() and a.mode==Run.Mode.WALK,"retry preserves cut")
	print("Alternate bench and cinema failures=",failures)
	quit(int(failures>0))
