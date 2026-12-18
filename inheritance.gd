extends RefCounted

enum Step { LOCKED, LETTER, KEY, NOTE, HOME }
const DESK := Vector2(356,114)
const POCKET := Rect2(93,56,755,54)
const KEY_PANEL := Rect2(150,160,658,218)
const NAME := "The cottage key"
const GOALS := ["Take Maeve the flour","Grandad's envelope","Unlock Grandad's cottage","Read the note on the table","The cottage is yours"]
const HINTS := ["Maeve is waiting at the café across the lough.","Press B to open your backpack. Look in the top pocket for Grandad’s envelope.","Sail to West Pier. Follow the road west and turn north to the cottage door.","There is a folded note on the table to the right of the stove.","Keep the ferry running and make a living from Grandad's oven."]
var step := Step.LOCKED
var drop := 0.0
var showing_key := false
var reading := false
var clicked := false


func restore(value: int) -> void:
	step = clampi(value,Step.LOCKED,Step.HOME)
	drop = 0.0
	showing_key = false
	reading = false
	clicked = false


func pending() -> bool:
	return step in [Step.LETTER,Step.KEY,Step.NOTE]


func open(g) -> void:
	clicked = false
	if step == Step.LETTER:
		step = Step.KEY
		showing_key = true
		drop = 0.85
		g.sound.play("bell",0.35)
	elif step == Step.KEY:
		showing_key = false
		drop = 0
		g.bag_open = false
	elif step == Step.HOME:
		g.bag_open = false
		reading = true


func draw_pocket(g, pad: bool) -> void:
	var o = g.overlay
	o.draw_rect(POCKET,Color("#34565a"))
	o.draw_rect(POCKET,g.GOLD,false,2)
	var p := Vector2(115,69)
	o.draw_rect(Rect2(p,Vector2(44,29)),Color("#f7dca1"))
	o.draw_polyline(PackedVector2Array([p,p+Vector2(22,16),p+Vector2(44,0)]),Color("#8d543c"),2)
	o.draw_circle(p+Vector2(22,14),5,Color("#b54438"))
	var verb := "Open Envelope"
	if step==Step.KEY:
		verb = "Take key" if showing_key else "Back to game"
		draw_key(o,Vector2(185,84))
	elif step==Step.HOME:
		verb = "Read again"
	elif step==Step.NOTE:
		verb = "Find the note"
	g._label(Vector2(257,90),"Grandad's envelope" if step==Step.LETTER else ("Grandad's letter" if step==Step.HOME else "Cottage key"),20)
	var button := "A" if pad else "E"
	var prompt := verb if step==Step.NOTE else button+"    "+verb
	if step==Step.LETTER:
		prompt="2) "+button+" - "+verb
	g._label(Vector2(578,90),prompt,18,g.GOLD)
	if showing_key:
		var t := 1.0-drop/0.85
		o.draw_rect(KEY_PANEL,g.INK)
		o.draw_rect(KEY_PANEL,g.GOLD,false,2)
		draw_key(o,Vector2(451,176+65*t*t))
		g._label(Vector2(249,303),"This must be Grandad's cottage key.",25)
		g._label(Vector2(337,345),"A   Take the key" if pad else "E   Take the key",19,g.GOLD)


func draw_key(o: Node2D, p: Vector2) -> void:
	var brass := Color("#ffd079")
	o.draw_circle(p,12,brass)
	o.draw_circle(p,7,Color("#684034"))
	o.draw_rect(Rect2(p+Vector2(10,-3),Vector2(37,6)),brass)
	o.draw_rect(Rect2(p+Vector2(32,2),Vector2(5,7)),brass)
	o.draw_rect(Rect2(p+Vector2(42,2),Vector2(5,11)),brass)


func draw_note(g) -> void:
	var o = g.overlay
	o.draw_rect(Rect2(0,0,960,540),Color("#0c1a21d9"))
	o.draw_rect(Rect2(95,29,770,482),Color("#f5e1b5"))
	o.draw_rect(Rect2(105,39,750,462),Color("#b3824c"),false,2)
	var ink := Color("#483533")
	var salutation := "Dear granddaughter," if g.character_style==0 else "Dear grandson,"
	g._label(Vector2(146,89),salutation,26,ink)
	var lines := [
		"If you're reading this, I'm no longer around. I loved this wee",
		"corner of Northern Ireland, and I know you do too.",
		"The cottage is yours. So is the boat. There's no bridge across",
		"the lough. When the ferry stops, Rosie misses her post and",
		"Maeve can't get flour. Will you keep the run going for me?",
		"That oven earned us a living once. Try a loaf in it. You'll find",
		"there's a warm welcome at most doors if you bring fresh bread.",
		"Mind yourself, %s. I'm proud of you." % g.player_name]
	for i in lines.size():
		g._label(Vector2(146,132+i*29+(13 if i>=2 else 0)+(13 if i>=5 else 0)+(10 if i>=7 else 0)),lines[i],19,ink)
	g._label(Vector2(146,427),"With love, Grandad",25,ink)
	g._label(Vector2(146,478),"B   Keep in backpack",16,ink)
	g._label(Vector2(613,478),"E / A   Fold letter",16,ink)


func desk(g) -> void:
	var p := DESK-Vector2(0,51)
	g.draw_rect(Rect2(p+Vector2(-13,-3),Vector2(28,11)),Color("#452520a0"))
	g._sprite_pixels(g,p-Vector2(13,6),[
		"..########################..",
		"..#LYyyyyyyyyyyyyyyyyyyYL#..",
		".#LYYLLyyyyyyyyyyyyyyLLYYL#.",
		".#LLYyyLLLyyyyyyyyLLLyyYLL#.",
		".#LLLYyyyyLLyyyyLLyyyyYLLL#.",
		"#LLLLLLyyyyyRrrRyyyyyLLLLLL#",
		"#LLLLyyyyyLRRwrRRyyyyyyLLLL#",
		"#LLyyyyLLLyRrrrRLLLLyyyyyLL#",
		"#yyLLLLLLLLLrrrLLLLLLLLLLyy#",
		"#LLLLLLLLLLLLLLLLLLLLLLLLLL#",
		"############################"],
		{"#":Color("#5f3226"),"L":Color("#f9e3af"),"Y":Color("#ffeba9"),"y":Color("#bd8858"),"R":Color("#8d2023"),"r":Color("#cd3924"),"w":Color("#ffaf62")},false)
	var spark := p+Vector2(10,-10)
	var size := 1+roundi(2.0*(1+sin(g.time*4)))
	g.draw_rect(Rect2(spark-Vector2(0,size),Vector2(1,2*size+1)),Color("#fff6a0"))
	g.draw_rect(Rect2(spark-Vector2(size,0),Vector2(2*size+1,1)),Color("#fff6a0"))
