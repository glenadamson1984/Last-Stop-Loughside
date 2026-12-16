extends RefCounted

const ART := preload("res://art/coast.png")
const TITLE := "The Last Ten Pence"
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


func save() -> Dictionary:
	return {"step":step,"last":last_delivery}


func restore(state: Dictionary) -> void:
	step = clampi(state.get("step",0),0,4)
	last_delivery = state.get("last",-1)


func blocked(p: Vector2) -> bool:
	for wall: Rect2 in WALLS:
		if wall.has_point(p):
			return true
	return false


func goal(g) -> Vector2:
	if step==3 and g.loaves==0:
		return g.COTTAGE_DOOR if g.flour_bags and g.yeast else g.SHOP_DOOR
	return SITES[mini(step,3)]


func price(g) -> int:
	return (18 if step==3 else 12)+(2 if g.book.close_to("Malachy") else 0)


func action(g) -> String:
	if g.player.distance_to(BOARD)<19:
		return "Check the ferry timetable"
	if g.player.distance_to(PHONE)<22:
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
	match prompt:
		"Check the ferry timetable":
			g._talk("WEST PIER  /  %d" % (1992+floori(g._day()/112.0)),"Eastshore and Beacon Island. Crossings by request. Someone's pencilled underneath, 'If the skipper's late, try the oven.'")
			return
		"Answer the ringing phone":
			step = 1
			g._talk("A CRACKLY LINE","It's Malachy at Ballybracken. Your grandad left a biscuit tin in the Giant's Steps. Any chance you'd fetch it? That's my last ten pence, so if you could just—")
		"Lift the receiver":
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
			g._talk("MALACHY  /  BALLYBRACKEN","We make whiskey here, but it's the smell of your grandad's bread I miss. Would you bring us a loaf for the night shift? I'll put the kettle on.")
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
			g._talk("MALACHY  /  +%d COINS" % fee,"That's the taste I remember. Same again tomorrow? Any chance of a lend of ten pence?")
	if step<4:
		g.tracked = TITLE
		g.mournes.tracking = ""
		g.pin = 0
	elif g.tracked==TITLE:
		g.tracked = ""


func draw(g) -> void:
	var visible: Rect2 = g._visible_area().grow(150)
	if visible.has_point(BOARD):
		g.draw_texture_rect_region(ART,Rect2(207,301,42,42),Rect2(898,526,505,489))
	if visible.has_point(PHONE):
		g.draw_texture_rect_region(ART,Rect2(634,-556,46,63),Rect2(194,514,378,505))
		if step==0 and sin(g.time*5)>0:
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
