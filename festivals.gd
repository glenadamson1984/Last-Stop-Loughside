extends RefCounted

# The calendar stores absolute days so a missed or completed year can never
# supply next year's stamps. Keepsakes survive the end of the event.
const DATES := [82,108,8,36]
const TITLES := ["Turnip Night","The Christmas Parcel","The Spring Tasting","Summer Regatta"]
const BELLS := "Five Little Bells"
const CINEMA := "The Garden Picture House"
const TASKS := [TITLES[0],TITLES[1],TITLES[2],TITLES[3],BELLS,CINEMA]
const REEL := Vector2(-585,264)
const HUNT := ["Speak to Cookie at home","Search the west garden rail","Show Sophie the film tin","Watch again at the garden rail"]
const HINTS := [
	"All four festival keepsakes are home. Talk to Cookie with C or Y. Check the garden on dry, mild afternoons.",
	"Cookie found a rusty lid. Look for a loose board on the left of the cottage gate, near the flowers.",
	"Take the reel to Sophie at home. Talk with C or Y. She plays outside on mild, dry afternoons.",
	"Return to the garden fence left of the gate whenever you fancy another screening."
]
var cinema := 0
var backwards := false
var guest_week := -1
const GUESTS := ["Rosie","Niall","Maeve","Bríd"]
const MEMORIES := [
	"That's our Moss. The envelopes dried out on my washing line. Every letter on the island came smelling of lavender.",
	"I'd forgotten that bag! Your granny made it out of my old school satchel. See the buckle? I put that dent in it with a conker.",
	"Your grandad came into the café that day dripping wet. Ordered two teas. One for him, one in a saucer for the dog.",
	"I'm the one shaking the camera. Your granny handed it to me while she went in after the letters. I was laughing that hard."
]


func guest(g) -> int:
	var week := floori(g._day()/7.0)
	return week%GUESTS.size() if cinema==3 and guest_week<week else -1


func finish_film(g,seen: bool) -> void:
	var visitor := guest(g)
	if visitor>=0 and seen:
		guest_week=floori(g._day()/7.0)
		var who: String=GUESTS[visitor]
		g.book.hearts[who]=mini(10,g.book.hearts.get(who,0)+1)
		g._show_notice(who+" stayed for the pictures   •   New guest next week")
	elif cinema!=3:
		g._show_notice("Play the film for a guest at the garden fence")
	cinema=3
	if g.tracked==CINEMA:
		g.tracked=""
const SQUARE := Vector2(2023,809)
const STAND := Vector2(0,-28)
const LAMPS := [Vector2(1816,798),Vector2(2186,798),Vector2(2426,798)]
const OPEN := ["turnip_start","parcel_start","tasting_start","regatta_start"]
const END := ["turnip_end","parcel_end","tasting_end","regatta_end"]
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
const Winter := preload("res://winter_round.gd")
const RECIPIENTS := Winter.TEAMS[0]
var globe := 0
var toy_x := 0.0

func steer_globe(g,delta: float) -> void:
	var direction := Input.get_axis("move_left","move_right")
	toy_x=clampf(toy_x+direction*delta*28,-17,17)
	if (g.chapter.beat==0 and toy_x>=16) or (g.chapter.beat==1 and toy_x<=-16):
		g.sound.play("bell",0.5,1.4 if toy_x>0 else 1.0)
		g._advance_scene()

var last_winter := 0
# Indexed by venue (pub, vets, surgery). Rotate the first stop every year.
const ROUTES := [[1,0,2],[2,1,0],[0,2,1]]
const RHYMES := [
	"",
	"Lucy's rhyme this year. A plaster for a ghostly knee, a dog that barks up the wrong tree, a hare that plays a tune for tea.",
	"Ben's rhyme goes like this. A fiddle by the fire, a doctor in a choir, a cat who keeps on climbing higher."
]
const NEW_CLUES := [
	[],
	["Listen for a fiddle by the fire. The last light is outside the Copper Hare.","The ghost has his plaster. Now where would you take a dog with a hoarse bark?","The ghost bumped his knee on a gravestone. Find him a plaster on Market Street."],
	["Follow the music to the pub. Who's playing the fiddle by the fire?","The cat's come down from the tree. Find the lantern where the vet can check her paws.","The doctor sings bass. Follow his voice to the surgery door."]
]


func trail_year(g) -> int:
	return floori(g._day()/112.0)%ROUTES.size()


func lamp(g) -> int:
	return ROUTES[trail_year(g)][step-1]


func riddle(g) -> String:
	var year := trail_year(g)
	return CLUES[step-1] if year==0 else NEW_CLUES[year][lamp(g)]


const ENCORE := ["hollow_bells","harbour_bells"]
const CHOIR := [Vector2(-183,10),Vector2(-88,8),Vector2(68,10),Vector2(197,8),Vector2(271,10)]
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
const AFTER_CONCERT := [
	[
		"Did ye hear that last note come back across the lough? Rosie rang the shelter bell. We had a word with her on Tuesday.",
		"I heard a wee squeak in the quiet bit. My turnip's got a mouse in it.",
		"The eyes I put on the back worked. Nobody pinched a single sweet.",
		"That spider sat through the whole tune on my sleeve. I think he liked the low notes.",
		"Lost a tooth on the last note. Only the apple one, mind.",
		"Tell me you heard the whistling after we stopped. There's no bins out on the water."
	],
	[
		"We left a gap in the last verse for Willow Bank. There's only Rosie over there and she came in bang on time.",
		"Miss says I can keep the low bell over Christmas. Mam wants a word with Miss.",
		"I've put a bell on Granny's gate. If Santa goes there again at least we'll hear him.",
		"Look at the very top of the tree. The angel's hat's over one eye. Just like my da after dinner.",
		"I heard a bicycle bell in the chorus. Me da's away round the back looking very guilty.",
		"The wee baby off the ferry slept through all five bells. Then I opened a sweet and up she sat."
	]
]
var voices := 0
var played := false
var date := -1
var step := 0
var keepsakes := 0
var replay := -1
var songs := 0
var supper := false
var tasting_day := -1


