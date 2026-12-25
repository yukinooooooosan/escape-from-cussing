extends RefCounted
## Each page belongs to one contact. The second bubble arrives on the
## physics clock, so interrupt, retry and a slow browser see the same exchange.
const CONTACTS:=["例の人","ご飯の人","すみれの友人","通知",""]
# Body, sent by the protagonist, small status beside the bubble.
const TEXT:={
	"out":["今日、出てるよー",true,"既読　19:08"],
	"invite":["今日も出てますか？",false,""],
	"old":["また誘ってもいいですか？",false,"二週間前"],
	"excuse":["ごめんなさい、／最近ちょっとバタバタしてて",true,""],
	"work":["全然大丈夫ですよ。／お仕事お疲れ様です",false,""],
	"now":["今から会えませんか？",false,""],
	"little":["ちょっとだけなら。",true,""],
	"clothes":["今日、どんな格好ですか？",false,""],
	"prefer":["どんなのが好きだっけ？",true,""],
	"suit":["前に着てた紺のスーツ、／似合ってましたよね",false,""],
	"cinema":["いつもの映画館にいます",false,""],
	"wait":["ちょっと待ってて。",true,""],
	"eta":["あとどのくらいですか？",false,""],
	"here":["着きました。紺のスーツです",true,"既読"],
	"see":["見えてますよ",false,""],
	"front":["もう少し前です",false,""],
	"there":["そこです",false,""],
	"leaving":["もう出ちゃうんですか？",false,""],
	"dinner":["ご飯、行きませんか？",false,""],
	"eat":["何食べる？",true,""],
	"yesterday":["昨日はありがとうございました",false,""],
	"again":["また会いたいです",false,""],
	"offend":["何か気に障ることしましたか？",false,""],
	"apology":["ごめんなさい",false,""],
	"mirror":["また会いたいです",true,""],
	"thank":["今日は会えて嬉しかったです",false,"未読"],
	"home":["着いたよー。今日もありがとね",true,""],
	"week":["お疲れー！　また来週ね",false,""],
	"still":["まだ、いますか？",false,""],
	"busy":["ごめん、／最近ちょっとバタバタしてて",false,""],
	"awake":["まだ起きてる？",false,""],
	"meet":["会いたいな",false,""]
}
# Contact, lifetime, first bubble, delay to second bubble, second bubble.
const PAGES:={
	"read":[0,6.1,"out"],
	"check":[0,2.55,"out"],
	"online":[0,2.22,"out"],
	"invite":[1,3.26,"invite"],
	"reply":[1,5.1,"old",1.68,"excuse"],
	"work":[1,2.54,"work"],
	"date":[1,3.81,"now",1.99,"little"],
	"wear":[1,4.47,"clothes",2.13,"prefer"],
	"suit":[1,3.62,"suit"],
	"where":[1,3.85,"cinema",2.06,"wait"],
	"eta":[1,2.61,"eta"],
	"meeting":[1,4.26,"here",2.28,"see"],
	"chair":[1,2.77,"front",1.51,"there"],
	"exit":[1,2.53,"leaving"],
	"dinner":[1,3.52,"dinner",2.02,"eat"],
	"yesterday":[3,3.92,"yesterday",1.88,"again"],
	"sorry":[3,2.78,"offend",1.42,"apology"],
	"mirror":[4,2.14,"mirror"],
	"unread":[1,2.65,"thank"],
	"home":[2,3.03,"home"],
	"week":[2,2.86,"week"],
	"unknown":[4,2.94,"still"],
	"late":[0,9.0,"busy",2.67,"awake",4.18,"meet"]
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
	var next:=3+2*index
	if next<data.size() and elapsed>=data[next]:
		index+=1
		age=0.
	if age==0. and not history and not TEXT[data[2+2*index]][1]:
		r.cue("pulse",r.x,-11.)
	elapsed+=dt
	age+=dt
	if elapsed>=data[1]:page=""
