extends RefCounted

# The calendar stores absolute days so a missed or completed year can never
# supply next year's stamps. Keepsakes survive the end of the event.
const DATES := [82,108]
const TITLES := ["Turnip Night","The Christmas Parcel"]
const SQUARE := Vector2(2023,793)
const LAMPS := [Vector2(1816,798),Vector2(2186,798),Vector2(2426,798)]
const OPEN := ["turnip_start","parcel_start"]
const END := ["turnip_end","parcel_end"]
const TRAIL := ["Follow the paw prints","Find the hare that sings","Find the doctor's light"]
const CLUES := [
	"The school lanterns are by the pub, vets and surgery. First up, a dog with a sore paw.",
	"Follow the music. Which hare has a fiddle and serves a pint?",
	"Who'd put a plaster on a turnip? Look for the last lantern by the surgery."
]
const LABELS := ["Give Dr Dev the woolly hat","Give Grace the blanket","Give Seamus the biscuits"]
const GIFTS := [
	"Half the island's seen my ears this winter. Bless you. Next one's for a patient with four legs and a wet nose.",
	"The wee stray will sleep warm tonight. Last parcel's for the man who plays the spoons at the Copper Hare.",
	"Shortbread! That's your grandad's tin. Bring it back to the square, will ye? There's something under the lining."
]
const RECIPIENTS := [6,3,0]
const ORDER := [1,0,2]
var date := -1
var step := 0
var keepsakes := 0


func save() -> Dictionary:
	return {"date":date,"step":step,"keepsakes":keepsakes}


func restore(data: Dictionary) -> void:
	date=data.get("date",-1)
	step=clampi(data.get("step",0),0,5)
	keepsakes=clampi(data.get("keepsakes",0),0,3)


func today(g) -> int:
	if not g.cafe_open or g.legacy.pending():
		return -1
	return DATES.find(g._day()%112)


func sync(g) -> void:
	if date!=g._day():
		date=g._day()
		step=0
	if g.tracked in TITLES and (today(g)!=TITLES.find(g.tracked) or step==5):
		g.tracked=""


func objective(g) -> String:
	if step==0:
		return TITLES[today(g)]+" at Market Square"
	if step==4:
		return "Return to Market Square"
	if step==5:
		return "See you next year!"
	return TRAIL[step-1] if today(g)==0 else LABELS[step-1]


func entry(g) -> Array:
	var hint := "Today only. Find the fountain between the pub and vets in Eastshore. Come back before midnight."
	if step in [1,2,3]:
		hint=CLUES[step-1] if today(g)==0 else "Take the parcels inside the surgery, vets and pub, in order. Speak to the person at the counter."
	elif step==4:
		hint="Meet Erin by the fountain for the last surprise."
	return [TITLES[today(g)],objective(g),step==5,hint]


func target(g) -> Vector2:
	if step in [1,2,3]:
		return LAMPS[ORDER[step-1]] if today(g)==0 else g.Town.DOORS[RECIPIENTS[step-1]/3]
	return SQUARE


func prompt(g) -> String:
	if today(g)<0 or step==5:
		return ""
	if g.player.distance_to(SQUARE)<23:
		return "Meet Erin" if step in [0,4] else "Ask Erin for a hint"
	if today(g)==0 and step>0:
		for at: Vector2 in LAMPS:
			if g.player.distance_to(at)<22:
				return "Check turnip lantern"
	return ""


func interact(g) -> void:
	var kind := today(g)
	if step==0 or step==4:
		g._start_scene(OPEN[kind] if step==0 else END[kind])
		return
	if kind==0 and g.player.distance_to(target(g))<22:
		step+=1
		g.sound.play("bell",0.5,1.0+step*0.1)
		g._talk("THE LANTERN",CLUES[step-1] if step<4 else "All three are lit. There's a fourth glow back at the fountain.")
	else:
		g._talk("ERIN",entry(g)[3])


func delivery(g, visitor: int) -> bool:
	return today(g)==1 and step in [1,2,3] and visitor==RECIPIENTS[step-1]


func give(g, visitor: int) -> void:
	var who: String = g.Town.NAMES[visitor]
	var gift: bool = g.Town.ferry_gift(g,who)
	g._talk(who.to_upper(),GIFTS[step-1]+(" Here’s five coins for the ferry fund." if gift else ""))
	step+=1
	g.sound.play("bell",0.4,1.5)


