extends "input.gd"
## The touch which failed an encounter must never dismiss the shot. A
## repeated loss can be skipped, but only a second gesture confirms retry.
func test():
	root.add_child(g)
	g.set_physics_process(false)
	g.set_process(false)
	g.sound.muted=true
	var cases:Dictionary=preload("after_shots.gd").CASES
	var pilot=preload("controls.gd")
	for id:String in cases:
		for attempt in 2:
			r.begin(cases[id])
			var knocks:=0
			var sting:=0
			var muted_cut:=0
			for tick in 4500:
				var hold:bool=pilot.hold(r,8.8,.35,id)
				if id=="short":hold=r.action==Run.Action.CHASE and r.age>=11.63
				if hold!=g.down:touch(0,hold)
				advance(1)
				for fx in r.cue_queue:
					if fx[0]=="knock":knocks+=1
				if r.mode!=Run.Mode.WALK:break
			var label:=id+"/"+str(attempt)
			verify(r.showing_loss() and r.loss.shot_key==("bob" if id=="hands" else id),label+" variant")
			verify(r.loss.repeated==(attempt==1 and id!="wake"),label+" independent history")
			if id=="wake":verify(knocks==2 and r.loss.short_hair,label+" two knocks and missing wig")
			advance(36)
			if g.down:touch(0,false)
			verify(r.showing_loss(),label+" release old contact")
			var t:=r.loss.time
			g.interrupt()
			advance(66)
			verify(r.loss.time==t,label+" no progress while suspended")
			touch(0,true)
			touch(0,false)
			verify(not g.suspended and r.showing_loss(),label+" resume does not skip")
			touch(0,true)
			touch(0,false,true)
			verify(r.showing_loss(),label+" cancelled tap")
			touch(0,true)
			touch(0,false)
			if attempt==1 and id!="wake":
				verify(r.mode==Run.Mode.LOST and r.retries==0,label+" skip only")
			else:
				verify(r.showing_loss(),label+" first tap ignored")
				touch(0,true)
				for tick in 680:
					advance(1)
					for fx in r.cue_queue:
						if fx[0]=="sting":
							sting+=1
							verify(absf(r.loss.time-74./30.)<.017,label+" fingers")
						if r.loss.time>=r.loss.DOOR and r.loss.time<7.77:muted_cut+=1
					if not r.showing_loss():break
				if id in ["short","hands","wake"]:verify(sting==1 and muted_cut==0,label+" silence at the door")
				if id=="wake":
					verify(r.mode==Run.Mode.DREAM and r.require_up and r.thoughts.again,label+" wake only")
					touch(0,false)
					continue
				touch(0,false)
				verify(r.mode==Run.Mode.LOST,label+" no automatic retry")
			var mark:=r.checkpoint
			touch(0,true)
			touch(0,false)
			verify(r.mode==Run.Mode.WALK and r.x==mark and r.retries==1 and r.loss.kind=="",label+" restart")
	# With the key she can still look back too soon. Before the run it is a bob.
	r.begin(31825.)
	r.memory.has_key=true
	advance(2)
	touch(0,true)
	advance(48)
	verify(r.mode==Run.Mode.HANDS_CUTIN and not r.loss.wake and r.loss.shot_key=="bob","turn before sprint with key")
	touch(0,false)
	g.sound.shutdown()
	print("incident inputs ",checks," failures ",faults)
	quit(int(faults>0))