func can_replay(g, kind: int) -> bool:
	return kind>=0 and (keepsakes & (1<<kind))!=0 and not g.chapter.playing()


func has_song(kind: int) -> bool:
	return kind in [0,1] and (songs & (1<<kind))!=0


func watch(g, kind: int, choir := false) -> void:
	if can_replay(g,kind) and (not choir or has_song(kind)):
		replay=kind
		g.chapter.start(ENCORE[kind] if choir else END[kind])


func save() -> Dictionary:
	return {"globe":globe,"last_winter":last_winter,"cinema":cinema,"guest_week":guest_week,"supper":supper,"songs":songs,"start_time":start_time,"result":result,"best":best,"gold_flag":gold_flag,"voices":voices,"played":played,"date":date,"step":step,"keepsakes":keepsakes,"tasting_day":tasting_day}


func restore(data: Dictionary) -> void:
	globe=clampi(data.get("globe",0),0,2)
	last_winter=clampi(data.get("last_winter",0),0,2)
	replay=-1
	start_time=data.get("start_time",-1.0)
	result=data.get("result",-1.0)
	best=data.get("best",-1.0)
	gold_flag=data.get("gold_flag",false)
	voices=clampi(data.get("voices",0),0,31)
	played=data.get("played",false)
	supper=played and data.get("supper",false)
	date=data.get("date",-1)
	step=clampi(data.get("step",0),0,5)
	keepsakes=clampi(data.get("keepsakes",0),0,15)
	cinema=clampi(data.get("cinema",0),0,3) if keepsakes==15 else 0
	guest_week=data.get("guest_week",-1) if cinema==3 else -1
	backwards=false
	tasting_day=data.get("tasting_day",date if step==5 and date%112==8 else -1)
	songs=clampi(data.get("songs",0),0,3) & keepsakes
	# Older saves only recorded the current year's performance.
	if played and step==5 and date>=0 and date%112 in [82,108]:
		songs |= 1<<DATES.find(date%112)


func today(g) -> int:
	if not g.cafe_open or g.legacy.pending():
		return -1
	return DATES.find(g._day()%112)


func sync(g) -> void:
	if date!=g._day():
		date=g._day()
		start_time=-1.0
		result=-1.0
		voices=0
		played=false
		supper=false
		step=0
	if g.tracked==BELLS and (today(g)<0 or step!=5 or played):
		g.tracked=""
	if g.tracked in TITLES and (today(g)!=TITLES.find(g.tracked) or step==5):
		g.tracked=""


# Neighbours share the lead-up, then react to this year's performance.
const CHAT := {
	"Maeve":[
		"I've a pot of soup on for Turnip Night. Three lanterns went out the door and six bowls came back. There's a mystery for you.",
		"Erin's at the fountain sorting the Christmas parcels. I sent a cake up for the helpers. Apparently there's only one helper and it's Erin.",
		"I could hear those five bells through the oven fan. Your grandad used to tap the last two notes on the counter with his change.",
		"I'd forgotten the second verse until the children started. There I was in the flour store singing away with nobody listening. I hope."
	],
	"Niall":[
		"Sold Erin six turnips for the square. She wanted a receipt for five. The sixth one's gone home on her head.",
		"Take a wee run to Market Square. There's a parcel out there wrapped in last week's paper. Save me the crossword, will you?",
		"One of those bells was off my shop door. Every time the wee lad played it I got up to serve somebody.",
		"The whole shop went quiet for the carol. First time I've heard the clock tick since I bought the place."
	],
	"Rosie":[
		"Your grandad put a turnip on the bow one year. Had to take it off. Nobody would get on till he paid his fare.",
		"There's a tin in the Christmas round with a dent in one corner. I sat on it on the way back from the dancing. Mind the lining.",
		"Five bells clear across the water. I rang the shelter bell back. Tell the young ones they had an audience on Willow Bank.",
		"That carol carried all the way over here. I opened the door and set another place at the table."
	],
	"Leah":[
		"I'm taping the ghost at the fountain. So far I've got two buses and Hugh blowing his nose.",
		"Erin wants the sound of snow for the school tape. Stand by the fountain a minute and try not to think too loudly.",
		"I turned the tape over and there it was. A sixth bell, way off, after the last note. Who's over on Willow Bank?",
		"I've the whole carol on tape. Right at the end you can hear somebody whisper, 'Are we famous yet?'"
	],
	"Owen":[
		"Made a stand for the lantern outside the vets. The dog thinks it's a new neighbour. Been sitting beside it all morning.",
		"Carved five wee handles for the school bells. Ronan's got the one with the ferry on it.",
		"That was Ronan on the low bell. Made the handle out of a bit of the old landing. Still knows when to come in.",
		"Did you see Ronan holding the bell with both hands? I made that handle twice. He wanted room for his mittens."
	]
}


