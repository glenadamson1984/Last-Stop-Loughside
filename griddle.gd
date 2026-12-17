extends RefCounted

const AT := Vector2(-32,251)
const TITLE := "Four Corners"
const COOK := "Turn soda farls with Colm"
const ARROWS := ["move_up","move_right","move_down","move_left"]
const LABELS := ["UP","RIGHT","DOWN","LEFT"]
const RECIPES := [[0,2,1,3],[1,2,3,0],[2,1,0,3],[3,1,2,0]]
const FIRST := [
	"Listen to the crust crack. Your granny wrapped hers in a tea towel. There was a clean towel in this house for all of ten minutes on a Saturday.",
	"I'll split mine with a fork like Colm does. I tried it with a spoon yesterday and the whole thing shot into the coal bucket.",
	"Four wee triangles make a whole loaf. If we stamped them on the bags everybody would know which ones came from our house."]
const AGAIN := [
	"I've the butter out already. I can smell that griddle from the garden.",
	"Can I have the one with the wee black corner? That's the crunchiest bit.",
	"Cookie's learnt the sound of that paper. She was at the door before you got to the gate."]
var cooked := -1
var parcel := false
var family := 0
var turned := 0
var retry := false

func save() -> Dictionary:
	return {"cooked":cooked,"parcel":parcel,"family":family}

func restore(data: Dictionary) -> void:
	cooked=data.get("cooked",-1)
	parcel=data.get("parcel",false)
	family=data.get("family",0)
	turned=0
	retry=false

func open(g) -> bool:
	return g.bakery.staff>=2 and fposmod(g.minutes,1440.0)>=420 and fposmod(g.minutes,1440.0)<1020

func available(g) -> bool:
	return not parcel and cooked!=g._day()

func entry(g) -> Array:
	var label := "Visit Colm   •   07:00 to 17:00"
	if parcel:
		label="Bring farls to "+next_name(g)
	elif cooked==g._day():
		label="Return to Colm tomorrow"
	if family==7:
		label="Four corners on the window bag"
	var hint := "Turn the farls beside the bakery. Share each lunch by chatting with a different member of your family at the cottage or in the garden."
	if family==7:
		hint="The first stamped loaf you sell to Niall each day earns three extra coins. You can still make lunch with Colm."
	return [TITLE,label,family==7,hint]

func visit(g) -> void:
	if available(g):
		turned=0
		retry=false
		g._start_scene("farls")
	elif parcel:
		g._talk("COLM","Take those home. Talk to Laura or one of the children to share them. Mind you, Cookie will claim she's one of the children.")
	else:
		g._talk("COLM","The griddle's off for today. I'll have another round ready between seven and five tomorrow.")

func flip(g) -> void:
	var side: int=RECIPES[g._day()%4][turned]
	for i in 4:
		if not Input.is_action_just_pressed(ARROWS[i]):
			continue
		retry=i!=side
		if retry:
			g.sound.play("till",0.19,0.7)
			return
		g.sound.play("till",0.4,1.0+turned*0.13)
		turned+=1
		if turned==4:
			g._advance_scene()
		return

func pack_lunch(g) -> void:
	if turned!=4 or not available(g):
		return
	cooked=g._day()
	parcel=true
	if family!=7 and g.tracked=="":
		g.tracked=TITLE
	g.health=minf(100,g.health+20)
	g._show_notice("Warm farls   •   Chat with family to share")

func share(g,i: int) -> void:
	parcel=false
	var fresh := (family & (1<<i))==0
	family |= 1<<i
	if fresh and family==7:
		if g.tracked==TITLE:
			g.tracked=""
		g._talk(g.Family.NAMES[i].to_upper(),["Look at the bags. One wee corner each, round the old stamp. Niall wants them in his window. He's put another coin on the price.",
			"I cut the stamp out of a spud. Sophie did the red bits. Niall liked the four corners so much he's giving us another coin for the window loaf.",
			"One wee corner each! Joshua cut the stamp and I did the red bits. Niall said he'd pay an extra coin. Cookie got ink on her nose."][i])
		g._show_notice("Family stamp   •   First stamped loaf now earns 3 extra coins")
		return
	g._talk(g.Family.NAMES[i].to_upper(),FIRST[i] if fresh else AGAIN[i])
	if family!=7:
		g._show_notice("Next lunch   •   Share with "+next_name(g))

func next_name(g) -> String:
	for i in 3:
		if (family & (1<<i))==0:
			return g.Family.NAMES[i]
	return "family"

