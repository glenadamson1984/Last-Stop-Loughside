extends RefCounted

const Town = preload("res://eastshore.gd")
const PEOPLE := ["Maeve","Una","Niall","Rosie","Bríd","Finn","Finn McCool","Etta","Dessie","Malachy"] + Town.NAMES
const PLACES := ["Café","Eastshore","Shop","Boat shed","Garage","Car yard","Shelter bell","Mournes","Café shore","Distillery"] + Town.PLACES
# A moving neighbour has a live marker. Everyone else is met at a landmark.
const VISITS := ["Maeve's café","Una","Niall's shop","Rosie","Bríd","Finn","Shelter bell","Mourne tent","Dessie's shore","Ballybracken"] + ["The Copper Hare","The Copper Hare","The Copper Hare","Eastshore Vets","Eastshore Vets","Eastshore Vets","Harbour Surgery","Harbour Surgery","Harbour Surgery","Ciaran","Aoife","Owen","Kate","Bert","Leah"]
const PORTRAITS := preload("res://art/neighbours.png")
const NOTES := [
	"I found two names scratched under the counter. Your grandad and mine. They built it on a wet Sunday with the door off the old phone box. That's why it still sticks.",
	"Your granny taught me to bake by ear. A good loaf sounds hollow underneath. A burnt one's when the neighbours start knocking.",
	"Found a receipt for a bicycle bell from 1974. Paid in full with a jar of brambles. I'm still trying to get that through the books.",
	"Your grandad rang once for post and twice for tea. He'd ring three times if he needed me to pretend I'd forgotten it was his birthday.",
	"The rattling under your grandad's bonnet was a teaspoon. He wanted me to leave it in. Said he'd never find it in the kitchen.",
	"Your grandad bought his first van off me. He asked if it came with a warranty. I said it came with a steering wheel and we shook on it.",
	"Your wee boat used to go past my window every morning. I built a step to wave from. There are a few more of them than I intended.",
	"Got my film back from the chemist. Twenty-three pictures of sheep and one of a giant. He's the one holding the camera.",
	"I asked a man in town for a reel. Came home with a fiddle tune on cassette. It works a treat on the trout.",
	"That biscuit tin was for ferry fares. Your grandad insisted the night shift travel free, so we filled it with shortbread instead."
]
const PERKS := ["A log burns for 30 seconds longer.","Wheat needs 25% less growing time.",
	"Niall pays one extra coin per loaf.","The Friday post pays two extra coins.",
	"Van repairs cost one coin.","Your own van goes 25% further before a repair.",
	"Finn restocks two woodlot logs while you sleep.","Pick two loads of berries at a time.",
	"Two extra seconds per fishing strike.","The night shift pays two extra coins per loaf."]
const MINT := Color("#a3e2cb")
const ROSE := Color("#ff807a")
const PAPER := Color("#203d45")
var hearts := {}
var last := {}
var wishes := {}
var party := preload("res://birthday_cards.gd").new()
var page := ""
var row := 0
var reading := -1
const PAGE_SIZE := 10
var prior := []


# A gift is only offered in a voluntary chat, never during a sale or story.
const FAVOURITES := {
	"Maeve":["jam","bramble jam","I'll keep it on the top shelf. That's where I hide the good stuff from myself."],
	"Una":["seeds","wheat seed","I'll put a row in beside the gate. You'll see it from the boat come summer."],
	"Niall":["loaves","a loaf","A loaf I don't have to put through the till! Here, I'll eat the evidence."],
	"Rosie":["berries","berries","Just like the ones your granny hid under the post in my bicycle basket."],
	"Bríd":["jam","bramble jam","That jar's the very size for my spare washers. Give me ten minutes with a spoon."],
	"Finn":["loaves","a loaf","That's lunch sorted. I've a glove box full of butter and no gloves."],
	"Etta":["berries","berries","I'll leave a few by the tent. If there's one enormous purple tongue in my next photo we'll know."],
	"Dessie":["loaves","a loaf","Half for me and half for the ducks. They'll get the bigger half, as usual."],
	"Malachy":["wheat","wheat","Look at that colour. My da could tell which field it came from just by the smell."],
	"Seamus":["fish","a trout","Into the pan with you. The fish, I mean. You're grand where you are."],
	"Niamh":["jam","bramble jam","I'll call the next tune The Sticky Fiddle. Best wash my hands first."],
	"Hugh":["wood","a log","A pair of spoons in there somewhere. Give me a quiet afternoon and nobody else will have one."],
	"Grace":["loaves","a loaf","The last time I left my lunch in the surgery a terrier took it home. I'll guard this one."],
	"Rory":["fish","a trout","That's me in the cat's good books. You'd think I was the one living in his house."],
	"Agnes":["berries","berries","Purple wool for the new scarf! I'll dye it out the back. The sink's only just gone white again."],
	"Dr Dev":["loaves","a loaf","First proper lunch I've had all week. Sit a minute and have the heel with me."],
	"Janet":["jam","bramble jam","I'll fetch the scones. We've time before the next appointment if we don't chew."],
	"Mabel":["berries","berries","I press the leaves between the pages. The fruit never gets that far."],
	"Ciaran":["loaves","a loaf","Fits the satchel lovely. I'll have to deliver that parcel now to make room."],
	"Aoife":["seeds","wheat seed","I'll tuck these in among the poppies. You'll know my garden by the noise of the sparrows."],
	"Owen":["wood","a log","There's a nice grain in that. Might make a wee ferry for the school windowsill."],
	"Kate":["wheat","wheat","Feel how dry that is. Your granny used to shake a handful by her ear like a box of matches."],
	"Bert":["jam","bramble jam","I used to take a jar on the first crossing. Your grandad brought a spoon. Neither of us ever remembered the bread."],
	"Leah":["berries","berries","Hear that wee pop? I'm recording it for the sound of rain on a tin roof."]
}
var gifts := {}
var chatting := ""


