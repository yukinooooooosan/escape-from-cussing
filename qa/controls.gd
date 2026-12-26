extends RefCounted
## Black-box inputs are also reconstructed from this policy for Web QA.
## Never used by the game.
const Run=preload("res://scripts/journey.gd")
const A=Run.Action

static func hold(r:Run,watch:=8.8,delay:=.35,omit:="",divert:=true)->bool:
	if r.mode!=Run.Mode.WALK or r.require_up: return false
	match r.action:
		A.BYE: return r.age>=1.07 and r.wave_age<1.52
		A.STALL: return r.out_time<0 and r.age<(2.6 if omit=="early" else Run.STALL_SAFE+delay)
		A.SEAT: return r.out_time<0 and (omit=="row" or r.age<watch)
		A.BATH: return r.out_time<0 and r.bath_time<(3.02 if omit=="room" else Run.Marks.BED_EMPTY+delay)
		A.CHASE: return omit=="hands" and r.age>8.46
		A.FREE:
			if divert and r.hawk_age>=.73 and r.hawk_age<1.98: return true
			var b:=r.beat("bench")
			if b.t>=delay and b.t<1.18 and omit!="bench": return true
			b=r.beat("gaze")
			if b.t>=delay and b.t<delay+1.39 and omit!="gaze": return true
			if omit!="late" and r.x>=Run.STALL-98+delay*72 and not r.handoff: return true
			if r.waiting() and r.age>=.72: return true
			if divert and r.x>21250 and r.x<21400 and not r.saw_face: return true
			if r.x>22235 and r.x<Run.Mirror.EDGE and not r.mirror.passed:
				return omit=="glass" or r.mirror.contact<.48+delay
			if divert and r.x>23070 and r.x<23280 and not r.gaze_side: return true
	return false
