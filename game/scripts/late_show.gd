extends RefCounted
## Two prints of the same film, one on each side of the auditorium.
const TRAIN=preload("res://art/late/train.png")
const OTHER=preload("res://art/late/night.png")
const CALL=preload("res://art/late/call.png")
const RATES=preload("res://art/late/rates.png")
const CLERK=preload("res://art/reel/man2.png")

static func bill(v,p:Vector2,size:Vector2,tex:Texture2D,light:float):
	var box:=Rect2(p-size*.5,size)
	v.draw_rect(box.grow(9),Color("150c10"))
	v.draw_rect(box.grow(6),Color("895038"),2.)
	v.draw_texture_rect(tex,box,false,Color(light,light*.89,light*.83))
	# The strip lamp inside the case has two dead spots.
	for side in [-1,1]:
		for j in 11:
			if (side<0 and j==3) or (side>0 and j==7):continue
			var q:=p+Vector2(side*(size.x*.5+5),size.y*(j-5)*.096)
			v.draw_circle(q,1.9,Color(1.,.67,.37,light*.89))
			v.glow(q,Vector2(29,36),Color(.98,.29,.023,light*.51))

static func smoke(v,p:Vector2,age:float,power:float):
	for j in 2:
		var prev:=p
		for i in range(1,20):
			var s:=i/19.
			var dx:=s*(24.*sin(age*2.-s*6.+j*.6)+9.*sin(age*3.21-s*10.)-18.)
			var q:=p+Vector2(dx,-s*107.)
			v.draw_line(prev,q,Color(.81,.77,.84,power*(1.-s)*.23),1.+s*5.,true)
			prev=q

static func foyer(v):
	var t:float=v.t
	var lamp:=.92+.055*sin(t*48.)-.38*pow(maxf(0.,cos(t*3.)),38.)
	v.glow(Vector2(13818,264),Vector2(876,840),Color(.94,.03,.16,.34*lamp))
	bill(v,Vector2(13692,305),Vector2(164,254),CALL,.96)
	bill(v,Vector2(13874,305),Vector2(166,254),TRAIN,1.13*lamp)
	v.sprite(RATES,Vector2(14072,490),Vector2(103,151),Vector2(.5,.5),-.064,Color("c9977e"))
	# A clerk rises behind the window. Glass, counter and tray stay in front.
	var peek:float=v.stage.window(v.vx,13680,13940,14226,14365)
	var head:=Vector2(14206+14*peek,397)
	v.sprite(CLERK,head,Vector2(125,108+8*peek),Vector2(.5,1),.0,Color(.69,.55,.51,peek))
	v.draw_rect(Rect2(14142,259,130,138),Color(.055,.022,.014,.23))
	v.draw_line(Vector2(14236,260),Vector2(14154,396),Color(.94,.89,.68,.043),19.)
	v.draw_rect(Rect2(14182,388,59,14),Color("150f11"))
	v.draw_line(Vector2(14183,390),Vector2(14239,390),Color("8d6944"),2.)
	# A cigarette is still alight in the overflowing dish.
	var dish:=Vector2(14300,394)
	v.ellipse(dish,Vector2(27,9),Color("9a6841"))
	v.ellipse(dish-Vector2(0,3),Vector2(26,7),Color("332023"))
	for i in 8:
		var q:=dish+Vector2(15*sin(3.5*i),-2*cos(i*4)-4)
		v.draw_line(q,q+Vector2.from_angle(i*1.8)*9,Color("bb9166"),3.)
	var tip:=dish-Vector2(34,13)
	v.draw_line(dish,tip,Color("d4bda1"),3.)
	v.draw_circle(tip,2.1,Color("ff631b"))
	v.glow(tip,Vector2(31,22),Color(1.,.19,.03,.56))
	smoke(v,tip,t,.8)
	# A wad of torn tickets and discarded handbills on the carpet.
	for i in 17:
		var q:=Vector2(14091+sin(i*12.19)*175+29*i,620+29*cos(2.38*i))
		v.ellipse(q,Vector2(17,4),Color(.04,.012,.02,.57))
		v.sprite(CALL if i%4==0 else RATES,q-Vector2(0,2),Vector2(19+10*sin(i),6),Vector2(.5,.5),.18*cos(i*2),Color("946d5e"))

static func exit_wall(v):
	# The advertising changes during a single ballast failure, even on
	# the early exit. The same red light is reflected across the wall.
	var x:float=v.vx
	var p:=Vector2(17169,234)
	var dim:=1.-.94*smoothstep(16860,16872,x)*(1.-smoothstep(16888,16905,x))
	var a:=dim*(.96+.034*sin(v.t*31.))
	v.glow(p,Vector2(731,817),Color(.97,.037,.13,.41*a))
	bill(v,p,Vector2(210,302),OTHER if x>=16880 else TRAIN,a)