func chat(g, who: String) -> String:
	var kind := today(g)
	if kind==SUMMER and who=="Dessie":
		if played:
			return "She'll do nine seconds on the nose. Faster if you leave off the wee sailor. He won't hear of it."
		return "The school asked for an old alarm clock. Turns out they only wanted the spring. If the wee boat rings at seven, that's why."
	if kind==SUMMER and who=="Bríd":
		return "They've a wind-up boat in the race. I fitted a propeller. Wouldn't start the first time. Had the key in my pocket."
	if kind==SPRING and who=="Niall":
		if played:
			return "Thirty points! I had to come round the counter to see how Ronan made eleven with one card."
		if g.bakery.hamper(g):
			return "Did you check outside your cottage gate? I left the makings of a loaf there. Take jam and berries to the square as well."
		return "Erin's running the tasting. One loaf, a jar of jam and a few berries. Don't let Conor near the bread till she's ready."
	if kind==SPRING and who=="Maeve":
		return "Ronan gave my sponge a twelve once. Out of ten. I kept the card." if played else "You'd best get down to the fountain. I heard the judges practising their serious faces."
	if kind not in [0,1] or not CHAT.has(who):
		return ""
	if step==5 and not played:
		var i := next_bell()
		if i<0:
			return "All five are ready. Give Erin the nod at the fountain before the children head home."
		return "Have you heard "+g.Civic.NAMES[i+1]+"'s bell yet? The children are waiting round the fountain in Eastshore."
	return CHAT[who][kind+(2 if played else 0)]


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
	if racing(g):
		return COURSE[step-1]+"   •   "+clock(g)+"   /   Rocket 9.0 s" if g.stage==g.Stage.SAILING else "Board the ferry for the regatta"
	if step==0:
		return TITLES[today(g)]+" at Market Square"
	if step==4:
		return "Return to Market Square"
	if step==5:
		return choir_entry(g)[1] if not played else "See you next year!"
	if today(g)==SPRING:
		return ORDERS[step-1]
	if today(g)==0:
		return ["Find the singing hare","Follow the paw prints","Find the doctor's light"][lamp(g)]
	return LABELS[step-1] if Winter.year(g)==0 else Winter.TASKS[Winter.year(g)][step-1]


func entry(g) -> Array:
	var hint := "Today only. Find the fountain between the pub and vets in Eastshore. Come back before midnight."
	if step==0 and today(g)==SPRING:
		hint="Bring one loaf, one jar of jam and one load of berries to Erin at Eastshore fountain before midnight."
		if g.bakery.hamper(g):
			hint+=" Niall left flour and yeast outside your gate."
	if step in [1,2,3]:
		hint="Red, yellow, then mint. Beat the Wee Rocket's 9 seconds for a gold pennant. Every finisher earns 20 coins from Erin before midnight." if racing(g) else GUIDE[step-1] if today(g)==SPRING else riddle(g) if today(g)==0 else "Take the parcels inside the surgery, vets and pub, in order. Speak to the person at the counter."
	elif step==4:
		hint="Meet Erin by the fountain for the last surprise."
	if today(g)==1 and step in [1,2,3]:
		var recipient := Winter.person(g)
		hint="Enter "+g.Town.TITLES[recipient/3]+" and look for the red parcel over "+g.Town.NAMES[recipient]+". Take the gifts round before midnight."
	return [TITLES[today(g)],objective(g),step==5,hint]


func target(g) -> Vector2:
	if racing(g):
		return GATES[step-1]
	if today(g)==SUMMER:
		return SQUARE
	if today(g)==SPRING:
		return SQUARE+CHOIR[JUDGES[step-1]] if step in [1,2,3] else SQUARE
	if step==5 and next_bell()>=0:
		return SQUARE+CHOIR[next_bell()]
	if step in [1,2,3]:
		return LAMPS[lamp(g)] if today(g)==0 else g.Town.DOORS[Winter.person(g)/3]
	return SQUARE


func local_task(g) -> String:
	if g.stage!=g.Stage.EXPLORE or g.room!=g.Room.OUTSIDE or g.tracked!="" or played:
		return ""
	var kind := today(g)
	if kind<0 or not Rect2(1670,736,810,140).has_point(g.player):
		return ""
	return BELLS if step==5 else TITLES[kind]


func by_child(g, spot: Vector2) -> bool:
	var offset: Vector2=g.player-spot
	return absf(offset.x)<18 and offset.y>=-38 and offset.y<=16


func occupied(g, point: Vector2) -> bool:
	if not Rect2(1820,766,500,50).has_point(point):
		return false
	var kind := today(g)
	if kind<0:
		return false
	for index in range(-1,0 if kind==SUMMER else CHOIR.size()):
		var feet: Vector2=SQUARE+STAND+(Vector2.ZERO if index<0 else CHOIR[index])
		var d := point-feet
		if absf(d.x)<13 and d.y>-10 and d.y<21:
			return true
	return false


func singer(g) -> int:
	for i in CHOIR.size():
		if by_child(g,SQUARE+CHOIR[i]):
			return i
	return -1


func cinema_goal(g) -> Vector2:
	if cinema in [1,3]:
		return REEL
	if g.Family.outside(g):
		return g.Family.YARD[3 if cinema==0 else 2]
	return g.COTTAGE_DOOR


func cinema_prompt(g) -> String:
	if keepsakes!=15 or g.player.distance_to(REEL)>19:
		return ""
	var visitor := guest(g)
	if visitor>=0:
		return "Invite "+GUESTS[visitor]+" to the film"
	return ["","Lift the loose board","","Show the garden film"][cinema]


func follow_cookie(g) -> void:
	cinema=1
	g.tracked=CINEMA
	g.mournes.tracking=""
	g.pin=0
	g._talk("COOKIE","Cookie puts a rusty lid at your feet. There's a wee trail of earth going out to the garden rail, left of the gate.")


func picture_house(g) -> void:
	if cinema==1:
		cinema=2
		g._talk("UNDER THE RAIL","A round film tin wrapped in oilcloth. Someone's scratched 'West Pier, 1974' into the lid. Sophie will want a look at this.")
	elif cinema in [2,3]:
		backwards=false
		g._start_scene("garden_film")


