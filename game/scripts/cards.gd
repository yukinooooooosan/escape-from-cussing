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
var handset:=preload("handset.gd").new()
var inbox:=preload("res://scripts/inbox.gd").new()
var farewell:=Plates.picture("sumire_bye")
var waking:=Plates.picture("sumire_wake")
const END_LOGO=preload("res://ui/ending.png")
const TITLE_LOGO=preload("res://ui/title.png")
const Street=preload("rain_title.gd")
var lock:=preload("res://scripts/lock.gd").new()
var stage
var run:Run
var hand:=false
var paused:=false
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
			if run.x>=Run.HOME:
				handset.draw(self,run)
			elif run.phone.page!="":inbox.draw(self,run)
			stage.terminal.insert(self,run)
			if not paused:captions()
		Run.Mode.DREAM:
			counter()
			var blink:=1.-smoothstep(.0,.88,t)+.54*exp(-pow((t-.99)/.105,2))
			draw_rect(FULL,Color(.013,.005,.009,blink))
			if not paused:captions()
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
	if run.returned:threshold(t)
	Street.rain(self,t)
	splash(Vector2(589,337),Vector2(531,251),Color(.032,.009,.055,.63))
	var at:=Vector2(40,109)
	for off in [Vector2(-2,2),Vector2(2,2),Vector2(0,4)]:
		draw_texture(TITLE_LOGO,at+off,Color(.02,.007,.03,.33))
	draw_texture(TITLE_LOGO,at)
	splash(Vector2(389,468),Vector2(1064,790),Color(.036,.014,.027,.93))
	line("登場人物は全員成人です",389,670,22,Color("d3b8a2"))

func threshold(t:float):
	# Both heels were left in the dark. Someone has put them together
	# on the wet pavement. The hand, this time, is behind the frosted glass.
	for i in 2:
		var p:=Vector2(558+34*i,599+9*i)
		splash(p+Vector2(22,0),Vector2(119,18),Color(.032,.014,.019,.93))
		ellipse(p+Vector2(19,-1),Vector2(33,3),Color(.06,.027,.017,.77))
		sprite(PUMP,p,Vector2(58,34),Vector2(.19,1),.034*i,Color("ad8065") if i==0 else Color("ffecd3"))
		ellipse(p+Vector2(-1,-27),Vector2(6,2),Color("301a1e"))
		draw_line(p+Vector2(-5,-31),p+Vector2(4,-25),Color(1,.72,.47,.81),1.32,true)
	var reach:=smoothstep(.62,2.54,t)*(1-smoothstep(3.27,4.68,t))
	if reach<=0:return
	var greet:=sin(t*6.1)*smoothstep(1.61,2.17,t)
	var wrist:=Vector2(488-2*greet,320-28*reach)
	var ink:=Color(.080,.030,.033,reach*.33)
	splash(wrist+Vector2(2,-10),Vector2(61,83),ink)
	splash(Vector2(492,306),Vector2(48,84),ink)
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
		sprite(PALM,p,Vector2(24,40),Vector2(.23,.93),tilt,Color(ink,.24*reach))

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

# Reserve the foot of the frame for a thought or an instruction. Voices
# have a separate, smaller name line. The world anchor only moves within
# the action shot, so the stills never inherit an old camera position.
func voice_center(who:String)->Vector2:
	var id:=run.speech
	if id=="announcement":return Vector2(640,389)
	if id=="echo":return Vector2(298,181)
	if run.action==Run.Action.STOOL or run.mode==Run.Mode.DREAM:
		return Vector2(312 if who=="友人" else 860,558 if id=="reply_yet" else 624)
	if run.action==Run.Action.DINNER:
		if who==Run.Phone.DINNER_NAME:return Vector2(906,136)
		return Vector2(310,604)
	var anchor:float=run.x
	match who:
		"友人":anchor=-49.
		"通りの男":anchor=run.caller()
		Run.Phone.DINNER_NAME:anchor=run.lobby.man
	var x:float=stage.to_global(Vector2(anchor,0.)).x
	if who==Run.Phone.DINNER_NAME:x+=112.
	if who=="私" and run.in_bar():x+=54.
	return Vector2(x,122)

