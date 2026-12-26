extends RefCounted
## One physical clock per incident. The camera, sound, ink and release gate
## read this clock even when the player never sees an intermediate frame.
const HANDS_END:=247./30.
const DOOR:=106./30.
const CAB_CUT:=1.
const CAB_SILENCE:=5.
const INK:={"cab":6.,"bench":5.58,"gaze":4.32,"late":4.14,"early":4.46,"row":4.8,
	"room":4.84,"glass":5.06,"hands":HANDS_END}
const HISTORY:="user://afterimages.cfg"
const FX:={
	"cab":[[.04,"cloth",-98.,-3.],[.78,"close",60.,1.,1.25],[.95,"tread",0.,1.]],
	"bench":[[1.86,"cloth",-162.,2.,1.09],[2.74,"cloth",222.,-5.,.75],
		[3.63,"cloth",-216.,3.,.915],[4.45,"cloth",122.,-4.,.806]],
	"gaze":[[1.1,"creak",34.,-7.,.71],[2.17,"pond",1.,1.,1.],
		[4.45,"pond",11.,-6.,.76]],
	"late":[[1.25,"heavy",-240.,-1.],[1.82,"latch",75.,1.],[2.24,"cloth",122.,-3.],
		[2.93,"cloth",203.,1.],[3.48,"buzz",-136.,-8.,.78]],
	"early":[[1.14,"creak",65.,-3.,.77],[1.72,"bang",91.,-1.],[2.19,"latch",76.,2.],
		[2.61,"cloth",201.,1.],[3.34,"knock",83.,-3.],[3.61,"knock",71.,-6.]],
	"row":[[1.4,"chair_up",-226.,-4.,.89],[1.94,"scrape",279.,-2.,.77],
		[2.32,"heavy",-87.,-1.],[2.91,"chair",232.,-3.],[3.66,"exhale",0.,-5.,.86]],
	"room":[[1.48,"cloth",242.,-5.],[2.27,"knock",-352.,-1.,.85],
		[2.39,"knock",-292.,-3.,.96],[3.43,"close",319.,-6.],[4.04,"exhale",-272.,-8.]],
	"glass":[[1.17,"cloth",-59.,-3.],[2.16,"exhale",21.,-6.],[2.79,"silver",1.,-3.,.81]],
	"hands":[[.05,"exhale",0.,-4.],[.26,"pulse",-28.,3.],[.89,"cloth",70.,-3.],
		[1.08,"pulse",-24.,4.],[1.78,"pulse",-13.,6.],[74./30.,"sting",0.,-1.],
		[2.69,"cloth",-124.,1.],[2.86,"cloth",84.,0.]]
}
var seen:={}
var kind:=""
var short_hair:=false
var wake:=false
var time:=0.
var ink:=0.
var finish:=0.
var shot_key:=""
var repeated:=false
var persistent:=false

func load_history():
	persistent=true
	var file:=ConfigFile.new()
	if file.load(HISTORY)==OK and file.has_section("viewed"):
		for key in file.get_section_keys("viewed"):
			seen[key]=true

func start(why:String,short_cut:bool,back_to_bar:=false):
	kind=why
	time=0.
	short_hair=short_cut
	wake=back_to_bar
	ink=INK[why]
	finish=HANDS_END if wake else ink+1.48
	shot_key=why
	if why=="hands":shot_key="wake" if wake else ("short" if short_cut else "bob")
	repeated=seen.has(shot_key)

func clear():
	kind=""
	wake=false
	time=0.
	repeated=false

func remember():
	if repeated or wake:return
	seen[shot_key]=true
	if not persistent:return
	var file:=ConfigFile.new()
	for key in seen:file.set_value("viewed",key,true)
	# Web private browsing can disable storage. Session history still works.
	if file.save(HISTORY)!=OK:persistent=false

func can_skip()->bool:
	return repeated and not wake and time>=.42 and time<finish-.16 and (kind!="hands" or time<7.7)

func at_bridge()->bool:
	return kind=="gaze" and time>=.66

func fade()->float:
	if kind in ["hands","cab"]:return 0.
	var start:=.16 if kind=="gaze" else (.84 if kind=="row" else .39)
	return smoothstep(start,minf(start+.28,.98),time)*(1.-smoothstep(1.12,2.06,time))

func tick(run,dt:float):
	var before:=time
	time+=dt
	for event in FX[kind]:
		if before<event[0] and time>=event[0]:
			run.cue_queue.append([event[1],run.x+event[2],event[3],event[4] if event.size()>4 else 1.])
	if not wake and before<ink+.08 and time>=ink+.08:
		run.cue_queue.append(["wax",run.x-274.,-2.,.98])
		run.cue_queue.append(["cloth",run.x-280.,-10.,.72])
