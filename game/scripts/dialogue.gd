extends RefCounted
## The story clock owns each line. No timers or input handlers survive retry.
const Run = preload("res://scripts/journey.gd")
const WORDS := {
	"dream":"「あんた、うなされてたけど、夢でも見てたの？」",
	"drink":"「飲みすぎよ」",
	"leaving":"「じゃ、そろそろ帰るね」",
	"bye":"「もう帰っちゃうの？」",
	"wave":"「またね」",
	"hello":"「ねえ、お姉さん。ひとり？」",
	"what":"「えっ！？　女装？」",
	"oh":"「……あ、どうも」",
	"watch":"目が、合った。",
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
	"loop":"……また、この鏡。",
	"call":"後ろで、ガラスを叩く音。",
	"closer":"私、動いてないのに。",
	"train":"……あと一駅。",
	"echo":"「もう帰っちゃうの？」"
}
const HINTS := {
	"bench":["袖に、指がかかった","携帯の光が消えたら長押し。手が空を切るまで待つ。"],
	"gaze":["背中に、息がかかる","足音が迫ったら長押し。相手がひるむまで振り向く。"],
	"late":["通せんぼ","空いている個室の前で、画面を長押し。"],
	"early":["まだ、そこにいた","足元を見て。男が通り過ぎてから指を離す。"],
	"row":["もう、席を立てない","囲まれる前に指を離して、席を立つ。"],
	"room":["水音が止んだ","ベッドから男が消えている間に、指を離す。"],
	"glass":["向こうから、出てきた","鏡の中の自分と目が合ったら、指を離して歩き出す。"],
	"hands":["振り向いてしまった","もう、振り向かない。何も押さずに走り抜ける。"]
}

static func guide(r:Run)->String:
	if r.mode!=Run.Mode.WALK: return ""
	match r.action:
		Run.Action.BYE:
			if r.wave_age<0:
				return "長押しで立ち止まり、振り向く"
			if r.out_time<0: return "離すと、また歩き出す"
		Run.Action.FREE:
			if r.mirror.waiting():return r.mirror.prompt(r)
			for rule in r.slots.park.values():
				var tip:String=rule.prompt(r)
				if tip!="": return tip
	for rule in r.slots.holds.values():
		var tip:String=rule.prompt(r)
		if tip!="":return tip
	return ""

static func line(r:Run)->String:
	if r.mode not in [Run.Mode.WALK,Run.Mode.DREAM] or r.speech=="": return ""
	return WORDS[r.speech]
