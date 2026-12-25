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
	"backs":"なんで私、背筋伸ばしてんの。",
	"stall":"空いてるのは、真ん中だけ。",
	"breath":"息、止めなきゃ。",
	"gone":"……行った。",
	"stand":"ここだけ空いてる。座って待とう。",
	"movie":"え、これ私。さっきのバーだ。",
	"strange":"いつの間に、隣に……。",
	"eyes":"みんな、私を見てる。",
	"water":"「先にシャワー、浴びてくるね」",
	"dent":"いない。今なら出られる。",
	"belong":"この鏡、知ってる。",
	"bag":"バッグも、ここに。",
	"loop":"……また、この鏡。",
	"call":"後ろで、ガラスを叩く音。",
	"closer":"私、動いてないのに。",
	"train":"……あと一駅。",
	"echo":"「もう帰っちゃうの？」",
	"hour":"「……何時？」",
	"textme":"「着いたら連絡してね」",
	"makeup":"化粧に二時間かけてさ。",
	"waste":"もう落とすの、もったいない。",
	"sent":"あれ。さっき送ったよね。",
	"fresh":"……口紅、まだつけたばっかりだ。",
	"short":"今日、もうちょっと短いのでもよかったな。",
	"loud":"声でかいって。",
	"safe":"よかった。ついてこない。",
	"left":"……もう行っちゃうんだ。",
	"follow":"ちょっとぐらい、ついてきてもいいのに。",
	"want":"今日、誰かと寝たいな。",
	"anyone":"……誰でもいいわけじゃないけど。",
	"phone":"……見てないか。",
	"public":"うわ。こんなとこで。",
	"together":"人が通っても、離れないんだ。",
	"wish":"……いいな。",
	"nearby":"ホテル、すぐそこじゃん。",
	"vacancy":"……空いてるかな。",
	"sister":"「お姉さん」のとこで、ちょっと笑っちゃった。",
	"voice":"さっきの人、声は好きだったな。",
	"message":"「今、映画館に着きました。紺のスーツです」",
	"age":"年齢、五つ引いちゃった。",
	"date":"待ち合わせの人、どの人だろ。",
	"seen":"あの映画、どこまで観たっけ。",
	"after":"席を立ったあと、何が映ったんだろう。",
	"still":"さっきの二人、まだいるかな。",
	"came":"結局、私も来てるし。",
	"kiss":"部屋に入るなり「キスは無理」って。",
	"nothing":"まだ何も言ってなかったのに。",
	"teeth":"歯まで磨いてきた。ばかみたい。",
	"rubber":"私がゴムを出したら、",
	"laugh":"「慣れてんね」って笑われた。",
	"bring":"じゃあ、お前が持ってこいよ。",
	"guest":"ベッドの男、まだ見てる。",
	"wait_guest":"あの人が消えたら、出よう。",
	"lipstick":"口紅、全然落ちてない。",
	"pretty":"今日、けっこう可愛かったのにな。",
	"test":"私が止まったら、あの人も止まるかな。",
	"stopped":"……止まった。",
	"go":"……今のうちに、行こ。",
	"aboard":"あの人も、こっちに乗った？",
	"search":"窓に映ると、つい探しちゃう。",
	"lied":"もう「着いたよ」って送っとこ。",
	"phonehome":"電話してもいいかな。",
	"sorry":"着いたって、嘘つかなきゃよかった。"
}
const CHOICES := {
	"street":["顔、見せてあげる。", "聞こえないふり。"],
	"repeat":["また驚くかな。", "今度はやめとこ。"],
	"missed":["今度は見てみようかな。", "やっぱりいいや。"],
	"pair":["もうちょっと見たい。", "邪魔しちゃ悪い。"],
	"platform":["確かめる。", "気づかないふり。"],
	"film":["もう少し観たい。", "席を立とう。"],
	"doubt":["振り向きたい。", "振り向きたくない。"]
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
