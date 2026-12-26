extends RefCounted
## Progress is independent of the suspended night. Keep the original
## afterimages.cfg format so all previous discoveries remain available.
const Run=preload("journey.gd")
const FILE:="user://chapters.cfg"
const TITLES:=["女装バー「ROSE」","深夜の繁華街","弁天沼公園","公衆トイレ","新宿タイヨー劇場","食事とホテル白鳥苑","すみれの部屋","郊外の駅","終電","宿業台","帰り道","暗闇と扉"]
const QUOTES:=["bye","want","follower","wide","age","sometimes","belong","test","train","where","cute_today","echo"]
const START:=[0.,2540.,6000.,11404.,13830.,Run.DINNER_ENTRY,19918.,22564.,Run.BOARD,Run.HOME,Run.HOME,31660.]
const LOSSES:=["bench","gaze","late","early","row","room","glass","cab","hands"]
const LOSS_CHAPTER:=[2,2,3,3,4,5,6,9,11]
var reached:=0
var keys:=0
var seen:={}
var persist:=false
var previous:=-1

func load_progress(r:Run,enabled:bool):
	persist=enabled
	if persist:
		r.loss.load_history()
		var file:=ConfigFile.new()
		if file.load(FILE)==OK:
			reached=clampi(int(file.get_value("night","chapter",0)),0,TITLES.size()-1)
			keys=int(file.get_value("night","keys",0))
	seen=r.loss.seen
	for i in LOSSES.size():
		if unlocked(i):reached=maxi(reached,LOSS_CHAPTER[i])

func unlocked(i:int)->bool:
	if LOSSES[i]=="hands":return seen.has("short") or seen.has("bob")
	return seen.has(LOSSES[i])

static func chapter(r:Run)->int:
	if r.in_terminal():return 9
	for i in range(START.size()-1,0,-1):
		if r.x>=START[i]:return i
	return 0

func observe(r:Run):
	if r.mode!=Run.Mode.WALK:return
	var index:=chapter(r)
	if previous==index:return
	previous=index
	var old:=keys
	if index>4:
		var bit:=1<<index
		keys=(keys|bit) if r.memory.has_key else (keys & ~bit)
	if reached>=index and old==keys:return
	reached=maxi(reached,index)
	if persist:
		var file:=ConfigFile.new()
		file.set_value("night","chapter",reached)
		file.set_value("night","keys",keys)
		if file.save(FILE)!=OK:persist=false

func bind(r:Run):
	r.loss.seen=seen
	r.loss.persistent=persist
	previous=-1

func start_at(r:Run,i:int):
	r.begin(START[i])
	bind(r)
	if i==5:
		r.start_action(Run.Action.DINNER)
	elif i==8:
		r.start_action(Run.Action.BOARD)
	elif i==9:
		r.start_action(Run.Action.TERMINUS)
	elif i==10:
		r.terminal.taxi=7.
		r.triggered["no_service"]=true
	if i>4:
		r.memory.has_key=(keys & (1<<i))!=0
		r.memory.watched=15. if r.memory.has_key else 5.
	observe(r)

# Play through the last approach at the regular physics rate without
# drawing it. The first visible frame is the actual hit, including the
# state of the bench, shower, projection or cab. Never write replay history.
func replay(r:Run,i:int):
	var id:String=LOSSES[i]
	r.begin([7580.,9860.,12832.,12995.,15488.,19055.,22210.,Run.HOME,32190.][i])
	if id=="cab":r.terminal.retry_at_rank(r)
	if id=="hands" and seen.has("short") and not seen.has("bob"):r.no_hairpiece=true
	for step in 1200:
		var press:=false
		match id:
			"early":press=r.age<2.6
			"room":press=r.bath_time<3.
			"glass","row","hands":press=true
			"cab":press=r.terminal.offered()
		r.tick(1./60.,press)
		if r.mode!=Run.Mode.WALK:break
	return r.showing_loss() and r.cause==id
