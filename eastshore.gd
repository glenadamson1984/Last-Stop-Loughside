extends RefCounted

const MARKET := preload("res://art/market_day.png")
const SQUARE := [Vector2(1880,770),Vector2(2023,762),Vector2(2270,770)]
const LAMP_POSTS := [1710,1850,1918,1994,2060,2204,2320,2470,2580]
const GOODS := [Rect2(6,236,516,592),Rect2(524,254,480,582),Rect2(1007,234,529,589)]
const FRONT := preload("res://art/high_street.png")
const FACES := preload("res://art/eastshore_faces.png")
const ROOMS := preload("res://art/eastshore_rooms.png")
const EXTENSIONS := [
	Rect2(1670,800,960,44), Rect2(1670,580,32,239), Rect2(2598,580,32,239),
	Rect2(1766,748,28,74), Rect2(2136,748,28,74), Rect2(2376,748,28,74),
	Rect2(-820,285,23,387), Rect2(-660,-140,24,421), Rect2(-660,-140,310,22)
]
const DOORS := [Vector2(1780,764),Vector2(2150,764),Vector2(2390,764)]
const TITLES := ["The Copper Hare","Eastshore Vets","Harbour Surgery"]
const BERRIES := [Vector2(-680,64),Vector2(-678,-88),Vector2(-562,-94),Vector2(-455,-96),Vector2(-788,398),Vector2(-843,509),Vector2(-843,589),Vector2(-604,246)]
const NAMES := ["Seamus","Niamh","Hugh","Grace","Rory","Agnes","Dr Dev","Janet","Mabel","Ciaran","Aoife","Owen","Kate","Bert","Leah"]
const PLACES := ["Copper Hare","Copper Hare","Copper Hare","Eastshore Vets","Eastshore Vets","Eastshore Vets","Harbour Surgery","Harbour Surgery","Harbour Surgery","Market Street","Market Street","Hazel Wood","West fields","West Pier","High Street"]
const Walk = preload("res://village_life.gd")
# Staff work the floor by the counter, leaving the exit aisle clear.
const SHIFTS := [
	[Vector3(203,143,10),Vector3(192,148,6),Vector3(221,145,9)],
	[Vector3(88,146,7),Vector3(88,164,0),Vector3(181,164,9),Vector3(88,164,0)],
	[Vector3(394,146,12),Vector3(394,156,0),Vector3(320,156,7),Vector3(394,156,0)],
	[Vector3(273,147,14),Vector3(293,143,9),Vector3(264,149,5)],
	[Vector3(88,146,6),Vector3(147,146,12),Vector3(147,164,0),Vector3(88,164,0)],
	[Vector3(394,146,15),Vector3(336,146,5),Vector3(336,166,0),Vector3(394,166,0)],
	[Vector3(214,145,8),Vector3(193,151,11),Vector3(223,144,5)],
	[Vector3(88,146,11),Vector3(88,166,0),Vector3(168,166,7),Vector3(168,146,5)],
	[Vector3(394,146,9),Vector3(394,166,0),Vector3(307,166,8),Vector3(307,146,4)]
]
const COATS := ["96283e","365c36","29436a","159990","658544","985678","f3ede1","364778","bb8052","304573","dc7380","54713a","345e8a","e5a325","d65f27"]
const HAIR := ["99908a","bd4f16","cec2a5","392630","d8a44a","eeeece","30252a","e7bb6e","aca6a2","a24420","372534","986446","dfb654","dedbd1","39232b"]
const LINES := [
	"Ye found us! Your grandad used to sit there with a lemonade and do the crossword in ink. Great faith in himself.",
	"Any requests? Hugh keeps asking for The Wild Rover, then falls asleep before the chorus.",
	"That ferry of yours has a grand wee engine. Heard her cough from here. Mind, that might've been Seamus.",
	"That cat on the counter owns the place. I'm just here to open tins and sign things.",
	"Have ye seen a sheep with a blue ribbon? If she asks, I'm away home.",
	"That's my sheep Rory's after. Ever since the show she thinks every street's a parade ring.",
	"Come in out of the cold. Have a wee sit down and we'll get you feeling yourself again.",
	"Your grandad was our first volunteer driver. Took him three trips to realise the handbrake was on.",
	"I brought a book for the waiting room in 1978. I'm here to renew it.",
	"One letter for the big lad up the mountain. Where am I meant to put the stamp on a boulder?",
	"Sweet peas for the tables down the pub. Seamus thinks they're for the soup. Keep an eye on him.",
	"That's Hazel Wood behind me. Take what ye need. There's a fine crop of brambles along the northern loop.",
	"Wheat needs two good waterings. I tried singing to it as well. The neighbours put a stop to that.",
	"Your grandad could tie a bowline in his sleep. Mind you, he snored like an outboard motor.",
	"I'm recording an interview with everyone on the island. I've got six hours of Hugh clearing his throat."
]
const NOTES := [
	"Found your grandad's crossword. Four letters for home. He wrote HERE.",
	"I learnt the reel he used to whistle at the pier. I'll play it for you on Friday.",
	"Your first trip on the ferry, you were asleep in a basket of clean towels. I was the one steering.",
	"The surgery cat waits by the door when your ferry comes in. Your grandad used to bring her a scrap of fish.",
	"I found the sheep. She was on the bus. She'd a better seat than I had.",
	"I knitted you a scarf from the prize wool. Rory says it's long enough to tow the ferry.",
	"Found a photo of your grandad beside our first ambulance. He'd painted the doors himself.",
	"Your granny left us a recipe for wheaten bread. The last instruction is to hide it from Hugh.",
	"I put a library in the waiting room. You can bring a book back whenever you've finished it.",
	"I got a reply from the mountain. Had to borrow a wheelbarrow to deliver it.",
	"Those flowers beside your door came from cuttings your granny gave my mum.",
	"Your grandad and I planted the first hazels. We had to shelter under the same sack when it rained.",
	"Every harvest I put aside the first bag of grain for your kitchen. It's an old arrangement.",
	"The day the lough froze we played cards in the ferry cabin. Best week's fishing I ever had.",
	"I found your grandad on the end of a cassette. Just his laugh, then the bell, then the sound of rain."
]


