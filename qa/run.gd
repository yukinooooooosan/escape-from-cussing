extends SceneTree
const Run=preload("res://scripts/journey.gd")
const C=preload("controls.gd")
var errors:=0
var checked:=0

func require(ok:bool,label:String):
	checked+=1
	if not ok:
		errors+=1
		printerr("FAIL ",label)

func play(omit:String,watch:float,rate:int,delay:float,divert:bool,recover:=false):
	var r:=Run.new()
	r.begin()
	var dt:=1.0/rate
	var sequence:Array=[]
	var before:=-1
	var got:=false
	var recovered:=false
	var down:=false
	var changes:=0
	var steps:=0
	var total:=0.0
	for i in range(rate*430):
		var at_door:=r.action==Run.Action.CHASE and (r.age>21. or r.loss.wake)
		if at_door and r.age<21.+dt+.000001 and r.age-dt<=21.:
			require(r.shoe_count==0 and r.no_bag and r.no_hairpiece,"lost items before lock")
			if omit=="":require(r.hawk_response==(1 if divert else 2),"optional bystander before wake")
		var b:=C.hold(r,watch,delay,omit if not got else "",divert)
		if b!=down:
			if b: changes+=1
			down=b
		var first_dress:=r.dress
		r.tick(dt,b)
		if r.mode==Run.Mode.DREAM:
			require(at_door and r.x==0 and r.checkpoint==0 and not r.memory.has_key,"wake at counter after capture")
			break
		if before!=r.action:
			if r.action!=0: sequence.append(Run.Action.keys()[r.action])
			before=r.action
		if first_dress!=r.dress:
			if r.dress==Run.WEAR_OFFICE:
				require(r.action==Run.Action.STALL and abs(r.stall_x()-Run.STALL)<4,"foot timing")
			if r.dress==Run.WEAR_PRIVATE: require(r.mirror_black()>.97,"salon flash")
			steps+=1
		total+=dt
		if r.mode==Run.Mode.LOST:
			require(not got and r.cause==omit,"wrong failure "+r.cause+" expected "+omit)
			got=true
			if not recover or recovered: break
			var save:=r.checkpoint
			r.retry()
			require(save==r.x and r.mode==Run.Mode.WALK and r.retries==1 and r.speech=="","restore")
			recovered=true
		if r.mode==Run.Mode.LIGHT: break
	require(got==(not omit.is_empty()),"missing failure "+omit)
	if omit=="" or recover:
		require(r.mode==(Run.Mode.LIGHT if watch>=Run.Marks.KEY_FRAME else Run.Mode.DREAM),"no finish %s x %.1f action %s" % [omit,r.x,Run.Action.keys()[r.action]])
		if r.mode==Run.Mode.LIGHT:require(r.no_hairpiece and r.shoe_count==0 and r.no_bag,"lost items")
		else:require(r.shoe_count==2 and not r.no_hairpiece and not r.no_bag,"clothes restored")
		require(r.memory.has_key==(watch>=Run.Marks.KEY_FRAME),"ending by film choice")
		print("Outcome ", "escape" if r.memory.has_key else "bar")
	if omit=="":
		require(total>180 and total<390,"pacing")
		require(steps==4,"dress count "+str(steps))
		require(sequence==["STOOL","BYE","BAR_EXIT","ENTRY","STALL","SEAT","DINNER","BATH","VANITY","BOARD","RIDE","DOZE","ARRIVE","TERMINUS","CHASE"],"visits "+str(sequence))
	print("scenario=%s rate=%d film=%.2f response=%.2f t=%.2f presses=%d checkpoint=%d end=%s" % [omit,rate,watch,delay,total,changes,r.checkpoint,Run.Mode.keys()[r.mode]])

func _init():
	play("",8.8,60,.35,true)
	play("",.0,60,.18,false)
	for rate in [30,60,120]:
		for delay in [.1,.49]:
			play("",16.8,rate,delay,true)
	for why in ["bench","gaze","late","early","row","room","glass","cab","hands"]:
		play(why,7.0,60,.35,false,true)
		if why in ["row","room","glass","cab","hands"]:play(why,14.1,60,.35,false,true)
	print("checks=",checked," errors=",errors)
	quit(int(errors>0))
