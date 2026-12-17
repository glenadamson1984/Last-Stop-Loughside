extends RefCounted

# Every paid shift is a single order. Its terms stay fixed through upgrades and saves.
const NAMES := ["Cottage kitchen","Double oven","Village bakery","Delivery depot","Loughside Bakehouse"]
const COST := [0,30,85,185,360]
const LIMIT := [0,0,2,3,5]
const FLEET := [0,0,0,1,2]
const CREW := ["Moira","Colm","Paddy","Siobhán","Orla"]
const ROLES := ["Baker","Baker","Driver","Baker","Driver"]
const HIRE := [12,16,24,28,32]
const BATCH := [1,2,3,4,5]
const ORDER := [0,4,7,10,14,20]
const RATE := [0,8,6,6,4,4]
const WAGE := 3
const UNIT_COST := 4
const PRICE := 8
const DOOR := Vector2(-122,243)
const WALL := Rect2(-146,177,106,58)
const MINT := Color("#a3e2cb")
const PAPER := Color("#203d45")
const RED := Color("#ff9972")

var level := 1
const SIGNS := ["Rising Tide","Cookie's Crust"]
const OPENING := "Hang the bakery sign"
const DOZEN := "Thirteen for the Pier"
const SLATE := "Good for It"
const BOOK := Vector2(237,219)
const OFFER := "Read Niall's ledger"
var terms := false
const BASKET := Vector2(124,419)
const ASK := "Ask Bert about the extra loaf"
const LIFT := "Lift the mill basket lid"
const TAKE := "Take a spare loaf"
var contributed := 0
var tale := 0
var shared := 0
var sign_id := 0
var choice := 1
const BENCH := Vector2(-74,253)
var griddle := preload("res://griddle.gd").new()
const HELP := "Fold dough with Moira"
var helped := -1
var lessons := 0
var stamp := 0
var stamp_day := -1
var hamper_year := 0
const HAMPER := Vector2(-558,279)
const OPEN_HAMPER := "Open Niall's hamper"
var design := 1
var staff := 0
var day_started := -1
var quantity := 0
var finish := 0.0
var dispatch := 0.0
var vans := 0
var profit := 0
var delivered := 0
var row := 0
var confirm := false
var message := ""
var accounts := false
var current := {}
var history := []


func save() -> Dictionary:
	return {"level":level,"sign_id":sign_id,"staff":staff,"day_started":day_started,"quantity":quantity,
		"contributed":contributed,"tale":tale,"shared":shared,"terms":terms,
		"helped":helped,"lessons":lessons,"griddle":griddle.save(),
		"stamp":stamp,"stamp_day":stamp_day,"hamper_year":hamper_year,
		"finish":finish,"dispatch":dispatch,"vans":vans,"profit":profit,"delivered":delivered,
		"current":current.duplicate(),"history":history.duplicate(true)}


func restore(state: Dictionary) -> void:
	level = clampi(state.get("level",1),1,5)
	contributed=maxi(0,state.get("contributed",0))
	tale=clampi(state.get("tale",0),0,2) if contributed>=4 else 0
	shared=clampi(state.get("shared",0),0,1+floori(contributed/12.0)) if tale==2 else 0
	sign_id=clampi(state.get("sign_id",0),0,2)
	helped=state.get("helped",-1)
	griddle.restore(state.get("griddle",{}))
	lessons=state.get("lessons",0)
	choice=1
	stamp = clampi(state.get("stamp",0),0,2)
	stamp_day = state.get("stamp_day",-1)
	hamper_year = maxi(0,state.get("hamper_year",0))
	design = 1
	staff = clampi(state.get("staff",0),0,LIMIT[level-1])
	day_started = state.get("day_started",-1)
	quantity = state.get("quantity",0)
	finish = state.get("finish",0.0)
	dispatch = state.get("dispatch",0.0)
	vans = state.get("vans",0)
	profit = state.get("profit",0)
	delivered = state.get("delivered",0)
	terms=state.get("terms",false) and delivered>=12
	history = state.get("history",[]).duplicate(true)
	current = state.get("current",{}).duplicate()
	if quantity and current.is_empty():
		current = receipt(day_started,quantity,vans)
	reset_menu()


func reset_menu() -> void:
	accounts = false
	row = 0
	confirm = false
	message = ""


func capacity() -> int:
	return BATCH[level-1]


func batch_seconds() -> int:
	return 14-2*level


func stamp_bonus(day: int) -> int:
	return (3 if griddle.family==7 else 2) if stamp and stamp_day!=day else 0


func hamper(g) -> bool:
	return stamp>0 and stamp_day>=0 and g._season()==0 and floori(g._day()/112.0)>hamper_year


func unwrap(g) -> void:
	if not hamper(g) or not g._space(2):
		return
	hamper_year=floori(g._day()/112.0)
	g.flour_bags+=1
	g.yeast+=1
	g.sound.play("bell",0.5)
	var note := "Your grandad used to leave a loaf on my step every spring. Here's the makings of one for you. One flour, one yeast."
	if g._day()%112<=8:
		note+=" Bring a loaf, jam and berries to the Spring Tasting on day 9."
	g._talk("NIALL  /  A NOTE IN THE BASKET",note)