func draw(g) -> void:
	if not open(g):
		return
	g._draw_avatar(AT,Vector2.DOWN,0,g,3,true)
	g.draw_rect(Rect2(AT+Vector2(-6,-23),Vector2(12,3)),g.IVORY)
	g.draw_rect(Rect2(AT+Vector2(-4,-26),Vector2(8,4)),g.IVORY)
	g.draw_rect(Rect2(AT+Vector2(-4,-11),Vector2(8,7)),g.IVORY)
	var stand := AT+Vector2(15,0)
	g.draw_rect(Rect2(stand+Vector2(-11,-6),Vector2(22,9)),Color("#633926"))
	g.draw_rect(Rect2(stand+Vector2(-12,-7),Vector2(24,4)),Color("#e6a662"))
	g.draw_rect(Rect2(stand+Vector2(-8,-8),Vector2(19,4)),g.INK)
	if available(g):
		for i in 3:
			g.draw_rect(Rect2(stand+Vector2(-7+i*5,-9),Vector2(4,3)),g.GOLD)
		g.draw_circle(AT+Vector2(0,-34+sin(g.time*4)*2),3,g.GOLD)

func film(g,beat: Array) -> void:
	var o=g.overlay
	var recipe: Array=RECIPES[g._day()%4]
	for y in 12:
		o.draw_rect(Rect2(0,48*y,960,48),Color("#613427"))
		o.draw_rect(Rect2(0,48*y,960,44),Color("#995738" if y%2 else "#8a4933"))
		for j in 7:
			o.draw_rect(Rect2((y*89+j*127)%955,48*y+12+j*3,63,3),Color("#70342177"))
	o.draw_rect(Rect2(427,166,435,46),g.INK)
	o.draw_rect(Rect2(678,172,178,31),Color("#543839"))
	o.draw_rect(Rect2(701,175,132,5),Color("#a75a37"))
	var centre := Vector2(465,185)
	for j in 3:
		o.draw_circle(centre,170-j*7,[g.INK,Color("#627077"),Color("#313542")][j])
	for side in 4:
		var angle := side*PI/2
		var done := recipe.find(side)<turned
		var selected: bool=g.chapter.beat==1 and recipe[turned]==side
		var gap := 10.0+sin(g.time*6)*3 if selected else 5.0
		var at := centre+Vector2.UP.rotated(angle)*gap
		var crust := PackedVector2Array([at])
		for j in 17:
			crust.append(at+Vector2.UP.rotated(angle-PI/4+PI*j/32)*133)
		o.draw_colored_polygon(crust,Color("#df8b3b" if done else "#ffe1a0"))
		crust.append(at)
		o.draw_polyline(crust,g.IVORY if selected else Color("#894725"),5)
		for j in 22:
			var spot := at+Vector2.UP.rotated(angle-0.6+(j*23%31)*0.04)*(38+j*41%88)
			o.draw_rect(Rect2(spot,Vector2(7,5)),Color("#86432b" if done else "#e6b062"))
		var p := centre+Vector2.UP.rotated(angle)*88
		o.draw_rect(Rect2(p-Vector2(38,16),Vector2(76,32)),g.INK)
		g._label(p-Vector2(30,-6),"DONE" if done else LABELS[side],17,g.GOLD if selected else g.IVORY)
	o.draw_rect(Rect2(36,96,225,162),g.INK)
	g._label(Vector2(58,132),"COLM'S GRIDDLE",20,g.GOLD)
	g._label(Vector2(58,172),"%d / 4 turned"%turned,20,g.IVORY)
	g._label(Vector2(58,218),("Try " if retry else "Turn ")+LABELS[recipe[turned]] if turned<4 else "Ready to share",21,g.GOLD)
	var line: String=beat[1]
	if cooked>=0 and g.chapter.beat==0:
		line=["I carried the buttermilk up that hill again this morning. Aye, the same jug. The line's still there.",
			"Moira says I talk to the griddle. I do. It knows when to keep its mouth shut.",
			"Your grandad had a trick for keeping the farls warm on the ferry. He put them under his cap. Never knew whether to believe him.",
			"I tried making a square one for the lunch tins. Your granny would have put me out on the road."][g._day()%4]
	elif g.chapter.beat==2 and family==7:
		line="Four corners, same as the bags in Niall's window. Take these home before the butter sets."
	g._draw_story(beat[0],line)
