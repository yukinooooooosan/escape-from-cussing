extends "res://scripts/mesh_art.gd"
## One subtitle at a time. Reserve the strip below the soles for controls
## and keep the upper register of the cinema clear for its moving image.
const Run=preload("res://scripts/journey.gd")
const Text=preload("res://scripts/dialogue.gd")
const FONT=preload("res://ui/mincho.otf")
const DISPLAY=preload("res://ui/inscription.otf")
const Plates=preload("res://scripts/plates.gd")
const GLOW=preload("res://art/props/glow.png")
const PUMP=preload("res://art/actor/pump.png")
const PALM=preload("res://art/actor/wave.png")
const PAPER=Color("f6e8d6")
const ROSE=Color("ed9e84")
const FULL=Rect2(0,0,1280,720)
var inbox:=preload("res://scripts/inbox.gd").new()
var farewell:=Plates.picture("sumire_bye")
var waking:=Plates.picture("sumire_wake")
var title_art:=Plates.picture("front")
var lock:=preload("res://scripts/lock.gd").new()
var stage
var run:Run
var hand:=false
var waiting:=false
var resume_hold:=false

func _draw():
	var t:=run.mode_time
	match run.mode:
		Run.Mode.TITLE: title()
		Run.Mode.WALK:
			if run.action==Run.Action.STOOL:
				counter()
				draw_rect(FULL,Color(0,0,0,smoothstep(run.counter_cut()-.36,run.counter_cut(),run.age)))
			elif run.counter_fade>0.:
				draw_rect(FULL,Color(0,0,0,smoothstep(0.,.36,run.counter_fade)))
			elif run.action==Run.Action.SEAT and run.projection_time()<.91:
				draw_rect(FULL,Color(0,0,0,.94*smoothstep(.69,.91,run.seat_weight())))
			elif run.action==Run.Action.CHASE:
				light()
			elif run.action==Run.Action.VANITY:
				draw_rect(FULL,Color(.018,.014,.019,run.mirror_black()))
			if run.alive_time<.45:
				draw_rect(FULL,Color(.015,.008,.011,1-smoothstep(0,.45,run.alive_time)))
			if run.action==Run.Action.DINNER:inbox.table(self,run)
			if run.lobby.fade()>0.:draw_rect(FULL,Color(.034,.011,.021,run.lobby.fade()))
			if run.phone.page!="":inbox.draw(self,run)
			captions()
		Run.Mode.DREAM:
			counter()
			var blink:=1.-smoothstep(.0,.88,t)+.54*exp(-pow((t-.99)/.105,2))
			draw_rect(FULL,Color(.013,.005,.009,blink))
			captions()
		Run.Mode.LOST:
			var words:Array=Text.HINTS[run.cause]
			var a:=smoothstep(-.2,.3,t)
			line(words[0],640,285,51,Color(PAPER,a),true)
			line(words[1],640,392,32,Color(PAPER,a))
			prompt("もう一度",640,544,a)
		Run.Mode.LIGHT: ending()
	if waiting:
		draw_rect(FULL,Color(.024,.014,.02,.78))
		prompt("長押しで再開" if resume_hold else "画面を押して再開",640,374,1)

func counter():
	# Hold the same eyeline through DREAM and the second conversation.
	var t:=run.clock
	draw_texture_rect(waking if run.thoughts.again else farewell,FULL,false)
	var lamp:=.12+.032*sin(t*2.2)+.019*sin(t*4.13)
	splash(Vector2(1184,78),Vector2(460,350),Color(1,.56,.28,lamp))
	splash(Vector2(935,501),Vector2(100,276),Color(1,.49,.22,lamp*.62))
	for p in [Vector2(1190,519),Vector2(1236,559),Vector2(1167,591)]:
		var flash:=pow(maxf(0.,cos(t*2.48+p.y)),12.)
		splash(p,Vector2(45,18),Color(1,.86,.58,flash*.32))