func gift_hint(g, who: String, controller: bool) -> String:
	if not FAVOURITES.has(who) or hearts.get(who,0)>=10:
		return ""
	var left: int = gifts.get(who,-7)+7-g._day()
	if left>0:
		return "Next gift in %d day%s"%[left,"" if left==1 else "s"]
	var fav: Array = FAVOURITES[who]
	if g.get(fav[0])<1:
		return "Likes "+fav[1]
	return ("X" if controller else "J")+"   Give "+fav[1]+"   (+1 heart)"


func give(g) -> void:
	var who := chatting
	if not FAVOURITES.has(who) or hearts.get(who,0)>=10 or gifts.get(who,-7)+7>g._day():
		return
	var fav: Array = FAVOURITES[who]
	if g.get(fav[0])<1:
		return
	g.set(fav[0],g.get(fav[0])-1)
	gifts[who]=g._day()
	hearts[who]=hearts.get(who,0)+1
	g.conversation=fav[2]
	g.sound.play("bell",0.5,1.3)
	if who in Town.NAMES and hearts[who]==5:
		g.coins+=5
		g.conversation+=" Here, five coins for the ferry fund."
	if who=="Kate" and hearts[who]==2:
		g._show_notice(g.fields.hint(g))
	if who=="Leah" and hearts[who]==3:
		g._show_notice("New story   •   Ask Leah about her tape")
	if who=="Maeve" and hearts[who]==2:
		g._show_notice("New story   •   The Spare Chair")


func save() -> Dictionary:
	return {"gifts":gifts.duplicate(),"hearts":hearts.duplicate(),"last":last.duplicate(),"wishes":wishes.duplicate(),"cards":party.cards.duplicate(),"guest":party.person,"picture":party.choice}


func restore(state: Dictionary) -> void:
	reading=-1
	chatting=""
	gifts=state.get("gifts",{}).duplicate()
	hearts = state.get("hearts",{}).duplicate()
	last = state.get("last",{}).duplicate()
	wishes = state.get("wishes",{}).duplicate()
	party.cards=state.get("cards",{}).duplicate()
	party.replay=false
	party.person=clampi(state.get("guest",0),0,3)
	party.choice=clampi(state.get("picture",0),0,1)
	page = ""
	prior.clear()
	row = 0


func greet(speaker: String, day: int) -> void:
	for person: String in PEOPLE:
		if person.to_upper() == speaker.get_slice("  /",0).to_upper() and last.get(person,-1) != day:
			hearts[person] = mini(10,hearts.get(person,0)+1)
			last[person] = day
			return


func close_to(person: String) -> bool:
	return hearts.get(person,0)>=5


func portrait(g, index: int, box: Rect2) -> void:
	if index>=10:
		var cell := Town.FACES.get_size()/Vector2(5,3)
		var i := index-10
		g.overlay.draw_texture_rect_region(Town.FACES,box,Rect2(Vector2(i%5,floori(i/5.0))*cell,cell))
	elif index<6:
		g.overlay.draw_texture_rect_region(g.PORTRAITS,box,Rect2((index%3)*512,floori(index/3.0)*512,512,512))
	else:
		var tile := PORTRAITS.get_size()/2
		g.overlay.draw_texture_rect_region(PORTRAITS,box,Rect2(Vector2((index-6)%2,floori((index-6)/2.0))*tile,tile))


