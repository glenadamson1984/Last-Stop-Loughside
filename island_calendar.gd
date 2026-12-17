extends RefCounted

const Party := preload("res://birthday_cards.gd")

# Day zero is the first Friday of spring. Keep holidays and birthdays separate.
const DAYS := {
	2:["Bert","I told them no fuss. They're out there spelling my name in bunting. Thank goodness I wasn't christened Bartholomew."],
	6:["Maeve","You're just in time. I've iced my own cake and written 'Surprise!' on it. Would you mind looking astonished?"],
	11:["Grace","The surgery cat brought me a present at five this morning. It got away, thank goodness."],
	15:["Owen","Planted a hazel on my birthday every year since I left school. There now, don't be counting them."],
	20:["Janet","Your granny made my first birthday cake. There's a wee floury handprint on the recipe. That's mine."],
	25:["Rory","You remembered! My sister knitted a jumper for me. Fits the sheep a treat."],
	29:["Una","I got a packet of seeds and a dry afternoon. Best birthday I've had in years."],
	34:["Dessie","Caught a trout the length of my arm on my birthday once. Aye, I was four at the time."],
	38:["Ciaran","Posted myself a card last Tuesday. It's in here somewhere. Hold that bag a second."],
	43:["Bríd","Finn bought me a jack. Best present he's given me. Last year he gave me a van to push."],
	47:["Niamh","I'm after learning Happy Birthday backwards. It's the only way they'll let me finish a tune in there."],
	53:["Kate","I asked for a day off for my birthday. The wheat didn't get the message."],
	57:["Niall","I've put a birthday candle in the shop window. Three people have asked how much."],
	61:["Leah","I've a whole tape of people singing to me. None in the same key. It's brilliant."],
	66:["Hugh","I promised I'd give up the spoons when I got to this age. Nobody said anything about forks."],
	70:["Agnes","I knitted myself a pair of birthday socks. No, you can't see the other one till I've finished it."],
	74:["Etta","There's a footprint beside the tent with a bunch of heather in it. I think the big lad remembered."],
	79:["Seamus","I'd a lovely quiet birthday planned. Then Niamh arrived with the fiddle and half of Eastshore."],
	85:["Rosie","A birthday card came on the Friday boat in your grandad's writing once. He'd posted it from across the road."],
	89:["Finn","Bríd says I'm a classic now. She said the same about a motor she sold for parts last week."],
	94:["Mabel","I gave myself permission to read the last page first today. I won't be doing that again."],
	98:["Malachy","We've a barrel here the same age as me. They keep it indoors and out of the draughts. Lucky thing."],
	102:["Aoife","I got flowers! I know, I grew them, but it's lovely having someone else tie the ribbon."],
	110:["Dr Dev","You remembered! I'm taking the afternoon off. If anybody asks, that's my twin sitting behind the desk."]
}


static func birthday(day: int) -> String:
	var relative := Party.DATES.find(day%112)
	if relative>=0:
		return Party.NAMES[relative]
	return DAYS[day%112][0] if DAYS.has(day%112) else ""


static func birthday_label(g, person: String) -> String:
	for day: int in DAYS:
		if birthday(day)==person:
			return "Birthday    •    %s %d    /    Day %d" % [g.SEASONS[floori(day/28.0)],day%28+1,day+1]
	return "Birthday    •    Nobody knows for sure"


static func due(g, person: String) -> bool:
	return person!="" and birthday(g._day())==person and g.book.wishes.get(person,-1)!=g._day()


static func wish(g, person: String) -> void:
	if person in Party.NAMES:
		if due(g,person):
			g.book.party.start(g,Party.NAMES.find(person))
		return
	var day: int = g._day()
	var before: int = g.book.hearts.get(person,0)
	g.book.wishes[person]=day
	g._talk(person.to_upper(),DAYS[day%112][1])
	var after := mini(10,g.book.hearts.get(person,0)+1)
	g.book.hearts[person]=after
	if person in ["Dr Dev","Mabel"] and not g.library.step and g.library.unlocked(g):
		g._show_notice("Overdue Since 1978   •   Ask Mabel at the surgery")
	if person in g.Town.NAMES and before<5 and after>=5:
		g.coins+=5
		g.conversation+=" Here, five coins for the ferry fund."
	if person=="Leah" and before<3 and after>=3:
		g._show_notice("New story   •   Ask Leah about her tape")


static func cell(index: int) -> Rect2:
	return Rect2(42+80*(index%7),146+78*floori(index/7.0),76,74)


static func arrow(next: bool) -> Rect2:
	return Rect2(546 if next else 42,62,52,40)


static func click(g, point: Vector2) -> void:
	var book=g.book
	for i in 28:
		if cell(i).has_point(point):
			book.row=book.row-book.row%28+i
	for next in [false,true]:
		if arrow(next).has_point(point):
			book.row=wrapi(book.row+(28 if next else -28),0,112)
	g._redraw()