func complete(g, scene: String) -> void:
	if scene in OPEN and step==0:
		step=1
		g.tracked=TITLES[today(g)]
		g.mournes.tracking=""
		g._show_notice(objective(g))
	elif scene in END and step==4:
		step=5
		keepsakes |= 1<<today(g)
		g.coins+=12
		sync(g)
		g.sound.play("bell")
		g._show_notice("12 coins   •   A keepsake for your cottage")


func token(o, at: Vector2, winter: bool, lit := true) -> void:
	var ink := Color("#392538")
	var wax := Color("#ffe778") if lit else ink
	o.draw_rect(Rect2(at+Vector2(-9,-3),Vector2(18,4)),Color("#18253678"))
	if not winter:
		o.draw_rect(Rect2(at+Vector2(-8,-12),Vector2(16,10)),ink)
		o.draw_rect(Rect2(at+Vector2(-6,-14),Vector2(12,14)),ink)
		o.draw_rect(Rect2(at+Vector2(-7,-11),Vector2(14,8)),Color("#c86838"))
		o.draw_rect(Rect2(at+Vector2(-5,-13),Vector2(10,12)),Color("#df8041"))
		o.draw_rect(Rect2(at+Vector2(-6,-11),Vector2(11,8)),Color("#ec9a52"))
		o.draw_rect(Rect2(at+Vector2(-5,-14),Vector2(10,3)),Color("#955066"))
		o.draw_rect(Rect2(at+Vector2(-2,-17),Vector2(3,4)),Color("#668342"))
		o.draw_rect(Rect2(at+Vector2(0,-16),Vector2(4,2)),Color("#97b243"))
		for x in [-5,2]:
			o.draw_rect(Rect2(at+Vector2(x,-10),Vector2(3,3)),ink)
			o.draw_rect(Rect2(at+Vector2(x,-9),Vector2(2,2)),wax)
		o.draw_rect(Rect2(at+Vector2(-4,-5),Vector2(8,2)),ink)
		o.draw_rect(Rect2(at+Vector2(-3,-5),Vector2(6,1)),wax)
		return
	o.draw_rect(Rect2(at+Vector2(-8,-14),Vector2(16,14)),ink)
	o.draw_rect(Rect2(at+Vector2(-7,-13),Vector2(14,12)),Color("#bc3553"))
	o.draw_rect(Rect2(at+Vector2(-7,-12),Vector2(14,4)),Color("#912741"))
	o.draw_rect(Rect2(at+Vector2(-9,-14),Vector2(18,4)),Color("#217369"))
	o.draw_rect(Rect2(at+Vector2(-1,-16),Vector2(3,15)),wax)
	for x in [-5,2]:
		o.draw_rect(Rect2(at+Vector2(x,-17),Vector2(4,3)),wax)
		o.draw_rect(Rect2(at+Vector2(x+1,-16),Vector2(2,1)),ink)


func draw(g) -> void:
	var kind := today(g)
	if kind<0:
		return
	g._draw_avatar(SQUARE-Vector2(0,12),Vector2.DOWN,0,g,25)
	for side in [-1,1]:
		token(g,SQUARE+Vector2(side*19,-10),kind==1)
	if kind==0:
		for i in 3:
			token(g,LAMPS[i],false,step>ORDER.find(i)+1)


func film(g, beat: Array, pan: float) -> void:
	var o=g.overlay
	var winter := today(g)==1
	var offset := roundf(40*pan)
	o.draw_rect(Rect2(0,0,960,540),Color("#14263b" if winter else "#292038"))
	for i in 3:
		o.draw_texture_rect_region(g.Town.FRONT,Rect2(-44+350*i+offset,-75,350,380),g.Town.facade(i),Color("#98acd2" if winter else "#bf7f87"))
	o.draw_rect(Rect2(0,291,960,249),Color("#aac7d2" if winter else "#57404b"))
	for i in 70:
		var y := fposmod(i*71+g.time*(30+i%18),355) if winter else 52+13*sin(i*0.38)
		o.draw_rect(Rect2(i*14,y,4 if winter else 7,5),Color.WHITE if winter else g.GOLD)
	o.draw_set_transform(Vector2(458+offset,339),0,Vector2(5,5))
	g._draw_avatar(Vector2(-19,0),Vector2.RIGHT,0,o,0)
	g._draw_avatar(Vector2(17,0),Vector2.LEFT,0,o,25)
	for x in [-67,0,67]:
		token(o,Vector2(x,2),winter)
	o.draw_set_transform(Vector2.ZERO)
	g._draw_story(beat[0],beat[1])
