extends RefCounted
## Bind scripts by role. Pass overrides when constructing a Run for rehearsal.
enum Action {FREE, STOOL, BYE, STALL, SEAT, BATH, VANITY, BOARD, ARRIVE, CHASE, ENTRY, BAR_EXIT, DINNER, RIDE, DOZE, TERMINUS}
const DEFAULTS={
	"bench":preload("bench.gd"),
	"gaze":preload("gaze.gd"),
	"footfalls":preload("footfalls.gd"),
	"mirror":preload("mirror.gd"),
	"stall":preload("stall.gd"),
	"seat":preload("seat.gd"),
	"bath":preload("bath.gd"),
}
var mirror:Script
var footfalls:Script
var holds:Dictionary={}
var park:Dictionary={}

func _init(replacements:Dictionary):
	for role in replacements:assert(DEFAULTS.has(role),"Unknown role "+str(role))
	for role in DEFAULTS:
		var script=replacements.get(role,DEFAULTS[role])
		if role=="footfalls":
			footfalls=script
			continue
		if role=="mirror":
			mirror=script
			continue
		var rule=script.new()
		if role in ["bench","gaze"]:
			park[role]=rule
		else:
			rule.action=Action[role.to_upper()]
			holds[rule.action]=rule

func try_enter(r,dt:float):
	for rule in holds.values():
		if rule.accepts(r):
			r.start_action(rule.action,dt)
			rule.entered(r)
			return