func card(g) -> void:
	var person: String = PEOPLE[row]
	var n: int = hearts.get(person,0)
	var o = g.overlay
	o.draw_rect(Rect2(44,94,872,359),PAPER)
	portrait(g,row,Rect2(66,128,214,214))
	g._label(Vector2(84,382),person,25,g.GOLD)
	g._label(Vector2(84,412),PLACES[row]+"   •   %d / 10"%n,16,MINT)
	g._label(Vector2(314,140),"A NOTE FROM "+person.to_upper() if n>=3 else "A SEALED NOTE",17,g.GOLD)
	g._paragraph(Vector2(314,181),(Town.NOTES[row-10] if row>=10 else NOTES[row]) if n>=3 else "Come back at three hearts to open this note. Say hello, visit or make a delivery on different days.",556,19)
	if FAVOURITES.has(person):
		var left: int = gifts.get(person,-7)+7-g._day()
		var status := "  •  Next gift in %dd"%left if left>0 else "  •  Give during chat"
		if n>=10:
			status="  •  Full hearts"
		g._label(Vector2(314,316),"Likes "+FAVOURITES[person][1]+status,16,MINT)
	if person=="Maeve":
		g._label(Vector2(314,258),g.sunday.objective(g) if g.sunday.available(g) else "Two hearts unlock The Spare Chair.",17,g.GOLD)
	if person in ["Una","Bríd"] and g.orders.picnic:
		var hint: String="Deliver bread to Una again." if g.orders.tin==0 else g.orders.CLUES[g.orders.tin]
		if g.orders.tin==3:
			hint="Lunch together by the garage at 12:30."
		g._label(Vector2(314,258),hint,17,g.GOLD)
	if person=="Niamh" and g.linen.rounds:
		g._label(Vector2(314,258),"The Missing Bar   •   "+g.linen.tune_entry()[1],17,g.GOLD)
	if person=="Kate":
		g._label(Vector2(314,258),g.fields.hint(g),17,g.GOLD)
	if person=="Owen":
		g._label(Vector2(314,258),g.penny.TASKS[g.penny.step] if n>=3 else "Three hearts unlock The Penny Ferry.",17,g.GOLD)
	if person=="Aoife":
		g._label(Vector2(314,258),g.letters.TASKS[g.letters.step] if n>=2 else "Two hearts unlock The Letter That Grew.",17,g.GOLD)
	if person=="Leah":
		g._label(Vector2(314,258),g.tape.TASKS[g.tape.step] if n>=3 else "Three hearts unlock The Other Side.",17,g.GOLD)
	if row>=19:
		g._label(Vector2(314,293),Town.Walk.schedule(row,g.minutes),17,MINT)
	g._label(Vector2(314,341),"FRIENDSHIP BONUS" if n>=5 else "AT FIVE HEARTS",16,g.GOLD)
	var perk: String = PERKS[row] if row<10 else "A one-off gift of five coins for the ferry fund."
	if person=="Owen":
		perk="Five coins. Water stumps within two days to save a week."
	if person=="Hugh":
		perk="Five coins and one less log per timber order at Kelly's yard."
	g._paragraph(Vector2(314,378),perk,556,18)
	g._label(Vector2(314,433),g.Calendar.birthday_label(g,person),16,MINT)
	g._label(Vector2(44,507),"Up / Down   Change neighbour     •     "+visit_hint(g),16,MINT)