func draw_hamper(g) -> void:
	if not hamper(g):
		return
	var at := HAMPER-Vector2(0,6)
	g.draw_arc(at,9,PI,TAU,12,Color("#563130"),3)
	g.draw_arc(at,9,PI,TAU,12,Color("#ffca76"),1)
	g.Family.bag(g,g,at-Vector2(1,4),0.5,stamp)
	g.draw_rect(Rect2(at+Vector2(-10,0),Vector2(20,9)),Color("#4c2a32"))
	for row in 3:
		for col in 6:
			g.draw_rect(Rect2(at+Vector2(-9+col*3+row%2,1+row*2),Vector2(3,2)),Color("#df9541") if (col+row)%2 else Color("#a55932"))
	g.draw_rect(Rect2(at+Vector2(-11,-1),Vector2(22,2)),Color("#ffc86b"))
	g.draw_rect(Rect2(at+Vector2(-1,-1),Vector2(3,9)),Color("#c43845"))
	var star := at+Vector2(7,-16+roundi(sin(g.time*4)))
	g.draw_rect(Rect2(star-Vector2(3,0),Vector2(7,1)),g.GOLD)
	g.draw_rect(Rect2(star-Vector2(0,3),Vector2(1,7)),g.IVORY)


func drivers() -> int:
	return int(staff >= 3)+int(staff >= 5)


func supplied(g) -> int:
	if row!=3:
		return 0
	return mini(ORDER[staff],g.flour_bags+g.cupboard.stock.get("flour_bags",0))


func costs(own := 0) -> int:
	return ORDER[staff]*UNIT_COST + staff*WAGE - own*3


func upfront(own := 0) -> int:
	return staff*WAGE if terms else costs(own)


func outstanding(order: Dictionary) -> int:
	return order.ingredients if order.get("on_slate",false) else 0


func seconds() -> int:
	return ceili(ORDER[staff]/float(maxi(1,staff-drivers())))*RATE[staff]


func awaiting_drop(minutes: float) -> bool:
	return quantity>0 and vans==0 and minutes>=dispatch


func blocked(g) -> String:
	if not g.cafe_open:
		return "Finish the first crossing for Maeve."
	if quantity > 0:
		return "Finish the current order first."
	match row:
		0:
			return g.works.blocked(g,3)
		1:
			if staff >= LIMIT[level-1]:
				return "Your team is full." if level == 5 else "Upgrade for a new staff place."
			if g.coins < HIRE[staff]:
				return "Save another %d coins." % (HIRE[staff]-g.coins)
		2,3:
			if staff == 0:
				return "Hire your first baker at level 3."
			if day_started == g._day():
				return "Today's wholesale order has already been filled."
			var own := supplied(g)
			if row==3 and not own:
				return "Mill some wheat or start a standard shift."
			if g.coins < upfront(own):
				if delivered>=12 and not terms:
					return "Read the ledger outside Niall's shop to pay for supplies on delivery."
				return "Save another %d coins for %s." % [upfront(own)-g.coins,"wages" if terms else "ingredients and wages"]
	return ""


func purchase(g) -> void:
	message = blocked(g)
	if not message.is_empty():
		confirm = false
		return
	if not confirm:
		confirm = true
		return
	confirm = false
	match row:
		0:
			g.works.book(g,3)
			message = "Kelly's crew is booked. Sleep at the cottage to finish."
		1:
			g.coins -= HIRE[staff]
			message = CREW[staff]+" joined the team."
			staff += 1
			if staff==2:
				message="Colm's griddle   •   Right of the bakery, 07:00 to 17:00"
		2,3:
			var own := supplied(g)
			var carried := mini(own,g.flour_bags)
			g.flour_bags-=carried
			if own>carried:
				g.cupboard.stock.flour_bags-=own-carried
			g.coins -= upfront(own)
			day_started = g._day()
			quantity = ORDER[staff]
			vans = drivers()
			current = receipt(day_started,quantity,vans,own)
			dispatch = g.minutes + seconds()*2
			finish = dispatch + (0 if vans==0 else 40)
			message = "Shift started. Help Moira outside the bakery to save 10 seconds."
	if row!=0:
		g.sound.play("till",0.6)


func settle(g) -> void:
	if quantity == 0 or g.minutes < finish:
		return
	var pay: int = current.sales-outstanding(current)
	var before := contributed
	contributed+=current.get("own",0)
	delivered += quantity
	profit += margin(current)
	history.push_front(current)
	if history.size()>5:
		history.pop_back()
	current = {}
	quantity = 0
	vans = 0
	g.coins += pay
	g.sound.play("till",0.6)
	g._show_notice("Wholesale delivery   •   +%d coins" % pay)
	if before<4 and contributed>=4:
		g._show_notice("+%d coins   •   Ask Bert about the extra loaf"%pay)
		if g.tracked=="" and g.pin==0 and g.mournes.tracking=="":
			g.tracked=DOZEN
	elif tale==2 and floori(before/12.0)<floori(contributed/12.0):
		g._show_notice("+%d coins   •   Spare bread at the mill"%pay)
	elif delivered>=12 and delivered-history[0].loaves<12:
		g._show_notice("+%d coins   •   Look for a red ledger outside Niall's shop"%pay)


