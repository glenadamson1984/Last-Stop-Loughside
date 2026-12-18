extends RefCounted

const Civic = preload("res://civic.gd")
const FILM := preload("res://art/missing_bell.png")
const TITLE := "The Silent Bell"
const RING := "Ring the school bell"
const SHED := Vector2(81,218)
const SPOTS := [Civic.STATION,Vector2(2586,225),Vector2(1980,764),SHED,Civic.STATION]
const TASKS := ["Call at Eastshore police station","Inspect the school gate","Check the fountain's west side","Search the old net shed","Return to the police station","School bell returned"]
const HINTS := [
	"Follow Market Street east to the blue door. The constable needs the ferry skipper.",
	"Someone stole the brass bell. Look for the loose rope just left of the school door.",
	"Erin saw the trolley stop at Market Square. Check the west side of the fountain for a delivery tag.",
	"The tag says West Pier. Sail home and search the net shed west of Niall's shop.",
	"Give Constable Kerr your statement. Check the three clues at the desk. The station is east of the market stalls, on the road above them.",
	"Constable Kerr presented you with a medal and 25 coins. See the medal above your cottage stove."
]
const SCENES := ["bell_theft","bell_found","bell_award"]


# The three discoveries persist in bell_case. Kerr takes a fresh statement
# each time the skipper comes to the counter.
const EXHIBITS := ["School gate", "Market Square", "West Pier"]
const NOTES := [
	"Erin saw a trolley head towards the fountain. A short length of blue rope lay at the gate.",
	"A tag beside the fountain reads '24 / West Pier / one very heavy haddock'. There's brass polish on the back.",
	"The bell was in crate 24. The blue rope round it matches the torn end at school. Davy Cole said 'haddock' before I showed him the tag."
]
const QUESTIONS := [
	"What links the crate to the school?",
	"How did the thief disguise the bell?",
	"Whose story matches the false label?"
]
const ANSWERS := [
	["The school ordered fish.", "The two ends of rope fit.", "Erin recognised the crate number."],
	["He painted it blue.", "He passed it off as scrap.", "He sent it as a fish delivery."],
	["Davy Cole's. He knew the fish.", "Erin's. She saw the trolley.", "The skipper's. I found the bell."]
]
const SOLUTION := [1,2,0]
const RETRY := [
	"What did ye find at both ends of the journey?",
	"Read what he put on the freight tag.",
	"Who knew what the tag said without seeing it?"
]
const WITNESSES := [
	"I saw a blue thread on his trolley. Conor found another on the gate. If you put them together, would the ends match?",
	"There's a funny twist in the blue rope. I did that myself waiting for the bus. I'd know it anywhere.",
	"His trolley had a fish painted on the side. Our cat followed it all the way to the fountain. Came back raging.",
	"I saw a tag with a fish on it float into the fountain. Mind, it was the only fish in there that day.",
	"He had a flat cap on. Same man who collects the scrap. He told me the crate was full of haddock. I never asked.",
	"Davy Cole waved at me by the gate. He knew what sort of fish was in the box without even lifting the lid."
]
const AFTER := [
	"Miss says I should join the police. I'd have to give up my paper round, though.",
	"I tied the new bell rope myself. Mind you, there's a bit of my shoelace in it.",
	"I drew the ceremony for the wall. I had to do your medal twice. First time it looked like a fried egg.",
	"The cat's still watching the fountain. I haven't the heart to tell her.",
	"I heard the bell from the football pitch. We were losing, so I was delighted.",
	"Miss says we've to stop ringing it for practice. We'll start practising quietly tomorrow."
]
const TIPS := [
	"Remember the twist in the rope. Compare both ends.",
	"The cat mistook the trolley for a fish delivery.",
	"Who could name the catch before seeing the tag?"
]