func quests(g) -> Array:
	var entries := []
	var open: bool = g.chapter.step == g.Chapter.Step.REOPENED
	var day: int = g._day()
	var first := "Take the flour from West Pier to Maeve at the Eastshore café."
	if g.cafe_open:
		first = "Maeve received Grandad's flour."
	entries.append(["First crossing",first,g.cafe_open,"Summer 1974. You're eight years old. Grandad points out a light in the kitchen window and asks you to make a promise." if g.cafe_open else ""])
	if g.ewe_step:
		entries.append(Town.ewe_entry(g))
	if g.legacy.pending():
		entries.append([g.legacy.NAME,g.legacy.GOALS[g.legacy.step],false,g.legacy.HINTS[g.legacy.step]])
		return entries
	if g.festival.keepsakes==15:
		var phase: int=g.festival.cinema
		var guest: int=g.festival.guest(g)
		var hint: String=g.festival.HINTS[phase]
		if guest>=0:
			hint="Invite %s this week. Start the projector left of the cottage gate and stay to hear their story."%g.festival.GUESTS[guest]
		entries.append([g.festival.CINEMA,g.festival.HUNT[phase],phase==3,hint])
	if g.festival.today(g)>=0:
		entries.append(g.festival.entry(g))
		if g.festival.step==5 and g.festival.today(g) in [0,1]:
			entries.append(g.festival.choir_entry(g))
	if g.cafe_open:
		entries.append(["The Fourth Stop","The café is open. Grandad’s route is back on the timetable." if open else g.chapter.objective(g),open,g.chapter.guidance(g)])
	if open:
		var remaining: int = g.orders.remaining(day)
		if g.bike_owned:
			entries.append(g.orders.cycle_entry(g))
		entries.append(["Bread round","%d of %d deliveries made today." % [g.orders.count_customers()-remaining,g.orders.count_customers()],remaining==0,"Daily orders. Open the ferry log with J / X during play to see each delivery."])
		entries.append(["Tea on Willow Bank",g._tea_task(),g.orders.picnic,"Finn has joined the bread round." if g.orders.picnic else ("Take Rosie one loaf with a jar of jam or three loads of blackberries." if g.orders.invitation else "Deliver to everyone in the ferry log on the same day. Rosie will put the kettle on.")])
	if g.seals.unlocked(g):
		entries.append(g.seals.entry(g))
	if g.bakery.staff>=2:
		entries.append(g.bakery.griddle.entry(g))
	if g.van_owned:
		entries.append(g.linen.entry(g))
		if g.linen.rounds:
			entries.append(g.linen.tune_entry())
	if g.orders.picnic:
		if g.orders.tin>0:
			entries.append([g.orders.TIN,g.orders.CLUES[g.orders.tin],g.orders.tin==3,g.orders.NOTES[g.orders.tin]])
		var post: String = g.post.objective(day)
		entries.append(["The Friday Post",post if post else "Mail service restored. More post on Friday.",post.is_empty(),"Take the weekly mailbag from Willow Bank to Niall."])
	if g.post.step == g.Post.Step.REGULAR:
		var done: bool = g.lost.step == g.Lost.Step.HOME
		entries.append(["The Lost Island","The breakfast club is open." if done else g._rowan_objective(),done,"Deliver bread to the school." if done else ("Use T / Y by the bed to wait for the next season." if g._waiting() else g.Lost.HINTS[g.lost.step])])
	if g.lost.step==g.Lost.Step.HOME:
		entries.append(g.petition.entry(g))
	if g.cafe_open:
		entries.append(g.works.quest(g))
		if g.library.unlocked(g):
			entries.append(g.library.entry(g))
		if g.bakery.contributed>=4:
			entries.append(g.bakery.dozen_entry())
		if g.bakery.terms:
			entries.append([g.kitchen.EARLY,"Share the first bake." if g.kitchen.rota else "Have tea with Laura.",g.kitchen.rota,"Choose an overnight batch at the bed, then collect it from the oven." if g.kitchen.rota else "Chat with Laura inside the cottage on a quiet morning. Come back after any festival."])
		if g.bakery.delivered>=12:
			entries.append([g.bakery.SLATE,"Trade account open." if g.bakery.terms else "Find Niall's ledger.",g.bakery.terms,"Pay only wages up front. Supplies come out of the delivery money." if g.bakery.terms else "Read the red ledger to the right of the shop door on Home Island."])
		if g.works.bridge:
			entries.append(g.fields.quest())
			if g.fields.learnt:
				entries.append(g.fields.entry(g))
		if g.fog.available(g):
			entries.append(g.fog.entry())
		if g.sunday.available(g):
			entries.append(g.sunday.entry(g))
		if g.catches.available(g):
			entries.append(g.catches.entry())
		if g.letters.available(g):
			entries.append(g.letters.entry())
		if g.penny.available(g):
			entries.append(g.penny.entry())
		if g.tape.available(g):
			entries.append(g.tape.entry())
		if hearts.get("Seamus",0)>=2:
			entries.append(Town.session_quest(g))
		entries.append(g.Bell.entry(g))
		var m = g.mournes
		entries.append([m.GIANT,"Etta has her proof." if m.giant == 4 else m.TASKS[m.giant],m.giant==4,"At three hearts Etta will lend you her camera." if m.giant==4 else m.HINTS[m.giant]])
		if m.giant==4 and (hearts.get("Etta",0)>=3 or m.frame>0):
			entries.append([m.FILM,m.film_task(day),m.frame==4,m.film_hint(day)])
		entries.append([m.LUNCH,"Tin returned to Dessie." if m.lunch == 3 else m.MEALS[m.lunch],m.lunch==3,"Earned 6 coins." if m.lunch==3 else m.TIPS[m.lunch]])
		var c = g.coast_trip
		if c.window.ready(g):
			entries.append([c.window.TITLE,"Sophie saw the signal." if c.window.answered else "Climb Beacon lighthouse.",c.window.answered,"The paper light beside the ferry points to West Pier." if c.window.answered else "Take the road north from Beacon pier. Look for Sophie's paper light from the lantern room."])
		if c.step>=3:
			entries.append([c.CALL,"Malt flour with every delivery." if c.connected else "Return to the red box.",c.connected,"Each night-shift loaf earns one bag of flour as well as coins." if c.connected else "Ring the malt house from the red payphone west of Beacon lighthouse. Try the year on the receipt."])
		entries.append([c.TITLE,"One loaf daily for the night shift." if c.step==4 else c.GOALS[c.step],c.step==4,"Deliver daily at Ballybracken Distillery on Beacon Island." if c.step==4 else c.HINTS[c.step]])
	return entries


