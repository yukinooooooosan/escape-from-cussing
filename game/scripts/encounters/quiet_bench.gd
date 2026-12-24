extends "res://scripts/encounters/bench.gd"
## An ordinary reader. No lunge, warning, or penalty.
func advance(_r,b,_dt:float):
	b.resolved=true
	b.spent=true

func prompt(_r)->String:return ""

func draw_actor(stage,_b):
	stage.reader(BENCH-25,592,268)

