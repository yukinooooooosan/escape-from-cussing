extends "res://scripts/encounters/positions.gd"
## The rule owns its interaction interval. Run owns time, input and animation.
const T=preload("res://scripts/terrain.gd")
var action:int
var start:float
var stop:float
var mandatory:bool
var project:=false
var line:String
var hint:String
var duration:float

func configure(a:float,b:float,block:bool,text:String,guide:String,seconds:=1.81):
	start=a
	stop=b
	mandatory=block
	line=text
	hint=guide
	duration=seconds

func accepts(r)->bool:
	return r.x>=start and r.x<=stop and not r.triggered.has(action)

func waiting(r)->bool:
	return mandatory and r.x==stop and not r.triggered.has(action)

func prompt(r)->String:
	if r.action!=r.Action.FREE:return ""
	# Give the seat and the running water their own beat before
	# naming the control. On a retry there is no need to wait.
	if not waiting(r):return ""
	return hint if r.age>=duration+.26 or r.lessons.has("room" if action==r.Action.BATH else "row") else ""

func approach(r,old:float):
	if mandatory and r.cross_at(old,stop) and not r.triggered.has(action):
		r.x=stop
		r.age=0
		if not line.is_empty() and line!="water":
			r.say(line,duration)
			if line=="stand":r.once("seat_line")

func entered(_r):pass
func missed(_r):pass
func draw_room(_view):pass
func draw_front(_view):pass