func category(g, title: String) -> String:
	if title==Town.EWE:
		return "EASTSHORE    /    AGNES"
	if title==g.library.TITLE:
		return "EASTSHORE    /    MABEL"
	if title==g.coast_trip.window.TITLE:
		return "FAMILY    /    SOPHIE"
	if title==g.kitchen.EARLY:
		return "FAMILY    /    LAURA"
	if title==g.coast_trip.CALL:
		return "BEACON ISLAND    /    MALACHY"
	if title==g.bakery.SLATE:
		return "BAKERY    /    NIALL"
	if title==g.festival.CINEMA:
		return "FAMILY    /    COOKIE & SOPHIE"
	if title==g.orders.TIN:
		return "FRIENDSHIP    /    UNA & BRÍD"
	if title==g.sunday.TITLE:
		return "SUNDAY ORDERS" if g.sunday.deliveries>0 else "FRIENDSHIP    /    MAEVE"
	if title==g.catches.TITLE:
		return "FISHING    /    DESSIE"
	if title==g.letters.TITLE:
		return "FRIENDSHIP    /    AOIFE"
	if title==g.penny.TITLE:
		return "FRIENDSHIP    /    OWEN"
	if title==g.tape.TITLE:
		return "FRIENDSHIP    /    LEAH"
	if title in g.festival.TASKS:
		return "FESTIVAL"
	match title:
		"First crossing", "The cottage key": return "MAIN STORY    /    CHAPTER 1"
		"The Fourth Stop", "Tea on Willow Bank": return "MAIN STORY    /    CHAPTER 2"
		"The Friday Post": return "FRIDAY SERVICE" if g.post.step==g.Post.Step.REGULAR else "MAIN STORY    /    CHAPTER 3"
		"The Lost Island": return "MAIN STORY    /    CHAPTER 4"
		"Bread round": return "DAILY ORDERS"
	if title==g.petition.TITLE:
		return "MAIN STORY    /    CHAPTER 5"
	if title==g.bakery.DOZEN:
		return "BAKERY    /    BERT & MOIRA"
	if title==g.bakery.griddle.TITLE:
		return "BAKERY    /    COLM"
	if title==g.seals.TITLE:
		return "FAMILY    /    JOSHUA"
	if title=="The Missing Bar":
		return "MUSIC    /    NIAMH"
	if title==g.linen.TITLE:
		return "DELIVERIES    /    HUGH"
	if title==g.orders.BELLS:
		return "DELIVERIES    /    UNA & BRÍD"
	if title==g.fields.FRIEND:
		return "SCHOOL    /    GARDENING CLUB"
	if title==g.fields.TITLE:
		return "RESTORATION    /    KATE"
	if title==g.works.TITLE:
		return "RESTORATION"
	if title==Town.SESSION:
		return "FRIDAY ORDERS" if g.pub_day>=0 else "FRIENDSHIP"
	return "SIDE QUEST"


func benefit(g, title: String) -> String:
	if title==Town.EWE:
		return "Eight coins from the show purse"
	if title==g.library.TITLE:
		return "10 coins and four stories to collect"
	if title==g.coast_trip.window.TITLE:
		return "A light to guide the ferry home"
	if title==g.kitchen.EARLY:
		return "Bake a batch while you sleep"
	if title==g.bakery.SLATE:
		return "Pay for supplies on delivery"
	if title==g.festival.CINEMA:
		return "A home movie from the old West Pier"
	if title==g.orders.TIN:
		return "Garage orders pay 12 coins per loaf"
	if title==g.fog.TITLE:
		return "15 coins and a pennant for your ferry"
	if title==g.sunday.TITLE:
		return "Granny’s jam recipe   •   %d / 3 orders"%g.sunday.deliveries if g.sunday.deliveries<3 else "20 coins per Sunday order"
	if title==g.catches.TITLE:
		return "Brass reel with a wider green zone" if g.catches.awards==0 else "Two extra coins per trout"
	if title==g.letters.TITLE:
		return "Two gardens with free wheat seed each week"
	if title==g.penny.TITLE:
		return "A model ferry and daily school announcements"
	if title==g.tape.TITLE:
		return "A recording to play at home"
	if title==g.festival.BELLS:
		return "A Christmas carol in the square" if g.festival.today(g)==1 else "Listen for an answer from the hills"
	if title==g.festival.TITLES[g.festival.SUMMER]:
		return "20 coins and a regatta flag"
	if title==g.festival.TITLES[g.festival.SPRING]:
		return "30 coins and the spring ribbon"
	if title in g.festival.TITLES:
		return "12 coins and a cottage keepsake"
	match title:
		"First crossing": return "Maeve has a message from Grandad."
		"The cottage key": return "Home Island    •    Cottage and oven"
		"The Fourth Stop": return "Unlocks the daily bread round"
		"Tea on Willow Bank": return "New customer and a mail route"
		"The Friday Post":
			var fee: int = g.Post.FEE + (2 if g.post.step==g.Post.Step.REGULAR and close_to("Rosie") else 0)
			return "%d coins per mailbag" % fee
		"The Lost Island": return "School breakfast    •    %d coins per loaf" % g.RoundBook.PRICES[4]
		"Bread round":
			var balance := 0
			for i in g.orders.count_customers():
				if g.orders.due(i,g._day()):
					balance+=g.orders.price(i)
			return "%d coins left to earn today" % balance if balance else "All paid    •    New orders tomorrow"
	if title==g.petition.TITLE:
		return "Keep the morning ferry on the timetable"
	if title==g.bakery.DOZEN:
		return "A spare loaf for every twelve bags used"
	if title==g.bakery.griddle.TITLE:
		return "20 health and a better window stamp"
	if title==g.seals.TITLE:
		return "A drawing for Eastshore Primary"
	if title=="The Missing Bar":
		return "A tune on the first boat each day"
	if title==g.linen.TITLE:
		return "18 coins every third day"
	if title==g.orders.BELLS:
		return "A restored bicycle and two-coin tips"
	if title==g.fields.FRIEND:
		return "Three seed packets every seven days"
	if title==g.fields.TITLE:
		return "Water four beds with one pull"
	if title==g.works.TITLE:
		return "Warmer home, faster ferry and a shortcut"
	if title==Town.SESSION:
		return "16 coins for two loaves"
	if title==g.Bell.TITLE:
		return "Witness tips %d/3   •   Medal and 25 coins"%g.Bell.lead_count(g) if g.bell_case in [1,2,3,4] else "Community medal    •    25 coins"
	if title==g.mournes.GIANT:
		return "12 coins    •    A lead on a photograph"
	if title==g.mournes.FILM:
		return "15 coins and a keepsake print"
	if title==g.mournes.LUNCH:
		return "6 coins"
	if title==g.coast_trip.CALL:
		return "One bag of flour with every night-shift order"
	if title==g.coast_trip.TITLE:
		return "Night shift orders    •    %d coins per loaf" % (12+2*int(close_to("Malachy")))
	return ""


