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
var dark:=StyleBoxFlat.new()
var rose:=StyleBoxFlat.new()
var case_back:=StyleBoxFlat.new()

func _init():
	for panel in [dark,rose,case_back]:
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

func draw(v,r):
	var m=r.phone
	var data:Array=Mail.PAGES[m.page]
	var last:bool=m.page=="late"
	var a:=smoothstep(0.,.22,m.elapsed)*smoothstep(0.,.32,data[1]-m.elapsed)
	var name:String=Mail.CONTACTS[data[0]]
	if m.page=="online":name+="　オンライン"
	var start:=Vector2(631,59)
	if m.page=="chair":start.x=857.
	if last:
		start=Vector2(337,170)
		a*=1.-smoothstep(6.12,6.52,r.mode_time)
	elif r.thoughts.again and m.page=="unknown":
		a*=1.-smoothstep(1.45,2.03,m.elapsed)
	if a<=.001:return
	var w:=584. if not last else 606.
	var from_right:bool=Mail.TEXT[data[2]][1]
	var align:=w-BOLD.get_string_size(name,HORIZONTAL_ALIGNMENT_LEFT,-1,26).x if from_right else 0.
	if name!="":
		var tag:=start+Vector2(align,0.)
		if last:v.draw_string(BOLD,tag,name,HORIZONTAL_ALIGNMENT_LEFT,-1,26,Color(SENT,a))
		else:label(v,name,tag,a,BRASS,26)
	var y:=start.y+12
	for n in m.index+1:
		var id:String=data[2+n*2]
		var item:Array=Mail.TEXT[id]
		var sent:bool=item[1]
		var body:String=item[0]
		var status:String=item[2]
		var reveal:=smoothstep(0.,.25,m.age) if n==m.index else 1.
		var opacity:=a*reveal
		if n<m.index and not last:opacity*=lerpf(1.,.84,smoothstep(.0,.38,m.age))
		var lines:=body.split("／")
		var sz:=33
		var width:=0.
		for line in lines:width=maxf(width,FONT.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x)
		width+=40.
		var height:=23.+42*lines.size()
		var x:=start.x+(w-width if sent else 0.)
		var rect:=Rect2(roundf(x),roundf(y+11.*(1.-reveal)),width,height)
		var ink:=SENT if sent else RECEIVED
		box(v,rose if sent else dark,rect,ink,opacity)
		var sign:=1. if sent else -1.
		var tip:=rect.position+Vector2(width if sent else 0.,17)
		v.draw_colored_polygon(PackedVector2Array([tip+Vector2(-3*sign,-6),tip+Vector2(14*sign,-4),tip+Vector2(-3*sign,11)]),Color(ink,opacity*.94))
		for j in lines.size():
			v.draw_string(FONT,rect.position+Vector2(20,44+42*j),lines[j],HORIZONTAL_ALIGNMENT_LEFT,-1,sz,Color(PAPER,opacity))
		if status!="":
			var s:=BOLD.get_string_size(status,HORIZONTAL_ALIGNMENT_LEFT,-1,25)
			var at:=Vector2(x-s.x-14 if sent else minf(x+width+14,1238.-s.x),rect.end.y-8)
			label(v,status,at,opacity,BRASS)
		y+=height+11.

func handset(v,center:Vector2,s:float,fold:float,a:float):
	var side:=absf(cos(fold*PI))
	var face:=fold<.5
	v.splash(center+Vector2(7,12),Vector2(284,175)*s,Color(.06,.023,.027,a*.6))
	v.draw_set_transform(center,-.23,Vector2(1.,.16+.84*side)*s)
	box(v,case_back,Rect2(-92,-50,184,100),Color("24181b"),a)
	if face:
		v.draw_rect(Rect2(-81,-41,162,82),Color(.35,.31,.33,.88*a))
		for i in 3:
			v.draw_rect(Rect2(-69+(i%2)*54,-30+22*i,64-i*4,12),Color(.96,.77,.69,.43*a))
	else:
		for i in 2:
			var p:=Vector2(-72+i*19,-31)
			v.draw_circle(p,8,Color(.46,.36,.32,a))
			v.draw_circle(p,6,Color(.066,.05,.076,a))
			v.draw_circle(p+Vector2(1,-2),1.6,Color(.74,.7,.65,a))
	v.draw_set_transform(Vector2.ZERO)

func dawn(v,r):
	var t:float=r.mode_time
	v.draw_rect(v.FULL,Color(.998,.987,.974))
	var a:=smoothstep(.15,.89,t)*(1.-smoothstep(8.27,9.,t))
	v.splash(Vector2(647,530),Vector2(1010,480),Color(.62,.38,.33,.22*a))
	handset(v,Vector2(642,533-14*sin(PI*smoothstep(6.12,6.61,t))),1.08,smoothstep(6.12,6.61,t),a)
	if r.phone.page!="":draw(v,r)
	var reply:=smoothstep(6.51,6.92,t)
	v.line(v.Text.WORDS.tomorrow,640,336,42,Color(SENT,a*reply),false,false)

# The sleeve at the other side of the table stays out of focus.
# The camera settles on the dark phone before the door to the hotel.
func table(v,r):
	var t:float=r.age
	var length:float=r.dinner_duration()
	var a:=smoothstep(.0,.48,t)*(1.-smoothstep(length-.8,length,t))
	var push:=smoothstep(.3,length+.36,t)
	var scale:=1.+.177*push
	var pivot:=Vector2(613,510)
	v.draw_set_transform(pivot*(1.-scale),0.,Vector2.ONE*scale)
	v.draw_texture_rect(dinner,v.FULL,false,Color(1,1,1,a))
	var ping:=smoothstep(3.19,3.69,t)*(1.-smoothstep(5.68,6.27,t))
	if ping>0.:
		v.splash(Vector2(616,498),Vector2(433,254),Color(.54,.62,.83,.22*a*ping))
		var panel:=PackedVector2Array([Vector2(495,432),Vector2(601,409),Vector2(738,565),Vector2(602,599)])
		v.draw_colored_polygon(panel,Color(.42,.54,.7,.34*a*ping))
	v.draw_set_transform(Vector2.ZERO)
	if ping>0.:label(v,Mail.CONTACTS[0]+"　"+Mail.TEXT.out[2],Vector2(753,430),a*ping,BRASS,27)
