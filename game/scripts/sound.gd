extends Node
## Sound foley and a short synthesized selector beep. Keep independent bus-free players so
## Web Audio sampling and the native mixer have the same cues.
const GAIN := {
	"tread":-7,"pond":-7,"silver":-9,"wax":-7,
	"ice":-9,"heel":-9,"heel2":-9,"loafer":-12,"loafer2":-12,"heavy":-10,"heavy2":-10,
	"cloth":-6,"creak":-7,"key":-6,"scrape":-6,"chain":-7,"bang":-10,
	"panel":-9,"close":-9,"bell":-11,"pulse":-14,"buzz":-5,"sting":-6,
	"taxi":-12,"latch":-5,"chair":-9,"chair_up":-5,"pass":-10,
	"knock":-9,"softstep":-7,"softstep2":-10,"exhale":-2,"nextdoor":-8
}
var samples := {}
var loops := {}
var alternates := {}
var players: Array[AudioStreamPlayer2D] = []
var started := false
var n := 0
var gain := 1.0
var muted := false

func _ready() -> void:
	for file in GAIN: samples[file] = load("res://audio/"+file+".wav")
	for file in ["pub","night","park","hall","reel","runningwater","platform","inside"]:
		var p := AudioStreamPlayer.new()
		p.stream=load("res://audio/"+file+".ogg")
		p.volume_db = -75
		add_child(p)
		loops[file] = p
	for i in 14:
		var p := AudioStreamPlayer2D.new()
		p.max_distance = 1750.0
		p.panning_strength = 1.15
		add_child(p)
		players.append(p)

func play(id: String, dx := 0.0, db := 0.0, rate := 1.0) -> void:
	if muted: return
	if id in ["heel","loafer","heavy","softstep"]:
		alternates[id] = not alternates.get(id,false)
		if alternates[id]: id += "2"
	var source := players[n]
	n=(n+1)%players.size()
	source.position=Vector2(640+clampf(dx,-530,530),360)
	if id=="heel_tail":id="heel"
	source.stream=samples[id]
	source.volume_db=GAIN[id]+db
	source.pitch_scale=rate
	source.play()

func band(x:float,a:float,b:float,c:float,d:float)->float:
	return smoothstep(a,b,x)*(1-smoothstep(c,d,x))