# The daily bread round and weekly post can recur after their story chapters.
func story_title(g) -> String:
	if g.legacy.pending():
		return g.legacy.NAME
	if not g.cafe_open:
		return "First crossing"
	if g.chapter.step!=g.Chapter.Step.REOPENED:
		return g.Chapter.TITLE
	if not g.orders.picnic:
		return "Tea on Willow Bank"
	if g.post.step!=g.Post.Step.REGULAR:
		return "The Friday Post"
	if g.lost.step!=g.Lost.Step.HOME:
		return "The Lost Island"
	return g.petition.TITLE


func current(g) -> String:
	if g.legacy.pending():
		return g.legacy.NAME
	if g.pin > 0:
		return ""
	if g.mournes.tracking != "":
		return g.mournes.tracking
	if not g.cafe_open:
		return "First crossing"
	if g.tracked==Town.EWE and g.ewe_step in [1,2]:
		return Town.EWE
	var event: String=g.festival.local_task(g)
	if event!="":
		return event
	if g.tracked in [g.orders.TIN,g.fog.TITLE,g.letters.TITLE,g.penny.TITLE,g.tape.TITLE,g.catches.TITLE,g.sunday.TITLE] or g.tracked in g.festival.TASKS:
		return g.tracked
	if g.tracked in [g.coast_trip.TITLE,g.coast_trip.CALL,g.coast_trip.window.TITLE,g.Bell.TITLE,g.works.TITLE,g.fields.TITLE,g.fields.FRIEND,g.bakery.DOZEN,g.bakery.SLATE,g.kitchen.EARLY,g.library.TITLE,g.orders.BELLS,g.linen.TITLE,g.seals.TITLE,"The Missing Bar",g.bakery.griddle.TITLE,Town.SESSION]:
		return g.tracked
	if g.chapter.step != g.Chapter.Step.REOPENED:
		return "The Fourth Stop"
	if g.tracked == "The Friday Post" and g._post_active():
		return g.tracked
	if g.tracked=="Tea on Willow Bank" and not g.orders.picnic:
		return g.tracked
	if g.tracked == "Bread round" and g.orders.remaining(g._day()) > 0:
		return g.tracked
	if g._mystery():
		return "The Lost Island"
	if g.petition.available(g):
		return g.petition.TITLE
	if g._post_active():
		return "The Friday Post"
	if g.orders.invitation and not g.orders.picnic:
		return "Tea on Willow Bank"
	return "Bread round" if g.orders.remaining(g._day()) > 0 else ""


func open_page(g, title: String) -> void:
	reading=-1
	page = title
	row = 0
	if page=="Calendar":
		row=g._day()%112
	elif page == "Map":
		g.preview_quest = false
		g.chart.offset=Vector2.ZERO
		g.chart_row = g.pin
		g.zoom_level = 0
	elif page == "Quests":
		var list := quests(g)
		for i in list.size():
			if list[i][0] == current(g):
				row = i


