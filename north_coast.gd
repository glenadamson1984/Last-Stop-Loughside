extends RefCounted

const ART := preload("res://art/coast.png")
const TITLE := "The Last Ten Pence"
const CALL := "The Late Tide"
const PHONE := Vector2(657,-490)
const STEPS := Vector2(660,-988)
const DISTILLERY := Vector2(914,-980)
const BOARD := Vector2(228,345)
const SITES := [PHONE,STEPS,DISTILLERY,DISTILLERY]
const GOALS := ["Answer the red payphone","Search the Giant's Steps","Take the docket to Ballybracken","Bring the night shift a loaf"]
const HINTS := ["On Beacon Island, take the road west below the lighthouse. Someone is ringing the old phone box.",
	"Follow the lane north, then turn east at the bend. Look for Grandad's tin in the basalt columns by the coast.",
	"Follow the north road east to Ballybracken Distillery. Ask about the handwritten receipt.",
	"Bake one loaf at home. Return to the green doors for an 18-coin reward and a regular customer."]
const WALLS := [Rect2(645,-513,24,17),Rect2(572,-1076,170,78),Rect2(817,-1064,194,75),Rect2(214,329,28,12)]
var step := 0
var last_delivery := -1
var connected := false
var window = preload("res://signal_window.gd").new()
var digit := 0
var dialled := ""
var wrong := false
const EXTENSION := "1974"


func save() -> Dictionary:
	return {"step":step,"last":last_delivery,"connected":connected,"window":window.save(),"number":dialled}


func restore(state: Dictionary) -> void:
	step = clampi(state.get("step",0),0,4)
	last_delivery = state.get("last",-1)
	connected = state.get("connected",false)
	window.restore(state.get("window",{}))
	dialled=state.get("number","")
	if not EXTENSION.begins_with(dialled):
		dialled=""
	wrong=false
	digit=0


func blocked(p: Vector2) -> bool:
	for wall: Rect2 in WALLS:
		if wall.has_point(p):
			return true
	return false


func goal(g) -> Vector2:
	if step==3 and g.loaves==0:
		return g._bread_source()
	return SITES[mini(step,3)]


func price(g) -> int:
	return (18 if step==3 else 12)+(2 if g.book.close_to("Malachy") else 0)


func action(g) -> String:
	if window.ready(g) and g.player.distance_to(g.BEACON_DOOR)<26:
		return window.PROMPT
	if g.player.distance_to(BOARD)<19:
		return "Check the ferry timetable"
	if g.player.distance_to(PHONE)<22:
		if step>=3 and not connected:
			return "Ring the old malt house"
		return "Answer the ringing phone" if step==0 else "Lift the receiver"
	if g.player.distance_to(STEPS)<25:
		return "Look between the stones" if step==1 else "Read the coast plaque"
	if g._near_resident(9,DISTILLERY,27):
		if step==2:
			return "Hand over the docket"
		if step>=3 and g.loaves>0 and last_delivery!=g._day():
			return "Deliver a loaf   +%d coins" % price(g)
		return "Knock at the distillery"
	return ""


func interact(g, prompt: String) -> void:
	if prompt==window.PROMPT:
		window.start(g)
		return
	match prompt:
		"Ring the old malt house":
			digit=0
			dialled=""
			wrong=false
			g._start_scene("extension")
			return
		"Check the ferry timetable":
			g._talk("WEST PIER  /  %d" % (1992+floori(g._day()/112.0)),"Eastshore and Beacon Island. Crossings by request. Someone's pencilled underneath, 'If the skipper's late, try the oven.'")
			return
		"Answer the ringing phone":
			step = 1
			g._talk("A CRACKLY LINE","It's Malachy at Ballybracken. Your grandad left a biscuit tin in the Giant's Steps. Any chance you'd fetch it? That's my last ten pence, so if you could just—")
		"Lift the receiver":
			if connected:
				g._talk("MALACHY","Aye, I'm still here. And before you ask, I've put your ten pence in the post. Cost me nineteen for the stamp.")
				return
			g._talk("BEACON EXCHANGE","A long dial tone. Someone has scratched 'MALACHY OWES ME 10P' into the paint.")
			return
		"Read the coast plaque":
			g._talk("GIANT'S STEPS","The islanders say Finn laid these stones to cross the sea. The council asks that he collect the rest by Friday.")
			return
		"Look between the stones":
			step = 2
			g._talk("A RUSTY BISCUIT TIN","Inside is a ferry receipt dated 1974. Two passengers, one bicycle and a hot loaf for the night shift. On the back, in Grandad's hand, 'Paid in full. Even the bike.'")
		"Hand over the docket":
			step = 3
			g._talk("MALACHY  /  BALLYBRACKEN","Bring a loaf for the night shift, would you? And try the red box on your way home. The year on that docket is our old malt house number.")
		"Knock at the distillery":
			var line := "The cooper's on the phone. Has been since Tuesday. Try the red box below the lighthouse."
			if step>=3:
				line = "That's us sorted till tomorrow, thanks." if last_delivery==g._day() else "A fresh loaf for the night shift would be grand."
			g._talk("MALACHY  /  DISTILLERY",line)
			return
		_:
			if not prompt.begins_with("Deliver a loaf   +") or g.loaves<1 or last_delivery==g._day():
				return
			var fee := price(g)
			g.coins += fee
			g.loaves -= 1
			step = 4
			last_delivery = g._day()
			g.sound.play("till")
			var line := "That's the taste I remember. Try ringing the malt house from the red box. Use the year on the docket."
			if connected:
				# The returned flour takes the slot the loaf just freed.
				g.flour_bags+=1
				line="A bag of malt flour for tomorrow's bake. Mind the bottom. I stitched it myself and I'm better at whiskey."
			g._talk("MALACHY  /  +%d COINS" % fee,line)
	if step<4:
		g.tracked = TITLE
		g.mournes.tracking = ""
		g.pin = 0
	elif g.tracked==TITLE:
		g.tracked = ""