func spare() -> int:
	return 1+floori(contributed/12.0)-shared if tale==2 else 0


func dozen_goal(g) -> Vector2:
	return g.Town.position(13,g.minutes) if tale==0 else BASKET


func dozen_entry() -> Array:
	var hint := "Moira found a thirteenth mark on an old order for twelve loaves. Ask Bert near West Pier or the island shop."
	if tale==1:
		hint="Find the lidded basket just left of the mill door, between the mill and the wheat bed."
	elif tale==2:
		hint="%d spare at the mill. Supply another %d flour on paid wholesale shifts for the next loaf."%[spare(),12-contributed%12]
	return [DOZEN,["Find Bert at West Pier","Open the basket by the mill","Bert's basket is back."][tale],tale==2,hint]


func dozen_action(g) -> String:
	if contributed<4 or g.player.distance_to(dozen_goal(g))>19:
		return ""
	if tale==0:
		if g.player.distance_to(g.SHOP_DOOR)<23 or g.player.distance_to(g.QUERN)<=19:
			return ""
		return ASK
	if g.player.distance_to(g.QUERN)<=19 and g.wheat:
		return ""
	return LIFT if tale==1 else TAKE if spare()>0 else ""


func dozen_meet(g) -> void:
	match tale:
		0:
			tale=1
			g.pin=0
			g.tracked=DOZEN
			g.mournes.tracking=""
			if g.Town.ferry_gift(g,"Bert"):
				g._show_notice("Bert gave 5 coins for the ferry fund")
			g._talk("BERT","Moira's asking why I marked thirteen for a dozen? Lift the lid on the basket left of the mill door. I could never bring myself to rub it out.")
		1:
			g._start_scene("bakers_dozen")
		2:
			if spare()>0 and g._space():
				shared+=1
				g.loaves+=1
				g.sound.play("bell",0.5)
				g._show_notice("One spare loaf   •   %d left at the mill"%spare())


func draw_basket(g) -> void:
	if not tale:
		return
	var at := BASKET-Vector2(0,3)
	g.draw_rect(Rect2(at+Vector2(-12,-2),Vector2(24,5)),Color("#261f3855"))
	g.draw_arc(at+Vector2(0,-8),9,PI,TAU,12,Color("#4d2828"),4)
	g.draw_arc(at+Vector2(0,-8),9,PI,TAU,12,Color("#eba054"),2)
	if spare():
		g.Kit.icon(g,8,Rect2(at-Vector2(9,21),Vector2(18,16)))
	g.draw_rect(Rect2(at-Vector2(11,9),Vector2(22,10)),Color("#472432"))
	for i in 3:
		for j in 5:
			g.draw_rect(Rect2(at+Vector2(j*4-10+i%2,i*3-8),Vector2(4,2)),Color("#bb6133") if (i+j)%2 else Color("#f6b34f"))
	g.draw_rect(Rect2(at-Vector2(12,10),Vector2(24,3)),Color("#d48943"))
	if tale==1 or spare():
		g.draw_circle(at+Vector2(0,-27+roundi(sin(g.time*3)*2)),3,g.GOLD)


func dozen_film(g,beat: Array) -> void:
	var o=g.overlay
	o.draw_rect(Rect2(0,0,960,540),Color("#402d35"))
	for row_index in 9:
		o.draw_rect(Rect2(0,43*row_index,960,40),Color("#8e4f34") if row_index%2 else Color("#a75d36"))
		for line in 8:
			o.draw_rect(Rect2((row_index*59+line*101)%908,43*row_index+5+line*4,53,2),Color("#66303077"))
	o.draw_rect(Rect2(87,24,779,314),Color("#44253c"))
	o.draw_rect(Rect2(96,15,778,314),Color("#ffe6b0"))
	o.draw_rect(Rect2(105,24,760,296),Color("#aa6343"),false,3)
	var ink := Color("#573239")
	g._label(Vector2(140,68),"WEST PIER     /     BREAD ORDER     /     1974",23,ink)
	for i in 12:
		var x := 160+floori(i/4.0)*167+(i%4)*29
		o.draw_line(Vector2(x,107),Vector2(x-9,193),ink,8)
	var marked: bool=g.chapter.beat>0
	if marked:
		var stroke := 1.0 if g.chapter.beat>1 else smoothstep(0,0.55,g.chapter.elapsed)
		o.draw_line(Vector2(676,107),Vector2(676-9*stroke,107+86*stroke),Color("#ad3637"),8)
		g._label(Vector2(142,266),"One more for whoever missed their tea.",26,Color("#ad3637"))
	if g.chapter.beat>=2:
		var rise := smoothstep(0,0.55,g.chapter.elapsed) if g.chapter.beat==2 else 1.0
		g.Family.bag(g,o,Vector2(783,162-345*(1-rise)),6,stamp)
	g._draw_story(beat[0],beat[1])


func tick(g) -> void:
	if quantity>0 and vans>0 and g.minutes>=finish:
		settle(g)