func cancel_preview(g) -> void:
	if prior.is_empty():
		return
	g.pin = prior[0]
	g.mournes.tracking = prior[1]
	g.tracked = prior[2]
	row = prior[3]
	page = prior[4]
	g.preview_quest = false
	prior.clear()


func visit_index(g) -> int:
	if not g.cafe_open or g.legacy.pending():
		return -1
	var sites: Array = g._destinations()
	for i in sites.size():
		if sites[i][0]==VISITS[row]:
			return i
	return -1


func visit_hint(g) -> String:
	if not g.cafe_open:
		return "Finish the first crossing"
	if g.legacy.pending():
		return "Read Grandad's note first"
	if visit_index(g)<0:
		return "Reach Willow Bank first"
	return "View   Find on map" if g.input_hint.begins_with("Stick") else "M   Find on map"


func handle(g) -> void:
	if page=="Quests" and reading>=0:
		if Input.is_action_just_pressed("bag") or Input.is_action_just_pressed("pause_game") or Input.is_action_just_pressed("journal"):
			reading=-1
		elif Input.is_action_just_pressed("move_left"):
			reading=wrapi(reading-1,0,g.library.pages)
		elif Input.is_action_just_pressed("move_right") or Input.is_action_just_pressed("interact"):
			reading=wrapi(reading+1,0,g.library.pages)
		g._redraw()
		return
	if Input.is_action_just_pressed("pause_game") or Input.is_action_just_pressed("bag") or (page == "Map" and Input.is_action_just_pressed("chart")):
		if page=="Map" and not prior.is_empty():
			cancel_preview(g)
		else:
			page = "Friends" if page=="Postcards" else ""
	elif page == "Map":
		g._chart_input()
	elif Input.is_action_just_pressed("chart"):
		var site := visit_index(g) if page in ["Friends","Postcards"] else -1
		if page=="Calendar":
			site=g.Calendar.visit(g)
		if site>=0:
			prior = [g.pin,g.mournes.tracking,g.tracked,row,page]
			open_page(g,"Map")
			g.chart_row = site
			g.zoom_level = 2
		elif page not in ["Friends","Postcards","Calendar"]:
			open_page(g,"Map")
	elif page=="Calendar":
		g.Calendar.handle(g)
	elif page in ["Friends","Postcards"]:
		if Input.is_action_just_pressed("move_up"):
			row = wrapi(row-1,0,PEOPLE.size())
		elif Input.is_action_just_pressed("move_down"):
			row = wrapi(row+1,0,PEOPLE.size())
		elif Input.is_action_just_pressed("interact"):
			page = "Postcards" if page=="Friends" else "Friends"
	elif page == "Quests":
		var list := quests(g)
		if Input.is_action_just_pressed("chart_focus"):
			var title := story_title(g)
			for i in list.size():
				if list[i][0]==title:
					row=i
					break
		elif Input.is_action_just_pressed("journal") and list[row][0]==g.library.TITLE and g.library.pages:
			reading=g.library.pages-1
		elif Input.is_action_just_pressed("move_left"):
			row=maxi(0,row-PAGE_SIZE)
		elif Input.is_action_just_pressed("move_right"):
			row=mini(list.size()-1,row+PAGE_SIZE)
		elif Input.is_action_just_pressed("move_up"):
			row = wrapi(row-1,0,list.size())
		elif Input.is_action_just_pressed("move_down"):
			row = wrapi(row+1,0,list.size())
		elif Input.is_action_just_pressed("interact") and list[row][0]=="First crossing" and g.cafe_open and not g.chapter.playing():
			g.memory.replay()
		elif Input.is_action_just_pressed("interact") and list[row][0]==g.petition.TITLE and g.petition.renewed and not g.chapter.playing():
			g.petition.replay=true
			g.chapter.start("council_return")
		elif Input.is_action_just_pressed("interact") and not list[row][2]:
			var title: String = list[row][0]
			prior = [g.pin,g.mournes.tracking,g.tracked,row,page]
			g.pin = 0
			g.mournes.tracking = title if g.mournes.active(title) else ""
			g.tracked = title if title in [g.orders.TIN,g.fog.TITLE,g.letters.TITLE,g.penny.TITLE,g.tape.TITLE,g.catches.TITLE,g.sunday.TITLE] or title in g.festival.TASKS or title in ["Bread round","The Friday Post","Tea on Willow Bank",g.coast_trip.TITLE,g.coast_trip.CALL,g.coast_trip.window.TITLE,g.Bell.TITLE,g.works.TITLE,g.fields.TITLE,g.fields.FRIEND,g.bakery.DOZEN,g.bakery.SLATE,g.kitchen.EARLY,g.library.TITLE,g.orders.BELLS,g.linen.TITLE,g.seals.TITLE,"The Missing Bar",g.bakery.griddle.TITLE,Town.SESSION,Town.EWE,g.petition.TITLE] else ""
			open_page(g,"Map")
			g.zoom_level = 1
			g.preview_quest = true
	g._redraw()