func title():
	var t:=run.clock
	draw_texture_rect(title_art,FULL,false)
	var hum:=.24+.037*sin(4.11*t)+.1*pow(maxf(0,cos(t*2.27)),58)
	splash(Vector2(574,154),Vector2(436,166),Color(1,.31,.54,hum))
	splash(Vector2(719,348),Vector2(122,142),Color(1,.68,.29,.29+.052*sin(2.1*t)))
	if run.returned:threshold(t)
	# Rain on the last lit storefront. Its reflection trembles in the road.
	for i in 64:
		var p:=Vector2(fposmod(i*161.14-t*53,1280),fposmod(i*89.76+t*(467+i%9*19),775)-27)
		draw_line(p,p+Vector2(-2,13+(i%11)),Color(.9,.91,1,.051+(i%5)*.015),.6,true)
	for i in 16:
		splash(Vector2(574+sin(i*4.05+t*.85)*35,602+i*8),Vector2(200+56*sin(i+5*t),5),Color(.96,.22,.14,.14))
	splash(Vector2(640,671),Vector2(1480,304),Color(.028,.014,.024,.96))
	prompt("押してはじめる",640,602,1)
	line("登場人物は全員成人です",640,668,21,Color("d3b8a2"))

func threshold(t:float):
	# Both heels were left in the dark. Someone has put them together
	# on the mat. The hand, this time, is behind the frosted glass.
	splash(Vector2(591,515),Vector2(270,121),Color(1,.65,.32,.35))
	for i in 2:
		var p:=Vector2(546+34*i,532+9*i)
		splash(p+Vector2(22,0),Vector2(119,18),Color(.032,.014,.019,.93))
		ellipse(p+Vector2(19,-1),Vector2(33,3),Color(.06,.027,.017,.77))
		sprite(PUMP,p,Vector2(58,34),Vector2(.19,1),.034*i,Color("ad8065") if i==0 else Color("ffecd3"))
		ellipse(p+Vector2(-1,-27),Vector2(6,2),Color("301a1e"))
		draw_line(p+Vector2(-5,-31),p+Vector2(4,-25),Color(1,.72,.47,.81),1.32,true)
	var reach:=smoothstep(.62,2.54,t)*(1-smoothstep(3.27,4.68,t))
	if reach<=0:return
	var greet:=sin(t*6.1)*smoothstep(1.61,2.17,t)
	var wrist:=Vector2(597-3*greet,390-55*reach)
	var ink:=Color(.080,.030,.033,reach*.33)
	splash(wrist+Vector2(2,-10),Vector2(105,121),ink)
	splash(Vector2(617,387),Vector2(96,224),ink)
	# The hand comes to rest on the pane. The rest of the arm is
	# further from the glass, gradually lost in the amber light.
	for i in 9:
		var s:=i/8.
		var center:=wrist+Vector2(11*s,82*s)
		splash(center,Vector2(33+45*s,54+20*s),Color(ink,.41*(1-s)*reach))
	var tilt:=-.29+.18*greet
	for i in range(-2,3):
		var soft:=(2.45-1.89*reach)*i
		var p:=wrist+Vector2(soft,1.7*sin(soft))
		sprite(PALM,p,Vector2(36,63),Vector2(.23,.93),tilt,Color(ink,.24*reach))

func line(text:String,x:float,baseline:float,height:int,color:Color,bold:=false,shadow:=true):
	var font:Font=DISPLAY if bold else FONT
	var pos:=Vector2(x-630,baseline)
	if shadow:
		draw_string_outline(font,pos+Vector2(0,1.6),text,HORIZONTAL_ALIGNMENT_CENTER,1260,height,5,Color(.06,.02,.025,.78*color.a))
	draw_string(font,pos,text,HORIZONTAL_ALIGNMENT_CENTER,1260,height,color)

func splash(at:Vector2,size:Vector2,c:Color):
	draw_texture_rect(GLOW,Rect2(at-size*.5,size),false,c)

func prompt(label:String,x:float,y:float,amount:float):
	var a:=(.89+.11*sin(run.clock*2.8))*amount
	var w:=label.length()*16.0+28.0
	for side in [-1,1]:
		var p:=Vector2(x+w*side,y-12)
		draw_line(p,p+Vector2(52*side,0),Color(ROSE,a*.65),1.6,true)
		draw_set_transform(p,PI*.25)
		draw_rect(Rect2(-3,-3,6,6),Color(ROSE,a))
		draw_set_transform(Vector2.ZERO)
	line("離す" if hand else label,x,y,32,Color(PAPER,a),true)