func prompt(g) -> String:
	if today(g)<0:
		return ""
	if today(g)==SUMMER:
		return ("Meet Erin" if step in [0,4] else "Check the course") if step<5 and by_child(g,SQUARE) else ""
	if today(g)==SPRING:
		return spring_prompt(g)
	var i := singer(g)
	if i>=0:
		return "Talk to "+g.Civic.NAMES[i+1]
	if step==5:
		if voices==31 and not played and by_child(g,SQUARE):
			return "Conduct the school bells"
		if played and by_child(g,SQUARE):
			return "Talk to Erin"
		return ""
	if by_child(g,SQUARE):
		return "Meet Erin" if step in [0,4] else "Ask Erin for a hint"
	if today(g)==0 and step>0:
		for at: Vector2 in LAMPS:
			if g.player.distance_to(at)<22:
				return "Check turnip lantern"
	return ""


func interact(g) -> void:
	var kind := today(g)
	if kind==SUMMER:
		if step in [0,4]:
			g._start_scene(OPEN[kind] if step==0 else END[kind])
		else:
			g._talk("ERIN",entry(g)[3])
		return
	if kind==SPRING:
		spring_serve(g)
		return
	var i := singer(g)
	if played and (i>=0 or by_child(g,SQUARE)):
		var reply: String=AFTER_CONCERT[kind][i+1]
		if i<0 and g.petition.renewed:
			reply="We kept the last two notes for your grandad. Miss says we'll play them on the first school boat back. Imagine if we'd lost that boat."
		g._talk(g.Civic.NAMES[i+1].to_upper(),reply)
		return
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
		g._talk("THE LANTERN",riddle(g) if step<4 else "All three are lit. There's a fourth glow back at the fountain.")
	else:
		g._talk("ERIN",entry(g)[3])


func delivery(g, visitor: int) -> bool:
	return today(g)==1 and step in [1,2,3] and visitor==Winter.person(g)


func give(g, visitor: int) -> void:
	var who: String = g.Town.NAMES[visitor]
	var gift: bool = g.Town.ferry_gift(g,who)
	var line: String=GIFTS[step-1] if Winter.year(g)==0 else Winter.REPLIES[Winter.year(g)][step-1]
	g._talk(who.to_upper(),line+(" Here’s five coins for the ferry fund." if gift else ""))
	step+=1
	g.sound.play("bell",0.4,1.5)


func complete(g, scene: String) -> void:
	if scene in ENCORE and not played:
		songs |= 1<<ENCORE.find(scene)
		played=true
		sync(g)
		g._show_notice("Christmas dinner   •   Talk to Laura at home" if today(g)==1 else "Four keepsakes   •   Talk to Cookie at home" if keepsakes==15 and cinema==0 else "The school bells   •   See you next year!")
	elif scene in OPEN and step==0:
		step=1
		g.tracked=TITLES[today(g)]
		g.mournes.tracking=""
		g._show_notice("Look for the red parcel above each person" if today(g)==1 else objective(g))
	elif scene in END and step==4:
		step=5
		keepsakes |= 1<<today(g)
		if today(g)==1:
			last_winter=Winter.year(g)
			globe=maxi(globe,last_winter)
		if today(g)==SUMMER:
			played=true
			gold_flag=gold_flag or beat_rocket(result)
			g.coins+=20
			sync(g)
			g.sound.play("bell")
			g._show_notice("20 coins   •   "+("Gold pennant" if beat_rocket(result) else "Regatta flag")+"   •   "+("See Cookie" if keepsakes==15 and cinema==0 else clock(g)))
			return
		if today(g)==SPRING:
			played=true
			tasting_day=g._day()
			g.coins+=30
			sync(g)
			g.sound.play("bell")
			g._show_notice("30 coins   •   See Cookie at home" if keepsakes==15 and cinema==0 else "30 coins   •   Spring ribbon for the cottage")
			return
		g.coins+=12
		sync(g)
		g.sound.play("bell")
		g._show_notice("12 coins   •   See Cookie at home" if keepsakes==15 and cinema==0 else "12 coins   •   A keepsake for your cottage")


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


func bunting(g, kind: int) -> void:
	var view: Rect2=g._visible_area().grow(25)
	var posts: Array=g.Town.LAMP_POSTS
	var shades := [Color("#ff554a"),Color("#ffef8c"),Color("#57e4bb"),Color("#ffbc6a")]
	for i in range(1,posts.size()):
		var span: int=posts[i]-posts[i-1]
		var start := Vector2(posts[i-1],758)
		if not view.intersects(Rect2(start,Vector2(span,22))):
			continue
		var count := roundi(span/12.0)
		var last := start
		for j in range(1,count+1):
			var u := float(j)/count
			var point := start+Vector2(roundf(span*u),roundf(sin(PI*u)*minf(9,span*0.07)))
			g.draw_line(last,point,Color("#47333c"),1)
			last=point
			if j==count:
				continue
			var col: Color=shades[(i+j)%4]
			if kind==1:
				g.draw_circle(point+Vector2(0,3),5+sin(g.time*2+i+j),Color(col,0.23))
				g.draw_rect(Rect2(point+Vector2(-1,0),Vector2(2,2)),g.INK)
				g.draw_rect(Rect2(point+Vector2(-2,2),Vector2(4,4)),col)
				g.draw_rect(Rect2(point+Vector2(-1,2),Vector2(2,2)),g.IVORY)
			else:
				if kind==0:
					col=Color("#ff8a30") if j%2 else Color("#583663")
				for k in 4:
					g.draw_rect(Rect2(point+Vector2(k-4,1+2*k),Vector2(8-2*k,2)),col)