static func blocked(p: Vector2) -> bool:
	for site: Vector2 in SQUARE:
		if Rect2(site-Vector2(27,34),Vector2(54,34)).has_point(p):
			return true
	for d: Vector2 in DOORS:
		if Rect2(d-Vector2(65,89),Vector2(130,80)).has_point(p):
			return true
	return false


static func reserved(p: Vector2) -> bool:
	if Rect2(1650,553,1040,330).has_point(p):
		return true
	for b: Vector2 in BERRIES:
		if p.distance_to(b)<(38 if b.x==-843 else 26):
			return true
	return false


static func position(i: int, minutes: float) -> Vector2:
	if i<9:
		return DOORS[i/3]
	return Walk.pose(i+10,minutes)[0]


static func indoor(i: int, minutes: float) -> Array:
	return Walk.follow(SHIFTS[i],minutes,39.0+i%3,[Vector2.DOWN,Vector2.RIGHT,Vector2.LEFT][i%3])


static func destinations(g, sites: Array) -> void:
	for i in 3:
		sites.append([TITLES[i],DOORS[i],g.EAST_BERTH])
	for i in range(9,15):
		sites.append([NAMES[i],position(i,g.minutes),g.WEST_BERTH if i in [11,12,13] else g.EAST_BERTH])
	sites.append(["Market Square",g.festival.SQUARE,g.EAST_BERTH])
	sites.append(["Hazel Wood",Vector2(-649,-124),g.WEST_BERTH])


static func prompt(g) -> String:
	for i in 3:
		if g.player.distance_to(DOORS[i])<23:
			return "Enter "+TITLES[i]
	if g.ewe_step==1 and g.player.distance_to(ewe_pose(g)[0])<25:
		return "Call the champion"
	for i in range(9,15):
		if g.player.distance_to(position(i,g.minutes))<28:
			return "Talk to "+NAMES[i]
	return ""


