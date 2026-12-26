extends Node2D
## One coordinate space for painting and hit testing, including letterboxed Web.
const Book=preload("bookmarks.gd")
const Run=preload("journey.gd")
const Text=preload("dialogue.gd")
const Plates=preload("plates.gd")
const FONT=preload("res://ui/mincho.otf")
const PAPER=Color("f8ead9")
const PINK=Color("ff9baf")
const DUST=Color("c59c94")
const INK=Color("100c15")
const RULE=Color("61414d")
const SCREEN=Rect2(0,0,1280,720)
const CORNER=Rect2(1170,0,110,104)
const BACK=Rect2(960,12,305,88)
const JUMP=Rect2(54,515,448,86)
const PREV=Rect2(812,615,115,100)
const NEXT=Rect2(1058,615,115,100)
enum Page {PLAY,HOME,PAUSE,CHAPTERS,GALLERY,CONFIRM,REPLAY}
var view:=Page.HOME
var book:=Book.new()
var game
var saved:Run
var original:Run
var original_hold:=false
var origin:=Page.HOME
var stopped:=false
var selected:=0
var leaf:=0
var focus:=""
var hits:={}
var pointer:=-99
var press_at:=Vector2.ZERO
var armed:=""
var covers:Texture2D
var stills:Texture2D

func open(page:Page):
	view=page
	cancel()
	if view!=Page.CHAPTERS:covers=null
	if view!=Page.GALLERY:stills=null
	layout()
	focus=hits.keys()[0] if not hits.is_empty() else ""
	if view==Page.CHAPTERS and selected>=0:focus="c"+str(selected)
	queue_redraw()

func cancel():
	pointer=-99
	armed=""

func labels()->Dictionary:
	var items:={}
	if view==Page.HOME:
		if saved:items.resume="つづきから"
		items.new_game="はじめから"
		items.chapters="チャプター選択"
		items.gallery="ゲームオーバー一覧"
	elif view==Page.PAUSE:
		items.resume="この章を続ける" if original else "ゲームに戻る"
		if original:items.restore="中断した本編に戻る"
		items.chapters="チャプター選択"
		items.title="タイトルに戻る"
	else:
		items.back="やめる"
		items.reset="はじめから"
	return items

func row(i:int)->Rect2:
	return Rect2(715,122+79*i,505,78)

func cell(i:int)->Rect2:
	return Rect2(49+(i%3)*398,120+186*floori(i/3.),386,176)

func layout():
	hits.clear()
	match view:
		Page.HOME,Page.PAUSE,Page.CONFIRM:
			var items:=labels()
			var x:=390 if view==Page.HOME else (931 if view==Page.PAUSE else 640)
			var y:=396 if view==Page.PAUSE else 387
			if items.size()==4:y-=52
			for key in items:
				hits[key]=Rect2(x-253,y-39,506,78)
				y+=80
		Page.CHAPTERS:
			for i in 6:
				var id:=leaf*6+i
				if id<=book.reached:hits["c"+str(id)]=row(i)
			if selected>=0:hits.jump=JUMP
			if leaf>0:hits.prev=PREV
			if leaf==0:hits.next=NEXT
			hits.back=BACK
		Page.GALLERY:
			for i in 9:
				if book.unlocked(i):hits["g"+str(i)]=cell(i)
			hits.back=BACK
		Page.REPLAY:
			hits.toggle=Rect2(12,595,141,117)
			hits.back=BACK

func blocks()->bool:
	return view in [Page.PAUSE,Page.CHAPTERS,Page.GALLERY,Page.CONFIRM] or (view==Page.REPLAY and stopped)

func pause_game():
	if view!=Page.PLAY or not show_control():return
	game.was_holding=game.down and game.run.mode==Run.Mode.WALK
	game.clear_buttons()
	game.sound.pause(true)
	open(Page.PAUSE)
	game.render_state()

func resume_game(r:Run):
	if r!=game.run:game.switch_run(r)
	saved=null
	game.clear_buttons()
	game.suspended=game.was_holding
	game.sound.pause(game.suspended)
	open(Page.PLAY)
	game.render_state()

func home():
	if view==Page.PAUSE:
		saved=game.run
		var title:=Run.new()
		title.title()
		game.switch_run(title)
	open(Page.HOME)
	game.render_state()

func back():
	match view:
		Page.PAUSE:resume_game(game.run)
		Page.CHAPTERS:
			if origin==Page.PAUSE:resume_game(game.run)
			else:home()
		Page.CONFIRM,Page.GALLERY:home()
		Page.REPLAY:
			var title:=Run.new()
			title.title()
			game.switch_run(title)
			open(Page.GALLERY)
			game.render_state()

