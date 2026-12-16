extends RefCounted

const TITLE := "The Other Side"
const SCENES := ["tape_found","tape_copied","tape_play"]
const RECORDER := Vector2(351,116)
const PLAY := "Play Leah's cassette"
const PEOPLE := [14,13,11,14]
const TASKS := ["Ask Leah about her tape","Find Bert near West Pier","Find Owen in Hazel Wood","Take the label back to Leah","Play the tape at the cottage","Side B is yours to keep."]
const CLUES := [
	"Leah has a recording of your grandad. She walks Market Street on Eastshore.",
	"Bert knew the ferry signals. Ask him what two short bells meant. He often shelters by the shop.",
	"Follow the lane north of the mill on Home Island. Ask Owen about the first hazels.",
	"Take the scrap of paper to Leah on Market Street. She has a spare cassette.",
	"Look on the kitchen table between the cupboard and the oven. Press play.",
	"Listen again any time at the kitchen table."
]
const ACTIONS := ["Ask Leah about the tape","Ask Bert about two bells","Ask Owen about the hazels","Give Leah the label"]
var step := 0


func available(g) -> bool:
	return g.cafe_open and not g.legacy.pending() and (step>0 or g.book.hearts.get("Leah",0)>=3)


func entry() -> Array:
	return [TITLE,TASKS[step],step==5,CLUES[step]]


func berth(g) -> Vector2:
	return g.EAST_BERTH if step in [0,3] else g.WEST_BERTH


func target(g) -> Vector2:
	if step>=4:
		return g.COTTAGE_DOOR
	return g.Town.position(PEOPLE[step],g.minutes)


func prompt(g) -> String:
	if step<4 and available(g) and g.player.distance_to(target(g))<29:
		return ACTIONS[step]
	return ""


func meet(g) -> void:
	var who: String = g.Town.NAMES[PEOPLE[step]]
	# Honour the neighbour's five-heart gift even if this meeting replaces a greeting.
	var gift: bool = g.Town.ferry_gift(g,who)
	g.book.greet(who,g._day())
	match step:
		0: g._start_scene("tape_found")
		1:
			step=2
			g.sound.play("bell",0.6)
			g._talk("BERT","Two bells? That wasn't a signal. It was Owen with a teaspoon. Your grandad had him up in Hazel Wood pretending to be a boat.")
		2:
			step=3
			g._talk("OWEN","Aye, we were making a tape for a wee one who'd gone away. Here's the label. Kept it in my seed tin all these years. Give it to Leah.")
		3: g._start_scene("tape_copied")
	if gift:
		g._show_notice(who+" gave 5 coins for the ferry fund")


func complete(g, scene: String) -> void:
	if scene=="tape_found" and step==0:
		step=1
		g.tracked=TITLE
		g.mournes.tracking=""
	elif scene=="tape_copied" and step==3:
		step=4
	elif scene=="tape_play" and step==4:
		step=5
		if g.tracked==TITLE:
			g.tracked=""
	else:
		return
	g._show_notice(TASKS[step])


func desk(g) -> void:
	var at := Vector2(336,51)
	g.draw_rect(Rect2(at+Vector2(2,3),Vector2(30,14)),Color("#45212ad9"))
	g.draw_rect(Rect2(at,Vector2(30,15)),g.INK)
	g.draw_rect(Rect2(at+Vector2(1,1),Vector2(28,12)),Color("#6b6c71"))
	g.draw_rect(Rect2(at+Vector2(5,-3),Vector2(20,1)),g.INK)
	for x in [5,25]:
		g.draw_line(at+Vector2(x,-3),at+Vector2(x,0),g.INK,1)
		g.draw_circle(at+Vector2(x,7),4,g.INK)
		g.draw_circle(at+Vector2(x,7),2,Color("#43454c"))
	g.draw_rect(Rect2(at+Vector2(10,4),Vector2(10,7)),g.INK)
	g.draw_rect(Rect2(at+Vector2(11,5),Vector2(8,3)),g.IVORY)
	g.draw_rect(Rect2(at+Vector2(9,1),Vector2(3,2)),Color("#e25741"))
	if step==4:
		g.draw_circle(at+Vector2(15,-7+roundf(sin(g.time*3))),3,g.GOLD)


func film(g, beat: Array) -> void:
	var o=g.overlay
	var t: float = g.time
	var ink := Color("#172435")
	var paper := Color("#ffedc5")
	var playing: bool = g.chapter.scene=="tape_play"
	o.draw_texture_rect(g.memory.DAWN,Rect2(-20,-90,1000,562),false,Color("#8e816e"))
	o.draw_rect(Rect2(223,50,536,288),Color("#1a192189"))
	o.draw_rect(Rect2(212,39,536,288),ink)
	o.draw_rect(Rect2(218,45,524,276),Color("#394659"))
	o.draw_rect(Rect2(237,60,486,204),paper)
	for i in 3:
		o.draw_rect(Rect2(237,199+i*17,486,17),[Color("#efba50"),Color("#e68643"),Color("#bb4b3b")][i])
	g._label(Vector2(257,98),"B    /    A wee bit of home" if playing else "A    /    Eastshore interviews",23,ink)
	g._label(Vector2(629,98),"C60",21,ink)
	o.draw_rect(Rect2(262,113,436,2),ink)
	o.draw_rect(Rect2(311,130,338,97),ink)
	o.draw_rect(Rect2(420,156,120,45),Color("#867565"))
	for x in [369,591]:
		var centre := Vector2(x,178)
		o.draw_circle(centre,42,Color("#302736"))
		o.draw_circle(centre,27,paper)
		o.draw_circle(centre,20,ink)
		for tooth in 6:
			var angle := tooth*TAU/6+t*(1.9 if playing else 0.4)
			o.draw_circle(centre+Vector2.from_angle(angle)*19,4,paper)
	for i in 11:
		o.draw_rect(Rect2(429+10*i,173,2,12 if i%5==0 else 6),paper)
	for x in [227,733]:
		for y in [53,311]:
			o.draw_circle(Vector2(x,y),5,ink)
			o.draw_line(Vector2(x-2,y),Vector2(x+2,y),paper,1)
	o.draw_rect(Rect2(316,276,328,45),ink)
	for x in [346,614]:
		o.draw_circle(Vector2(x,298),12,Color("#627381"))
		o.draw_circle(Vector2(x,298),7,ink)
	g._label(Vector2(416,306),"LOUGHSIDE",19,paper)
	g._draw_story(beat[0],beat[1])