const SESSION := "The Last Crossing"
const EWE := "First in Her Class"
const SHIFT_CHAT := [
	["There's a man at the door waiting on us opening. It's Hugh. He's got the key.","If you're heading for the last boat, would ye take that glass back out of your pocket?"],
	["I practise before the place fills up. You can hear where the floorboards join in.","Give me a minute to tune up. Hugh's been hanging his coat on the fiddle again."],
	["I've the paper read and the racing circled. Now if I could only find my glasses.","I've kept that stool for you. Mind the short leg."],
	["First appointment was a tortoise. Left home last night, apparently.","Last call's a budgie with a sore throat. I'm to ring back when he's finished the match."],
	["I took a half day to come here. Should've said which half.","I'm away as soon as I get my good wellies back."],
	["There's tea in the flask. Hold the lid level or you'll scald your thumb.","Rory's offered me a lift. I'll wait and see if the van starts first."],
	["First boat in? I can tell by the colour of ye.","That's me nearly finished. Just the house calls up the hill."],
	["I'll take the long way round today. The wee ones love to see the minibus going past.","I've a blanket on the back seat for the last run. Gets fierce cold by the water."],
	["I keep my place with an old ferry ticket. Threepence it cost.","One more chapter and I'll go home. I said that at half two."]
]
const AFTER_SHOW := [
	["Bridie's here for a check-up. She's brought the rosette in case I forget who she is.","Agnes had to take the mirror down. Bridie was blocking the door."],
	["Second place went to a man in a tie. I'm wearing two next year.","I've been practising my show voice. Cleared the entire street of pigeons."],
	["I let her keep the ribbon. The cup's mine. I keep my clothes pegs in it.","I've entered Rory next year. If I can get him brushed."]
]
const PARADE := [Vector3(2220,840,7),Vector3(2340,840,8),Vector3(2300,840,4)]


static func ewe_pose(g) -> Array:
	return Walk.follow(PARADE,g.minutes,23.0,Vector2.LEFT)


static func ewe_entry(g) -> Array:
	if g.ewe_step==1:
		return [EWE,"Call the champion on Market Street",false,"Look for a blue ribbon between the vets and Harbour Surgery. Give her a proper introduction."]
	if g.ewe_step==2:
		return [EWE,"Tell Agnes at Eastshore Vets",false,"Agnes is on the right in the waiting room. Tell her whose name was on the ribbon."]
	return [EWE,"Agnes shared the prize money.",true,"Agnes won best turned-out shepherd. Bridie got the ribbon."]


static func order_due(g) -> bool:
	return g.book.hearts.get("Seamus",0)>=2 and (g.pub_day<0 or (g._day()%7==0 and g.pub_day<g._day()))


static func order_goal(g) -> String:
	if g.loaves<2:
		return "Bake at the cottage    •    %d / 2 loaves" % g.loaves
	return "Take two loaves to the Copper Hare"


static func session_quest(g) -> Array:
	var due := order_due(g)
	var hint := "Take two loaves to Seamus at the Copper Hare, south of the café. Speak to him first. He pays 16 coins."
	if g.pub_day>=0:
		hint="The musicians meet every Friday. Seamus pays 16 coins for two loaves once a week."
	return [SESSION,order_goal(g) if due else "The pub has a standing Friday order.",not due,hint]


static func ready(g) -> bool:
	return order_due(g) and g.loaves>=2 and g.book.last.get("Seamus",-1)==g._day()


const WET_LINES := [
	"There's a letter in this bag for a spaniel. If I can get it to the vets dry, she'll have it in shreds by tea.",
	"I've sold three bunches of daffodils and rented out the same umbrella twice. Grand wee morning.",
	"Your grandad kept a dry pair of socks under the eaves. I'm half hoping they're still there.",
	"See that? Half an hour ago I was praying for rain. I should've said how much.",
	"Niall says it'll clear after lunch. He's been having his lunch since nine.",
	"I've a whole side of this tape filled with rain. Seamus reckons we could sell it to folk who've moved away."
]