func tick(run,dt: float):
	if muted: return
	if run.mode==run.Mode.TITLE:
		for p in loops.values():
			if p.playing: p.stop()
			p.volume_db=-75
		return
	var x: float=run.x
	var cinema:=band(x,13005,13930,run.DINNER_ENTRY,run.Lobby.START)
	var bath:float=0
	if run.action==run.Action.BATH:
		bath=smoothstep(.17,1.35,run.bath_time)*(1-smoothstep(0,.76,run.out_time))
		# When the room empties the water seems to recede behind a wall.
		bath*=1.0-.78*band(run.bed_clock(),run.Marks.BED_EMPTY-.09,run.Marks.BED_EMPTY+.20,run.Marks.BED_RETURN-1.1,run.Marks.BED_RETURN)
	var goals_pub:=0.0
	if run.action==run.Action.DINNER:
		var dinner:=band(run.age,.0,.65,run.dinner_duration()-.91,run.dinner_duration())
		goals_pub=.34*dinner
		cinema*=1.-dinner
	var projector:=cinema*.27
	loops.reel.pitch_scale=1.
	if run.action==run.Action.SEAT:
		var caught:=band(run.age,.94,1.35,3.14,4.74)
		var stop:=smoothstep(16.48,run.LIMIT,run.age)
		projector*=1.0-.74*stop
		loops.reel.pitch_scale=1.-.34*stop+.051*stop*sin(21.*run.age)
		if run.memory.has_key:projector*=1.-smoothstep(.0,.34,run.out_time)
		goals_pub=caught*.31
	if run.left_seat>=0:
		projector*=1-.92*run.audience_stare()*(1-smoothstep(.97,2.18,run.left_seat))
	if run.action==run.Action.CHASE:
		if not run.memory.has_key:goals_pub+=.48*smoothstep(21.46,22.2,run.age)
	# Hear the tiled room while the shoes are still visible outside.
	var room_x:=x
	if run.entering_park_wc():room_x=lerpf(x,run.BASINS,smoothstep(.12,1.62,run.age))
	var outside:=smoothstep(1910,2500,x)
	var muffled:=smoothstep(.7,1.58,run.age) if run.action==run.Action.BAR_EXIT else float(not run.in_bar())
	var goals:={
		"pub":goals_pub+.44*(1.-.92*muffled)*(1.-outside),
		"night":(.046*muffled+.164*outside)*(1.-smoothstep(5340.,6240.,x)),
		"park":.35*band(room_x,5430,6150,11620,12380)+.11*band(x,28500,29000,29650,30960),
		"hall":.16*muffled*(1.-outside)+.29*band(room_x,11710,12380,13150,14100)+.18*band(x,16960,17950,22120,22890),
		"reel":projector,
		"runningwater":bath*.62,
		"platform":.29*band(x,22200,22930,24650,25530)+.20*band(x,27172,27860,28400,29490),
		"inside":.31*band(x,24420,25503,27165,27958)
	}
	if x>26400 and x<27600:goals.inside*=1-.67*band(x,26430,26656,27075,27385)
	if run.action==run.Action.DOZE:
		goals.inside=.19*(1.-smoothstep(.2,3.69,run.age))
		goals.platform=.13*smoothstep(6.71,8.62,run.age)
	if run.in_terminal():
		var hall:=band(run.terminal.d,1400.,1850.,3490.,4130.)
		goals.platform=.21*(1.-hall*.78)*(1.-smoothstep(3800.,5050.,run.terminal.d))
		goals.hall=.14*hall
		goals.park=.11*smoothstep(3870.,5080.,run.terminal.d)
	if x>21200 and x<22700:
		var m=run.mirror
		goals.platform*=m.door()
		goals.hall*=1-.68*m.pressure()
	if run.showing_loss() or run.mode==run.Mode.LOST:
		var seq=run.loss
		if seq.kind=="cab":
			# Clear all tails on the very frame the last patch turns yellow.
			if seq.time>=seq.CAB_SILENCE and seq.time-dt<seq.CAB_SILENCE:flush()
			for name in goals:goals[name]*=1.-smoothstep(1.,3.06,seq.time)
		if seq.kind=="hands":
			if seq.time>=seq.DOOR and seq.time-dt<seq.DOOR:flush()
			for name in goals:goals[name]=0.
		elif seq.time>=1.:
			if seq.kind=="room":goals.runningwater=1.-.86*smoothstep(3.2,3.59,seq.time)
			if seq.kind=="glass":goals.platform=0.
		if seq.kind!="cab":
			for name in goals:goals[name]*=.23
		if run.cause=="row":
			goals.reel=.09*band(seq.time,1.03,1.63,3.52,4.67)
			if seq.time<1.:loops.reel.volume_db=-75
		if run.cause=="room" and seq.time<1.:goals.runningwater=0
		if run.cause=="glass" and seq.time<1.:goals.platform=.17*run.lunge()
	for name in loops:
		var player:AudioStreamPlayer=loops[name]
		var aim:float=goals[name]*gain
		player.volume_linear=lerpf(player.volume_linear,aim,1.0-exp(-dt*4))
		if aim>0.001 and not player.playing: player.play()
		elif aim<=0.001 and player.volume_linear<0.001 and player.playing: player.stop()
	for cue in run.cue_queue:
		var db:float=cue[2]
		var rate:=.77 if cue[0]=="heel_tail" else 1.
		if cue[0] in ["heel","loafer"]:
			db -= cinema*7.0
			if x>=run.T.LANDING and x<run.T.BOTTOM:rate*=1.07
			if cue[0]=="loafer": rate=.77 if run.dress!=run.WEAR_ROBE else 1.05
			db-=smoothstep(29870,31400,x)*(1-smoothstep(32250,32550,x))*14.0
			rate*=1+.021*sin(run.clock*11.2)
		play(cue[0],cue[1]-x,db,cue[3] if cue.size()>3 else rate)

func pause(quiet: bool):
	for p in players: p.stream_paused=quiet
	for p in loops.values(): p.stream_paused=quiet
	muted=quiet

func flush():
	for p in loops.values():
		p.stop()
		p.volume_db=-75
	for p in players: p.stop()

func shutdown() -> void:
	muted=true
	flush()
	for p in players: p.stream=null
	for p in loops.values():
		p.stop()
		p.stream=null
	loops.clear()

func _exit_tree() -> void:
	shutdown()
