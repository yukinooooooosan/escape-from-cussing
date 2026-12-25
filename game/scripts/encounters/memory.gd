extends RefCounted
## A few seconds of puppet poses from this play only. Sampled on the physics
## clock, including when a frame is skipped, never from a camera or the screen.
const FPS:=15
const CHANNELS:=[
	"clock","look","eyes","shoulder","waist","walk","brake","heel",
	"hair","skirt","purse","breath","shrug","grip","glance","drive_off","head_speed",
	"catch_breath","settle","check_low","brake_phase"
]

class Take:
	var poses:Array[PackedFloat32Array]=[]
	var next:=0.0
	var pivot:=-1
	func collect(r,stamp:float,turned:bool,wave:=-1.0):
		if stamp+.00001<next and not (turned and pivot<0):return
		if pivot<0 and turned:pivot=poses.size()
		# For an indecisive goodbye retain the lead-in to the last gesture.
		if pivot>=0 and poses.size()-pivot>=FPS*2:return
		next=stamp+1.0/FPS
		var p:=PackedFloat32Array([r.x,wave])
		for name in CHANNELS:p.append(r.motion.get(name))
		poses.append(p)
		if pivot<0 and poses.size()>FPS*5:poses.pop_front()

	func start()->int:
		return maxi(0,pivot-FPS) if pivot>=0 else 0

	func sample(t:float)->PackedFloat32Array:
		return poses[clampi(start()+floori(t*FPS),0,poses.size()-1)]

var goodbye:=Take.new()
var street:=Take.new()
var answered:=false
var watched:=0.0
var has_key:=false
var stolen:=false

func record(r):
	if r.action==r.Action.BYE:
		goodbye.collect(r,r.age,r.wave_age>=0,r.wave_age)
	elif r.hawk_age>=0 and r.hawk_age<4.85 and r.x<4050:
		answered=r.hawk_response==1
		street.collect(r,r.hawk_age,answered)

func restore(earlier,checkpoint:float):
	# Rewind only what can be played again from this checkpoint.
	if checkpoint>=2120:goodbye=earlier.goodbye
	if checkpoint>=6000:
		street=earlier.street
		answered=earlier.answered
	if checkpoint>=17600:
		watched=earlier.watched
		has_key=earlier.has_key
	if checkpoint>=31660:stolen=earlier.stolen