static func ferry_gift(g, who: String) -> bool:
	if g.book.hearts.get(who,0)==4 and g.book.last.get(who,-1)!=g._day():
		g.coins+=5
		return true
	return false


static func speak(g, i: int, chat_only := false) -> void:
	if not chat_only and i==0 and ready(g):
		var first: bool = g.pub_day<0
		g.loaves-=2
		g.coins+=16
		g.pub_day=g._day()
		if g.tracked==SESSION:
			g.tracked=""
		if first:
			g.book.greet("Niamh",g._day())
			g._start_scene("pub_reel")
		else:
			g._talk("SEAMUS","Sixteen coins, as agreed. Save us two more for next Friday. Hugh's after eating the set list again.")
		return
	var name: String = NAMES[i]
	var day: int = g._day()
	var fresh: bool = g.book.last.get(name,-1)!=day
	var line: String = LINES[i]
	if i>=9 and g._shower():
		line=WET_LINES[i-9]
	elif g.book.hearts.get(name,0)>=3 and day%2==1:
		line = NOTES[i]
	elif i<9 and g.book.last.has(name):
		line=SHIFT_CHAT[i][int(fposmod(g.minutes,1440)>=960)]
	if i in [3,4,5]:
		if g.ewe_step==1:
			line=["Try announcing first prize. Rory's been out there going ‘Here, sheep’ for an hour.",
				"Between here and the surgery. Blue ribbon, big notions. Give her the full cattle show treatment.",
				"Bridie? She likes a crowd. Give her a big introduction and she'll come trotting over."][i-3]
		elif g.ewe_step==2:
			line="See Agnes over there? Go on, tell her what it says on the ribbon."
		elif g.ewe_step==3 and (i!=3 or day%2==0):
			line=AFTER_SHOW[i-3][day%2]
	if name=="Aoife" and g.letters.step==5:
		line=["I caught myself waving to the pansies as the boat came in. Then I saw Ciaran on the pier waving back with both hands.","I put Mam's drawing in the shop window. Three folk have asked for a copy. I'll need a bigger box of crayons."][day%2]
	if name=="Ciaran" and g.letters.step==5:
		line=["Aoife's given me a new round. Two tins, every Friday. Never had a customer try to eat the post till I met those sparrows.","May used to draw a tiny face inside the flap of every envelope. I've started doing it on the gas bills. Takes the bad look off them."][day%2]
	if name=="Owen" and g.book.close_to(name):
		line="See the wee buds round a stump? Give them a drink within two days of the axe. You'll get a week's head start on the next tree."
	if name=="Kate" and g.works.bridge:
		if not g.fields.claimed:
			line="Cross the new bridge and look for the sign between the two fences. I've left four packets of wheat seed for you."
		elif not g.fields.working:
			line="Meet me at the waterwheel by the west fields. There's four bends to fit. The first takes the water from the right and sends it straight down."
		elif not g.fields.learnt:
			line="Your granny kept a book on saving seed. I'll put it by the sign for you. Keep a bundle of wheat back when you go to the mill."
		else:
			line=["Hear that little knock every turn? Your granny could hear it from her pillow. If it stopped, she'd be down here in her slippers.",
				"A heron landed on the wheel this morning. Went round twice before he worked it out."][day%2]
	if name=="Niamh" and g.linen.rounds:
		if g.linen.duet:
			if g.linen.played_day==day:
				line=["Mam rang me after you sailed. Didn't say hello. Just tapped the six notes on the receiver.","She had the window up before I got the kettle on. There was a gull in the good room by half seven."][day%2]
			else:
				line="When you put out today, give those bells a good rattle. Mam's got the best seat in the house."
		elif not g.linen.scrap:
			line=g.linen.NAMES[g.linen.choice]+" is at the front step again. Would you see what she's fishing for under there?"
		else:
			line="That's his writing! Come over and show me the page. We'll try those last notes together."
	if name=="Hugh" and g.book.close_to(name):
		line="See the old benches out the back? Your grandad made those out of ferry planks. Kelly's putting them by for your jobs. Mind the chewing gum."
	var seasonal: String = g.festival.chat(g,name) if chat_only else ""
	if seasonal!="":
		line=seasonal
	if i==6 and g.health<100:
		g.health=100
		line="There ye are, back on your feet. Keep a few logs by the stove for the cold nights."
	if ferry_gift(g,name):
		line="Here, five coins for the ferry fund. It's a comfort knowing you're keeping her going."
		if name=="Owen":
			line="Five coins for the boat. And a tip from your grandad. Water a fresh stump within two days and it'll grow back a week early."
		if name=="Hugh":
			line="Five coins for the boat. And I've left the old pub benches at Kelly's. They'll knock a log off each timber order for ye."
	elif i==4 and g.ewe_step==0 and seasonal=="":
		g.ewe_step=1
		line="Bridie's doing laps between here and the surgery. Blue ribbon on her. Would ye call her over like you're announcing first prize?"
		g._show_notice("New quest   •   "+EWE)
	elif i==5 and g.ewe_step==2 and seasonal=="":
		g.ewe_step=3
		g.coins+=8
		if g.tracked==EWE:
			g.tracked=""
		line="Aye, I won best turned-out shepherd. She ate the pin off my coat and wore the ribbon home. Here, half the winnings for ye."
		g._show_notice(EWE+"   •   +8 coins")
	elif i==0:
		g.book.greet(name,day)
		if order_due(g):
			line="Niamh's playing your grandad's tune. I'll give ye sixteen coins for two loaves for the band. Just ask me again when you're ready."
	g._talk(name.to_upper(),line)
	if i in [6,8] and fresh and not g.library.step and g.library.unlocked(g):
		g._show_notice("Overdue Since 1978   •   Ask Mabel at the surgery")
	if name=="Kate" and fresh and g.book.hearts.get(name)==2:
		g._show_notice(g.fields.hint(g))
	if name=="Leah" and fresh and g.book.hearts.get(name)==3 and g.tape.available(g):
		g._show_notice("New story   •   Ask Leah about her tape")