func captions():
	var guide:=Text.guide(run)
	if run.action==Run.Action.RIDE and guide!="":
		var a:=smoothstep(.33,.68,run.age)*(1.-smoothstep(5.86,6.31,run.age))
		splash(Vector2(972,465),Vector2(594,136),Color(.012,.02,.034,.90*a))
		prompt(guide,972,477,a)
		guide=""
	var text:=Text.line(run)
	var pair:=run.mode==Run.Mode.WALK and run.thoughts.question!="" and guide=="" and not waiting
	if pair:alternatives()
	if text!="":
		var y:=82 if pair or guide!="" or run.speech in ["hello","what","oh","together","nearby","go","echo","bye","wave","follower","water"] else 675
		var a:=smoothstep(0,.115,run.speech_time)*smoothstep(0,.21,run.speech_life-run.speech_time)
		if run.action==Run.Action.STOOL and not run.thoughts.again:a*=smoothstep(.14,.49,run.mode_time)
		var x:=640.0
		if run.speech in ["hello","what","oh","echo","textme"]: x=420.0
		if run.in_bar() and run.mode==Run.Mode.WALK and run.speech not in ["today","cute","always","wave","textme"]:
			y=667
			x=497. if run.speech in Run.Thoughts.FRIEND else 768.
		if run.in_bar() and run.speech in ["today","cute","always","wave","textme"]:y=82
		splash(Vector2(x,y-12),Vector2(1340,152),Color(.024,.009,.016,a*.92))
		var hue:=Color("f1c3aa") if run.speech in Run.Thoughts.FRIEND or run.speech in ["outfit","cheap","lost_item","vacant","seen_here","hurry","glad","long_time","always_say","echo","dream","drink"] else PAPER
		line(text,x,y,35,Color(hue,a),text.begins_with("「"))
	if guide!="":
		splash(Vector2(640,666),Vector2(1440,150),Color(.018,.008,.016,.94))
		prompt(guide,640,678,1)

func light():
	lock.shot(self,run.age)

func ending():
	var t:=run.mode_time-Run.EPILOGUE
	if t<0.:
		inbox.dawn(self,run)
		return
	var a:=smoothstep(.38,1.91,t)
	var b:=smoothstep(1.17,2.33,t)
	draw_rect(FULL,Color(.998,.987,.974))
	line("女装ハッテン場からの脱出",640,342,70,Color(.121,.084,.116,a),true,false)
	line("〜Escape from Cruising〜",640,421,39,Color(.438,.187,.209,b),false,false)
	if t>5.2:
		line("はじめに戻る",640,664,24,Color(.40,.32,.31,.82*smoothstep(5.2,6.54,t)),false,false)

# Both phrases share one continuous gesture. Neither is a hit target.
func alternatives():
	var mind:=run.thoughts
	var id:=mind.question
	var words:Array=Text.CHOICES[id]
	var age:=mind.since
	var film:=id=="film"
	var doubt:=id=="doubt"
	var opacity:=smoothstep(.0,.23,age)
	var attention:=smoothstep(.025,.94,run.motion.look)
	var leave:=.0
	match id:
		"street","repeat","missed":leave=smoothstep(1.07,4.83,run.hawk_age)
		"pair":leave=smoothstep(mind.PAIR_START,mind.PAIR_END,run.x)
		"platform","again_platform":leave=smoothstep(mind.PLATFORM,23540.,run.x)
		"film":
			attention=.29
			opacity*=1.-smoothstep(8.94,9.20,run.age)
		"doubt":
			opacity*=1.-smoothstep(1.22,2.28,age)
			attention*=.42
	if mind.answer!=0:
		opacity*=smoothstep(.0,.39,mind.fade)
		attention=float(mind.answer>0)
		leave=1.-attention
	var footnote:=film or id in ["street","repeat","missed"]
	var y:=656. if footnote else 680.
	for i in 2:
		var x:=344.+592.*i
		var bias:=attention-leave*(1.-attention)
		var score:=bias*(1.-2.*i)
		var a:=opacity*clampf(.83+.69*score,.09,1.)
		var col:=PAPER.lerp(ROSE,maxf(0,score)*.56)
		var size:=34 if words[i].length()<=13 else 31
		var shift:=0.
		if doubt:
			shift=sin(age*11.+i*PI)*age*3.
			a*=.85+.14*cos(age*16.+i*PI)
		splash(Vector2(x,y-10),Vector2(817,132),Color(.013,.006,.013,a*.88))
		line(words[i],x+shift,y-4*score,size,Color(col,a))
		if footnote:
			var tip:=("押したまま" if i==0 else "指を離す") if film else ("長押し" if i==0 else "そのまま歩く")
			line(tip,x,699,24,Color(ROSE,a*.93),true)