static func interview(g, i: int) -> void:
	var line: String = Civic.TALES[i]
	if g.bell_case in [1,2,3,4]:
		line=WITNESSES[i]
		var bit := 1<<floori(i/2.0)
		if not (g.bell_leads & bit):
			g.bell_leads |= bit
			g.sound.play("bell",0.35,1.4)
			g._show_notice("Witness tip   •   %d/3 for Constable Kerr"%lead_count(g))
	elif g.petition.started and not g.petition.renewed and not g.petition.unsigned(i):
		line=g.petition.FOLLOW_UP[i]
	elif g.petition.school_reply(g,i)!="":
		line=g.petition.school_reply(g,i)
	elif g.festival.school_review(g,i)!="":
		line=g.festival.school_review(g,i)
	elif g.seals.voyages>0 and g._day()%3==g.seals.last%3:
		line=[
			"We're putting Joshua's seal in the school paper. I had to take a paragraph out about my own birthday.",
			"See the star on its head? I looked it up. Every seal has different markings, like our fingerprints.",
			"I've named the seal Twinkle. Ronan calls it Mr Fish. We've agreed to disagree.",
			"We're keeping a chart of the days you see the seals. Will you tell us next time?",
			"I was drawing a seal too. Miss thought it was a potato with whiskers.",
			"There's no rule says a seal can't be in the swimming gala. I checked."
		][i]
	elif g.fields.club and g._day()%2==1:
		line=[
			"Our dog stood still at last. The wheat's four inches ahead. I don't suppose you'd measure Cookie as well?",
			"That's my pot, beside the book. I turn it every day so the wheat can see the ferry coming.",
			"Do you want a label for your garden? I can spell everything in it. Unless you've planted a rhododendron.",
			"I've lent Ronan the ruler. He says the plant grows quicker when he isn't watching.",
			"I've a worm called Brian. He lives under the box by the school door. Give him a wave when you pass.",
			"Tara beat me by half a leaf. We're growing beans next. I've been practising."
		][i]
	elif g.bell_case==5 and g._day()%2==0:
		line=AFTER[i]
	g._talk(Civic.NAMES[i].to_upper(),line)


static func lead_count(g) -> int:
	var count := 0
	for i in 3:
		if g.bell_leads & (1<<i):
			count+=1
	return count


static func entry(g) -> Array:
	var note: String = HINTS[g.bell_case]
	if g.bell_case==5 and not g.bell_echo:
		note+=" Pull the new rope left of the school door during class, 09:00 to 15:00."
	if g.bell_case in [1,2,3,4]:
		note+=" The pupils have given you three tips." if g.bell_leads==7 else " Ask pupils at school or on their walk for optional tips."
	return [TITLE,TASKS[g.bell_case],g.bell_case==5,note]


var opened := false
var question := 0
var selection := 0
var hint := ""


func begin() -> void:
	opened=true
	question=0
	selection=0
	hint=""


func handle(g) -> void:
	if Input.is_action_just_pressed("pause_game") or Input.is_action_just_pressed("bag"):
		opened=false
	elif Input.is_action_just_pressed("move_up") or Input.is_action_just_pressed("move_down"):
		selection=wrapi(selection+(-1 if Input.is_action_just_pressed("move_up") else 1),0,3)
	elif Input.is_action_just_pressed("interact"):
		if selection!=SOLUTION[question]:
			hint=RETRY[question]
		else:
			question+=1
			selection=0
			hint=""
			if question==QUESTIONS.size():
				opened=false
				g._start_scene("bell_award")
	g._redraw()


