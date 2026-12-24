extends "res://scripts/mesh_art.gd"
## The typography is drawn after the light mask, with a constant optical
## size across desktop and touch. There is no running HUD.
const Run=preload("res://scripts/journey.gd")
const FONT=preload("res://ui/mincho.otf")
const DISPLAY=preload("res://ui/inscription.otf")
const Plates=preload("res://scripts/plates.gd")
var title_art:=Plates.picture("title")
var mirror_art:=Plates.picture("mirror")
const GLOW=preload("res://art/props/glow.png")
const PAPER=Color("eedcca")
const ROSE=Color("d7746a")
const FULL=Rect2(0,0,1280,720)
const HINTS:={
	"fitting":["袖をつかまれた","足先が動いたら、幕の手前で閉まるまで待つ。"],
	"locker":["鍵が、回った","揺れる鍵の手前で止まる。扉が閉まるまで。"],
	"heavy":["足音が重なった","重い靴音からは、振り向かず歩いて逃げる。"],
	"bench":["あと、一歩だった","男の腰が浮いた瞬間に押し、手が空を切るまで待つ。"],
	"swing":["空のブランコ","鎖が鳴ったら止まる。座面が奥に戻ってから。"],
	"wc":["ぶつかった","人感灯がついたら止まる。影が通り過ぎるまで。"],
	"fingers":["指が、届いた","背もたれの指が引っ込むまで、手前で止まる。"],
	"guest":["席を譲られた","手招きされても、空いた席の前を歩き続ける。"],
	"beam":["みんな、見ている","赤い背もたれに体が隠れたら押し、光が消えるまで待つ。"],
	"lift":["満員だった","扉が開いても、エレベーターの前で足を止めない。"],
	"gaze":["顔を見られなかった","靴を擦る音がしたら、背後の顔をひるむまで見つめる。"],
	"double":["挟まれた","鍵が鳴ったら振り向き、扉が閉まるまで見続ける。"],
	"gate":["出迎えられた","マットの手前で止まり、一度ドアが閉まるのを待つ。"]
}
var run:Run
var hand:=false
var waiting:=false

func _draw():
	var t:=run.mode_time
	match run.mode:
		Run.Mode.TITLE: title()
		Run.Mode.WALK:
			var txt:=thought()
			if txt!="": caption(txt)
		Run.Mode.LOST:
			var words:Array=HINTS[run.cause]
			var a:=smoothstep(-.2,.3,t)
			line(words[0],640,286,49,Color(PAPER,a),true)
			line(words[1],640,393,29,Color(PAPER,a))
			prompt("もう一度",640,547,a)
		Run.Mode.MIRROR,Run.Mode.DAWN: ending()
	if waiting:
		draw_rect(FULL,Color(.024,.014,.02,.72))
		prompt("画面を押して再開",640,374,1)

func title():
	var t:=run.clock
	draw_texture_rect(title_art,FULL,false)
	splash(Vector2(280,24),Vector2(692,130),Color(1,.25,.24,.21+.06*sin(4.1*t)+.035*cos(16.2*t)))
	splash(Vector2(683,237),Vector2(131,131),Color(1,.75,.41,.3+.12*sin(2.1*t)))
	motes(675,0,179,720)
	# Lettering follows two offset, right-to-left columns.
	var x:=1081.0
	for i in 7:
		var ch:="女装ハッテン場"[i]
		var small:=i in [2,3,4,5]
		line(ch,x,118+64*i,51 if small else 63,PAPER,true)
	for i in 5:
		var ch:="からの脱出"[i]
		line(ch,973,208+57*i+maxi(0,i-2)*16,39 if i<3 else 68,PAPER if i<3 else ROSE,true)
	var sig:=Vector2(893,467)
	draw_set_transform(sig,-.063)
	draw_rect(Rect2(-20,-20,40,40),Color("a73834"))
	draw_rect(Rect2(-17,-17,34,34),Color("e89776"),false,1.3,true)
	draw_string(DISPLAY,Vector2(-13,10),"仮",HORIZONTAL_ALIGNMENT_LEFT,-1,26,Color("f1bc9d"))
	draw_set_transform(Vector2.ZERO)
	prompt("押してはじめる",1020,608,1)
	line("登場人物は全員成人です",1019,679,18,Color("ad9587"))

