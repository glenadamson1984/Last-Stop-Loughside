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
	return {"level":level,"staff":staff,"day_started":day_started,"quantity":quantity,
		"stamp":stamp,"stamp_day":stamp_day,"hamper_year":hamper_year,
		"finish":finish,"dispatch":dispatch,"vans":vans,"profit":profit,"delivered":delivered,
		"current":current.duplicate(),"history":history.duplicate(true)}


func restore(state: Dictionary) -> void:
	level = clampi(state.get("level",1),1,5)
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
	return 2 if stamp and stamp_day!=day else 0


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


func costs() -> int:
	return ORDER[staff]*UNIT_COST + staff*WAGE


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
		2:
			if staff == 0:
				return "Hire your first baker at level 3."
			if day_started == g._day():
				return "Today's wholesale order has already been filled."
			if g.coins < costs():
				return "Save another %d coins for ingredients and wages." % (costs()-g.coins)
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
		2:
			g.coins -= costs()
			day_started = g._day()
			quantity = ORDER[staff]
			vans = drivers()
			current = receipt(day_started,quantity,vans)
			dispatch = g.minutes + seconds()*2
			finish = dispatch + (0 if vans==0 else 40)
			message = "Shift started. Resume play to run the ovens."
	if row!=0:
		g.sound.play("till",0.6)


func settle(g) -> void:
	if quantity == 0 or g.minutes < finish:
		return
	var pay: int = current.sales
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
			row = wrapi(row+(-1 if Input.is_action_just_pressed("move_up") else 1),0,3)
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


func receipt(day: int, count: int, vehicles: int) -> Dictionary:
	return {"day":day,"loaves":count,"ingredients":count*UNIT_COST,
		"wages":staff*WAGE,"sales":count*PRICE,"vehicles":vehicles}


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
		var order := current if quantity else receipt(g._day(),ORDER[staff],drivers())
		var route: String = ["Deliver by hand","Paddy drives","Paddy and Orla drive"][order.vehicles]
		g._label(Vector2(58,187),"%d loaves    •    %s" % [order.loaves,route],18)
		g._label(Vector2(58,211),"Paid up front" if quantity else "Needed up front",15,MINT)
		g._label(Vector2(201,211),"%d coins" % (order.ingredients+order.wages),15,g.IVORY)
		for i in 4:
			var x := 442+i*119
			g._label(Vector2(x,155),["Sales","Ingredients","Wages","Profit"][i],15,MINT)
			g._label(Vector2(x,192),str([order.sales,-order.ingredients,-order.wages,margin(order)][i]),23,g.GOLD if i==3 else g.IVORY)
	g._label(Vector2(40,255),"LAST FIVE PAID SHIFTS",15,g.GOLD)
	g._label(Vector2(445,255),"Lifetime    •    %d loaves    •    %d coins profit" % [delivered,profit],16,MINT)
	var columns := [57,189,356,463,570,718,831]
	for i in columns.size():
		g._label(Vector2(columns[i],286),["Day","Delivery","Loaves","Sales","Ingredients","Wages","Profit"][i],16,MINT)
	for n in history.size():
		var entry: Dictionary = history[n]
		var y := 318+n*34
		if n%2==0:
			o.draw_rect(Rect2(40,y-23,880,33),PAPER)
		var values := [entry.day+1,["By hand","1 van","2 vans"][entry.vehicles],entry.loaves,entry.sales,-entry.ingredients,-entry.wages,margin(entry)]
		for i in columns.size():
			g._label(Vector2(columns[i],y),str(values[i]),17,g.GOLD if i==6 else g.IVORY)
	if history.is_empty():
		g._label(Vector2(57,345),"Your next paid shift will appear here.",18)
	var hint := "Wholesale orders only. You can start one shift per day."
	if awaiting_drop(g.minutes):
		hint = action+"   Pin Niall's shop and resume to deliver your crate"
	elif quantity:
		hint = "Resume play to keep the shift moving."
	g._label(Vector2(40,505),hint,17,MINT)
	g._label(Vector2(741,505),hide+"   Back to bakery",16,g.GOLD)


func draw(g) -> void:
	var o = g.overlay
	o.draw_rect(Rect2(0,0,960,540),g.INK)
	g._label(Vector2(39,68),"BAKERY    /    "+NAMES[level-1].to_upper(),18,g.GOLD)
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
	for i in 3:
		o.draw_rect(Rect2(40,137+51*i,361,45),Color("#39615e") if row==i else PAPER)
		g._label(Vector2(57,166+51*i),options[i],19,g.GOLD if row==i else g.IVORY)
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
		2:
			title = "Wholesale   /   once a day"
			detail = "Hire a baker to unlock wholesale. Niall supplies the ingredients separately from your backpack."
			if staff>0:
				detail = "%d loaves in %ds. Niall supplies flour and yeast for %d coins. Wages cost %d. Pay %d now and receive %d on delivery. Profit is %d coins." % [ORDER[staff],seconds(),ORDER[staff]*UNIT_COST,staff*WAGE,costs(),ORDER[staff]*PRICE,ORDER[staff]*PRICE-costs()]
				detail += " Take the crate to Niall's door yourself." if not drivers() else " Drivers deliver in another 20s."
	g._label(Vector2(446,178),title,22,g.GOLD)
	g._paragraph(Vector2(446,217),detail,445,18)
	g._label(Vector2(446,391),"WHOLESALE TO DATE",14,g.GOLD)
	g._label(Vector2(446,424),"%d loaves    •    %d coins profit" % [delivered,profit],18,MINT)
	var info := blocked(g) if message=="" else message
	if row==0 and info=="":
		info="Kelly's crew will finish the work when you sleep."
	var question := "Confirm purchase?"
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


func draw_shop(g) -> void:
	if level<3 or not g._visible_area().intersects(Rect2(-950,85,1210,270)):
		return
	g._draw_path(Rect2(-134,234,24,39))
	g.draw_texture_rect_region(g.mournes.ART,Rect2(-158,111,135,133),Rect2(1029,500,502,486))
	if quantity>0 and g.minutes<dispatch:
		for i in 3:
			var at := Vector2(-44+sin(g.time+i)*4,119-fposmod(g.time*11+9*i,27))
			g.draw_circle(at,3,Color("#eee9db90"))
	for i in staff:
		if ROLES[i] == "Baker" and quantity>0 and g.minutes<dispatch:
			var x := -136+i*19+sin(g.time*1.6+i)*7
			g._draw_avatar(Vector2(x,258).round(),Vector2.RIGHT,g.time*25,g,2+i)
	for i in FLEET[level-1]:
		var place := van_position(i,g.minutes)
		g.draw_texture_rect_region(g.MOTORS,Rect2(place.round()-Vector2(26,31),Vector2(52,38)),Rect2(1080,142,408,297),Color.WHITE if i==0 else Color("#abb8ff"))
