extends Node
## All clips are edits of Sound foley. Keep independent bus-free players so
## Web Audio sampling and the native mixer have the same cues.
const GAIN := {
	"heel":-9,"heel2":-9,"loafer":-12,"loafer2":-12,"heavy":-10,"heavy2":-10,
	"cloth":-6,"creak":-7,"key":-6,"scrape":-6,"chain":-7,"bang":-10,
	"close":-9,"bell":-11,"pulse":-14,"buzz":-5,"sting":-6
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
	for file in ["hall","park","reel","dawn"]:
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
	if id in ["heel","loafer","heavy"]:
		alternates[id] = not alternates.get(id,false)
		if alternates[id]: id += "2"
	var source := players[n]
	n=(n+1)%players.size()
	source.position=Vector2(640+clampf(dx,-530,530),360)
	source.stream=samples[id]
	source.volume_db=GAIN[id]+db
	source.pitch_scale=rate
	source.play()

func tick(run,dt: float):
	if muted: return
	if run.mode==run.Mode.TITLE:
		for p in loops.values():
			if p.playing: p.stop()
			p.volume_db=-75
		return
	var x: float=run.x
	var open_air := smoothstep(5580,6300,x)*(1.0-smoothstep(11520,12575,x))
	var cinema := smoothstep(11520,12575,x)*(1.0-smoothstep(17100,17860,x))
	var dawn := smoothstep(28540,30040,x)
	var room := clampf(1.0-open_air-cinema-dawn,0,1)
	var goals := {"hall":room*.17,"park":open_air*.33,"reel":cinema*.21,"dawn":dawn*.20}
	for name in loops:
		var player:AudioStreamPlayer=loops[name]
		var aim:float=goals[name]*gain
		player.volume_linear=lerpf(player.volume_linear,aim,1.0-exp(-dt*4))
		if aim>0.001 and not player.playing: player.play()
		elif aim<=0.001 and player.volume_linear<0.001 and player.playing: player.stop()
	for cue in run.cue_queue:
		var db:float=cue[2]
		var rate:=1.0
		if cue[0] in ["heel","loafer"]:
			db -= cinema*7.0
			if cue[0]=="loafer": rate=0.80
			rate*=1+.021*sin(run.clock*11.2)
		play(cue[0],cue[1]-x,db,rate)

func pause(quiet: bool):
	for p in players: p.stream_paused=quiet
	for p in loops.values(): p.stream_paused=quiet
	muted=quiet

func flush():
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
