extends "res://scripts/encounters/seat.gd"
## Alternate cut. The same gesture and risks, with no compulsory halt.
func _init():
	project=true
	configure(SEAT-130,SEAT,false,"","長押しで空席に座る")

func prompt(r)->String:
	return hint if r.action==r.Action.FREE and accepts(r) else ""