func play_chapter(index:int,reset:bool):
	if reset:
		original=null
		saved=null
	elif not original and (saved or origin==Page.PAUSE):
		original=saved if saved else game.run
		original_hold=game.was_holding
	saved=null
	game.was_holding=false
	if game.run.mode!=Run.Mode.TITLE or game.flights.size()>1:game.switch_run(Run.new())
	book.start_at(game.run,index)
	resume_game(game.run)
	if index==0:game.sound.play("cloth",0,-6)

func restore():
	var parked:=original
	original=null
	game.was_holding=original_hold
	resume_game(parked)

func flip(direction:int):
	var n:=leaf+direction
	if n<0 or n>1:return
	leaf=n
	selected=n*6 if n*6<=book.reached else -1
	open(Page.CHAPTERS)

func replay(index:int):
	var film:=Run.new()
	if not book.replay(film,index):return
	game.switch_run(film)
	stopped=false
	open(Page.REPLAY)
	game.sound.tick(film,0.)
	game.render_state()

func act(key:String):
	if not hits.has(key):return
	match key:
		"resume":resume_game(saved if saved else game.run)
		"restore":restore()
		"title":home()
		"new_game":
			if saved:open(Page.CONFIRM)
			else:play_chapter(0,true)
		"reset":play_chapter(0,true)
		"chapters":
			origin=view
			selected=Book.chapter(saved if saved else game.run)
			selected=mini(book.reached,selected)
			leaf=floori(selected/6.)
			open(Page.CHAPTERS)
		"gallery":open(Page.GALLERY)
		"back":back()
		"jump":play_chapter(selected,false)
		"prev":flip(-1)
		"next":flip(1)
		"toggle":
			stopped=not stopped
			game.sound.pause(stopped)
		_:
			if key.begins_with("c"):
				selected=key.substr(1).to_int()
				layout()
				focus="jump"
			elif key.begins_with("g"):replay(key.substr(1).to_int())
	queue_redraw()

func at(pos:Vector2)->String:
	for key in hits:
		if hits[key].has_point(pos):return key
	return ""

func handle(event:InputEvent)->bool:
	var play:=view==Page.PLAY
	if event is InputEventKey:
		if event.echo or not event.pressed:return not play
		var code:int=event.keycode
		if code in [KEY_ESCAPE,KEY_P]:
			if play:pause_game()
			elif view==Page.REPLAY and code==KEY_P:act("toggle")
			else:back()
			return true
		if play:return false
		if code in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]:
			act("toggle" if view==Page.REPLAY and code==KEY_SPACE else focus)
		elif code in [KEY_LEFT,KEY_UP,KEY_RIGHT,KEY_DOWN,KEY_TAB]:
			var dir:=-1 if code in [KEY_LEFT,KEY_UP] else 1
			if view==Page.CHAPTERS and code in [KEY_LEFT,KEY_RIGHT]:
				flip(dir)
			elif not hits.is_empty():
				var keys:=hits.keys()
				focus=keys[posmod(keys.find(focus)+dir,keys.size())]
				queue_redraw()
		return true
	if event is InputEventMouseMotion and not play:
		var next:=at(event.position)
		if next!="" and focus!=next:
			focus=next
			queue_redraw()
		return true
	if not (event is InputEventScreenTouch or (event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT)):
		return not play
	var pos:Vector2=event.position
	if play:
		if event.pressed and CORNER.has_point(pos) and show_control():
			pause_game()
			return true
		return false
	var id:int=event.index if event is InputEventScreenTouch else -1
	if event.canceled:
		if pointer==id:cancel()
	elif event.pressed and pointer==-99:
		pointer=id
		press_at=pos
		armed=at(pos)
		if armed!="":focus=armed
	elif not event.pressed and id==pointer:
		var key:=armed
		cancel()
		var dx:=pos.x-press_at.x
		if view==Page.CHAPTERS and absf(dx)>104 and absf(dx)>absf(pos.y-press_at.y):
			flip(-1 if dx>0 else 1)
		elif not key.is_empty() and at(pos)==key:act(key)
	queue_redraw()
	return true

func type_at(label:String,x:float,y:float,size:int,tint:=PAPER):
	var pos:=Vector2(x-600,y+size*.35)
	draw_string_outline(FONT,pos,label,HORIZONTAL_ALIGNMENT_CENTER,1200,size,4,Color(.04,.02,.045,tint.a*.78))
	draw_string(FONT,pos,label,HORIZONTAL_ALIGNMENT_CENTER,1200,size,tint)