func draw(g) -> void:
	var o=g.overlay
	var mint := Color("#a9dfc9")
	o.draw_rect(Rect2(0,0,960,540),Color("#0a1723e8"))
	o.draw_rect(Rect2(38,32,884,476),g.INK)
	o.draw_rect(Rect2(38,32,884,476),Color("#527274"),false,2)
	g._label(Vector2(66,74),"EASTSHORE   /   THE SILENT BELL",22,g.GOLD)
	g._label(Vector2(711,73),"STATEMENT    %d / 3" % (question+1),17,mint)
	o.draw_line(Vector2(66,92),Vector2(894,92),Color("#527274"),2)
	for i in 3:
		var y := 126+i*119
		g._label(Vector2(66,y),"0%d    %s" % [i+1,EXHIBITS[i].to_upper()],15,mint)
		g._paragraph(Vector2(66,y+24),NOTES[i],343,16)
	o.draw_rect(Rect2(439,111,455,334),Color("#213d47"))
	g._label(Vector2(459,140),"CONSTABLE KERR",15,g.GOLD)
	g._paragraph(Vector2(459,169),QUESTIONS[question],408,20)
	for i in 3:
		var y := 245+i*48
		if selection==i:
			o.draw_rect(Rect2(454,y-28,425,40),Color("#40625f"))
		g._label(Vector2(465,y),("›   " if i==selection else "    ")+ANSWERS[question][i],18,g.GOLD if i==selection else g.IVORY)
	if hint=="" and g.bell_leads & (1<<question):
		g._paragraph(Vector2(460,391),"Pupil tip   •   "+TIPS[question],402,17)
	else:
		g._paragraph(Vector2(460,391),hint,402,17)
	var pad: bool = g.input_hint.begins_with("Stick")
	g._label(Vector2(457,483),"D-pad   Choose       A   Answer       B   Leave" if pad else "Up / Down   Choose     E   Answer     Esc   Leave",16,mint)


static func target(step: int) -> Vector2:
	return SPOTS[clampi(step,0,4)]


static func action(g) -> String:
	if g.bell_case==5 and g.player.distance_to(SPOTS[1])<21 and Civic.in_class(g.minutes):
		return RING
	if g.bell_case<5 and g.player.distance_to(target(g.bell_case))<21:
		return ["Meet Constable Kerr","Examine blue rope","Read freight tag","Check crate 24","Make a statement"][g.bell_case]
	return ""


static func investigate(g) -> void:
	if g.bell_case==5:
		g._start_scene("roll_call")
		return
	g.pin = 0
	g.tracked = TITLE
	g.mournes.tracking = ""
	match g.bell_case:
		0: g._start_scene("bell_theft")
		1:
			g.bell_case=2
			g._talk("ERIN'S NOTE AT THE GATE","That's a bit of our bell rope. Conor tied the blue twist himself. A fella wheeled a crate past the fountain before school.")
		2:
			g.bell_case=3
			g._talk("A SOGGY FREIGHT TAG","Crate 24. West Pier net shed. Somebody's written 'one very heavy haddock' in pencil. The back is covered in brass polish.")
		3: g._start_scene("bell_found")
		4: g.statement.begin()


static func complete(g, scene: String) -> void:
	if scene=="bell_theft" and g.bell_case==0:
		g.bell_case=1
	elif scene=="bell_found" and g.bell_case==3:
		g.bell_case=4
	elif scene=="bell_award" and g.bell_case==4:
		g.bell_case=5
		g.coins+=25
		g.tracked=""
		g.sound.play("bell")
		g._show_notice("Medal + 25 coins   •   Ring the school bell during class")


static func film(g, line: Array, progress: float) -> void:
	var frame := SCENES.find(g.chapter.scene)
	var o = g.overlay
	o.draw_rect(Rect2(0,0,960,540),g.INK)
	var crop := 26*progress
	var start := 26-crop if frame==1 else crop
	o.draw_texture_rect_region(FILM,Rect2(0,0,960,380),Rect2(start,frame*468+6+crop*0.22,1120-crop,452-crop*0.4))
	o.draw_rect(Rect2(0,0,960,34),Color("#12242bcc"))
	g._label(Vector2(32,24),TITLE.to_upper(),16,g.GOLD)
	g._label(Vector2(856,24),"%d / %d" % [g.chapter.beat+1,g.Chapter.SCENES[g.chapter.scene].size()],15)
	g._draw_story(line[0],line[1].replace("{name}",g.player_name))