static func performance(g, beat: Array, pan: float) -> void:
	var o=g.overlay
	var left: bool = beat[0]=="NIAMH"
	var shift := 32.0*pan
	o.draw_texture_rect_region(ROOMS,Rect2(0,0,960,386),Rect2(15+shift,22,1020,410))
	o.draw_rect(Rect2(0,0,960,386),Color("#20182055"))
	var x := 68.0+shift if left else 601.0-shift
	o.draw_rect(Rect2(x-4,59,294,294),g.GOLD)
	g.book.portrait(g,11 if left else (12 if beat[0]=="HUGH" else 10),Rect2(x,63,286,286))
	o.draw_rect(Rect2(0,0,960,38),g.INK)
	g._label(Vector2(28,26),"THE COPPER HARE    /    THE LAST CROSSING",16,g.GOLD)
	g._label(Vector2(868,26),"%d / %d" % [g.chapter.beat+1,g.Chapter.SCENES["pub_reel"].size()],16)
	g._draw_story(beat[0],beat[1])


static func street_action(g, action: String) -> bool:
	if action=="Call the champion" and g.ewe_step==1:
		g.ewe_step=2
		g._talk("BRIDIE","‘And first prize goes to…’ She bows so low you can read the ribbon. Best Turned-Out Shepherd. Agnes! Better tell her at the vets.")
		return true
	for i in 3:
		if action=="Enter "+TITLES[i]:
			g._enter(g.Room.PUB+i)
			return true
	for i in range(9,15):
		if action=="Talk to "+NAMES[i]:
			speak(g,i)
			return true
	return false


static func facade(i: int) -> Rect2:
	return Rect2(512*i+12,165,488,699)


