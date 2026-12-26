extends RefCounted
## One thread at a time. The same ink and paper appear beside the player,
## on the table between the two glasses, and in the morning light.
const Mail=preload("messages.gd")
const FONT=preload("res://ui/mincho.otf")
const BOLD=preload("res://ui/inscription.otf")
var dinner:=preload("res://scripts/plates.gd").picture("izakaya")
const RECEIVED=Color("1e1a22")
const SENT=Color("502932")
const PAPER=Color("f5e8d5")
const BRASS=Color("e5bda1")
const COOL=Color("bdd3cd")
var dark:=StyleBoxFlat.new()

func _init():
	for panel in [dark]:
		panel.set_corner_radius_all(17)
		panel.set_border_width_all(1)
		panel.corner_detail=7
		panel.shadow_size=8
		panel.shadow_offset=Vector2(0,3)

func box(v,style:StyleBoxFlat,rect:Rect2,ink:Color,a:float):
	style.bg_color=Color(ink,.934*a)
	style.border_color=Color(BRASS,.38*a)
	style.shadow_color=Color(.02,.01,.016,.49*a)
	v.draw_style_box(style,rect)

func label(v,text:String,p:Vector2,a:float,col:Color,sz:=25):
	var width:=BOLD.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
	v.splash(p+Vector2(width*.5,-sz*.41),Vector2(width*2.2+72,sz*3.2),Color(.03,.012,.018,.93*a))
	v.draw_string_outline(BOLD,p,text,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,5,Color(.042,.024,.02,.96*a))
	v.draw_string(BOLD,p,text,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,Color(col,a))

# Keep the phone separate from the speaker. The whole thread slides
# from one edge, including its little envelope and its inward margin.
func incoming(v,rect:Rect2,opacity:float,right:bool,ink:Color):
	box(v,dark,rect,RECEIVED,opacity)
	var side:=1. if right else -1.
	var edge:=Vector2(rect.end.x if right else rect.position.x,rect.position.y+16)
	var tail:=PackedVector2Array([edge+Vector2(-2*side,-4),edge+Vector2(26*side,-10),
		edge+Vector2(13*side,8),edge+Vector2(-2*side,19)])
	v.draw_colored_polygon(tail,Color(RECEIVED,.98*opacity))
	v.draw_polyline(tail,Color(ink,.73*opacity),1.9,true)

func sender(v,p:Vector2,id:String,ink:Color,opacity:float,right:bool):
	var width:=BOLD.get_string_size(id,HORIZONTAL_ALIGNMENT_LEFT,-1,26).x
	var at:=p+Vector2(-width-40 if right else 0,0)
	label(v,id,at+Vector2(40,0),opacity,ink,26)
	var origin:=at-Vector2(0,19)
	var col:=Color(ink,.94*opacity)
	v.draw_rect(Rect2(origin,Vector2(29,19)),Color(RECEIVED,.80*opacity))
	v.draw_rect(Rect2(origin,Vector2(29,19)),col,false,1.8,true)
	v.draw_polyline(PackedVector2Array([origin,origin+Vector2(14.5,11),origin+Vector2(29,0)]),col,1.9,true)

func thread(page:String)->String:
	match page:
		"home_safe","week":return "友人"
		"outfits","remember","met","knew","crowd":return "未登録"
		"wear","suit","where","eta","meeting","chair":return "映画館の人"
		"reply":return "ご飯の人・履歴"
		"invite","work","dinner","unread":return Mail.DINNER_NAME
		"yesterday","sorry":return "ワンナイトの人"
	return "受信"

func notice(v,r):
	var eye=r.glances
	if eye.envelope<0. or eye.opened>=0.:return
	var on:=smoothstep(0.,.29,eye.envelope)
	var p:=Vector2(982.,96.)
	var pulse:=.68+.24*cos(eye.envelope*4.3)
	v.splash(p,Vector2(357,184),Color(.21,.39,.41,on*pulse*.52))
	var rect:=Rect2(p.x-99,p.y-37,242,68)
	incoming(v,rect,on,true,COOL)
	sender(v,rect.position+Vector2(20,43),"新着メッセージ",COOL,on,false)

