extends RefCounted

# The calendar stores absolute days so a missed or completed year can never
# supply next year's stamps. Keepsakes survive the end of the event.
const DATES := [82,108,8]
const TITLES := ["Turnip Night","The Christmas Parcel","The Spring Tasting"]
const BELLS := "Five Little Bells"
const TASKS := [TITLES[0],TITLES[1],TITLES[2],BELLS]
const SQUARE := Vector2(2023,793)
const LAMPS := [Vector2(1816,798),Vector2(2186,798),Vector2(2426,798)]
const OPEN := ["turnip_start","parcel_start","tasting_start"]
const END := ["turnip_end","parcel_end","tasting_end"]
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
const ENCORE := ["hollow_bells","harbour_bells"]
const CHOIR := [Vector2(-152,45),Vector2(-86,36),Vector2(77,23),Vector2(130,48),Vector2(181,23)]
const TUNES := [[1.0,1.1892,1.4983,1.0595,1.0],[1.0,1.2599,1.4983,1.6818,1.4983]]
const LINES := [
	["I carved the headmaster out of a turnip. He gave me full marks for the ears.",
	"I painted eyes on the back of mine. Now it can mind the house while we're out.",
	"That's a real spider. Charged me two flies to sit there.",
	"Don't eat the apple in my pocket. That's my spare set of vampire teeth.",
	"I heard a giant in the hills. Mam says it's the bins. The bins don't whistle."],
	["Miss says I've to ring the low bell. Fair enough. I can't reach the high one.",
	"I drew a map for Santa. He missed our house last year and left everything at Granny's.",
	"Our angel's wearing a woolly hat. There's a terrible draught up that tree.",
	"Me da's wrapped a bicycle in the hall. Says it's a book. With pedals.",
	"I've kept my bell quiet all morning. The baby was asleep on the ferry."]
]
var voices := 0
var played := false
var date := -1
var step := 0
var keepsakes := 0


func save() -> Dictionary:
	return {"voices":voices,"played":played,"date":date,"step":step,"keepsakes":keepsakes}


func restore(data: Dictionary) -> void:
	voices=clampi(data.get("voices",0),0,31)
	played=data.get("played",false)
	date=data.get("date",-1)
	step=clampi(data.get("step",0),0,5)
	keepsakes=clampi(data.get("keepsakes",0),0,7)


func today(g) -> int:
	if not g.cafe_open or g.legacy.pending():
		return -1
	return DATES.find(g._day()%112)


func sync(g) -> void:
	if date!=g._day():
		date=g._day()
		voices=0
		played=false
		step=0
	if g.tracked==BELLS and (today(g)<0 or step!=5 or played):
		g.tracked=""
	if g.tracked in TITLES and (today(g)!=TITLES.find(g.tracked) or step==5):
		g.tracked=""


func next_bell() -> int:
	for i in 5:
		if not (voices & (1<<i)):
			return i
	return -1


func choir_entry(g) -> Array:
	var count := 0
	for i in 5:
		if voices & (1<<i):
			count+=1
	var next := next_bell()
	var task := "Give Erin the nod at the fountain"
	if next>=0:
		task="Find "+g.Civic.NAMES[next+1]+"   •   %d/5 bells"%count
	var hint := "Meet the pupils with notes over their heads in Market Square. Any order will do. Speak to Erin before midnight."
	return [BELLS,"The bells rang out across the lough." if played else task,played,hint]


func objective(g) -> String:
	if step==0:
		return TITLES[today(g)]+" at Market Square"
	if step==4:
		return "Return to Market Square"
	if step==5:
		return choir_entry(g)[1] if g.tracked==BELLS else "See you next year!"
	if today(g)==SPRING:
		return ORDERS[step-1]
	return TRAIL[step-1] if today(g)==0 else LABELS[step-1]


func entry(g) -> Array:
	var hint := "Today only. Find the fountain between the pub and vets in Eastshore. Come back before midnight."
	if step in [1,2,3]:
		hint=GUIDE[step-1] if today(g)==SPRING else CLUES[step-1] if today(g)==0 else "Take the parcels inside the surgery, vets and pub, in order. Speak to the person at the counter."
	elif step==4:
		hint="Meet Erin by the fountain for the last surprise."
	return [TITLES[today(g)],objective(g),step==5,hint]


func target(g) -> Vector2:
	if today(g)==SPRING:
		return SQUARE+CHOIR[JUDGES[step-1]] if step in [1,2,3] else SQUARE
	if step==5 and next_bell()>=0:
		return SQUARE+CHOIR[next_bell()]
	if step in [1,2,3]:
		return LAMPS[ORDER[step-1]] if today(g)==0 else g.Town.DOORS[RECIPIENTS[step-1]/3]
	return SQUARE


func singer(g) -> int:
	for i in CHOIR.size():
		if g.player.distance_to(SQUARE+CHOIR[i])<19:
			return i
	return -1


