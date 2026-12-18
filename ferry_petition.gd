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
	"I drew the ferry. Sophie did the stripe with my red pencil. Will you ask them to send it back?",
	"I wrote down what happened in the fog. We knew it was our boat. You could smell the bread before you could see it."
]
const FOLLOW_UP := [
	"If I play a tune at the meeting, will they listen? Mam says try asking them first.",
	"Have ye been to Kelly's yard yet? Up the road by the garage and turn left. They can sign off the ferry.",
	"I wrote mine twice. One for the council and one for Granny's fridge.",
	"My wee brother wants to sign too. He's done a lovely scribble on the wall at home.",
	"I drew the ferry going both ways. Just in case they think we all swim back.",
	"Keep the wee slips from the breakfast tin. You need three different days. I checked with Miss."
]
const AFTER_VOTE := [
	"Miss let me read the letter out at assembly. I got as far as ‘Service renewed’ and that was the last anybody could hear.",
	"Me da took the long way home to see the timetable. He pretended he was checking the price of spuds.",
	"Granny's coming over for my birthday now. She's bringing a cake. I'm to keep it level on the way back.",
	"My wee brother got to pull the cord on the ferry. Scared the life out of himself. Wants another go.",
	"Did they send our drawing back? I've kept the red pencil sharp for Sophie.",
	"I've asked Miss if we can count the whole thing as our English homework. She's thinking about it."
]
var started := false
var names := 0
var breakfasts := 0
var renewed := false
var framed := false
var framed_day := -1
var ending := {}
var replay := false


func record(g) -> Dictionary:
	var friends := 0
	for person in g.book.PEOPLE:
		if g.book.close_to(person):
			friends+=1
	return {"day":g._day(),"bakery":g.bakery.level,"friends":friends,"repairs":g.works.house+g.works.ferry+g.works.bridge}


func credits(g) -> void:
	var o=g.overlay
	var logbook := ending if not ending.is_empty() else record(g)
	var t: float = g.chapter.elapsed
	o.draw_texture_rect(g.memory.DAWN,Rect2(-roundf(70*(1-exp(-t/8))),-28,1040,585),false)
	for i in 65:
		var x := fposmod(119.0*i-t*(15+i%27),990)-30
		o.draw_rect(Rect2(x,243+i*73%102,6+i%24,2),Color(1.0,0.87,0.68,0.35))
	var ferry := Vector2(roundf(328+180*(1-exp(-t/6))),roundf(314+2*sin(t*2)))
	for i in 12:
		var age := fposmod(t*0.5+i/12.0,1.0)
		o.draw_circle(ferry+Vector2(36-age*80,-78-age*44),3+age*7,Color(0.23,0.25,0.34,0.45*(1-age)))
	for i in 7:
		var position := ferry+Vector2(100+i*19,-26)
		o.draw_set_transform(position,0,Vector2.ONE*(1.55 if i==0 else 1.3))
		g._draw_avatar(Vector2.ZERO,Vector2.RIGHT if i<4 else Vector2.LEFT,0,o,0 if i==0 else 24+i)
	o.draw_set_transform(Vector2.ZERO)
	o.draw_texture_rect(g.memory.BOAT,Rect2(ferry-Vector2(0,104),Vector2(244,104)),false)
	o.draw_rect(Rect2(0,0,960,103),Color("#142832ee"))
	g._label(Vector2(50,41),"LAST STOP, LOUGHSIDE",27,g.GOLD)
	g._label(Vector2(50,78),"A game by Modern Software",18,g.IVORY)
	g._label(Vector2(746,60),"THE END",30,g.GOLD)
	o.draw_rect(Rect2(0,341,960,199),g.INK)
	o.draw_rect(Rect2(0,341,960,2),g.GOLD)
	var heading := "THE MORNING FERRY    /    SERVICE RENEWED"
	if not ending.is_empty() or not renewed:
		heading+="    /    DAY %d    •    YEAR %d"%[logbook.day%112+1,1+floori(logbook.day/112.0)]
	g._label(Vector2(50,377),heading,16,g.GOLD)
	g.PauseBoard.fit(g,Vector2(50,414),"Skipper "+g.player_name+"    •    Bakery level %d    •    %d close %s    •    %d/6 repairs"%[logbook.bakery,logbook.friends,"friend" if logbook.friends==1 else "friends",logbook.repairs],855,19,g.IVORY)
	g._label(Vector2(50,455),"Six names on the school run. A loaf on every seat. Tomorrow, we go again.",19,g.IVORY)
	g._label(Vector2(50,505),("A" if g.input_hint.begins_with("Stick") else "E / Space")+("    Return to Quests" if replay else "    Keep playing on the islands"),18,g.GOLD)


func save() -> Dictionary:
	return {"started":started,"names":names,"breakfasts":breakfasts,"renewed":renewed,"framed":framed,"framed_day":framed_day,"ending":ending.duplicate()}


func restore(state: Dictionary) -> void:
	started=state.get("started",false)
	names=int(state.get("names",0)) & ALL
	breakfasts=clampi(state.get("breakfasts",0),0,3)
	renewed=state.get("renewed",false)
	framed=renewed and state.get("framed",false)
	ending=state.get("ending",{}).duplicate()
	framed_day=int(state.get("framed_day",ending.get("day",-1))) if framed else -1
	replay=false


func available(g) -> bool:
	return g.lost.step==g.Lost.Step.HOME and not renewed


func unsigned(i: int) -> bool:
	return started and not renewed and not (names & (1<<i))


func signed_count() -> int:
	var count := 0
	for i in 6:
		count+=int(bool(names & (1<<i)))
	return count