func line(text:String,x:float,baseline:float,height:int,color:Color,bold:=false):
	var font:Font=DISPLAY if bold else FONT
	var pos:=Vector2(x-630,baseline)
	draw_string_outline(font,pos+Vector2(0,1.6),text,HORIZONTAL_ALIGNMENT_CENTER,1260,height,4,Color(.06,.02,.025,.67*color.a))
	draw_string(font,pos,text,HORIZONTAL_ALIGNMENT_CENTER,1260,height,color)

func splash(at:Vector2,size:Vector2,c:Color):
	draw_texture_rect(GLOW,Rect2(at-size*.5,size),false,c)

func motes(x:float,y:float,w:float,h:float):
	for i in 13:
		var t:=run.clock+i*2.17
		var p:=Vector2(x+fposmod(i*53.04+cos(t*.72)*26,w),y+fposmod(i*72.6+t*22,h))
		draw_line(p,p+Vector2(4*cos(t*1.25),6*sin(t*2.5)),Color(.91,.48,.44,.17+.33*sin(t)*sin(t)),1.8+i%3,true)

func prompt(label:String,x:float,y:float,amount:float):
	var a:=(.87+.115*sin(run.clock*2.8))*amount
	var w:=label.length()*14.0+21.0
	for side in [-1,1]:
		var p:=Vector2(x+w*side,y-10)
		draw_line(p,p+Vector2(51*side,0),Color(ROSE,a*.65),1,true)
		draw_set_transform(p,PI*.25)
		draw_rect(Rect2(-2.5,-2.5,5,5),Color(ROSE,a))
		draw_set_transform(Vector2.ZERO)
	line("離す" if hand else label,x,y,28,Color(PAPER,a),true)

func thought() -> String:
	var x:=run.x
	if x<747 and run.alive_time<7.25: return "押している間、振り向きます。"
	if x>1090 and x<1595: return "そろそろ帰ろうと思った。"
	if x>2110 and run.beat("fitting").t<0 and x<2410: return "足先が、こちらを向いたら……"
	if run.beat("fitting").t>=0 and run.beat("fitting").t<1.56: return "……今は、待とう。"
	if x>3640 and x<4035: return "返したはずの、四〇四番。"
	if x>6050 and x<6560: return "重い足音。歩けば離れていく。"
	if x>11020 and x<11500: return "どこかで、観たことがある。"
	if x>15050 and x<Run.PROJECTOR+77 and not run.beat("beam").resolved:
		if x<Run.PROJECTOR-77: return "光が来る。赤い背もたれの陰へ。"
		if run.held_in_cover(): return "息を止めて。"
		return "……ここ。"
	if x>19945 and x<20580 and not run.beat("gaze").resolved: return "靴を擦る音。目を合わせたら……"
	if x>26875 and x<27370: return "私の服だ。"
	if x>Run.CHOICE and run.invitation<4.15: return "「もう帰るの？」"
	return ""

func caption(txt:String):
	splash(Vector2(640,657),Vector2(1020,138),Color(.014,.008,.012,.88))
	line(txt,640,667,30,PAPER)

func ending():
	var t:=run.mode_time
	var other:=run.mode==Run.Mode.MIRROR
	if other:
		draw_texture_rect(mirror_art,FULL,false,Color(1,1,1,smoothstep(.05,.74,t)))
		draw_rect(FULL,Color(.035,.013,.023,smoothstep(2.8,4.55,t)*.91))
	else:
		draw_rect(FULL,Color(.067,.044,.059,smoothstep(.82,2.91,t)*.6))
	var a:=smoothstep(3.3 if other else 1.4,4.37 if other else 2.54,t)
	line("鏡の向こう" if other else "朝帰り",640,294,46,Color(PAPER,a),true)
	line("私が、私を待っていた。" if other else "ヒールの音が、ひとり分に戻った。",640,384,29,Color(PAPER,a))
	if t>3.4: prompt("表題に戻る",640,573,smoothstep(3.4,4.6,t))