func prompt(g) -> String:
	if today(g)<0:
		return ""
	if today(g)==SPRING:
		return spring_prompt(g)
	var i := singer(g)
	if i>=0:
		return "Talk to "+g.Civic.NAMES[i+1]
	if step==5:
		if voices==31 and not played and g.player.distance_to(SQUARE)<23:
			return "Conduct the school bells"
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
	if kind==SPRING:
		spring_serve(g)
		return
	var i := singer(g)
	if i>=0:
		var line: String = LINES[kind][i]
		if step==5 and not played:
			voices |= 1<<i
			var count := 0
			for n in 5:
				if voices & (1<<n):
					count+=1
			line+=(" All five bells! Go and give Erin the nod." if count==5 else " Find all five bells by the fountain.   %d/5"%count)
		g.sound.play("bell",0.5,TUNES[kind][i])
		g._talk(g.Civic.NAMES[i+1].to_upper(),line)
		return
	if step==5:
		if voices==31 and not played:
			g._start_scene(ENCORE[kind])
		return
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
	if scene in ENCORE and not played:
		played=true
		sync(g)
		g._show_notice("The school bells   •   See you next year!")
	elif scene in OPEN and step==0:
		step=1
		g.tracked=TITLES[today(g)]
		g.mournes.tracking=""
		g._show_notice(objective(g))
	elif scene in END and step==4:
		step=5
		keepsakes |= 1<<today(g)
		if today(g)==SPRING:
			played=true
			g.coins+=30
			sync(g)
			g.sound.play("bell")
			g._show_notice("30 coins   •   Spring ribbon for the cottage")
			return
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
	g.Civic.child(g,0,SQUARE-Vector2(0,12),Vector2.DOWN)
	for i in CHOIR.size():
		var at: Vector2 = SQUARE+CHOIR[i]
		g.Civic.child(g,i+1,at,Vector2.DOWN)
		if kind!=SPRING and step==5 and not (voices & (1<<i)):
			note(g,at-Vector2(0,24),g.GOLD)
	if kind==SPRING:
		fair(g)
		return
	if step==5 and voices==31 and not played:
		note(g,SQUARE-Vector2(0,36),g.GOLD)
	for side in [-1,1]:
		token(g,SQUARE+Vector2(side*19,-10),kind==1)
	if kind==0:
		for i in 3:
			token(g,LAMPS[i],false,step>ORDER.find(i)+1)


func note(o,at: Vector2,tint: Color) -> void:
	o.draw_rect(Rect2(at+Vector2(-2,-6),Vector2(9,10)),Color("#202438"))
	o.draw_rect(Rect2(at,Vector2(4,2)),tint)
	o.draw_rect(Rect2(at+Vector2(3,-4),Vector2(1,5)),tint)
	o.draw_rect(Rect2(at+Vector2(3,-4),Vector2(3,2)),tint)


func ring(g, delta: float) -> void:
	if g.chapter.beat!=0:
		return
	if today(g)==0 and g.chapter.elapsed<2.35 and g.chapter.elapsed+delta>=2.35:
		g.sound.play("bell",0.48,0.5)
	for i in 5:
		var strike := 0.25+0.38*i
		if g.chapter.elapsed<strike and g.chapter.elapsed+delta>=strike:
			g.sound.play("bell",0.55,TUNES[today(g)][i])


func film(g, beat: Array, pan: float) -> void:
	var o=g.overlay
	if today(g)==SPRING:
		tasting(g,beat,pan)
		return
	var winter := today(g)==1
	var offset := roundf(40*pan)
	o.draw_rect(Rect2(0,0,960,540),Color("#14263b" if winter else "#292038"))
	for i in 3:
		o.draw_texture_rect_region(g.Town.FRONT,Rect2(-44+350*i+offset,-75,350,380),g.Town.facade(i),Color("#98acd2" if winter else "#bf7f87"))
	o.draw_rect(Rect2(0,291,960,249),Color("#aac7d2" if winter else "#57404b"))
	for i in 70:
		var y := fposmod(i*71+g.time*(30+i%18),355) if winter else 52+13*sin(i*0.38)
		o.draw_rect(Rect2(i*14,y,4 if winter else 7,5),Color.WHITE if winter else g.GOLD)
	if g.chapter.scene in ENCORE:
		for i in 5:
			var elapsed: float = g.chapter.elapsed-0.25-i*0.38
			var ringing: bool = g.chapter.beat==0 and elapsed>=0 and elapsed<0.38
			var lift := roundf(12*sin(elapsed*PI/0.38)) if ringing else 0.0
			o.draw_set_transform(Vector2(188+i*146,334-lift),0,Vector2(4,4))
			g._draw_avatar(Vector2.ZERO,Vector2.DOWN,0,o,26+i)
			note(o,Vector2(-2,-32),g.GOLD if ringing else Color.WHITE)
		o.draw_set_transform(Vector2.ZERO)
		g._draw_story(beat[0],beat[1])
		return
	o.draw_set_transform(Vector2(458+offset,339),0,Vector2(5,5))
	g._draw_avatar(Vector2(-19,0),Vector2.RIGHT,0,o,0)
	g._draw_avatar(Vector2(17,0),Vector2.LEFT,0,o,25)
	for x in [-67,0,67]:
		token(o,Vector2(x,2),winter)
	o.draw_set_transform(Vector2.ZERO)
	g._draw_story(beat[0],beat[1])