static func handle(g) -> void:
	var book=g.book
	var choir := Input.is_action_just_pressed("chat")
	if Input.is_action_just_pressed("journal") and book.row in Party.DATES:
		book.party.read(g,Party.DATES.find(book.row))
		g._redraw()
		return
	if Input.is_action_just_pressed("journal") or choir:
		g.festival.watch(g,g.festival.DATES.find(book.row),choir)
		g._redraw()
		return
	var steps := {"move_left":-1,"move_right":1,"move_up":-7,"move_down":7}
	for action in steps:
		if Input.is_action_just_pressed(action):
			book.row=wrapi(book.row+steps[action],0,112)
	if Input.is_action_just_pressed("interact"):
		book.row=g._day()%112


static func mail(g, day: int) -> String:
	return g.post.calendar(g._day()-g._day()%112+day,g._day())


static func visit(g) -> int:
	if not g.cafe_open or g.legacy.pending():
		return -1
	var day: int = g.book.row
	var person: int = g.book.PEOPLE.find(birthday(day))
	var site: String = g.book.VISITS[person] if person>=0 else "Market Square"
	if day in Party.DATES:
		site="Cottage"
	elif person<0 and day not in g.festival.DATES:
		if day%7==g.sunday.SUNDAY and g.sunday.deliveries>0:
			site="Maeve's café"
		elif mail(g,day)=="Mailbag aboard":
			site="Niall's shop"
		elif mail(g,day)=="Friday post":
			site="Red postbox"
		elif g.library.next_day(g._day())==g._day()-g._day()%112+day:
			site=g.Civic.TITLES[0]
		else:
			return -1
	var sites: Array = g._destinations()
	for i in sites.size():
		if sites[i][0]==site:
			return i
	return -1