func draw(g) -> void:
	var kind := today(g)
	if kind<0:
		return
	bunting(g,kind)
	var view: Rect2=g._visible_area().grow(40)
	var host := SQUARE+STAND
	if view.has_point(host):
		g.Civic.child(g,0,host,Vector2.DOWN)
	if kind==SUMMER:
		course(g)
		for side in [-1,1]:
			flag(g,host+Vector2(18*side,4),Color(COLOURS[side+1]))
		return
	for i in CHOIR.size():
		var at: Vector2 = SQUARE+CHOIR[i]+STAND
		if not view.has_point(at):
			continue
		g.Civic.child(g,i+1,at,Vector2.DOWN)
		if kind!=SPRING and step==5 and not (voices & (1<<i)):
			note(g,at-Vector2(0,24),g.GOLD)
	if kind==SPRING:
		fair(g)
		return
	if step==5 and voices==31 and not played:
		note(g,host-Vector2(0,24),g.GOLD)
	for side in [-1,1]:
		token(g,host+Vector2(side*19,2),kind==1)
	if kind==0:
		for i in 3:
			token(g,LAMPS[i],false,step>ROUTES[trail_year(g)].find(i)+1)


func note(o,at: Vector2,tint: Color) -> void:
	var ink := Color("#202438")
	o.draw_circle(at,4,ink)
	o.draw_rect(Rect2(at+Vector2(1,-10),Vector2(4,11)),ink)
	o.draw_rect(Rect2(at+Vector2(4,-9),Vector2(4,5)),ink)
	o.draw_rect(Rect2(at+Vector2(-2,-1),Vector2(5,3)),tint)
	o.draw_rect(Rect2(at+Vector2(2,-9),Vector2(2,10)),tint)
	o.draw_rect(Rect2(at+Vector2(4,-8),Vector2(3,2)),tint)


func ring(g, delta: float) -> void:
	if g.chapter.beat!=0:
		return
	var kind := ENCORE.find(g.chapter.scene)
	if kind<0:
		return
	if kind==0 and g.chapter.elapsed<2.35 and g.chapter.elapsed+delta>=2.35:
		g.sound.play("bell",0.48,0.5)
	for i in 5:
		var strike := 0.25+0.38*i
		if g.chapter.elapsed<strike and g.chapter.elapsed+delta>=strike:
			g.sound.play("bell",0.55,TUNES[kind][i])


func fourth_lantern(g,o) -> void:
	var t: float=g.chapter.elapsed if g.chapter.beat==0 else 3.0
	var down := smoothstep(0.0,1.25,t)
	var up := smoothstep(1.35,2.4,t)
	var nail := Vector2(510,roundi(117-378*(1-down+up)))
	var base := Vector2(510,roundi(350-378*(1-down)))
	var glow := smoothstep(1.12,1.55,t)
	for i in 7:
		o.draw_circle(base-Vector2(0,87),250-25*i,Color(1,0.65,0.18,glow*0.055))
	for x in [110,256,839]:
		o.draw_set_transform(Vector2(x,344),0,Vector2(5,5))
		token(o,Vector2.ZERO,false)
	o.draw_set_transform(Vector2.ZERO)
	for i in 2:
		o.draw_set_transform(Vector2(368+i*304,335),0,Vector2(4,4))
		g._draw_avatar(Vector2.ZERO,Vector2.RIGHT if i==0 else Vector2.LEFT,0,o,25+i)
	o.draw_set_transform(Vector2.ZERO)
	o.draw_arc(base-Vector2(0,147),84,PI,TAU,24,Color("#231c31"),9)
	o.draw_arc(base-Vector2(0,147),84,PI,TAU,24,g.GOLD,3)
	for side in [-1,1]:
		o.draw_rect(Rect2(base.x+84*side-5,base.y-148,10,49),Color("#231c31"))
		o.draw_rect(Rect2(base.x+84*side-2,base.y-148,4,49),g.GOLD)
	if t<2.4:
		# A shadow coming over the roof. Only the fingertips catch the candlelight.
		var ink := Color("#20192c")
		o.draw_set_transform(nail+Vector2(roundf(up*170),0),0,Vector2(6,6))
		g._sprite_pixels(o,Vector2(-13,-22),[
			"...........###############",
			"..........################",
			".........#################",
			"........##################",
			".......###################",
			"......####################",
			".....#####################",
			"....######################",
			"...######################.",
			"..######################..",
			".######################...",
			".#####################....",
			"######################....",
			"#######...############....",
			"######.....###########....",
			"#####......######.####....",
			"#####......#####..####....",
			"#####......#####..###a....",
			"#####......####a...aa.....",
			".####a.....####a..........",
			".#####a...#####a..........",
			"..#####a..####a...........",
			"...#aaaa..aaaa............"
		],{"#":ink,"a":Color("#965044")},false)
		o.draw_set_transform(Vector2.ZERO)
	o.draw_set_transform(base,0,Vector2(5,5))
	var wax := Color("#fff9ac").lerp(Color("#ffbc42"),0.3+0.25*sin(t*8)) if t>=1.15 else Color("#412837")
	g._sprite_pixels(o,Vector2(-19,-34),[
		".....................###..............",
		"...........####.....#ggg#.............",
		"..........#gggg##..#ggg#..............",
		"...........##gggg##ggg#..####.........",
		".............###ggggg####gggg#........",
		"...........#######ggggggg####.........",
		"........###mmmmmmmmggmmmmm###.........",
		"......##mmpppppmmmmmmmmmmmmmm##.......",
		".....#mmppppppppppppppppppmmmmm#......",
		"....#mpptttttpppppppppppppppmmmm#.....",
		"...#mppttttttttttttttttttttpppmmm#....",
		"..#mpppttttttttttttttttttttttpppmm#...",
		"..#pppttttttttttttttttttttttttppmm#...",
		".#pppttt#####tttttttttttt#####tppmm#..",
		".#ppttt##www##tttttttttt##www##tppm#..",
		".#pttt##wwwww##tttttttt##wwwww##tpm#..",
		".#pttt#wwwwwww#tttttttt#wwwwwww#tpm#..",
		".#pttt#########tttttttt#########tpm#..",
		".#pttttttttttttttt##tttttttttttttpm#..",
		".#ptttttttttttttt#ww#ttttttttttttpm#..",
		".#ppttttttttttttt####tttttttttttppm#..",
		"..#ptttt##tttttttttttttttttt##ttpp#...",
		"..#ppttt#w##################w#ttpp#...",
		"...#pptt##www##wwwwwwww##www##tpp#....",
		"...#ppptt##ww##www##www##ww##tppp#....",
		"....#ppptt###wwwww##wwwww###tppp#.....",
		".....#pppptt##############ttppp#......",
		"......#ppppttttttttttttttttppp#.......",
		".......##ppppppptttttttppppp##........",
		".........##mmmmppppppppmmm##..........",
		"...........####mmmmmmm####............",
		"...............#######................",
		".................#m#..................",
		"..................##.................."
	],{"#":Color("#331f33"),"m":Color("#8d4057"),"p":Color("#c56849"),"t":Color("#f4ac56"),"w":wax,"g":Color("#8ea14a")},false)
	o.draw_set_transform(Vector2.ZERO)
	for i in 16:
		var age := fposmod(t*0.45+i*0.38,1.0)
		o.draw_rect(Rect2(510+sin(i*13+age)*113,280-age*220,5,5),Color(1,0.87,0.38,glow*(1-age)))


