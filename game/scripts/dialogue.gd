extends RefCounted
## The story clock owns each line. No timers or input handlers survive retry.
const Run = preload("res://scripts/journey.gd")
const WORDS := {
	"red":"今、乗ってったよね。",
	"red_again":"今度は、降りるとこも見せてよ。",
	"recognise":"……前に会ったっけ。",
	"avert":"目、そらすんだ。",
	"wet":"……そこ、濡れるよ。",
	"loafers":"あれ、私のじゃん。",
	"portrait":"……そっちの方が、いい顔。",
	"audience":"映画、終わってないよ。",
	"audience_key":"……これ、私のでしょ。",
	"expecting":"この人なら、すぐ返してくれるのに。",
	"second_thought":"「……だめ？」",
	"angle":"撮るなら、こっちからにして。",
	"fringe":"……私より似合ってる。",
	"in_step":"……律儀に止まるんだ。",
	"eleven_clock":"まだ、十一時？",
	"eleven_again":"……ずっと、十一時。",
	"window":"……そんなに似合ってる？",
	"window_again":"……前より、増えてる。",
	"red_home":"……赤、似合うね。",
	"heels":"……私の靴の音だ。",
	"pose_again":"……もう一枚だけ。",
	"pose":"これ、さっきよりよく撮れてる。",
	"suit_fit":"あれ、ちょっときついんだよね。",
	"soonish":"今度はいつ出かけられるかな？",
	"leaving":"「んじゃ、帰るわ」",
	"bye":"「もう帰っちゃうの？」",
	"reply_yet":"「返事は？」",
	"read":"「既読。もう四時間」",
	"send_again":"「もう一回送れば？」",
	"lose_face":"「やだ。負けた気する」",
	"meal":"「ご飯の人は？」",
	"weeks":"「三週間返してない」",
	"decline":"「ひっど」",
	"invite":"「断ったら、もう誘ってくれないじゃん」",
	"cute":"「せっかく今日、可愛いのに」",
	"today":"「今日？」",
	"always":"「今日も」",
	"wave":"「よろしい。またね」",
	"textme":"「着いたら連絡してね」",
	"makeup":"化粧に二時間かけてさ。",
	"waste":"まだ、可愛いって二回しか言われてない。",
	"wrong":"……そっちか。",
	"already":"「それ、さっきも言わなかった？」",
	"sent":"あれ。着いたって送ったよね。",
	"fresh":"……口紅、まだつけたばっかりだ。",
	"knew":"……はいはい。",
	"short":"もうちょっと短いのにすればよかった。",
	"shorter":"やっぱり、もうちょっと短くてもよかったな。",
	"hello":"「ねえ、お姉さん。ひとり？」",
	"what":"「えっ！？　女装？」",
	"oh":"「……あ、どうも」",
	"loud":"声でかいって。",
	"safe":"……一回で諦めるんだ。",
	"left":"そっちから声かけてきたんじゃん。",
	"predicted":"……知ってた。",
	"handy":"……ちょうどいいや。",
	"same":"……ここで返すんだ、私。",
	"kind":"ほら、まだ誘ってくれる。",
	"want":"せっかく、こんな格好してるんだし。",
	"sailor":"これ着てくると、ウケいいんだよね。",
	"close_call":"いや、いきなりは無理。",
	"public":"あの男、結構タイプ。",
	"still_here":"まだ、あそこにいる。",
	"which_face":"そういえば、顔見てなかったな。",
	"together":"私の方がきれいじゃない？",
	"wish":"……いいな。",
	"unwanted":"……私のこと、見たよね？",
	"staring":"……こっち見てる。",
	"nearby":"よくやるわ。",
	"done":"……私も人のこと言えないけど。",
	"expensive":"……持ってきてるけど。",
	"follower":"声くらいかければいいのに。",
	"coming":"……来た。",
	"wide":"……化粧、直しとこ。",
	"tight":"ウエスト、きっつ。",
	"shoes":"この靴、捨てたはずなのに。",
	"easier":"……そんなに会いたい？",
	"age":"どこにいるんだろ。",
	"come_here":"……そっちから来いよ。",
	"seen":"あの映画、どこまで観たっけ。",
	"after":"席を立ったあと、何が映ったんだろう。",
	"sure":"でしょうね。",
	"movie":"……私だ。",
	"long_time":"「久しぶりだね」",
	"really":"「そうだっけ？」",
	"glad":"「今日も可愛いね」",
	"thanks":"「今度は私が出すね」",
	"praise":"この人、いつも褒めてくれる。",
	"treat":"ご飯も奢ってくれる。",
	"sometimes":"だから、たまに会いたくなる。",
	"rest":"……まあ、そうなるよね。",
	"always_say":"「じゃ、また会えるね」",
	"me_too":"……そう言うと、喜ぶんだよね。",
	"water":"「シャワー浴びるね」",
	"trouble":"……でもなあ。",
	"wait_guest":"いなくなってくれないかなぁ。",
	"belong":"最初の頃、毎週来てたな。",
	"bag":"さすがに、この格好じゃ帰れないか。",
	"hundred":"初めて可愛いって言われたとき、",
	"pretty":"それだけで嬉しかったのにな。",
	"forgotten":"……どんな顔だっけ。",
	"annoyed":"次はないよ。",
	"back":"ただいま。",
	"twin":"……あんたも、また来たんだ。",
	"closer":"……私って、あんな感じなんだ。",
	"test":"……知ってる人じゃないよね。",
	"found":"あ、いた。",
	"polite":"……律儀。",
	"go":"向こうも分かんないでしょ。",
	"feet":"足、痛っ。この靴、もう捨てよ。",
	"last_train":"終電、間に合うもんだね。",
	"forget":"……もういいや。",
	"train":"……あと一駅。",
	"beard":"今日の写真、結構いいじゃん。",
	"line":"あれ。この写真、撮ったっけ。",
	"answer":"返事ぐらいしてよ。",
	"busy":"開くと、返さなきゃだし。",
	"persistent":"……また見てる。",
	"later":"……まだ開けてない。",
	"announcement":"「終点です。」",
	"nap":"……寝てた？",
	"where":"……どこ、ここ。",
	"overslept":"やっば。寝過ごした。",
	"late_clock":"……二時間も寝てた？",
	"awake":"……まだ起きててくれたんだ。",
	"worry":"心配させちゃうし。",
	"lied":"……着いたってことにしとこ。",
	"call_taxi":"タクシー、呼ぼ。",
	"no_service":"……マジか。",
	"main_road":"大通り、出よ。",
	"echo":"「もう帰っちゃうの？」",
	"tomorrow":"……明日返そ。",
	"dream":"「あんた、うなされてたけど、夢でも見てたの？」",
	"drink":"「飲みすぎよ」",
	"hour":"「……何時？」",
	"eleven":"「もう十一時過ぎ」",
	"yet":"「……まだ？」",
	"what_is":"「何が？」",
	"nothing":"「なんでもない」",
	"hungry":"そういえば、お腹すいたな。",
	"outfit":"「その格好なら、どこでも連れてけるね」",
	"dining":"……じゃあ、もっといい店にしてくれればいいのに。",
	"cheap":"「一番安い部屋でいいかな？」",
	"silence":"……。",
	"lost_item":"「ん？　なんか忘れた？」",
	"vacant":"「ほら、部屋空いてるよ。」",
	"seen_here":"「……ここ、人に見られるからさ。」",
	"hurry":"「ねえ、早く行こうよ。」",
	"ready":"……やる気満々じゃん。",
	"promised":"何もしないって言ってたくせに。",
	"paid":"ご飯、奢ってもらったしな。",
	"cute_today":"今日の私も、可愛かったよね？",
	"who":"……誰？"
}
const CHOICES := {
	"street":[
		"どんな男？",
		"聞こえないふり。"
	],
	"repeat":[
		"また驚くかな。",
		"今度はやめとこ。"
	],
	"missed":[
		"今度は見てみようかな。",
		"やっぱりいいや。"
	],
	"pair":[
		"もうちょっと見たい。",
		"邪魔しちゃ悪い。"
	],
	"again_platform":[
		"今度はこっちから。",
		"今日はいいや。"
	],
	"platform":[
		"確かめる。",
		"気づかないふり。"
	],
	"doubt":[
		"誰？",
		"見たくない。"
	]
}
const HINTS := {
	"bench":["袖に、指がかかった","携帯の光が消えたら長押し。手が空を切るまで待つ。"],
	"gaze":["背中に、息がかかる","足音が迫ったら長押し。相手がひるむまで振り向く。"],
	"late":["通せんぼ","空いている個室の前で、画面を長押し。"],
	"early":["まだ、そこにいた","足元を見て。男が通り過ぎてから指を離す。"],
	"row":["もう、席を立てない","囲まれる前に指を離して、席を立つ。"],
	"room":["水音が止んだ","ベッドから男が消えている間に、指を離す。"],
	"glass":["向こうから、出てきた","鏡の中の自分と目が合ったら、指を離して歩き出す。"],
	"cab":["YELLOW CAB","乗り場では、何も押さずに歩き続ける。"],
	"hands":["振り向いてしまった","もう、振り向かない。何も押さずに走り抜ける。"]
}