func gem(p:Vector2,c:=PINK):
	draw_colored_polygon(PackedVector2Array([p+Vector2(0,-6),p+Vector2(6,0),p+Vector2(0,6),p+Vector2(-6,0)]),c)

func rule(x:float,y:float,w:float):
	draw_line(Vector2(x-w,y),Vector2(x+w,y),RULE,1.5,true)
	gem(Vector2(x,y))

func lock_at(x:float,y:float):
	draw_arc(Vector2(x,y-3),8,PI,TAU,18,DUST,2,true)
	draw_rect(Rect2(x-11,y-3,22,17),DUST,false,2)
	draw_circle(Vector2(x,y+5),2,DUST)

func arrow(x:float,y:float,d:int,color:Color):
	draw_polyline(PackedVector2Array([Vector2(x-d*5,y-12),Vector2(x+d*6,y),Vector2(x-d*5,y+12)]),color,2.7,true)

func backdrop():
	draw_rect(SCREEN,INK)
	draw_texture_rect(game.stage.props.glow,Rect2(-500,-380,1660,1220),false,Color(.46,.15,.21,.24))
	draw_texture_rect(game.stage.props.grain,SCREEN,true,Color(1,1,1,.06))

func stack():
	if view==Page.PAUSE:
		draw_rect(SCREEN,Color(.035,.017,.044,.53))
		draw_texture_rect(game.stage.props.glow,Rect2(85,-562,1880,1820),false,Color(.047,.023,.055,.99))
		for n in 56:
			draw_rect(Rect2(439+n*15.2,0,16,720),Color(INK,.84*smoothstep(0.,.56,n/55.)))
		type_at("P a u s e",931,123,27,PINK)
		type_at("一 時 停 止",931,197,57)
		var id:=Book.chapter(game.run)
		type_at("%02d   %s"%[id,Book.TITLES[id]],931,265,29,Color("efc7b4"))
		rule(931,304,214)
	elif view==Page.CONFIRM:
		draw_rect(SCREEN,Color(.043,.018,.039,.9))
		type_at("中断した場面が失われます。",640,224,34)
		type_at("はじめからプレイしますか？",640,281,34)
		rule(640,329,190)
	var options:=labels()
	for key in options:
		var p:Vector2=hits[key].get_center()
		var label:String=options[key]
		var on:bool=key==focus
		var size:=36 if label.length()<10 else 33
		if on:
			var space:=FONT.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x*.5+24
			for side in [-1,1]:
				var center:=p+Vector2(space*side,0)
				draw_line(center,center+Vector2(side*52,0),RULE,1.5)
				gem(center)
				draw_texture_rect(game.stage.props.glow,Rect2(center-Vector2(37,37),Vector2(74,74)),false,Color(1,.21,.4,.25))
		type_at(label,p.x,p.y,size,PINK if on else PAPER)

func back_label(label:String):
	var c:=PINK if focus=="back" else PAPER
	arrow(1000,56,-1,c)
	type_at(label,1128,55,28,c)