static func draw(g) -> void:
	var o=g.overlay
	var b=g.book
	var focus: int = b.row
	var start := focus-focus%28
	var season := floori(focus/28.0)
	var today: int = g._day()%112
	var issue: int=g.library.next_day(g._day())
	var accents := [Color("#99d7ab"),Color("#ffe09c"),Color("#ffa57d"),Color("#b0d8f9")]
	var accent: Color = accents[season]
	o.draw_rect(Rect2(0,0,960,540),g.INK)
	for next in [false,true]:
		var button := arrow(next)
		o.draw_rect(button,b.PAPER)
		g._label(button.position+Vector2(19,28),"›" if next else "‹",23,g.GOLD)
	g._label(Vector2(205,90),"%s    /    %d" % [g.SEASONS[season],1992+floori(g._day()/112.0)],24,accent)
	for col in 7:
		g._label(Vector2(62+col*80,132),g.RoundBook.DAYS[col].left(3).to_upper(),15,b.MINT)
	for i in 28:
		var day := start+i
		var rect := cell(i)
		var p := rect.position
		o.draw_rect(rect,Color("#446569") if day==focus else b.PAPER)
		if day==focus:
			o.draw_rect(rect,g.GOLD,false,2)
		if day==today:
			o.draw_rect(Rect2(p+Vector2(4,67),Vector2(68,4)),b.MINT)
		g._label(p+Vector2(9,24),str(day+1),17,accent)
		var person: int = b.PEOPLE.find(birthday(day))
		if person>=0:
			b.portrait(g,person,Rect2(p+Vector2(22,28),Vector2(36,36)))
		elif day in Party.DATES:
			b.party.draw_date(g,p,Party.DATES.find(day))
		elif day in g.festival.DATES:
			o.draw_set_transform(p+Vector2(38,63),0,Vector2(2,2))
			if season==1:
				g.festival.flag(o,Vector2(-4,-2),g.GOLD)
			elif season==0:
				g.festival.ribbon(o,Vector2.ZERO)
			else:
				g.festival.token(o,Vector2.ZERO,season==3)
			o.draw_set_transform(Vector2.ZERO)
		if day%7==g.sunday.SUNDAY and g.sunday.deliveries>0:
			g.Kit.icon(o,12,Rect2(p+Vector2(4,38),Vector2(18,21)))
		var post := mail(g,day)
		if post!="":
			var corner := p+Vector2(54,47)
			o.draw_rect(Rect2(corner-Vector2.ONE,Vector2(19,14)),g.INK)
			o.draw_rect(Rect2(corner,Vector2(17,12)),b.MINT if post=="Post delivered" else g.IVORY)
			for side in [0,16]:
				o.draw_line(corner+Vector2(side,1),corner+Vector2(8,7),Color("#ad5443"),2)
			o.draw_rect(Rect2(corner+Vector2(7,6),Vector2(4,4)),Color("#ad5443"))
		if g.VillageLife.wet_day(day):
			for x in 3:
				var at := p+Vector2(53+x*5,12)
				o.draw_line(at,at+Vector2(-3,7),Color("#85c7ed"),2)
		if issue==g._day()-today+day:
			var cover:=p+Vector2(58,27)
			o.draw_rect(Rect2(cover,Vector2(14,17)),Color("#86bddf"))
			o.draw_rect(Rect2(cover+Vector2(3,1),Vector2(10,15)),Color("#346394"))
			o.draw_rect(Rect2(cover+Vector2(5,4),Vector2(6,4)),g.GOLD)
			o.draw_rect(Rect2(cover+Vector2(2,13),Vector2(12,3)),g.IVORY)
	o.draw_rect(Rect2(621,62,298,392),b.PAPER)
	g._label(Vector2(641,95),g.RoundBook.DAYS[focus%7]+"    /    Day "+str(focus+1),19,g.GOLD)
	g._label(Vector2(641,125),g.SEASONS[season]+" "+str(focus%28+1)+("    •    Today" if today==focus else ""),17,b.MINT)
	var festival: int = g.festival.DATES.find(focus)
	var name := birthday(focus)
	var heading := "Around the island"
	var detail := "School runs from 09:00 to 15:00." if g.Civic.weekday(focus) else "School is closed for the weekend."
	if festival>=0:
		heading=g.festival.TITLES[festival]
		detail="School holiday. Meet Erin at the Eastshore fountain before midnight after reading Grandad's note."
		if festival==g.festival.SUMMER:
			detail="Meet Erin in Market Square. Sail through three pairs of flags and return before midnight."
			if g.festival.best>=0:
				detail+=" Best time %.1f s."%g.festival.best
		elif festival==g.festival.SPRING:
			detail="Take a loaf, jam and berries to Erin and the judges in Market Square. Finish before midnight."
	elif focus in Party.DATES:
		heading=name+"'s birthday"
		detail="Press "+("Y" if g.input_hint.begins_with("Stick") else "C")+" by "+name+" at home or in the garden to make a card."
		if b.wishes.get(name,-1)==g._day()-today+focus:
			detail="Birthday celebrated! The card is here to keep."
	elif name!="":
		heading=name+"'s birthday"
		detail="Birthday wishes given!" if b.wishes.get(name,-1)==g._day()-today+focus else "Press "+("Y" if g.input_hint.begins_with("Stick") else "C")+" near "+name+" on the day for an extra heart."
	elif focus%7==g.sunday.SUNDAY and g.sunday.deliveries>0:
		heading=g.sunday.TITLE
		detail="Take Maeve a loaf and a jar of jam for 20 coins." if g.sunday.last!=g._day()-today+focus else "Paid. See you next Sunday."
	elif focus%7==0:
		heading="Friday on the lough"
		detail="Look out for weekly orders and the post run as you restore the route."
	var postage := mail(g,focus)
	if postage!="" and name=="" and festival<0 and not (focus%7==g.sunday.SUNDAY and g.sunday.deliveries>0):
		heading=postage
		detail="Collect at the red postbox on Willow Bank and take the bag to Niall. You can deliver it another day."
		if postage=="Mailbag aboard":
			detail="Take the mailbag to Niall's shop on Home Island. It stays aboard overnight."
		elif postage=="Post delivered":
			detail="Niall has the letters. The next bag goes out on Friday."
	elif postage!="" and festival<0:
		g._label(Vector2(641,402),postage,15,g.GOLD)
	g.PauseBoard.fit(g,Vector2(641,174),heading,260,20,accent)
	g._paragraph(Vector2(641,208),detail,254,17)
	if focus in Party.DATES:
		var caption: String=Party.TITLES[b.party.cards[name]] if b.party.cards.has(name) else "Family birthday"
		g._label(Vector2(641,298),"Cottage   •   "+caption,16,b.MINT)
	elif name!="":
		var person: int = b.PEOPLE.find(name)
		g._label(Vector2(641,298),b.PLACES[person]+"    •    %d / 10" % b.hearts.get(name,0),16,b.MINT)
	if name!="" and focus%7==g.sunday.SUNDAY and g.sunday.deliveries>0:
		g._label(Vector2(641,320),"Café order   •   Bread and jam",15,g.GOLD)
	g._label(Vector2(641,344),"OUTLOOK",15,g.GOLD)
	g._label(Vector2(641,374),"Showers 09:00–15:00" if g.VillageLife.wet_day(focus) else ("Cold all day" if season==3 else "Dry"),17,b.MINT)
	if focus in Party.DATES and b.party.cards.has(name) and not g.chapter.playing():
		g._label(Vector2(641,402),"J / X    Read birthday card",16,accent)
	elif g.festival.can_replay(g,festival):
		g._label(Vector2(641,402),"J / X    Replay the finale",16,accent)
		if g.festival.has_song(festival):
			g._label(Vector2(641,309),"C / Y    Play Five Little Bells",16,g.GOLD)
	if visit(g)>=0:
		g._label(Vector2(641,428),"M / View    Locate on map",16,g.GOLD)
	if issue>=0:
		g.PauseBoard.fit(g,Vector2(621,476),g.library.reminder(g._day()),298,16,g.GOLD if issue==g._day() else b.MINT)
	g._label(Vector2(43,502),"Arrows / D-pad   Browse days      •      E / A   Today      •      Esc / B   Back",17,b.MINT)