const SPRING := 2
const JUDGES := [0,2,4]
const FOOD := ["loaves","jam","berries"]
const PLATES := [8,12,11]
const ORDERS := ["Give Conor one loaf","Give Tara one jar of jam","Give Ronan one load of berries"]
const GUIDE := [
	"Bake a loaf at home with flour and yeast. Take it to Conor on the left of the square.",
	"Gather berries with the wheelbarrow and cook jam at the cottage. Tara is just right of the fountain.",
	"Pick one more load of berries. Look for Ronan at the far right of the square."
]
const REVIEWS := [
	"I'd give it ten out of ten for the crust. I'll have to try the middle again. Just to be sure.",
	"There's a rule says we can't lick the spoon. There's no rule about the lid.",
	"I counted every berry twice. There were three fewer the second time. I suspect Conor."
]


func spring_prompt(g) -> String:
	if g.player.distance_to(SQUARE)<23 and step<5:
		return "Meet Erin" if step in [0,4] else "Check the tasting list"
	var i := singer(g)
	if i<0:
		return ""
	if step in [1,2,3] and i==JUDGES[step-1] and g.get(FOOD[step-1])>0:
		return ORDERS[step-1]
	return "Talk to "+g.Civic.NAMES[i+1]


func spring_serve(g) -> void:
	var i := singer(g)
	if i<0:
		if step in [0,4]:
			g._start_scene(OPEN[SPRING] if step==0 else END[SPRING])
		elif step<4:
			g._talk("ERIN",GUIDE[step-1])
		return
	var who: String = g.Civic.NAMES[i+1].to_upper()
	if step in [1,2,3] and i==JUDGES[step-1]:
		var item: String = FOOD[step-1]
		if g.get(item)<=0:
			g._talk(who,GUIDE[step-1])
			return
		g.set(item,g.get(item)-1)
		g._talk(who,REVIEWS[step-1])
		g.sound.play("bell",0.5,1.0+step*0.1)
		step+=1
	else:
		g._talk(who,["I've polished the bread knife. Well, it's a spoon, but it's the thought.","I'm doing the certificates. Does delicious have one L or two?","I've put a clean hanky in my pocket for the judging.","I'll be collecting the crumbs. Me and the ducks.","I've never been trusted with a clipboard before."][i])


func ribbon(o, at: Vector2) -> void:
	for x in [-5,1]:
		o.draw_rect(Rect2(at+Vector2(x,-9),Vector2(4,10)),Color("#c1314c"))
	o.draw_circle(at-Vector2(0,12),8,Color("#81293d"))
	o.draw_circle(at-Vector2(0,12),7,Color("#ec5252"))
	o.draw_circle(at-Vector2(0,12),4,Color("#ffdd75"))


func fair(g) -> void:
	for j in 3:
		var at: Vector2 = SQUARE+CHOIR[JUDGES[j]]
		g.draw_rect(Rect2(at+Vector2(-16,-4),Vector2(32,12)),Color("#6b3f33"))
		g.draw_rect(Rect2(at+Vector2(-16,-5),Vector2(32,8)),Color("#fff0bf"))
		for i in 4:
			g.draw_rect(Rect2(at+Vector2(i*8-16,-5),Vector2(4,8)),Color("#d56a56"))
		if step>j+1:
			g.Kit.icon(g,PLATES[j],Rect2(at+Vector2(-8,-11),Vector2(16,16)))
		elif step==j+1:
			g.Kit.icon(g,PLATES[j],Rect2(at+Vector2(-11,-48),Vector2(22,22)))
	ribbon(g,SQUARE+Vector2(17,-8))


func tasting(g,beat: Array,pan: float) -> void:
	var o=g.overlay
	o.draw_rect(Rect2(0,0,960,540),g.INK)
	o.draw_texture_rect_region(g.INTERIORS,Rect2(-20*pan,0,980,392),Rect2(0,627,1254,627))
	for i in 3:
		o.draw_set_transform(Vector2(230+i*250,253),0,Vector2(5,5))
		g._draw_avatar(Vector2.ZERO,Vector2.DOWN,0,o,JUDGES[i]+26)
	o.draw_set_transform(Vector2.ZERO)
	o.draw_rect(Rect2(0,227,960,142),Color("#ffe6bd"))
	for i in 24:
		o.draw_rect(Rect2(i*40,227,20,142),Color("#cb505467"))
	for i in 4:
		o.draw_rect(Rect2(0,227+40*i,960,20),Color("#cb505467"))
	for i in 3:
		var pos := Vector2(230+i*250,286)
		o.draw_circle(pos,56,g.IVORY)
		o.draw_arc(pos,48,0,TAU,48,Color("#599ab5"),3)
		if step==4:
			g.Kit.icon(o,PLATES[i],Rect2(pos-Vector2(44,44),Vector2(88,88)))
	if step==4:
		o.draw_set_transform(Vector2(598,326-18*pan),0,Vector2(4,4))
		ribbon(o,Vector2.ZERO)
		o.draw_set_transform(Vector2.ZERO)
	g._draw_story(beat[0],beat[1])