func handle(g) -> void:
	if not confirm and (Input.is_action_just_pressed("move_left") or Input.is_action_just_pressed("move_right")):
		accounts = not accounts
		g._redraw()
		return
	if accounts:
		if Input.is_action_just_pressed("bag") or Input.is_action_just_pressed("pause_game"):
			accounts = false
		elif Input.is_action_just_pressed("interact") and awaiting_drop(g.minutes):
			var sites: Array = g._destinations()
			for i in sites.size():
				if sites[i][1]==g.SHOP_DOOR:
					g.pin = i
					g.book.page = ""
					g._toggle_pause()
					g._show_notice("Wholesale crate   •   Niall's shop")
					break
		g._redraw()
		return
	if Input.is_action_just_pressed("bag") or Input.is_action_just_pressed("pause_game"):
		if confirm:
			confirm = false
		else:
			g.book.page = ""
	elif Input.is_action_just_pressed("interact"):
		purchase(g)
	elif not confirm:
		if Input.is_action_just_pressed("move_up") or Input.is_action_just_pressed("move_down"):
			row = wrapi(row+(-1 if Input.is_action_just_pressed("move_up") else 1),0,4 if staff else 3)
			message = ""
	g._redraw()


func status(minutes: float) -> String:
	if quantity == 0:
		return "No open wholesale order"
	if minutes < dispatch:
		return "Baking %d loaves   •   %ds" % [quantity,ceili((dispatch-minutes)/2)]
	if vans==0:
		return "Deliver %d loaves at Niall's door" % quantity
	return "On the road   •   %ds" % maxi(0,ceili((finish-minutes)/2))


func receipt(day: int, count: int, vehicles: int, own := 0) -> Dictionary:
	return {"day":day,"loaves":count,"ingredients":count*UNIT_COST-own*3,"own":own,
		"wages":staff*WAGE,"sales":count*PRICE,"vehicles":vehicles,"on_slate":terms}


func margin(order: Dictionary) -> int:
	return order.sales-order.ingredients-order.wages


func draw_accounts(g) -> void:
	var o = g.overlay
	var pad: bool = g.input_hint.begins_with("Stick")
	var action := "A" if pad else "E"
	var hide := "B" if pad else "Esc"
	var heading := "SHIFT IN PROGRESS" if quantity else "NEXT SHIFT"
	if not quantity and day_started==g._day():
		heading = "TOMORROW'S SHIFT"
	o.draw_rect(Rect2(40,128,880,96),PAPER)
	g._label(Vector2(58,155),heading,15,g.GOLD)
	if not staff:
		g._label(Vector2(58,191),"Hire your first baker at level 3 to supply wholesale orders.",18)
	else:
		var order := current if quantity else receipt(g._day(),ORDER[staff],drivers(),supplied(g))
		var route: String = ["Deliver by hand","Paddy drives","Paddy and Orla drive"][order.vehicles]
		g._label(Vector2(58,187),"%d loaves    •    %s" % [order.loaves,route],18)
		g._label(Vector2(58,211),"Paid up front" if quantity else "Needed up front",15,MINT)
		var outlay := "%d coins" % (order.ingredients+order.wages-outstanding(order))
		if order.get("own",0)>0:
			outlay+=" + %d flour"%order.own
		g._label(Vector2(201,211),outlay,15,g.IVORY)
		for i in 4:
			var x := 442+i*119
			g._label(Vector2(x,155),["Sales","Ingredients","Wages","Net coins"][i],15,MINT)
			g._label(Vector2(x,192),str([order.sales,-order.ingredients,-order.wages,margin(order)][i]),23,g.GOLD if i==3 else g.IVORY)
	g._label(Vector2(40,255),"LAST FIVE PAID SHIFTS",15,g.GOLD)
	g._label(Vector2(445,255),"Lifetime    •    %d loaves    •    %d net coins" % [delivered,profit],16,MINT)
	var columns := [57,145,263,356,482,561,700,795]
	for i in columns.size():
		g._label(Vector2(columns[i],286),["Day","Delivery","Loaves","Own flour","Sales","Ingredients","Wages","Net coins"][i],16,MINT)
	for n in history.size():
		var entry: Dictionary = history[n]
		var y := 318+n*34
		if n%2==0:
			o.draw_rect(Rect2(40,y-23,880,33),PAPER)
		var values := [entry.day+1,["By hand","1 van","2 vans"][entry.vehicles],entry.loaves,entry.get("own",0),entry.sales,-entry.ingredients,-entry.wages,margin(entry)]
		for i in columns.size():
			g._label(Vector2(columns[i],y),str(values[i]),17,g.GOLD if i==7 else g.IVORY)
	if history.is_empty():
		g._label(Vector2(57,345),"Your next paid shift will appear here.",18)
	var hint := "Wholesale orders only. You can start one shift per day."
	if awaiting_drop(g.minutes):
		hint = action+"   Pin Niall's shop and resume to deliver your crate"
	elif quantity:
		hint = "Resume play to keep the shift moving."
	if staff:
		var bill := current if quantity else receipt(g._day(),ORDER[staff],drivers(),supplied(g))
		if outstanding(bill) and not awaiting_drop(g.minutes):
			hint="Niall keeps %d for supplies. You collect %d coins."%[bill.ingredients,bill.sales-bill.ingredients]
	g._label(Vector2(40,505),hint,17,MINT)
	g._label(Vector2(741,505),hide+"   Back to bakery",16,g.GOLD)