func sign(g, i: int) -> void:
	names |= 1<<i
	var note: String = ACCOUNTS[i]
	if names==ALL:
		note+=" That's all six of us now."
	g._talk(g.Civic.NAMES[i].to_upper()+"  /  FERRY LOG",note)


func school_reply(g, pupil: int) -> String:
	# Keep the news in the classroom for a week, including across a year boundary.
	if not renewed or not ending.has("day") or g._day()-int(ending.day) not in range(0,7):
		return ""
	if pupil==4 and framed:
		return "Sophie put Cookie at the wheel! I knew there was somebody missing. I'll draw her a wee captain's hat at break."
	return AFTER_VOTE[pupil]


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
		ending=record(g)
		renewed=true
		g.tracked=""
		g.sound.play("bell")
		g._show_notice("Service renewed    •    Show Sophie the drawing at home")


func breakfast_first(g) -> bool:
	if g.works.ferry==2:
		return breakfasts<3
	# Rowan Bank continues buying bread even after the last receipt.
	return g.orders.school and g.works.pending<0 and g.coins<g.works.cost(g,1)


func timber_source(g) -> Vector2:
	if g.works.ferry<2 and g.works.timber(g)<g.works.logs(g,1):
		if g.wood_remaining>0:
			return g.WOODPILE
		for index in [4,3,2,1,0]:
			var tree: Vector2=g.Woodland.HOME[index]
			if not g.woods.felled.has(tree):
				return tree
		# The five shop trees may still be growing back after earlier repairs.
		# Stay on the near side of Mill Burn, along the cottage road.
		for tree: Vector2 in [Vector2(-601,331),Vector2(-554,333),Vector2(-462,336),Vector2(-407,329),Vector2(-731,327),Vector2(-587,337)]:
			if not g.woods.felled.has(tree) and g.woods.nearby(tree-Vector2(0,18),false)==tree:
				return tree
	return Vector2.INF


func objective(g) -> String:
	if renewed:
		return "The island service is safe."
	if not started:
		return "Check the timetable at West Pier."
	if names!=ALL:
		if not g.Civic.in_class(g.minutes):
			return "Eastshore Primary   •   "+g.Civic.next_class(g)
		return "Eastshore Primary   •   %d / 6 signatures"%signed_count()
	if breakfast_first(g):
		if not g.orders.due(4,g._day()):
			return "Sleep for tomorrow's breakfast"
		if g.loaves==0:
			return g._loaf_task()
		if breakfasts>=3:
			return "Rowan Bank   •   Earn 14 for the ferry"
		return "Rowan breakfast %d/3   •   14 coins"%(breakfasts+1)
	if g.works.ferry<2:
		if g.works.pending>=0:
			return "Sleep at home for the crew."
		if timber_source(g).is_finite():
			if g.wood_remaining==0:
				return "Ferry timber   •   Five axe swings per tree"
			return "Woodlot   •   Split %d for the ferry"%mini(g.wood_remaining,g.works.logs(g,1)-g.works.timber(g))
		var supply: String=g.works.needed(g,1)
		return "Ferry refit   •   Gather "+supply if supply!="" else "Refit the ferry at Kelly's yard."
	return "Bring the ferry log to West Pier."


func entry(g) -> Array:
	var note := "A council envelope is pinned to the board just south of the pier on Home Island."
	if not started and breakfasts>0:
		note+=" School receipts already in your log: %d/3."%breakfasts
	if renewed:
		var chat := "Y" if g.input_hint.begins_with("Stick") else "C"
		if framed:
			note="The main story is complete. Keep playing at your own pace. Press %s by the cottage storage bin to see the family drawing again."%chat
		else:
			var place := "in the cottage garden" if g.Family.outside(g) else "inside the cottage"
			note="The main story is complete. Ben's drawing came back with the letter. Find Sophie %s and press %s to show her."%[place,chat]
	elif started:
		note="%d/6 names, %d/2 ferry repairs, %d/3 breakfasts. " % [signed_count(),g.works.ferry,breakfasts]
		if names!=ALL:
			note+="Ask each pupil in class on weekdays from 09:00 to 15:00. Look for the gold marks."
		elif breakfast_first(g):
			note+="Rowan Bank pays 14 coins for a loaf each day. "
			if g.works.ferry<2:
				note+="You need %d more coins for the %s."%[g.works.cost(g,1)-g.coins,"engine" if g.works.ferry==1 else "hull"]
			else:
				note+="The three days needn't be consecutive."
		elif g.works.ferry<2:
			note+="Kelly's yard needs %d coins and %d wood for the next ferry repair. Stored wood counts."%[g.works.cost(g,1),g.works.logs(g,1)] if g.works.pending<0 else "The crew is booked. Rest at home."
		else:
			note+="Pin the children's accounts and the school receipts to the timetable board."
	return [TITLE,objective(g),renewed,note]


func route(g) -> Array:
	if not started or ready(g):
		return [g.WEST_BERTH,g.coast_trip.BOARD]
	if names!=ALL:
		return [g.EAST_BERTH,g.Civic.SCHOOL]
	if not breakfast_first(g):
		if g.works.pending>=0:
			return [g.WEST_BERTH,g.COTTAGE_DOOR]
		var source := timber_source(g)
		if source.is_finite():
			return [g.WEST_BERTH,source]
		return [g.EAST_BERTH,g.Civic.MERCHANT]
	if not g.orders.due(4,g._day()):
		return [g.WEST_BERTH,g.COTTAGE_DOOR]
	if g.loaves==0:
		return [g.WEST_BERTH,g._bread_source()]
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