static func chime(g, before: float) -> void:
	if g.bell_case in [1,2,3,4] or not Civic.weekday(g._day()):
		return
	var indoors: bool=g.room==g.Room.SCHOOL
	if not indoors and (g.room!=g.Room.OUTSIDE or g.player.distance_to(Civic.SCHOOL)>260):
		return
	for at in [540,900]:
		var strike: int=g._day()*1440+at
		if before<strike and g.minutes>=strike:
			g.sound.play("bell",0.48 if indoors else 0.32,1.15)


static func echo_film(g,line: Array) -> void:
	var o=g.overlay
	var t: float=g.chapter.elapsed
	var n: int=g.chapter.beat
	var sky := Color("#a7dfea")
	var ink := Color("#352331")
	o.draw_rect(Rect2(0,0,960,540),sky)
	var zoom := smoothstep(0,1.8,t) if n==4 else 0.0
	o.draw_texture_rect_region(g.mournes.ART,Rect2(-100-220*zoom,-5,1160+440*zoom,362+138*zoom),Rect2(0,0,1536,479))
	o.draw_rect(Rect2(0,310,960,230),Color("#759746"))
	o.draw_rect(Rect2(0,340,960,200),Color("#ae854c"))
	for i in 145:
		var at := Vector2((i*177)%960,310+(i*29)%31)
		o.draw_rect(Rect2(at,Vector2(12,3)),Color("#52713e"))
		o.draw_line(at,at-Vector2(3,5+i%6),Color("#aabe53"),3)
		o.draw_line(at+Vector2(4,0),at+Vector2(8,-6),Color("#668536"),3)
		o.draw_rect(Rect2(at+Vector2(3,35),Vector2(8+i%6,3)),Color("#d49f5c"))
	if n==4:
		o.draw_texture_rect_region(g.mournes.ART,Rect2(190-48*zoom,222,166,110),Rect2(5,632,518,348))
		for i in 3:
			var age := fposmod(t*0.9+i/3.0,1)
			o.draw_arc(Vector2(580,106),32+200*age,0.43,2.7,30,Color(1,0.95,0.76,1-age),5)
	else:
		for x in [340,590]:
			o.draw_rect(Rect2(x,55,30,300),ink)
			o.draw_rect(Rect2(x+4,55,21,294),Color("#78442f"))
			o.draw_rect(Rect2(x+5,55,6,294),Color("#c48245"))
			o.draw_rect(Rect2(x-8,322,46,34),ink)
		o.draw_rect(Rect2(317,34,326,42),ink)
		o.draw_rect(Rect2(321,38,318,32),Color("#a45d33"))
		o.draw_rect(Rect2(321,39,318,6),Color("#e49b52"))
		for x in [355,480,605]:
			o.draw_circle(Vector2(x,56),9,ink)
			o.draw_circle(Vector2(x-1,54),5,Color("#b09a78"))
		var swing := sin(t*7.0)*exp(-1.35*t) if n in [1,2,3] else 0.0
		var pivot := Vector2(480,76)
		o.draw_set_transform(pivot,0.6*swing,Vector2.ONE)
		o.draw_rect(Rect2(-8,-7,16,45),ink)
		o.draw_circle(Vector2(0,69),52,ink)
		o.draw_circle(Vector2(0,69),47,Color("#edab48"))
		for j in 9:
			var w := 52+floori(j*j/3.0)
			var y := 66+j*8
			o.draw_rect(Rect2(-w,y,2*w,9),ink)
			o.draw_rect(Rect2(5-w,y,2*w-10,9),Color("#bb652c"))
			o.draw_rect(Rect2(5-w,y,w+14,9),Color("#eda43d"))
			o.draw_rect(Rect2(15-w,y,13,9),Color("#ffe583"))
		for y in [57,118,132]:
			var width := 52 if y==57 else 80
			o.draw_rect(Rect2(-width,y,width*2,9),ink)
			o.draw_rect(Rect2(4-width,y,width*2-8,5),g.GOLD)
		var end := Vector2(20*swing,153)
		o.draw_line(Vector2(0,138),end,ink,10)
		o.draw_circle(end,14,ink)
		o.draw_circle(end,10,Color("#9a5c36"))
		o.draw_set_transform(Vector2.ZERO)
		var knot := pivot+end.rotated(0.6*swing)
		var handle := Vector2(480,308+17*swing)
		o.draw_line(knot,handle,ink,13)
		o.draw_line(knot,handle,Color("#5892bd"),7)
		o.draw_arc(handle+Vector2(0,12),13,0,TAU,18,Color("#285176"),6)
		for i in 6:
			var pos := Vector2([68,174,278,682,786,890][i],350)
			o.draw_set_transform(pos,0,Vector2(5,5))
			g._draw_avatar(Vector2.ZERO,Vector2.RIGHT if i<3 else Vector2.LEFT,0,o,25+i)
			o.draw_set_transform(Vector2.ZERO)
	if n>=2:
		for i in 4:
			var p := Vector2(fposmod(90+i*82+g.time*80,1010)-25,122-16*i+8*sin(t+i))
			for side in [-1,1]:
				o.draw_line(p,p+Vector2(side*13,7*sin(g.time*6+i)-4),Color.WHITE,4)
	var words: String=line[1]
	if n==5 and g.mournes.giant>0:
		words="Have you told Etta about this? She'll be measuring him for a uniform next. Miss says he'll need two ties."
	g._draw_story(line[0],words)


