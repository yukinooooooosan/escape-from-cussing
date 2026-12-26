extends RefCounted
## A cropped close-up of her phone. Nothing in the inset is a hit target.
const Mail=preload("messages.gd")
const PAPER=Color("eee1cf")
const DIM=Color("b8b5aa")
const BRASS=Color("d5ac90")
const GLASS=Color("191b21")
const MIST=Color("afc8c7")
var panel:=StyleBoxFlat.new()

func box(v,rect:Rect2,col:Color,radius:int):
	panel.set_corner_radius_all(radius)
	panel.bg_color=col
	v.draw_style_box(panel,rect)

func print_at(v,p:Vector2,text:String,size:int,col:Color):
	v.draw_string(v.DISPLAY,p,text,HORIZONTAL_ALIGNMENT_LEFT,-1,size,col)

func status(v,o:Vector2,age:float,offline:bool):
	var ink:=Color("ded7cb")
	if offline:
		print_at(v,o+Vector2(43,57),"圏外",28,Color("f0b7a1"))
		for dir in [-1,1]:
			v.draw_line(o+Vector2(112,40-8*dir),o+Vector2(128,40+8*dir),Color("d49b89"),2.7,true)
	else:
		for i in 4:
			var h:=7.+i*5.
			var bars:=4 if age<.48 else (2 if age<.82 else 1)
			v.draw_rect(Rect2(o+Vector2(46+11*i,51.-h),Vector2(7,h)),Color(ink,1. if i<bars else .23))
		print_at(v,o+Vector2(99,51),"4G",21,ink)
	box(v,Rect2(o+Vector2(190,26),Vector2(99,18)),Color("08080a"),9)
	v.draw_circle(o+Vector2(271,35),5.,Color("242330"))
	v.draw_rect(Rect2(o+Vector2(398,33),Vector2(35,17)),ink,false,2.)
	v.draw_rect(Rect2(o+Vector2(401,36),Vector2(11,11)),BRASS)
	v.draw_rect(Rect2(o+Vector2(435,37),Vector2(3,9)),ink)

func map(v,o:Vector2,t:float):
	var center:=o+Vector2(241,331)
	for i in 7:
		var p:=o+Vector2(46+55*i,165)
		v.draw_line(p,p+Vector2(56,357),Color(.44,.52,.54,.16),6.,true)
	for i in 6:
		var p:=o+Vector2(39,226+i*58)
		v.draw_line(p,p+Vector2(394,-63),Color(.44,.52,.54,.15),7.,true)
	v.draw_polyline(PackedVector2Array([o+Vector2(48,488),center+Vector2(-78,31),center+Vector2(80,20),o+Vector2(424,174)]),Color(.37,.48,.52,.28),13.,true)
	var pulse:=fposmod(t,1.41)/1.41
	v.draw_arc(center,19.+pulse*80.,0.,TAU,62,Color(MIST,.58*(1.-pulse)),2.,true)
	v.draw_circle(center,10.,MIST,true,-1,true)
	v.draw_circle(center,4.,GLASS,true,-1,true)
	v.draw_arc(center+Vector2(0,242),16.,t*3.,t*3.+4.37,26,DIM,2.35,true)

func bubble(v,o:Vector2,key:String,y:float,age:float,ink:Color)->float:
	var text:String=Mail.TEXT[key]
	var size:=28
	var lines:=[text]
	# Reserve 58 px for the tail and 32 for padding. Keep the closing
	# question mark on the last line even on a narrower Japanese font.
	if v.DISPLAY.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>357.:
		var cut:=text.find("、")+1
		if cut<4:cut=mini(9,text.length()-2)
		lines=[text.left(cut),text.substr(cut)]
	var width:=0.
	for row:String in lines:
		width=maxf(width,v.DISPLAY.get_string_size(row,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x)
	var h:=31.+lines.size()*39.
	var a:=smoothstep(0.,.21,age)
	var pos:=o+Vector2(58-7*(1.-a),y+14.*(1.-a))
	v.inbox.incoming(v,Rect2(pos,Vector2(width+32,h)),a,false,ink)
	for i in lines.size():
		print_at(v,pos+Vector2(16,45+i*39),lines[i],size,Color(PAPER,a))
	return h+25.

func draw(v,r):
	var st=r.terminal
	var a:=smoothstep(0.,1.,st.screen)
	if a<=.001:return
	var o:=Vector2(761.+523.*(1.-a),82.+144.*(1.-a))
	var m=r.phone
	var local:bool=r.in_terminal() and st.taxi<0.
	var offline:bool=not local and (st.taxi<0. or st.taxi>=1.13)
	var ink:=BRASS if local else MIST
	var size:=Vector2(480,942)
	v.splash(o+Vector2(238,370),Vector2(1054,1804),Color(.014,.006,.011,.87*a))
	box(v,Rect2(o,size),Color("211c21"),56)
	box(v,Rect2(o,size).grow(-2),Color("837673"),54)
	box(v,Rect2(o,size).grow(-5),Color("070609"),52)
	box(v,Rect2(o,size).grow(-13),GLASS,46)
	box(v,Rect2(o+Vector2(-3,165),Vector2(5,47)),Color("877c79"),2)
	box(v,Rect2(o+Vector2(-3,224),Vector2(5,81)),Color("877c79"),2)
	status(v,o,st.taxi,offline)
	var notify:bool=r.glances.envelope>=0. and r.glances.opened<0.
	var locating:bool=st.taxi>=0. and st.taxi<5.15
	var title:="タクシー" if locating else ("友人" if local else "未登録")
	if notify:title="新着メッセージ"
	var w:float=v.DISPLAY.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,31).x
	print_at(v,o+Vector2(240-w*.5,116.),title,31,ink)
	v.draw_line(o+Vector2(30,139),o+Vector2(450,139),Color(ink,.36),1.25,true)
	for i in 3:v.draw_circle(o+Vector2(396+12*i,102),2.24,ink)
	if notify:
		v.inbox.sender(v,o+Vector2(170,235),"未登録",MIST,.91+.09*sin(7.*r.clock),false)
		return
	if locating:
		map(v,o,st.taxi)
		return
	if local:
		bubble(v,o,"home_safe",181.,st.friend,ink)
		if st.sent>=.0:
			var t:=smoothstep(.0,.43,st.sent)
			print_at(v,o+Vector2(364,305.-12*t),"既読",22,Color(DIM,t))
		if st.sent>=1.15:bubble(v,o,"week",338.,m.age,ink)
		return
	var page:String=m.page if m.page!="" else st.previous
	if page=="":return
	var data:Array=Mail.PAGES[page]
	var y:=181.
	for i in range(m.index+1):
		y+=bubble(v,o,data[1+i*2],y,m.age if i==m.index else 1.,ink)
