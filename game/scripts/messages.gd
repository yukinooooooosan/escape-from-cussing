extends RefCounted
## Only incoming messages become bubbles. Reopening the phone shows
## a quiet read receipt even when the last reply is hours old.
const DINNER_NAME:="ご飯の人"
const RECEIPTS:={"read":"既読","check":"既読"}
const STAMPS:={"thank":"未読"}
const TEXT:={
	"invite":"今日、会えたりします？",
	"old":"またご飯、行きませんか？",
	"work":"いえいえ、／お忙しいのにすみません",
	"clothes":"今日、どんな格好ですか？",
	"suit":"前に着てた紺のスーツ、／似合ってましたよね",
	"cinema":"いつもの映画館にいます",
	"eta":"あとどのくらいですか？",
	"see":"見えてますよ",
	"front":"もう少し前です",
	"there":"そこです",
	"dinner":"いつものとこで、ご飯どうですか？",
	"yesterday":"初めて会った気がしませんでした",
	"offend":"また会えませんか？",
	"thank":"今日は会えて嬉しかったです",
	"home_safe":"無事に帰れた？",
	"week":"よかった！　また来週ね",
	"still":"まだ、いますか？",
	"busy":"最近、会えなくて寂しいです",
	"meet":"また会いたいです",
	"uniform":"セーラー服、可愛かったよね",
	"office":"紺のスーツも似合ってたよ",
	"now_wear":"やっぱり今の格好が一番好きかな",
	"call_out":"あのとき、声かければよかった？",
	"saw_me":"私のこと、見たよね？",
	"met":"目、合ったね",
	"knew":"気づいてるよね",
	"cute":"今日も可愛いね",
	"where_now":"今どこですか？"
}
# Lifetime in seconds (zero waits until the reply). Then bubble IDs, separated by arrival offsets.
const PAGES:={
	"read":[6.1],
	"check":[2.55],
	"invite":[3.26,"invite"],
	"reply":[3.16,"old"],
	"work":[2.54,"work"],
	"wear":[3.1,"clothes"],
	"suit":[3.62,"suit"],
	"where":[3.1,"cinema"],
	"eta":[2.61,"eta"],
	"meeting":[2.12,"see"],
	"chair":[2.77,"front",1.51,"there"],
	"dinner":[2.83,"dinner"],
	"yesterday":[2.76,"yesterday"],
	"sorry":[2.65,"offend"],
	"unread":[2.65,"thank"],
	"home_safe":[0.,"home_safe"],
	"week":[3.38,"week"],
	"outfits":[5.72,"uniform",1.68,"office",3.33,"now_wear"],
	"remember":[3.35,"call_out",1.46,"saw_me"],
	"met":[2.1,"met"],
	"knew":[2.1,"knew"],
	"crowd":[4.48,"cute",.94,"meet",1.91,"where_now",2.93,"still"]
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
	if age==0. and (page!="outfits" or index==0) and not history and page not in RECEIPTS:
		r.cue("pulse",r.x,-11.)
	elapsed+=dt
	age+=dt
	if data[0]>0. and elapsed>=data[0]:page=""