func film(g, beat: Array, pan: float) -> void:
	var o=g.overlay
	var kind := replay if replay>=0 else today(g)
	if kind==SUMMER:
		race_film(g,beat,pan)
		return
	if kind==SPRING:
		tasting(g,beat,pan)
		return
	var winter := kind==1
	var edition := last_winter if replay>=0 else Winter.year(g)
	if winter and edition and g.chapter.scene==END[1]:
		Winter.film(g,edition)
		return
	var offset := roundf(40*pan)
	o.draw_rect(Rect2(0,0,960,540),Color("#14263b" if winter else "#292038"))
	for i in 3:
		o.draw_texture_rect_region(g.Town.FRONT,Rect2(-44+350*i+offset,-75,350,380),g.Town.facade(i),Color("#98acd2" if winter else "#bf7f87"))
	o.draw_rect(Rect2(0,291,960,249),Color("#aac7d2" if winter else "#57404b"))
	for i in 70:
		var y := fposmod(i*71+g.time*(30+i%18),355) if winter else 52+13*sin(i*0.38)
		o.draw_rect(Rect2(i*14,y,4 if winter else 7,5),Color.WHITE if winter else g.GOLD)
	if g.chapter.scene in ENCORE:
		# The far shore answers the children's last note.
		var reply: float = g.chapter.elapsed-2.35 if g.chapter.beat==0 else g.chapter.elapsed+0.25
		if reply>=0 and winter:
			for i in 12:
				var light := Vector2(33+i*81,289+(i*17)%19)
				if fposmod(reply*2.6-i*0.17,1.0)<0.53:
					o.draw_circle(light,12,Color("#ffe08344"))
					o.draw_rect(Rect2(light-Vector2(4,4),Vector2(8,8)),Color("#fff6c1"))
		elif reply>=0 and reply<1.6:
			note(o,Vector2(858,roundf(162-36*reply)),g.GOLD)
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
	if g.chapter.scene==END[0]:
		fourth_lantern(g,o)
		g._draw_story(beat[0],beat[1])
		return
	o.draw_set_transform(Vector2(458+offset,339),0,Vector2(5,5))
	g._draw_avatar(Vector2(-19,0),Vector2.RIGHT,0,o,0)
	g._draw_avatar(Vector2(17,0),Vector2.LEFT,0,o,25)
	for x in [-67,0,67]:
		token(o,Vector2(x,2),winter)
	o.draw_set_transform(Vector2.ZERO)
	var line: String = beat[1]
	if g.chapter.scene==OPEN[0] and g.chapter.beat==1 and trail_year(g)>0:
		line=RHYMES[trail_year(g)]
	if g.chapter.scene==OPEN[1] and edition:
		line=Winter.INTRO[edition][g.chapter.beat]
	g._draw_story(beat[0],line)


const SPRING := 2
const SCHOOL_REVIEWS := [
	"I've put a lid on the scores for next year. Ten means ten. Ronan's appealing.",
	"I gave your loaf a nine so you'd have to come back next year. Clever, eh?",
	"I did all the sums twice. Thirty points, and one of them wasn't even on the scale.",
	"Would you ever write down how you make that jam? My granny's had three goes at it.",
	"The ducks followed the crumbs all the way from the square. Miss says they can't enrol.",
	"I gave the berries eleven. They were a ten, but there was a wee one hiding under the leaf."
]


