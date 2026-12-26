extends "gallery.gd"
## Inspect the door knob, sliding screens and both trips across each sill.
func test():
	if output=="": output=ProjectSettings.globalize_path("res://../outputs/thresholds")
	DirAccess.make_dir_recursive_absolute(output)
	tab=FileAccess.open(output+"/frames.tsv",FileAccess.WRITE)
	root.add_child(game)
	game.set_physics_process(false)
	game.set_process(false)
	game.sound.muted=true
	if not args.has("--inside"):
		r.begin(1480)
		for n in 676:
			tick(Controls.hold(r))
			if n%4==0:await snap("door_%04d"%n)
	if not args.has("--door"):
		for start in [Run.BATH-70,Run.STALL-138]:
			var bath:bool=start>Run.STALL
			if not bath and args.has("--shower"):continue
			r.begin(start)
			var at:float=Run.BATH if bath else Run.STALL-72
			var triggered:=false
			var released:=false
			var name:="bath" if bath else "stall"
			for n in 660:
				if r.x>=at:triggered=true
				if r.age>(Run.Marks.BED_EMPTY+.46 if bath else 4.08):released=true
				tick(triggered and not released)
				var frame:=roundi(r.age*60)
				if triggered and r.action==Run.Action.FREE:
					await snap(name+"_done")
					break
				if not triggered:continue
				if frame<85 and frame%3==0 or frame in [141,218,281] or released and frame%3==0:
					await snap(name+"_%03d"%frame)
	tab.close()
	game.sound.shutdown()
	print("Thresholds ",frames)
	quit(0)
