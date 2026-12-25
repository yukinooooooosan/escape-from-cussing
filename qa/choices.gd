extends SceneTree
## Exercise both orderings of the choices across a real dream and a clear.
const Run=preload("res://scripts/journey.gd")
const Controls=preload("controls.gd")
var failed:=false

func check(ok:bool,label:String):
	if not ok:
		printerr("FAIL ",label)
		failed=true

func _init():
	for yes in [true,false]:
		var r:=Run.new()
		r.begin()
		var log:=[{},{}]
		for frame in 60*620:
			var loop:=r.thoughts.again
			var turn:bool=yes!=loop
			var park:bool=turn and r.x>8460 and r.x<8715 and not r.thoughts.watched_pair
			r.tick(1./60.,park or Controls.hold(r,15.8 if loop else 7.94,.35,"",turn))
			var n:=int(r.thoughts.again)
			if r.speech!="":log[n][r.speech]=true
			if r.thoughts.question!="":log[n][r.thoughts.question]=true
			if r.action==Run.Action.SEAT and r.age>=Run.Marks.DOOR_FILM:
				check(r.thoughts.question=="" and r.speech=="","silent door and key")
			if r.action==Run.Action.CHASE:check(r.thoughts.question=="","last call")
			if r.mode==Run.Mode.LIGHT:break
		check(r.mode==Run.Mode.LIGHT and r.memory.has_key,"second night with key")
		check(r.thoughts.last_pair==yes and r.thoughts.last_answer==yes and abs(r.thoughts.last_exit-7.94)<.02,"last night")
		for n in 2:
			var turned:bool=yes!=(n==1)
			var expected:=["textme","pair","platform","film","doubt","echo","wait_guest","dent","lied","sorry"]
			expected.append_array(["makeup","street","message","age"] if n==0 else ["dream","sent","fresh","repeat" if yes else "missed","seen","after"])
			var shown:=["sister","what","wish","kiss","lipstick","stopped","aboard"]
			var hidden:=["voice","oh","nearby","rubber","laugh","go","search"]
			expected.append_array(shown if turned else hidden)
			for id in expected:check(id in log[n],"missing "+id+" night "+str(n))
			for id in (hidden if turned else shown):check(id not in log[n],"wrong branch "+id)
		r.checkpoint=Run.ABOARD
		r.retry()
		check(r.thoughts.again and r.thoughts.watched_pair!=yes and r.gaze_side!=yes and r.memory.answered!=yes,"retry on train")
		r.checkpoint=7300
		r.retry()
		check(r.thoughts.last_pair==yes and not r.thoughts.watched_pair and not r.gaze_side and r.thoughts.question=="","retry before pair")
		r.title()
		check(not r.thoughts.again and not r.thoughts.last_pair,"title reset")
	var quick:=Run.new()
	quick.begin(8350)
	for i in 290:quick.tick(1./60.,i>=26 and i<31)
	check(not quick.thoughts.watched_pair and quick.x>8715,"a short press can be taken back")
	print("Two orderings, door silence, retries and brief press checked")
	quit(int(failed))