func chapters():
	backdrop()
	if selected>=0:
		if not covers:covers=Plates.picture("menu_c")
		var source:=Rect2((selected%4)*672,640*floori(selected/4.),672,640)
		draw_texture_rect_region(covers,Rect2(0,0,756,720),source,Color(.93,.85,.87))
		for i in 64:
			var f:=i/63.
			draw_rect(Rect2(496+i*4.1,0,4.8,720),Color(INK,smoothstep(.0,.78,f)))
			draw_rect(Rect2(0,189+i*8.4,711,9.1),Color(INK,.93*smoothstep(.0,.87,f)))
		for i in 32:
			draw_rect(Rect2(0,i*6,710,6),Color(INK,.8*(1.-smoothstep(.06,.96,i/31.))))
		type_at("Chapter   %02d"%selected,147,324,28,PINK)
		var name:String=Book.TITLES[selected]
		var quote:String=Text.WORDS[Book.QUOTES[selected]]
		type_at(name,57+FONT.get_string_size(name,0,-1,48).x*.5,386,48)
		type_at(quote,57+FONT.get_string_size(quote,0,-1,29).x*.5,462,29)
		draw_rect(JUMP,Color("762f46") if focus=="jump" else Color("562437"))
		draw_rect(JUMP,PINK if focus=="jump" else DUST,false,1.6)
		type_at("この章から始める",250,557,34)
		arrow(458,558,1,PAPER)
	elif leaf>0:
		lock_at(328,320)
		type_at("まだ訪れていない場所",328,390,30,DUST)
	draw_line(Vector2(54,78),Vector2(59,39),PINK,4)
	type_at("チャプター選択",243,55,43)
	back_label("タイトルに戻る" if origin==Page.HOME else "ゲームに戻る")
	var parked:Run=original if original else (saved if saved else (game.run if origin==Page.PAUSE else null))
	if parked:
		var place:=Book.chapter(parked)
		gem(Vector2(65,650))
		type_at("中断中   /   %02d  %s"%[place,Book.TITLES[place]],337,650,26)
	for i in 6:
		var index:=leaf*6+i
		var box:=row(i)
		var mid:=box.get_center().y
		var lit:=selected==index
		var on:=focus=="c"+str(index)
		if lit or on:draw_rect(box,Color("482231") if lit else Color("2a1a25"))
		draw_line(box.position,box.position+Vector2(box.size.x,0),RULE,1.2)
		if on:gem(Vector2(box.position.x,mid))
		type_at("%02d"%index,761,mid,27,PINK if lit else DUST)
		if index>book.reached:
			lock_at(834,mid)
			type_at("未到達",935,mid,28,Color("ad9097"))
		else:
			var title:String=Book.TITLES[index]
			type_at(title,805+FONT.get_string_size(title,0,-1,30).x*.5,mid,30,PINK if lit else PAPER)
			if parked and index==Book.chapter(parked):type_at("本編",1171,mid,23,PINK)
			elif original and index==Book.chapter(saved if saved else game.run):type_at("現在地",1166,mid,22,PINK)
	draw_line(Vector2(715,596),Vector2(1220,596),RULE,1.2)
	arrow(870,663,-1,PINK if focus=="prev" else (PAPER if leaf else RULE))
	arrow(1116,663,1,PINK if focus=="next" else (RULE if leaf else PAPER))
	type_at("%d   /   2"%(leaf+1),992,662,27)

func gallery():
	backdrop()
	draw_texture_rect(game.aftermath.ink.texture,Rect2(53,13,166,85),false)
	type_at("ゲームオーバー一覧",430,56,37)
	back_label("タイトルに戻る")
	var count:=0
	for y in [103,666]:
		for i in 50:draw_rect(Rect2(50+24*i,y,11,7),Color("48313b"))
	for i in 9:
		var box:=cell(i)
		var on:=focus=="g"+str(i)
		var known:=book.unlocked(i)
		draw_rect(box,Color("361c29") if on else Color("120e15"))
		var label:="未発見"
		if known:
			count+=1
			label=Text.HINTS[Book.LOSSES[i]][0]
			if not stills:stills=Plates.picture("menu_g")
			var source:=Rect2(384*(i%3),140*floori(i/3.),384,140)
			draw_texture_rect_region(stills,Rect2(box.position,Vector2(386,130)),source)
			arrow(box.end.x-24,box.end.y-24,1,PINK)
		else:
			draw_rect(Rect2(box.position,Vector2(386,130)),Color("211821"))
			lock_at(box.get_center().x,box.position.y+63)
		type_at("%02d"%(i+1),box.position.x+29,box.end.y-24,22,DUST)
		type_at(label,box.get_center().x+4,box.end.y-24,25,PAPER if known else DUST)
		draw_rect(box,PINK if on else RULE,false,3. if on else 1.)
	type_at("%02d  /  09"%count,745,56,31,PINK)
	type_at("見たことのある場面を、もう一度。",640,694,23,DUST)

func control(p:Vector2,play:=false):
	draw_circle(p,32,Color(.03,.015,.04,.68))
	draw_arc(p,31,0,TAU,48,Color(.93,.71,.66,.65),1.7,true)
	if play:
		draw_colored_polygon(PackedVector2Array([p+Vector2(-7,-13),p+Vector2(-7,13),p+Vector2(13,0)]),PAPER)
	else:
		for dx in [-8,3]:draw_rect(Rect2(p+Vector2(dx,-11),Vector2(5,22)),PAPER)

func show_control()->bool:
	return not game.suspended and game.run.mode!=Run.Mode.LIGHT

func _draw():
	match view:
		Page.PLAY:
			if show_control():
				control(Vector2(1221,51))
		Page.CONFIRM,Page.HOME,Page.PAUSE:stack()
		Page.CHAPTERS:chapters()
		Page.GALLERY:gallery()
		Page.REPLAY:
			draw_rect(Rect2(952,14,314,84),Color(.03,.01,.04,.67))
			back_label("一覧に戻る")
			control(Vector2(81,650),stopped)
			var seq=game.run.loss
			draw_rect(Rect2(0,715,1280*seq.time/(seq.finish+2.15),5),PINK)