static func draw(g) -> void:
	var view: Rect2 = g._visible_area().grow(155)
	if view.intersects(Rect2(1620,610,1060,260)):
		for x in LAMP_POSTS:
			var lamp := Vector2(x,795)
			g.draw_rect(Rect2(lamp-Vector2(2,29),Vector2(4,29)),Color("#283237"))
			g.draw_rect(Rect2(lamp-Vector2(1,29),Vector2(1,28)),Color("#697574"))
			g.draw_rect(Rect2(lamp-Vector2(3,7),Vector2(6,6)),g.INK)
			g.draw_rect(Rect2(lamp-Vector2(4,4),Vector2(8,4)),g.INK)
			g.draw_rect(Rect2(lamp-Vector2(5,35),Vector2(10,11)),g.INK)
			g.draw_rect(Rect2(lamp-Vector2(4,34),Vector2(8,8)),g.GOLD)
			g.draw_rect(Rect2(lamp-Vector2(3,33),Vector2(6,5)),Color("#fff7b4"))
			g.draw_rect(Rect2(lamp-Vector2(1,34),Vector2(1,8)),Color("#80502e"))
			for tier in 3:
				g.draw_rect(Rect2(lamp+Vector2(-6+2*tier,-35-tier*2),Vector2(12-4*tier,2)),g.INK)
			g.draw_rect(Rect2(lamp-Vector2(1,41),Vector2(2,2)),g.GOLD)
			if g._night()>0.3:
				g.draw_circle(lamp-Vector2(0,30),16,Color("#ffb34332"))
		for x in [1730,1820,2080,2190,2350,2430,2490,2540]:
			g._draw_hedge(Vector2(x,854))
		for x in [1820,2090,2340,2480]:
			g._draw_hedge(Vector2(x,669))
	for i in 3:
		var stall: Vector2 = SQUARE[i]
		if view.has_point(stall):
			g.draw_texture_rect_region(MARKET,Rect2(stall-Vector2(31,66),Vector2(62,66)),GOODS[i])
		var d: Vector2 = DOORS[i]
		if not view.has_point(d):
			continue
		g.draw_texture_rect_region(FRONT,Rect2(d-Vector2(66,137),Vector2(132,131)),facade(i))
		for side in [-1,1]:
			g._draw_hedge(d+Vector2(72*side,-4))
		g.draw_rect(Rect2(d+Vector2(26,-1),Vector2(3,13)),Color("#643e30"))
		g.draw_rect(Rect2(d+Vector2(19,-5),Vector2(18,9)),g.INK)
		g.draw_string(ThemeDB.fallback_font,d+Vector2(19,2),["PUB","VET","GP"][i],HORIZONTAL_ALIGNMENT_CENTER,18,7,g.GOLD)


static func draw_ewe(g, pose: Array) -> void:
	var at: Vector2=pose[0]
	var bow: int=3 if g.speaker=="BRIDIE" and g.conversation!="" else 0
	var flip: bool=pose[1].x<0
	if bow:
		# Face the caller and leave enough room for the ribbon to show.
		flip=g.player.x<=at.x
		at.x=g.player.x+(24 if flip else -24)
	var stride := int(pose[2]/5.0)%2
	g.draw_rect(Rect2(at-Vector2(10,2),Vector2(20,3)),Color("35294055"))
	for x in [-7,-4,3,6]:
		g.draw_rect(Rect2(at+Vector2(x,-6),Vector2(2,6-stride)),Color("392939"))
		stride=1-stride
	var palette := {"x":Color("392939"),"w":Color("fff6db"),"s":Color("d9bb99"),"f":Color("655062"),"b":Color("2152bc"),"l":Color("65ccff"),"p":Color("ffac95")}
	g._sprite_pixels(g,at-Vector2(12,16+stride),[
		"......xxxx.xxx......",
		"...xxxwwwwxwwwxxx...",
		"..xwwwwwwwwwwwwwwx..",
		".xwwwwwwwwwwwwwwwwx.",
		".xwwswwwwswwwwswwwx.",
		"xwswwsswwwwwsswwswx.",
		"xwswwwwwwwwwwwwwwsx.",
		".xxswwwwwwwwwwwwssx.",
		"..xsswwsswwwwsssssxx",
		"...xxssssssssssssxx.",
		".....xxxxxxxxxxxx..."],palette,flip)
	g._sprite_pixels(g,at+Vector2(-14 if flip else 2,-16+bow-stride),[
		"....xxxxx...",
		"...xwwwwwx..",
		"xxxxwswwsxxx",
		"xpfxxxxxxfpx",
		".xxxfffwfxx.",
		"..blxffxfxx.",
		".blbbxfffppx",
		"..blbxxxxxx.",
		".bb.b......."],palette,flip)