func draw(g) -> void:
	var o = g.overlay
	o.draw_rect(Rect2(0,0,960,540),g.INK)
	var heading: String=SIGNS[sign_id-1].to_upper() if sign_id else "BAKERY"
	g._label(Vector2(39,68),heading+"    /    "+NAMES[level-1].to_upper(),18,g.GOLD)
	g._label(Vector2(722,68),"Level %d     •     %d coins" % [level,g.coins],18,MINT)
	for n in 5:
		o.draw_rect(Rect2(40+n*177,77,170,5),g.GOLD if n<level else Color("#385763"))
	g._label(Vector2(40,109),"%d per batch      •      %d / %d staff      •      %d / %d vans crewed" % [capacity(),staff,LIMIT[level-1],drivers(),FLEET[level-1]],18)
	g._label(Vector2(620,109),status(g.minutes),16,MINT)
	if accounts:
		draw_accounts(g)
		return
	var options := ["Fully upgraded" if level==5 else "Build   •   %d coins   •   %d wood" % [COST[level],g.works.logs(g,3)],
		"Hire staff" if staff>=LIMIT[level-1] else "Hire %s   •   %d coins" % [CREW[staff],HIRE[staff]],"Start wholesale shift"]
	if staff:
		options.append("Shift with your flour")
	for i in options.size():
		o.draw_rect(Rect2(40,132+42*i,361,38),Color("#39615e") if row==i else PAPER)
		g._label(Vector2(57,158+42*i),options[i],18,g.GOLD if row==i else g.IVORY)
	g._label(Vector2(40,321),"TODAY'S TEAM",15,g.GOLD)
	if not staff:
		g._label(Vector2(40,352),"You bake and deliver by hand.",17)
	for i in staff:
		g._label(Vector2(40,349+i*23),CREW[i],16)
		g._label(Vector2(209,349+i*23),ROLES[i],16,MINT)
	o.draw_rect(Rect2(422,137,498,315),PAPER)
	var title := ""
	var detail := ""
	match row:
		0:
			title = NAMES[mini(4,level)]
			detail = ["Kelly fits a second rack overnight. Bake two loaves in 10 seconds with two flour and two yeast. You'll still do the deliveries.",
				"Open the shop east of the cottage. Bake three at once, hire two bakers and take bulk orders. You still deliver the crates to Niall.",
				"Four loaves per batch. A fleet van comes with the depot. Hire Paddy to deliver wholesale orders while you explore.",
				"Five loaves per batch and room for five staff. Hire a third baker and a second driver for two simultaneous van routes.",
				"Run two delivery routes with three bakers and two drivers. Your personal bread round stays yours."][level-1]
		1:
			title = "Staff and wages"
			detail = "Upgrade to level 3 to hire staff. Wages cost three coins per person per shift. No wages are charged on days off."
			if staff<LIMIT[level-1]:
				title = CREW[staff]+"   /   "+ROLES[staff]
				detail = "The next shift can supply %d loaves. " % ORDER[staff+1]
				detail += "This driver takes over a van route." if ROLES[staff]=="Driver" else "Another pair of hands speeds up baking."
				detail += " Hiring is permanent. Each worker earns three coins per shift."
				if staff==1:
					detail+=" Colm teaches soda farls."
		2:
			title = "Wholesale   /   once a day"
			detail = "Hire a baker to unlock wholesale. Niall supplies the ingredients separately from your backpack."
			if staff>0:
				detail = "%d loaves in %ds. Niall supplies flour and yeast for %d coins. Wages cost %d. Pay %d now and receive %d on delivery. Profit is %d coins." % [ORDER[staff],seconds(),ORDER[staff]*UNIT_COST,staff*WAGE,costs(),ORDER[staff]*PRICE,ORDER[staff]*PRICE-costs()]
				detail += " Take the crate to Niall's door yourself." if not drivers() else " Drivers deliver in another 20s."
		3:
			var own := supplied(g)
			var bill := costs(own)
			title="Your flour   /   %d loaves"%ORDER[staff]
			detail="Use %d from your bag and %d from the cupboard. Each bag saves 3 coins. Niall supplies yeast and any missing flour."%[mini(own,g.flour_bags),maxi(0,own-g.flour_bags)]
			detail+=" Pay %d coins including wages. Receive %d on delivery. Net gain is %d coins before the cost of your stock."%[bill,ORDER[staff]*PRICE,ORDER[staff]*PRICE-bill]
	if row>=2 and staff and terms:
		var supplied_flour := supplied(g)
		title="Niall's ledger   /   %d loaves"%ORDER[staff]
		detail="Flour from bag %d, cupboard %d. "%[mini(supplied_flour,g.flour_bags),maxi(0,supplied_flour-g.flour_bags)] if row==3 else ""
		detail+="Pay %d in wages now. In %ds the crate is ready. Niall deducts %d for supplies and pays you %d on delivery. Net gain is %d coins."%[upfront(),seconds(),costs(supplied_flour)-upfront(),ORDER[staff]*PRICE-costs(supplied_flour)+upfront(),ORDER[staff]*PRICE-costs(supplied_flour)]
		detail+=" Your drivers deliver it." if drivers() else " Take it to Niall's door."
	if row>=2 and quantity>0:
		title="Wholesale   /   %d loaves"%quantity
		detail="This order used %d bags of your flour. You paid %d coins for supplies and %d in wages. Niall pays %d coins on delivery."%[current.get("own",0),current.ingredients,current.wages,current.sales]
		if outstanding(current):
			detail="You paid %d in wages and used %d bags of your flour. Niall keeps %d for supplies and pays you %d coins on delivery."%[current.wages,current.own,current.ingredients,current.sales-current.ingredients]
		detail+=" Your drivers take this one." if vans else " Take the finished crate to Niall's shop."
	g._label(Vector2(446,178),title,22,g.GOLD)
	g._paragraph(Vector2(446,217),detail,445,18)
	g._label(Vector2(446,391),"WHOLESALE TO DATE",14,g.GOLD)
	g._label(Vector2(446,424),"%d loaves    •    %d net coins" % [delivered,profit],18,MINT)
	var info := blocked(g) if message=="" else message
	if row==0 and info=="":
		info="Kelly's crew will finish the work when you sleep."
	var question := "Confirm purchase?"
	if row==3:
		question="Spend %d flour and %d coins?"%[supplied(g),upfront(supplied(g))]
	elif row==2 and terms:
		question="Pay %d in wages and settle supplies on delivery?"%upfront()
	if row==0 and g.works.logs(g,3)>g.wood:
		question="Use %d wood from the cupboard and pay?"%(g.works.logs(g,3)-g.wood)
	g.PauseBoard.fit(g,Vector2(40,483),question+"    E / A   Yes     •     Esc / B   Cancel" if confirm else info,874,17,g.GOLD if confirm else MINT)
	g._label(Vector2(40,518),"Up / Down   Choose     •     Left / Right   Accounts     •     E / A   Select     •     Esc / B   Back",16,g.IVORY)