static func clues(g) -> void:
	if g.bell_case==5:
		var base: Vector2=SPOTS[1]
		var top := Civic.SCHOOL-Vector2(0,108)
		var elbow := Vector2(base.x,top.y+49)
		g.draw_line(top,elbow,Color("#4a3231"),1)
		g.draw_line(elbow,base-Vector2(0,28),Color("#4a3231"),1)
		g.draw_circle(elbow,2,Color("#b1783d"))
		g.draw_rect(Rect2(base-Vector2(3,29),Vector2(6,30)),Color("#69372c"))
		g.draw_rect(Rect2(base-Vector2(5,3),Vector2(10,4)),Color("#534447"))
		g.draw_rect(Rect2(base-Vector2(2,29),Vector2(2,30)),Color("#db9751"))
		g.draw_rect(Rect2(base-Vector2(4,31),Vector2(8,3)),Color("#ad6936"))
		g.draw_line(base-Vector2(0,27),base-Vector2(9,27),Color("#4b3028"),4)
		var knot := base+Vector2(-9+roundi(sin(g.time*2)),-13)
		g.draw_line(base-Vector2(9,27),knot,Color("#246c93"),2)
		g.draw_arc(knot+Vector2(0,3),3,0,TAU,12,Color("#24567b"),2)
		if not g.bell_echo and Civic.in_class(g.minutes):
			var star := base-Vector2(9,36+sin(g.time*3))
			g.draw_rect(Rect2(star-Vector2(4,0),Vector2(9,1)),g.GOLD)
			g.draw_rect(Rect2(star-Vector2(0,4),Vector2(1,9)),g.IVORY)
	if g.bell_case in [1,2,3]:
		var p := target(g.bell_case)
		if g.bell_case==1:
			g.draw_arc(p,6,0,TAU,12,Color("#226091"),3)
			g.draw_line(p+Vector2(4,4),p+Vector2(15,7),Color("#226091"),2)
		elif g.bell_case==2:
			g.draw_rect(Rect2(p-Vector2(9,6),Vector2(18,12)),Color("#654739"))
			g.draw_rect(Rect2(p-Vector2(8,5),Vector2(16,9)),g.IVORY)
			g.draw_rect(Rect2(p-Vector2(7,3),Vector2(3,3)),Color("#ab543a"))
			for y in [-3,0]:
				g.draw_rect(Rect2(p+Vector2(-2,y),Vector2(8,1)),g.INK)
			var glint := p+Vector2(9,-10+roundf(sin(g.time*3)*2))
			g.draw_rect(Rect2(glint-Vector2(4,1),Vector2(9,2)),g.GOLD)
			g.draw_rect(Rect2(glint-Vector2(1,4),Vector2(2,9)),g.GOLD)
		else:
			g._draw_crate(p)
