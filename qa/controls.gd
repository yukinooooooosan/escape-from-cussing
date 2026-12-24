extends RefCounted
## Used only by replay tests, outside the Godot project. Wait after a cue
## rather than moving the protagonist or setting flags in the simulation.
const Run = preload("res://scripts/journey.gd")
static func hold(run:Run, mirror:=false, delay:=0.35, omit:="") -> bool:
	if mirror and run.x>Run.CHOICE+128: return true
	for b in run.events:
		if b.spent or b.t<0 or b.kind==omit: continue
		if b.kind=="beam": return run.x>b.target-28 and b.t<3.78
		if b.t<delay: continue
		match b.kind:
			"fitting","locker","swing","wc","fingers","gate":
				if not b.resolved: return true
			"bench":
				if b.t<1.12:return true
			"gaze":
				if b.t<delay+.98: return true
			"double":
				if b.t<1.9 or not b.resolved: return true
	return false
