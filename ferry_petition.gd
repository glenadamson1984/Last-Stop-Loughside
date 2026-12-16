extends RefCounted

const TITLE := "The Empty Crossing"
const READ := "Read the council notice"
const HAND_IN := "Submit the ferry log"
const ALL := 63
const ACCOUNTS := [
	"I go over every Tuesday for fiddle lessons. Mam says I'm getting better. Dad's bought earmuffs.",
	"That's our shopping on the deck every Thursday. Does the council think the spuds swim?",
	"My granny's on Willow Bank. On her birthday we took the whole cake across without losing a cherry.",
	"Put down my brother too. He's only wee. He gets the boat to see Dr Dev.",
	"I saw you bring the bread in the fog. You could smell the boat before you could see it.",
	"I've drawn a wee picture of the ferry in case they've forgotten what one looks like."
]
var started := false
var names := 0
var breakfasts := 0
var renewed := false


func save() -> Dictionary:
	return {"started":started,"names":names,"breakfasts":breakfasts,"renewed":renewed}


func restore(state: Dictionary) -> void:
	started=state.get("started",false)
	names=int(state.get("names",0)) & ALL
	breakfasts=clampi(state.get("breakfasts",0),0,3)
	renewed=state.get("renewed",false)


func available(g) -> bool:
	return g.lost.step==g.Lost.Step.HOME and not renewed


func unsigned(i: int) -> bool:
	return started and not renewed and not (names & (1<<i))


func sign(g, i: int) -> void:
	names |= 1<<i
	var note: String = ACCOUNTS[i]
	if names==ALL:
		note+=" That's all six of us now."
	g._talk(g.Civic.NAMES[i].to_upper()+"  /  FERRY LOG",note)


func ready(g) -> bool:
	return names==ALL and breakfasts==3 and g.works.ferry==2


func prompt(g) -> String:
	if not available(g) or g.player.distance_to(g.coast_trip.BOARD)>=19:
		return ""
	if not started:
		return READ
	return HAND_IN if ready(g) else ""


func complete(g, scene: String) -> void:
	if scene=="council_notice":
		started=true
		g.tracked=TITLE
		g.mournes.tracking=""
	elif scene=="council_return" and ready(g) and not renewed:
		renewed=true
		g.tracked=""
		g.sound.play("bell")
		g._show_notice("Ferry service renewed    •    School runs continue")


func objective(g) -> String:
	if renewed:
		return "The island service is safe."
	if not started:
		return "Check the timetable at West Pier."
	if names!=ALL:
		if not g.Civic.in_class(g.minutes):
			return "Eastshore Primary    •    Mon–Fri 09:00–15:00"
		return "Ask the pupils at Eastshore Primary."
	if g.works.ferry<2:
		return "Sleep at home for the crew." if g.works.pending>=0 else "Refit the ferry at Kelly's yard."
	if breakfasts<3:
		if not g.orders.due(4,g._day()):
			return "Return tomorrow for breakfast."
		return "Bake a school loaf." if g.loaves==0 else "Deliver breakfast to Rowan Bank."
	return "Bring the ferry log to West Pier."


func entry(g) -> Array:
	var note := "A council envelope is pinned to the board just south of the pier on Home Island."
	if renewed:
		note="The children have their crossing. The bread round and Friday post carry on as usual."
	elif started:
		var count := 0
		for i in 6:
			if names & (1<<i):
				count+=1
		note="%d/6 names, %d/2 ferry repairs, %d/3 breakfasts. " % [count,g.works.ferry,breakfasts]
		if names!=ALL:
			note+="Ask each pupil in class on weekdays from 09:00 to 15:00. Look for the gold marks."
		elif g.works.ferry<2:
			note+="Book both stages at the builders’ merchants on Eastshore. Earlier repairs count."
		elif breakfasts<3:
			note+="Sell a loaf to Rowan Bank school on three different days. They needn't be consecutive."
		else:
			note+="Pin the children's accounts and the school receipts to the timetable board."
	return [TITLE,objective(g),renewed,note]


func route(g) -> Array:
	if not started or ready(g):
		return [g.WEST_BERTH,g.coast_trip.BOARD]
	if names!=ALL:
		return [g.EAST_BERTH,g.Civic.SCHOOL]
	if g.works.ferry<2:
		if g.works.pending>=0:
			return [g.WEST_BERTH,g.COTTAGE_DOOR]
		return [g.EAST_BERTH,g.Civic.MERCHANT]
	if not g.orders.due(4,g._day()):
		return [g.WEST_BERTH,g.COTTAGE_DOOR]
	if g.loaves==0:
		return [g.WEST_BERTH,g.COTTAGE_DOOR if g.flour_bags and g.yeast else g.SHOP_DOOR]
	return [g.Lost.BERTH,g.Lost.SCHOOL]


func board(g) -> void:
	if g.lost.step!=g.Lost.Step.HOME:
		return
	var at: Vector2 = g.coast_trip.BOARD-Vector2(0,27)
	if renewed:
		g.draw_rect(Rect2(at-Vector2(13,5),Vector2(26,10)),Color("#285848"))
		g.draw_string(ThemeDB.fallback_font,at+Vector2(-12,2),"OPEN",HORIZONTAL_ALIGNMENT_CENTER,24,7,g.IVORY)
	elif not started or ready(g):
		g.draw_rect(Rect2(at-Vector2(9,6),Vector2(18,12)),g.IVORY)
		for side in [-1,1]:
			g.draw_line(at+Vector2(8*side,-5),at,Color("#99653a"),1)
		g.draw_circle(at,2,Color("#a6382b"))


func notice(g, progress: float) -> void:
	var o=g.overlay
	var accepted: bool = g.chapter.scene=="council_return"
	var at := Vector2(253,roundf(80-14*progress))
	var ink := Color("#423c36")
	o.draw_rect(Rect2(at+Vector2(7,8),Vector2(454,263)),Color("#18161980"))
	o.draw_rect(Rect2(at,Vector2(454,263)),Color("#ffefc7"))
	o.draw_rect(Rect2(at+Vector2(9,9),Vector2(436,245)),Color("#987c50"),false,2)
	g._label(at+Vector2(35,47),"LOUGHSIDE DISTRICT COUNCIL",22,ink)
	g._label(at+Vector2(35,78),"MORNING FERRY    /    SERVICE REVIEW",16,ink)
	o.draw_line(at+Vector2(35,93),at+Vector2(416,93),ink,2)
	g._label(at+Vector2(35,126),"School accounts received" if accepted else "Recorded passengers",19,ink)
	g._label(at+Vector2(375,126),"06" if accepted else "00",20,ink)
	g._label(at+Vector2(35,158),"Hull and engine signed off" if accepted else "Awaiting the skipper's log",18,ink)
	var stamp := Color("#246954") if accepted else Color("#973f32")
	o.draw_rect(Rect2(at+Vector2(34,184),Vector2(385,47)),stamp,false,3)
	g._label(at+Vector2(53,216),"SERVICE RENEWED" if accepted else "WITHDRAWAL PROPOSED",23,stamp)