func dial(g) -> void:
	var left := Input.is_action_just_pressed("move_left")
	if left or Input.is_action_just_pressed("move_right"):
		digit=wrapi(digit+(-1 if left else 1),0,10)
		wrong=false
		g.sound.play("till",0.2,1.0+digit*0.05)
	elif Input.is_action_just_pressed("interact"):
		wrong=str(digit)!=EXTENSION[dialled.length()]
		g.sound.play("bell",0.45,0.55 if wrong else 1.3)
		if not wrong:
			dialled+=str(digit)
			if dialled==EXTENSION:
				g._advance_scene()


func exchange(g, beat: Array) -> void:
	var o=g.overlay
	o.draw_rect(Rect2(0,0,960,540),Color("#11232b"))
	o.draw_texture_rect_region(ART,Rect2(0,0,960,360),Rect2(770,40,766,287),Color("#8293a9"))
	# Bakelite dial and the receipt tucked under the phone.
	o.draw_rect(Rect2(149,96,345,194),Color("#49332b"))
	o.draw_rect(Rect2(146,90,345,194),Color("#f6db9e"))
	var ink:=Color("#61382c")
	g._label(Vector2(170,131),"LOUGHSIDE   /   1974",22,ink)
	o.draw_line(Vector2(171,144),Vector2(405,144),ink,2)
	g._label(Vector2(170,177),"2 fares     1 bicycle",19,ink)
	g._label(Vector2(170,205),"1 loaf      Paid in full",19,ink)
	g._label(Vector2(170,254),"MALT HOUSE   "+dialled.rpad(4,"_"),19,ink)
	var hub:=Vector2(581,181)
	for ring in [[162,"311e24"],[156,"c64331"],[145,"702b27"],[137,"191f29"],[129,"e6be79"],[82,"38333a"],[73,"181f27"]]:
		o.draw_circle(hub,ring[0],Color(ring[1]))
	for n in 10:
		var pos:=hub+Vector2.UP.rotated(n*TAU/10.0)*105
		o.draw_circle(pos,24,g.GOLD if n==digit else ink)
		o.draw_circle(pos,20,Color("#a73525") if n==digit else Color("#1c2731"))
		g._label(pos+Vector2(-7,8),str(n),23)
	var status: String="10p" if g.chapter.beat==0 else ("RING" if g.chapter.beat==1 else "LIVE")
	if wrong:
		status="RETRY"
	g._label(hub+Vector2(-35,7),status,21,g.GOLD)
	if g.chapter.beat>=2:
		for i in 11:
			var h:=4+absf(sin(i*7+g.time*6))*12
			o.draw_rect(Rect2(549+i*6,211-h/2,3,h),g.GOLD)
	g._draw_story(beat[0],beat[1])


func draw(g) -> void:
	var visible: Rect2 = g._visible_area().grow(150)
	if visible.has_point(BOARD):
		g.draw_texture_rect_region(ART,Rect2(207,301,42,42),Rect2(898,526,505,489))
	if visible.has_point(PHONE):
		g.draw_texture_rect_region(ART,Rect2(634,-556,46,63),Rect2(194,514,378,505))
		if (step==0 or (step>=3 and not connected)) and sin(g.time*5)>0:
			for side in [-1,1]:
				g.draw_line(PHONE+Vector2(side*21,-58),PHONE+Vector2(side*26,-63),g.GOLD,2)
				g.draw_line(PHONE+Vector2(side*23,-53),PHONE+Vector2(side*29,-55),g.GOLD,2)
	if visible.has_point(STEPS):
		g.draw_texture_rect_region(ART,Rect2(550,-1137,222,145),Rect2(0,0,765,496))
		if step==1:
			g.draw_circle(STEPS-Vector2(0,18),2.5+sin(g.time*4),g.GOLD)
	if visible.has_point(DISTILLERY):
		g._draw_resident(9)
		g.draw_texture_rect_region(ART,Rect2(806,-1126,216,142),Rect2(770,0,766,493))
		for i in 5:
			var rise := fposmod(g.time*8+i*7,35)
			g.draw_circle(Vector2(851-rise*.42,-1123-rise),2+rise/7,Color(0.9,0.87,0.81,0.55-rise/70))