func school_review(g, pupil: int) -> String:
	if tasting_day>=0 and g._day()-tasting_day in range(1,8):
		return SCHOOL_REVIEWS[pupil]
	return ""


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
	if by_child(g,SQUARE) and step<5:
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
		var at: Vector2 = SQUARE+CHOIR[JUDGES[j]]+STAND
		g.draw_rect(Rect2(at+Vector2(-16,-4),Vector2(32,12)),Color("#6b3f33"))
		g.draw_rect(Rect2(at+Vector2(-16,-5),Vector2(32,8)),Color("#fff0bf"))
		for i in 4:
			g.draw_rect(Rect2(at+Vector2(i*8-16,-5),Vector2(4,8)),Color("#d56a56"))
		if step>j+1:
			g.Kit.icon(g,PLATES[j],Rect2(at+Vector2(-8,-11),Vector2(16,16)))
		elif step==j+1:
			g.Kit.icon(g,PLATES[j],Rect2(at+Vector2(-11,-48),Vector2(22,22)))
	ribbon(g,SQUARE+STAND+Vector2(17,4))


func tasting(g,beat: Array,pan: float) -> void:
	var o=g.overlay
	var results: bool=g.chapter.scene==END[SPRING]
	o.draw_rect(Rect2(0,0,960,540),g.INK)
	o.draw_texture_rect_region(g.INTERIORS,Rect2(-20*pan,0,980,392),Rect2(0,627,1254,627))
	for i in 3:
		var x := 230+i*250
		var lift := 1.0 if g.chapter.beat>0 else smoothstep(0.12+i*0.36,0.42+i*0.36,g.chapter.elapsed)
		o.draw_set_transform(Vector2(x,253-roundf(5*sin(lift*PI))),0,Vector2(5,5))
		g._draw_avatar(Vector2.ZERO,Vector2.DOWN,0,o,JUDGES[i]+26)
		o.draw_set_transform(Vector2.ZERO)
		if results:
			var y := 266-roundi(151*lift)
			o.draw_rect(Rect2(x+65,y,9,164),Color("#6d382b"))
			o.draw_rect(Rect2(x+67,y,4,164),Color("#dd9b54"))
			o.draw_rect(Rect2(x+34,y-46,72,58),Color("#432d37"))
			o.draw_rect(Rect2(x+38,y-42,64,50),Color("#fff0be"))
			o.draw_string(ThemeDB.fallback_font,Vector2(x+38,y-5),str(9+i),HORIZONTAL_ALIGNMENT_CENTER,64,36,Color("#a73443"))
			var hand_y := 247-5*roundi(10*lift)
			var outline := Color("#332739")
			var sleeve := Color("#2f6465")
			o.draw_rect(Rect2(x+26,202,16,27),outline)
			o.draw_rect(Rect2(x+27,207,10,22),sleeve)
			for j in 6:
				var elbow := Vector2(x+35+5*j,220+5*roundi((hand_y-220)*j/25.0))
				o.draw_rect(Rect2(elbow-Vector2(5,10),Vector2(14,20)),outline)
				o.draw_rect(Rect2(elbow-Vector2(6,5),Vector2(12,10)),sleeve)
			o.draw_rect(Rect2(x+59,hand_y-10,20,20),outline)
			o.draw_rect(Rect2(x+62,hand_y-6,14,12),Color("#a75d3e" if i==1 else "#ffca94"))
	o.draw_rect(Rect2(0,227,960,142),Color("#ffe6bd"))
	for i in 24:
		o.draw_rect(Rect2(i*40,227,20,142),Color("#cb505467"))
	for i in 4:
		o.draw_rect(Rect2(0,227+40*i,960,20),Color("#cb505467"))
	for i in 3:
		var pos := Vector2(230+i*250,286)
		o.draw_circle(pos,56,g.IVORY)
		o.draw_arc(pos,48,0,TAU,48,Color("#599ab5"),3)
		if results:
			g.Kit.icon(o,PLATES[i],Rect2(pos-Vector2(44,44),Vector2(88,88)))
	if results:
		o.draw_set_transform(Vector2(598,326-18*pan),0,Vector2(4,4))
		ribbon(o,Vector2.ZERO)
		o.draw_set_transform(Vector2.ZERO)
	g._draw_story(beat[0],beat[1])


const SUMMER := 3
const ROCKET_TIME := 9.0
var gold_flag := false
const GATES := [Vector2(1030,184),Vector2(580,475),Vector2(1080,505)]
const COURSE := ["Beacon turn","Home turn","Willow turn"]
const COLOURS := ["#f87154","#ffcc46","#84efbd"]
var start_time := -1.0
var result := -1.0
var best := -1.0


func racing(g) -> bool:
	return step in [1,2,3] and today(g)==SUMMER


func guided(g) -> bool:
	return racing(g) and g.tracked==TITLES[SUMMER] and g.pin==0


func clock(g) -> String:
	if result>=0:
		return "%.1f s"%result
	return "%.1f s"%((g.minutes-start_time)/2.0) if start_time>=0 else "Start at first flag"


func pass_gate(g) -> void:
	if not racing(g) or g.ferry.distance_to(GATES[step-1])>48:
		return
	if step==1:
		start_time=g.minutes
	g.sound.play("bell",0.6,0.9+step*0.15)
	step+=1
	if step==4:
		result=maxf(0,(g.minutes-start_time)/2.0)
		if best<0 or result<best:
			best=result
		g._show_notice("Finish   •   "+clock(g)+"   •   Return to Erin")
	else:
		g._show_notice("Flag %d of 3   •   "%(step-1)+COURSE[step-1]+" next")


func flag(o, at: Vector2, colour: Color) -> void:
	o.draw_rect(Rect2(at+Vector2(-1,-22),Vector2(2,22)),Color("#522e31"))
	for i in 12:
		o.draw_rect(Rect2(at+Vector2(1+i,-22+floori(i/3.0)),Vector2(1,9-floori(i*0.67))),colour)
	o.draw_rect(Rect2(at+Vector2(-7,-3),Vector2(14,4)),Color("#fff2bd"))
	o.draw_rect(Rect2(at+Vector2(-6,1),Vector2(12,3)),colour)