# Only audible dialogue has a speaker. The same sentence over the dark
# belongs to the space behind her, not to the friend in the opening still.
const FRIEND:=Run.Thoughts.FRIEND
const CALLER:=["hello","what","oh"]
const DATE:=["long_time","glad","always_say","outfit","cheap","second_thought","lost_item","vacant","seen_here","hurry"]
static func speaker(id:String)->String:
	if id=="announcement":return "車内放送"
	if id in FRIEND:return "友人"
	if id in CALLER:return "通りの男"
	if id in DATE:return Run.Phone.DINNER_NAME
	if id=="echo":return "背後の声"
	if id!="" and WORDS[id].begins_with("「"):return "私"
	return ""

static func guide(r:Run)->String:
	if r.mode!=Run.Mode.WALK: return ""
	match r.action:
		Run.Action.STOOL:
			if not r.thoughts.again and not r.thoughts.checked and r.age+Run.Thoughts.OPENING>=Run.Thoughts.READ_AT:
				return "タップでスマホを見る"
		Run.Action.DINNER:
			if not r.thoughts.hidden and r.age>=Run.Thoughts.LIT:return "タップで画面を消す"
		Run.Action.TERMINUS:return r.terminal.prompt(r.pressed)
		Run.Action.RIDE:
			if r.glance_age<0. and r.age>=.33 and r.age<5.52:return "タップで窓を見る"
		Run.Action.SEAT:
			if r.age<1.95 and r.out_time<0 and r.seat_release<0:return "指を離して席を立つ"
		Run.Action.BYE:
			if r.wave_age<0:
				return "長押しで立ち止まり、振り向く"
			if r.out_time<0: return "離すと、また歩き出す"
		Run.Action.FREE:
			if r.lobby.choice>=.63 and r.lobby.choice<Run.Lobby.LEAVE and not r.lobby.consent:
				return "タップでうなずく"
			var sight:=r.glances.prompt(r)
			if sight!="":return sight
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