func draw(g) -> void:
	if page=="Quests" and reading>=0:
		g.library.album(g,reading)
		return
	if page=="Calendar":
		g.Calendar.draw(g)
		return
	if page == "Map":
		g._draw_chart()
		return
	var o = g.overlay
	o.draw_rect(Rect2(0,0,960,540),g.INK)
	g._label(Vector2(44,62),page.to_upper(),14,g.GOLD)
	g._label(Vector2(749,62),"DAY %d     •     YEAR %d" % [g._day()%112+1,1+floori(g._day()/112.0)],15,MINT)
	o.draw_line(Vector2(44,68),Vector2(916,68),Color("#43616a"),2)
	if page == "Postcards":
		card(g)
	elif page == "Friends":
		var first := clampi(row-4,0,PEOPLE.size()-10)
		g._label(Vector2(306,62),"Neighbour %d / %d" % [row+1,PEOPLE.size()],14,MINT)
		for i in range(first,first+10):
			var person: String = PEOPLE[i]
			var y := 100+(i-first)*40
			if i%2 == 0:
				o.draw_rect(Rect2(44,y-25,872,40),PAPER)
			if row==i:
				o.draw_rect(Rect2(44,y-25,872,40),Color("#43676b"))
				o.draw_rect(Rect2(44,y-25,4,40),g.GOLD)
			portrait(g,i,Rect2(49,y-24,38,38))
			g._label(Vector2(104,y),person,18)
			g._label(Vector2(270,y),PLACES[i],16,MINT)
			var n: int = hearts.get(person,0)
			for k in 10:
				var p := Vector2(452+k*32,y-15)
				var color := ROSE if k<n else Color("#6a8285")
				for j in 7:
					var inset: int = [1,0,0,0,1,2,3][j]
					o.draw_rect(Rect2(p+Vector2(inset*3,j*3),Vector2(21-inset*6,3)),color)
				o.draw_rect(Rect2(p+Vector2(9,0),Vector2(3,3)),Color("#43676b") if row==i else (PAPER if i%2==0 else g.INK))
			g._label(Vector2(791,y),"%d / 10" % n,16)
			if last.get(person,-1) == g._day():
				g._label(Vector2(857,y),"Today",15,MINT)
		g._label(Vector2(44,507),"Up / Down   Choose     •     E / A   Postcard     •     "+visit_hint(g),16,MINT)
	else:
		var list := quests(g)
		var choice: Array = list[row]
		var active := current(g)
		g._label(Vector2(306,62),"Quest %d / %d" % [row+1,list.size()],14,MINT)
		var first := clampi(row-5,0,maxi(0,list.size()-PAGE_SIZE))
		for i in range(first,mini(list.size(),first+PAGE_SIZE)):
			var y := 111+39*(i-first)
			if row == i:
				o.draw_rect(Rect2(44,y-27,368,38),Color("#365b5e"))
			g.PauseBoard.fit(g,Vector2(57,y),list[i][0],263,18,g.GOLD if row==i else g.IVORY)
			var status := "DONE" if list[i][2] else ("ACTIVE" if list[i][0]==active else "OPEN")
			g._label(Vector2(327,y),status,14,MINT if status=="DONE" else g.GOLD)
		o.draw_rect(Rect2(435,86,481,362),PAPER)
		g._label(Vector2(460,114),category(g,choice[0]),14,MINT)
		g.PauseBoard.fit(g,Vector2(460,148),choice[0],430,25,g.GOLD)
		g._paragraph(Vector2(460,186),choice[1],430,21)
		g._paragraph(Vector2(460,252),choice[3],426,17)
		o.draw_line(Vector2(460,359),Vector2(890,359),Color("#43616a"))
		g.PauseBoard.fit(g,Vector2(460,386),benefit(g,choice[0]),430,17,g.GOLD)
		var action := "Completed" if choice[2] else "E / A   Track and view on map"
		if choice[0]=="First crossing" and g.cafe_open and not g.chapter.playing():
			action="E / A   Replay Grandad's promise"
		if choice[0]==g.petition.TITLE and g.petition.renewed and not g.chapter.playing():
			action="E / A   Replay the ending"
		if choice[0]==g.library.TITLE and g.library.pages:
			action="J / X   Read pages" if choice[2] else "J / X   Read pages    •    E / A   Track"
		g._label(Vector2(460,418),action,17,MINT)
		var focus := "Y" if g.input_hint.begins_with("Stick") else "F"
		g._label(Vector2(44,507),"Up / Down   Choose    •    Left / Right   Page    •    "+focus+"   Main story    •    M / View   Map",16,MINT)
	g._label(Vector2(779,507),"Esc / B   Back",16,g.GOLD)
