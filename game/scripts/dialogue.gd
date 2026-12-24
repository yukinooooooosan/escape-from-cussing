extends RefCounted
## The story clock owns each line. No timers or input handlers survive retry.
const Run = preload("res://scripts/journey.gd")
const WORDS := {
	"leaving":"「じゃ、そろそろ帰るね」",
	"bye":"「もう帰っちゃうの？」",
	"wave":"「またね」",
	"hello":"「ねえ、お姉さん。ひとり？」",
	"what":"「えっ！？　女装？」",
	"oh":"「……あ、どうも」",
	"follower":"……足音が、ひとつ多い。",
	"backs":"目を、そらした。",
	"stall":"空いてるのは、真ん中だけ。",
	"breath":"息、止めなきゃ。",
	"gone":"……行った。",
	"stand":"ここだけ、席が空いてる。",
	"movie":"あの席から、誰が撮ってたの？",
	"strange":"隣、こんなに近かった？",
	"eyes":"誰も、映画を観てない。",
	"water":"水音がする。",
	"dent":"まだ、沈んでる。",
	"belong":"この鏡、知ってる。",
	"bag":"バッグも、ここに。",
	"train":"……あと一駅。",
	"echo":"「もう帰っちゃうの？」"
}
const HINTS := {
	"bench":["袖に、指がかかった","男が腰を浮かせたら長押し。手が空を切るまで待つ。"],
	"gaze":["背中に、息がかかる","足音が迫ったら長押し。相手がひるむまで振り向く。"],
	"late":["通せんぼ","空いている個室の前で、画面を長押し。"],
	"early":["まだ、そこにいた","足元を見て。男が通り過ぎてから指を離す。"],
	"row":["もう、席を立てない","囲まれる前に指を離して、席を立つ。"],
	"room":["タオルが落ちた","ベッドから男が消えている間に、指を離す。"],
	"hands":["振り向いてしまった","もう、振り向かない。何も押さずに走り抜ける。"]
}

static func guide(r:Run)->String:
	if r.mode!=Run.Mode.WALK: return ""
	match r.action:
		Run.Action.BYE:
			if r.wave_age<0:
				return "画面を長押しして、振り向く"
			if r.out_time<0: return "離すと、また歩き出す"
		Run.Action.STALL:
			if r.out_time>=0: return ""
			if r.age>=Run.STALL_SAFE: return "離して、外へ"
			if r.age<1.55: return "そのまま、隠れる"
		Run.Action.FREE:
			if r.waiting() and r.x==Run.BATH: return "長押しでシャワーを浴びる"
			if r.waiting() and r.x==Run.SEAT: return "長押しで空席に座る"
			if r.x>=Run.STALL_OPEN and r.x<=Run.STALL_END and not r.handoff:
				return "長押しで個室に入る"
			if r.x>Run.STALL_OPEN-256 and r.x<Run.STALL_OPEN and r.motion.press_time>.65:
				return "離して、個室の前まで進む"
			if r.x>Run.BENCH-640 and r.x<Run.BENCH-200:
				var b:=r.beat("bench")
				if b.resolved: return "指を離して、通り抜ける" if r.pressed else ""
				if b.t<0:
					if r.motion.press_time>.65: return "離して、もう少し近づく"
					return "腰が浮いたら、長押しで止まる"
				if r.pressed: return "そのまま、待つ"
			if r.x>9780 and r.x<10580 and not r.beat("gaze").resolved:
				return "後ろの足音に、振り向く"
	return ""

static func line(r:Run)->String:
	if r.mode!=Run.Mode.WALK or r.speech=="": return ""
	return WORDS[r.speech]