static func draw_walkers(g) -> void:
	var view: Rect2 = g._visible_area().grow(40)
	var ewe := ewe_pose(g)
	if view.has_point(ewe[0]):
		draw_ewe(g,ewe)
	for i in range(9,15):
		var pose := Walk.pose(i+10,g.minutes)
		if view.has_point(pose[0]):
			g._resident_pose(pose,i+10)
			if g._shower():
				umbrella(g,pose[0],Color(COATS[i]))


static func umbrella(g, feet: Vector2, cloth: Color) -> void:
	var at := feet-Vector2(12,34)
	g.draw_rect(Rect2(at+Vector2(19,8),Vector2(1,16)),g.INK)
	g.draw_rect(Rect2(at+Vector2(11,0),Vector2(2,3)),g.INK)
	for y in 8:
		var inset: int = [9,6,4,3,2,1,1,0][y]
		g.draw_rect(Rect2(at+Vector2(inset,y+2),Vector2(24-2*inset,2)),g.INK)
		g.draw_rect(Rect2(at+Vector2(inset+1,y+2),Vector2(22-2*inset,1)),cloth)
		g.draw_rect(Rect2(at+Vector2(10-y/2,y+2),Vector2(3+y,1)),cloth.lightened(0.35))
	for x in [1,9,17]:
		g.draw_rect(Rect2(at+Vector2(x,10),Vector2(6,1)),cloth.darkened(0.25))
		g.draw_rect(Rect2(at+Vector2(x,11),Vector2(6,1)),g.INK)


static func map_icons(g, origin: Vector2, factor: float) -> void:
	for i in 3:
		var d: Vector2 = origin+DOORS[i]*factor
		var h: float = [15,28,42,54][g.zoom_level]
		g.overlay.draw_texture_rect_region(FRONT,Rect2(d-Vector2(h*0.42,h),Vector2(h*0.84,h)),facade(i))
	if g.zoom_level>0:
		for i in 3:
			var at: Vector2 = origin+SQUARE[i]*factor
			g.overlay.draw_texture_rect_region(MARKET,Rect2(at-Vector2(10,22),Vector2(20,22)),GOODS[i])
	for i in range(9,15):
		g.overlay.draw_circle(origin+position(i,g.minutes)*factor,3,Color("#aef8ee"))


static func contact(g) -> int:
	var first: int = (g.room-g.Room.PUB)*3
	var nearest := -1
	var closest := 27.0
	for i in range(first,first+3):
		var distance: float = g.inside.distance_to(indoor(i,g.minutes)[0])
		if distance<closest:
			nearest=i
			closest=distance
	if nearest<0 and g.inside.y<=153 and absf(g.inside.x-240)<55:
		return first
	return nearest


static func draw_worker(g, i: int) -> void:
	var pose := indoor(i,g.minutes)
	g._resident_pose(pose,i+10)
	if g.festival.delivery(g,i):
		g.festival.Winter.marker(g,i,pose[0])
		return
	if i==1 and g.linen.scrap and not g.linen.duet:
		var at: Vector2=pose[0].round()-Vector2(0,37+roundi(sin(g.minutes*3)))
		g.draw_circle(at,8,g.INK)
		g.draw_circle(at+Vector2(-2,2),2.5,g.GOLD)
		g.draw_rect(Rect2(at+Vector2(0,-5),Vector2(1,8)),g.GOLD)
		g.draw_rect(Rect2(at+Vector2(1,-5),Vector2(3,2)),g.GOLD)


static func interior(g) -> void:
	var n: int = g.room-g.Room.PUB
	var source := Rect2(3,3+n*467,1116,462)
	g.draw_texture_rect_region(ROOMS,Rect2(0,0,480,188),source)
	draw_worker(g,n*3)
	draw_worker(g,n*3+1)
	draw_worker(g,n*3+2)
	g._draw_person(g.inside)