func draw(v,r):
	var m=r.phone
	var data:Array=Mail.PAGES[m.page]
	var a:=smoothstep(0.,.22,m.elapsed)*smoothstep(0.,.32,data[0]-m.elapsed)
	if a<=.001:return
	if m.page in Mail.RECEIPTS:
		var at:=Vector2(932,116)
		if r.on_train():at=Vector2(881,541)
		label(v,Mail.RECEIPTS[m.page],at,a,BRASS,29)
		return
	var name:=thread(m.page)
	var ink:Color=COOL if name in ["未登録","映画館の人"] else BRASS
	if name=="ワンナイトの人":ink=Color("d6b7d7")
	if name=="友人":ink=Color("efb4ad")
	# The cinema messages come from the seats on the left. The dinner
	# thread returns to the right when she leaves the theatre.
	var right:bool=m.page not in ["meeting","chair","where"]
	var base:=1191. if right else 89.
	var y:=104.
	if r.on_train():y=527.
	if m.page=="reply":y=151.
	if m.page=="where":y=134.
	if m.page!="crowd":
		sender(v,Vector2(base+(-8. if right else 8.),y-16),name,ink,a,right)
	for n in m.index+1:
		var id:String=data[1+n*2]
		var body:String=Mail.TEXT[id]
		var reveal:=smoothstep(0.,.29,m.age) if n==m.index else 1.
		var opacity:=a*reveal
		if n<m.index:opacity*=lerpf(1.,.83,smoothstep(.0,.38,m.age))
		var lines:=body.split("／")
		var sz:=34
		var width:=0.
		for line in lines:width=maxf(width,FONT.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x)
		width+=44.
		var height:=24.+42*lines.size()
		if m.page=="crowd":
			right=n%2==1
			base=[110.,1129.,126.,1180.][n]
			y=[139.,241.,439.,523.][n]
		var x:=base-(width if right else 0.)+(-28. if not right else 28.)*(1.-reveal)
		var rect:=Rect2(roundf(x),roundf(y),width,height)
		incoming(v,rect,opacity,right,ink)
		for j in lines.size():
			v.draw_string(FONT,rect.position+Vector2(22,45+42*j),lines[j],HORIZONTAL_ALIGNMENT_LEFT,-1,sz,Color(PAPER,opacity))
		if id in Mail.STAMPS:
			label(v,Mail.STAMPS[id],Vector2(rect.position.x-72,rect.end.y-8),opacity,ink)
		y+=height+12.

func dawn(v,r):
	var t:float=r.mode_time
	v.draw_rect(v.FULL,Color(.998,.987,.974))
	var a:=smoothstep(.15,.89,t)*(1.-smoothstep(12.,12.6,t))
	for i in 2:
		var since:=t-.42-i*2.65
		var opacity:=smoothstep(.0,.4,since)*(1.-smoothstep(2.15,2.65,since))
		v.line(Mail.TEXT.busy if i==0 else Mail.TEXT.meet,640,336,41,Color(SENT,a*opacity),false,false)
	var reply:=smoothstep(5.94,6.25,t)*(1.-smoothstep(7.55,7.91,t))
	v.line(v.Text.WORDS.tomorrow,640,336,42,Color(SENT,a*reply),false,false)
	v.line(v.Text.WORDS.soonish,640,336,42,Color(SENT,a*smoothstep(9.67,10.09,t)),false,false)

# The sleeve at the other side of the table stays out of focus.
# The camera settles on the dark phone before the door to the hotel.
func table(v,r):
	var t:float=r.age
	var length:float=r.dinner_duration()
	var a:=smoothstep(.15,.39,t)*(1.-smoothstep(length-.8,length,t))
	# Let the cinema go dark before the table appears.
	if t<.39:v.draw_rect(v.FULL,Color(.016,.009,.013,smoothstep(0.,.18,t)))
	var push:=smoothstep(.3,length+.36,t)
	var scale:=1.+.177*push
	var pivot:=Vector2(613,510)
	v.draw_set_transform(pivot*(1.-scale),0.,Vector2.ONE*scale)
	v.draw_texture_rect(dinner,v.FULL,false,Color(1,1,1,a))
	var ping:=smoothstep(r.Thoughts.LIT-.33,r.Thoughts.LIT+.20,t)*(1.-smoothstep(.0,.47,r.thoughts.covered))
	if ping>0.:
		v.splash(Vector2(616,498),Vector2(433,254),Color(.54,.62,.83,.22*a*ping))
		var panel:=PackedVector2Array([Vector2(495,432),Vector2(601,409),Vector2(738,565),Vector2(602,599)])
		v.draw_colored_polygon(panel,Color(.42,.54,.7,.34*a*ping))
	v.draw_set_transform(Vector2.ZERO)
	if ping>0.:label(v,Mail.RECEIPTS.read,Vector2(762,462),a*ping,BRASS,28)
