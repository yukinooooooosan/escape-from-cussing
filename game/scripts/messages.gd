extends RefCounted
## Only incoming messages become bubbles. Reopening the phone shows
## a quiet read receipt even when the last reply is hours old.
const RECEIPTS:={"read":"既読　19:08","check":"既読　19:08","online":"オンライン　　既読　19:08"}
const STAMPS:={"old":"二週間前","thank":"未読"}
const TEXT:={
	"invite":"今日も出てますか？",
	"old":"また誘ってもいいですか？",
	"work":"いえいえ、／お忙しいのにすみません",
	"now":"今から会えませんか？",
	"clothes":"今日、どんな格好ですか？",
	"suit":"前に着てた紺のスーツ、／似合ってましたよね",
	"cinema":"いつもの映画館にいます",
	"eta":"あとどのくらいですか？",
	"see":"見えてますよ",
	"front":"もう少し前です",
	"there":"そこです",
	"leaving":"もう出ちゃうんですか？",
	"dinner":"ご飯、行きませんか？",
	"yesterday":"昨日はありがとうございました",
	"again":"また会いたいです",
	"offend":"何か気に障ることしましたか？",
	"apology":"ごめんなさい",
	"thank":"今日は会えて嬉しかったです",
	"week":"よかった！　また来週ね",
	"still":"まだ、いますか？",
	"busy":"ごめん、／最近ちょっとバタバタしてて",
	"awake":"まだ起きてる？",
	"meet":"会いたいな"
}
# Lifetime in seconds. Then bubble IDs, separated by arrival offsets.
const PAGES:={
	"read":[6.1],
	"check":[2.55],
	"online":[2.22],
	"invite":[3.26,"invite"],
	"reply":[3.16,"old"],
	"work":[2.54,"work"],
	"date":[2.85,"now"],
	"wear":[3.1,"clothes"],
	"suit":[3.62,"suit"],
	"where":[3.1,"cinema"],
	"eta":[2.61,"eta"],
	"meeting":[2.12,"see"],
	"chair":[2.77,"front",1.51,"there"],
	"exit":[2.53,"leaving"],
	"dinner":[2.83,"dinner"],
	"yesterday":[3.92,"yesterday",1.88,"again"],
	"sorry":[2.78,"offend",1.42,"apology"],
	"unread":[2.65,"thank"],
	"week":[2.86,"week"],
	"unknown":[2.94,"still"],
	"late":[9.0,"busy",2.67,"awake",4.18,"meet"]
}
var page:=""
var elapsed:=0.
var age:=0.
var index:=0
var history:=false

func show(id:String,old:=false):
	page=id
	history=old
	elapsed=0.
	age=0.
	index=0

func tick(r,dt:float):
	if page=="":return
	var data:Array=PAGES[page]
	var next:=2+2*index
	if next<data.size() and elapsed>=data[next]:
		index+=1
		age=0.
	if age==0. and not history and page not in RECEIPTS:
		r.cue("pulse",r.x,-11.)
	elapsed+=dt
	age+=dt
	if elapsed>=data[0]:page=""