func van_position(index: int, minutes: float) -> Vector2:
	var yard := Vector2(-198-60*index,248)
	if index>=vans or minutes<dispatch or minutes>=finish:
		return yard
	var junction := Vector2(yard.x,284)
	var stop := Vector2(225,284) if index==0 else Vector2(-912,284)
	# Retrace the route home, with a short stop to unload halfway through.
	var elapsed := minf(minutes-dispatch,finish-minutes)
	if elapsed<2:
		return yard.lerp(junction,elapsed/2)
	return junction.lerp(stop,clampf((elapsed-2)/16,0,1))


func on_shift(g) -> bool:
	return staff>0 and quantity>0 and g.minutes<dispatch


func shift_goal(g) -> Vector2:
	if on_shift(g) and helped!=day_started:
		return BENCH
	if quantity and not vans:
		return g.SHOP_DOOR
	return Vector2.INF


func shift_hint(g) -> String:
	if shift_goal(g)==BENCH:
		return "Help Moira   •   %ds"%ceili((dispatch-g.minutes)/2)
	return status(g.minutes)


func help_moira(g) -> void:
	if not on_shift(g) or helped==day_started:
		return
	helped=day_started
	lessons+=1
	var saved := minf(20,dispatch-g.minutes)
	dispatch-=saved
	finish-=saved
	g.sound.play("bell",0.5)
	g._show_notice("Dough folded   •   %.1f seconds saved"%(saved/2.0))


func fold(g) -> void:
	var action: String=["move_left","move_right","interact"][g.chapter.beat-1]
	if Input.is_action_just_pressed(action):
		g.sound.play("till",0.35,0.7+g.chapter.beat*0.1)
		g._advance_scene()