func beat_rocket(seconds: float) -> bool:
	return seconds>=0 and roundi(seconds*10)<roundi(ROCKET_TIME*10)


func rocket_position(seconds: float) -> Vector2:
	var leg := 0 if seconds<ROCKET_TIME/2 else 1
	var fraction := clampf(seconds*2.0/ROCKET_TIME-leg,0,1)
	return GATES[leg].lerp(GATES[leg+1],fraction)+Vector2(0,-24)


func rocket(g,o,at: Vector2,scale_factor: float,facing: int,moving: bool) -> void:
	o.draw_set_transform(at.round(),0,Vector2(scale_factor*facing,scale_factor))
	if moving:
		for i in 12:
			var age := fposmod(g.time*1.7+i*0.083,1.0)
			o.draw_rect(Rect2(-13-age*24,-1+sin(i*4)*age*5,5,1.5),Color(0.86,1,1,1-age))
	var edge := Color("#392636")
	o.draw_rect(Rect2(-9,-12,16,10),edge)
	o.draw_rect(Rect2(-7,-11,13,7),Color("#fff2bf"))
	for x in [-6,-1,4]:
		o.draw_rect(Rect2(x,-10,3,4),Color("#206081"))
	o.draw_rect(Rect2(-10,-14,19,3),edge)
	o.draw_rect(Rect2(-9,-14,17,2),g.GOLD)
	o.draw_rect(Rect2(-2,-20,2,7),edge)
	var offset := 4*absf(cos(g.time*6)) if moving else 4.0
	for side in [-1,1]:
		var centre := Vector2(-1+side*offset,-20)
		o.draw_circle(centre,4,edge)
		o.draw_circle(centre,3,g.GOLD)
		o.draw_circle(centre,1.5,edge)
	for i in 7:
		o.draw_rect(Rect2(-15+floori(i/2.0),i-6,32-i*2,1),edge)
		if i in [1,2,3,4,5]:
			o.draw_rect(Rect2(-14+floori(i/2.0),i-6,30-i*2,1),g.GOLD if i==1 else Color("#2677bc"))
	o.draw_set_transform(Vector2.ZERO)


func course(g) -> void:
	if not racing(g) and step!=4:
		return
	var seconds: float=(g.minutes-start_time)/2.0 if start_time>=0 else 0.0
	var pos := rocket_position(seconds)+Vector2(0,roundf(sin(g.time*4)))
	rocket(g,g,pos,1,-1 if seconds<ROCKET_TIME/2 else 1,step>1 and seconds<ROCKET_TIME)
	for i in 3:
		var at: Vector2 = GATES[i]
		var colour := Color(COLOURS[i]) if i>=step-1 else Color("#9ea6aa")
		for side in [-1,1]:
			flag(g,at+Vector2(0,side*46+roundf(sin(g.time*3))),colour)
		if step-1==i:
			g.draw_arc(at,48,0,TAU,48,colour,2)


func chart(g, origin: Vector2, factor: float) -> void:
	if not racing(g):
		return
	var seconds: float=(g.minutes-start_time)/2.0 if start_time>=0 else 0.0
	g.overlay.draw_circle(origin+rocket_position(seconds)*factor,5,g.GOLD)
	for i in 3:
		var at: Vector2 = origin+GATES[i]*factor
		if i<2:
			g.overlay.draw_dashed_line(at,origin+GATES[i+1]*factor,Color("#fff2bd"),2,6)
		flag(g.overlay,at,Color(COLOURS[i]) if i>=step-1 else Color("#76838d"))


func race_film(g, beat: Array, pan: float) -> void:
	var o=g.overlay
	o.draw_rect(Rect2(0,0,960,540),g.INK)
	o.draw_rect(Rect2(0,0,960,367),Color("#227785"))
	for i in 125:
		var x := fposmod(i*113-g.time*43,1040)-64
		o.draw_rect(Rect2(x,i*67%365,26+i%37,4),Color("#76c3be"))
	for i in 25:
		var y := 30+roundf(36*sin(PI*i/24.0))
		o.draw_rect(Rect2(i*40,y,42,3),g.INK)
		for j in 7:
			o.draw_rect(Rect2(i*40+2*j,y+j*4,28-4*j,4),Color(COLOURS[i%3]))
	for i in 3:
		o.draw_set_transform(Vector2(148+333*i,213+roundf(5*sin(i+g.time*2))),0,Vector2(4,4))
		flag(o,Vector2.ZERO,Color(COLOURS[i]))
	o.draw_set_transform(Vector2.ZERO)
	var hull := Vector2(260+g.chapter.beat*215+pan*215,279+roundf(5*sin(g.time*2)))
	for i in 10:
		o.draw_rect(Rect2(hull.x-180+i*6,hull.y+24+i*4,250-i*22,3),Color("#b7ede2"))
	o.draw_texture_rect_region(g.FERRY_ART,Rect2(hull-Vector2(122,122),Vector2(244,216)),Rect2(0,512,512,512))
	var seconds := best if replay==SUMMER else result
	var won := beat_rocket(seconds)
	var x := hull.x+(-143 if won else 142)
	rocket(g,o,Vector2(x,193+roundi(4*sin(g.time*3))),3,1,true)
	var words: String=beat[1].replace("{time}","%.1f s"%seconds).replace("{best}","%.1f s"%best)
	if g.chapter.scene==END[SUMMER] and g.chapter.beat==0 and won:
		words="You beat the Wee Rocket in %.1f seconds! Twenty coins and a gold pennant for your ferry. Your best time is %.1f seconds."%[seconds,best]
	g._draw_story(beat[0],words)