func voice(text:String,who:String,opacity:float):
	var sz:=35
	var width:=DISPLAY.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
	var half:=width*.5
	var center:=voice_center(who)
	var x:=clampf(center.x,half+54.,1226.-half)
	var y:=center.y
	var left:=x-half+16.
	var ink:=Color("efb4ad") if who=="私" else Color("f7c795")
	if who in ["通りの男",Run.Phone.DINNER_NAME]:ink=Color("d7cfaa")
	if who=="背後の声":ink=Color("c1c2cf")
	var a:=opacity
	splash(Vector2(x,y-24),Vector2(width*1.68+310.,195.),Color(.012,.008,.017,.98*a))
	splash(Vector2(x,y-14),Vector2(width*1.42+144.,98.),Color(.015,.008,.012,.8*a))
	var name_width:=DISPLAY.get_string_size(who,HORIZONTAL_ALIGNMENT_LEFT,-1,27).x
	var mark:=Vector2(left,y-46.)
	splash(mark+Vector2(name_width*.46,-10),Vector2(name_width*2.4+71.,92.),Color(.016,.008,.016,.85*a))
	draw_string_outline(DISPLAY,mark,who,HORIZONTAL_ALIGNMENT_LEFT,-1,27,4,Color(.04,.018,.023,.91*a))
	draw_string(DISPLAY,mark,who,HORIZONTAL_ALIGNMENT_LEFT,-1,27,Color(ink,a))
	var tick:=mark+Vector2(name_width+12,-9)
	draw_line(tick,tick+Vector2(minf(104.,maxf(22.,width-name_width-58.)),0),Color(ink,.64*a),1.45,true)
	line(text,x,y,sz,Color(PAPER,a),true)

func captions():
	var guide:=Text.guide(run)
	if run.action==Run.Action.RIDE and guide!="":
		var a:=smoothstep(.33,.68,run.age)*(1.-smoothstep(5.06,5.52,run.age))
		splash(Vector2(966,402),Vector2(594,136),Color(.012,.02,.034,.90*a))
		prompt(guide,966,414,a)
		guide=""
	var text:=Text.line(run)
	var pair:=run.mode==Run.Mode.WALK and run.thoughts.question!="" and guide=="" and not waiting
	if pair:alternatives()
	if text!="":
		var a:=smoothstep(0,.115,run.speech_time)*smoothstep(0,.21,run.speech_life-run.speech_time)
		if run.action==Run.Action.STOOL and not run.thoughts.again:a*=smoothstep(.14,.49,run.mode_time)
		var who:=Text.speaker(run.speech)
		if who!="":voice(text,who,a)
		else:
			var y:=671.
			var x:=640.
			# Keep one position for the entire line, even as a choice
			# fades or the finger leaves the glass.
			if run.speech in ["public","which_face","still_here","together","staring","nearby","test","found","polite","in_step","go","follower","coming","wet","heels","expecting"]:
				y=93.
			if run.speech=="heels":
				y=139.
				x=328.
			if run.speech=="expecting":x=450.
			if run.speech=="wet":x=888.
			if run.speech in ["makeup","sent"]:y=568.
			if run.speech in ["awake","worry","lied","call_taxi","no_service","who","red_home"]:x=389.
			if run.speech=="lied":y=104.
			if y>630 and guide!="" and run.speech not in ["busy","answer"]:y=565.
			splash(Vector2(x,y-15),Vector2(1360,156),Color(.016,.011,.019,.95*a))
			line(text,x,y,36,Color(PAPER,a))
	if guide!="":
		var pos:=393. if run.terminal.screen>0. else 640.
		splash(Vector2(pos,666),Vector2(1440,150),Color(.018,.008,.016,.94))
		prompt(guide,pos,678,1)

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
	# The gap between the two lines lets the subtitle follow the main lettering.
	var top:=Rect2(0,0,936,179)
	var bottom:=Rect2(0,179,936,46)
	var origin:=Vector2(172,248)
	draw_texture_rect_region(END_LOGO,Rect2(origin,top.size),top,Color(1,1,1,a))
	draw_texture_rect_region(END_LOGO,Rect2(origin+bottom.position,bottom.size),bottom,Color(1,1,1,b))
	if run.mode_time>Run.RETURN_TITLE:
		line("はじめに戻る",640,664,24,Color(.40,.32,.31,.82*smoothstep(0.,1.34,run.mode_time-Run.RETURN_TITLE)),false,false)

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