func dough_film(g,beat: Array) -> void:
	var o=g.overlay
	var n: int=g.chapter.beat
	var t: float=g.chapter.elapsed
	var amount := smoothstep(0,0.32,t)
	for row_index in 12:
		var y := 49*row_index
		o.draw_rect(Rect2(0,y,960,49),Color("#603336"))
		o.draw_rect(Rect2(0,y,960,46),Color("#aa6441"))
		o.draw_rect(Rect2(0,y,960,3),Color("#d78b54"))
		for i in 12:
			o.draw_rect(Rect2((row_index*184+i*197)%960,y+6+i*3,84,2),Color("#77342c55"))
	o.draw_set_transform(Vector2(478,29),-0.045)
	for pair in [[Rect2(-212,-9,424,18),"#59303a"],[Rect2(-207,-6,414,10),"#e18d4d"],[Rect2(-149,-24,298,48),"#522c31"],[Rect2(-144,-20,288,39),"#b66134"],[Rect2(-144,-19,288,29),"#f3b35e"],[Rect2(-144,-12,288,6),"#ffe18a"]]:
		o.draw_rect(pair[0],Color(pair[1]))
	o.draw_set_transform(Vector2.ZERO)
	for i in 260:
		var speck := Vector2(480,172)+Vector2(cos(i*3.1)*352,sin(i*3.1)*143)*(0.5+0.5*absf(sin(i)))
		o.draw_rect(Rect2(speck,Vector2(4,4)),Color("#ffefd7aa"))
	var left := 0.0 if n<2 else amount if n==2 else 1.0
	var right := 0.0 if n<3 else amount if n==3 else 1.0
	var press := sin(amount*PI) if n==4 else 0.0
	var radius := 228-48*(left+right)+press*32
	var centre := 480+48*(left-right)
	for layer in 4:
		var tint := Color(["#643236","#ca8544","#ffd086","#ffebbc"][layer])
		for j in range(-23+layer,24-layer):
			var length := roundi((radius-layer*6)*sqrt(1.0-pow(j/24.0,2))/4)*4
			o.draw_rect(Rect2(centre-length,177+j*4-layer*4,length*2,4),tint)
	for side in [-1,1]:
		var part := left if side<0 else right
		if part>0:
			for j in range(-15,16):
				var x: float=centre+side*((radius-28)*(1.0-part)+part*(9+j*j*0.28))
				var at := Vector2(roundi(x/4)*4,160+j*4)
				o.draw_rect(Rect2(at,Vector2(9,4)),Color("#e7ad6f"))
				o.draw_rect(Rect2(at+Vector2(10*side,0),Vector2(8,4)),Color("#fff9dd"))
	if n in [1,2,3]:
		var button: String=["Left","Right","A" if g.input_hint.begins_with("Stick") else "E"][n-1]
		var x: int=[156,752,454][n-1]
		var y := (289 if n==3 else 137)+roundi(5*sin(g.time*4))
		o.draw_rect(Rect2(x,y,94,49),g.INK)
		o.draw_rect(Rect2(x,y,94,49),g.GOLD,false,3)
		o.draw_string(ThemeDB.fallback_font,Vector2(x,y+33),button,HORIZONTAL_ALIGNMENT_CENTER,94,23,g.GOLD)
	var line: String=beat[1]
	if n==4 and lessons:
		line=["That's the two of us in time now. You'd think we'd been at this for years.",
			"Your grandad used to whistle to keep time. Always the same tune. Always the wrong notes.",
			"That's how I knew the ferry was in, even in the fog. I could hear him murdering Danny Boy."][lessons%3]
	g._draw_story(beat[0],line)


func plaque(g,o,at: Vector2,id: int,large: bool,tilt := 0.0) -> void:
	o.draw_set_transform(at,tilt,Vector2.ONE*(4 if large else 1))
	var width := 37 if large else 10
	o.draw_rect(Rect2(-width-1,-11,width*2+2,24),Color("#422530"))
	o.draw_rect(Rect2(-width,-10,width*2,21),Color("#edac52"))
	o.draw_rect(Rect2(1-width,-9,width*2-2,19),Color("#20515a") if id==1 else Color("#773241"))
	var left := -width+4
	g._sprite_pixels(o,Vector2(left,-5),g.Family.PRINTS[id-1],{"#":g.IVORY},false)
	for side in [-1,1]:
		o.draw_rect(Rect2(side*(width-3),-8,1,1),g.IVORY)
	o.draw_set_transform(Vector2.ZERO)
	if large:
		o.draw_string(ThemeDB.fallback_font,at+Vector2(-77,10),SIGNS[id-1],HORIZONTAL_ALIGNMENT_CENTER,204,26,g.IVORY)


func opening_film(g,beat: Array) -> void:
	var o=g.overlay
	var n: int=g.chapter.beat
	var t: float=g.chapter.elapsed
	o.draw_rect(Rect2(0,0,960,540),Color("#7fa056"))
	o.draw_texture_rect_region(g.mournes.ART,Rect2(-80,-628,1120,1100),Rect2(1029,500,502,486))
	o.draw_rect(Rect2(0,0,960,380),Color("#42192a50"))
	g.Family.actor(g,o,1,Vector2(103,354),9,Vector2.RIGHT)
	g.Family.actor(g,o,2,Vector2(849,354),9,Vector2.LEFT)
	if n<2:
		for i in [1,2]:
			var y := 154 if n==0 or i!=choice else 141+roundi(sin(g.time*4)*4)
			var x := 310 if i==1 else 650
			if n==1 and i==choice:
				o.draw_rect(Rect2(x-162,y-54,324,113),g.GOLD,false,5)
			plaque(g,o,Vector2(x,y),i,true)
	else:
		var y := 106+roundi(48*exp(-5*t)) if n==2 else 106
		for side in [-1,1]:
			o.draw_line(Vector2(480,22),Vector2(480+side*123,y-35),Color("#502b28"),9)
			o.draw_line(Vector2(480,22),Vector2(480+side*123,y-35),Color("#e7ab5e"),4)
		o.draw_circle(Vector2(480,22),9,g.GOLD)
		plaque(g,o,Vector2(480,y),choice,true)
		g.Family.bag(g,o,Vector2(480,277),5,0)
		for i in 15:
			var at := Vector2(561+39*(i%3),324-12*floori(i/3.0))
			if n==2:
				at.y-=roundi(400*maxf(0,1.0+i*0.06-t))
				if at.y<230:
					continue
			o.draw_rect(Rect2(at,Vector2(37,13)),Color("#693127"))
			o.draw_rect(Rect2(at+Vector2(2,1),Vector2(33,9)),g.GOLD)
			o.draw_rect(Rect2(at+Vector2(7,1),Vector2(6,9)),g.IVORY)
	g._draw_story(beat[0],beat[1])
	if n==1:
		o.draw_rect(Rect2(42,477,880,38),Color("#142832"))
		g._label(Vector2(48,502),"Left / Right    Choose a name       "+("A" if g.input_hint.begins_with("Stick") else "E")+"    Hang this sign",18,g.GOLD)


func ledger(g) -> void:
	if terms or delivered<12:
		return
	g.draw_rect(Rect2(BOOK-Vector2(9,10),Vector2(18,12)),Color("#522f31"))
	g.draw_rect(Rect2(BOOK-Vector2(9,12),Vector2(18,6)),Color("#b36a38"))
	g.draw_rect(Rect2(BOOK-Vector2(7,14),Vector2(14,8)),g.IVORY)
	g.draw_rect(Rect2(BOOK-Vector2(7,15),Vector2(14,7)),Color("#ae2845"))
	g.draw_rect(Rect2(BOOK-Vector2(5,15),Vector2(1,7)),g.GOLD)
	g.draw_circle(BOOK-Vector2(0,23+sin(g.time*4)*2),2.5,g.GOLD)


func ledger_film(g,beat: Array) -> void:
	var o=g.overlay
	var ink:=Color("#523335")
	o.draw_rect(Rect2(0,0,960,540),Color("#301e2a"))
	for i in 12:
		o.draw_rect(Rect2(0,31*i,960,29),Color("#764634") if i%2 else Color("#814b34"))
	o.draw_rect(Rect2(95,18,770,329),Color("#88223c"))
	for side in 2:
		var x:=111+side*374
		o.draw_rect(Rect2(x,29,365,307),Color("#f6dfaa"))
		for j in 6:
			o.draw_rect(Rect2(x+19,96+37*j,327,1),Color("#cfa785"))
		g._label(Vector2(x+24,73),["WEST PIER   /   1958","BAKERY   /   TODAY"][side],21,ink)
		var lines: Array=["Flour and yeast","Paid on delivery","One packet of sweets","For the wee lad","No charge"] if not side else [SIGNS[sign_id-1] if sign_id else "Village bakery","%d loaves delivered"%delivered,"Wages paid first","Supplies off the bill","Good for it"]
		for j in (5 if side==0 else mini(5,2+g.chapter.beat)):
			g._label(Vector2(x+24,126+37*j),lines[j],19,ink)
	if g.chapter.beat>=3:
		o.draw_rect(Rect2(592,284,169,41),Color("#aa3646"),false,3)
		g._label(Vector2(610,312),"APPROVED",22,Color("#aa3646"))
	g._draw_story(beat[0],beat[1])


func draw_shop(g) -> void:
	if level<3 or not g._visible_area().intersects(Rect2(-950,85,1210,270)):
		return
	g._draw_path(Rect2(-134,234,24,39))
	g.draw_texture_rect_region(g.mournes.ART,Rect2(-158,111,135,133),Rect2(1029,500,502,486))
	if sign_id:
		plaque(g,g,Vector2(-114,176),sign_id,false,sin(g.time*2)*0.035)
	else:
		g.draw_circle(Vector2(-119,181+sin(g.time*3)*2),5,g.GOLD)
	if quantity>0 and g.minutes<dispatch:
		for i in 3:
			var at := Vector2(-44+sin(g.time+i)*4,119-fposmod(g.time*11+9*i,27))
			g.draw_circle(at,3,Color("#eee9db90"))
	if on_shift(g):
		g._draw_avatar(BENCH,Vector2.DOWN,0,g,2,true)
		g.draw_rect(Rect2(BENCH+Vector2(-3,-11),Vector2(6,9)),g.IVORY)
		g.draw_rect(Rect2(BENCH+Vector2(-7,-23),Vector2(14,3)),g.IVORY)
		g.draw_rect(Rect2(BENCH+Vector2(-5,-26),Vector2(10,4)),g.IVORY)
		if helped!=day_started:
			g.draw_circle(BENCH+Vector2(0,-34+sin(g.time*4)*2),3,g.GOLD)
		if staff>=2 and not griddle.open(g):
			g._draw_avatar(Vector2(-47+roundi(5*sin(g.time*2)),255),Vector2.LEFT,g.time*25,g,3,true)
		if staff>=4:
			g._draw_avatar(Vector2(-147+roundi(4*sin(g.time*2)),250),Vector2.RIGHT,g.time*25,g,5,true)
	griddle.draw(g)
	for i in FLEET[level-1]:
		var place := van_position(i,g.minutes)
		g.draw_texture_rect_region(g.MOTORS,Rect2(place.round()-Vector2(26,31),Vector2(52,38)),Rect2(1080,142,408,297),Color.WHITE if i==0 else Color("#abb8ff"))
