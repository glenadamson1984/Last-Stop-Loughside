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


func save() -> Dictionary:
	return {"level":level,"staff":staff,"day_started":day_started,"quantity":quantity,
		"finish":finish,"dispatch":dispatch,"vans":vans,"profit":profit,"delivered":delivered}


func restore(state: Dictionary) -> void:
	level = clampi(state.get("level",1),1,5)
	staff = clampi(state.get("staff",0),0,LIMIT[level-1])
	day_started = state.get("day_started",-1)
	quantity = state.get("quantity",0)
	finish = state.get("finish",0.0)
	dispatch = state.get("dispatch",0.0)
	vans = state.get("vans",0)
	profit = state.get("profit",0)
	delivered = state.get("delivered",0)
	reset_menu()


func reset_menu() -> void:
	row = 0
	confirm = false
	message = ""


func capacity() -> int:
	return BATCH[level-1]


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
			if level == 5:
				return "Your bakery is fully upgraded."
			if g.coins < COST[level]:
				return "Save another %d coins." % (COST[level]-g.coins)
			if level == 2 and (WALL.grow(6).has_point(g.player) or (g.van_owned and WALL.grow(6).has_point(g.van))):
				return "Move yourself and your van off the new bakery site."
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
			g.coins -= COST[level]
			level += 1
			message = "Opened the "+NAMES[level-1]+"."
		1:
			g.coins -= HIRE[staff]
			message = CREW[staff]+" joined the team."
			staff += 1
		2:
			g.coins -= costs()
			day_started = g._day()
			quantity = ORDER[staff]
			vans = drivers()
			dispatch = g.minutes + seconds()*2
			finish = dispatch + (0 if vans==0 else 40)
			message = "Shift started. Resume play to run the ovens."
	g.sound.play("till",0.6)


func settle(g) -> void:
	if quantity == 0 or g.minutes < finish:
		return
	var pay := quantity*PRICE
	delivered += quantity
	profit += pay-costs()
	quantity = 0
	vans = 0
	g.coins += pay
	g.sound.play("till",0.6)
	g._show_notice("Wholesale delivery   •   +%d coins" % pay)


func tick(g) -> void:
	if quantity>0 and vans>0 and g.minutes>=finish:
		settle(g)


func handle(g) -> void:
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


func draw(g) -> void:
	var o = g.overlay
	o.draw_rect(Rect2(0,0,960,540),g.INK)
	g._label(Vector2(39,46),"BAKERY    /    "+NAMES[level-1].to_upper(),23,g.GOLD)
	g._label(Vector2(722,46),"Level %d     •     %d coins" % [level,g.coins],18,MINT)
	for n in 5:
		o.draw_rect(Rect2(40+n*177,67,170,5),g.GOLD if n<level else Color("#385763"))
	g._label(Vector2(40,109),"%d per batch      •      %d / %d staff      •      %d / %d vans crewed" % [capacity(),staff,LIMIT[level-1],drivers(),FLEET[level-1]],18)
	g._label(Vector2(620,109),status(g.minutes),16,MINT)
	var options := ["Fully upgraded" if level==5 else "Upgrade   •   %d coins" % COST[level],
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
			detail = ["Bake up to two loaves per visit. Each loaf still uses one flour and one yeast. Sell your bread or deliver it yourself.",
				"Open the shop west of the cottage. Bake three at once, hire two bakers and take bulk orders. You still deliver the crates to Niall.",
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
	g._label(Vector2(40,483),"Confirm purchase?    E / A   Yes     •     Esc / B   Cancel" if confirm else info,17,g.GOLD if confirm else MINT)
	g._label(Vector2(40,518),"Up / Down   Choose     •     E / A   Select     •     Esc / B   Back",16,g.IVORY)


func draw_shop(g) -> void:
	if level<3 or not g._visible_area().intersects(Rect2(-340,85,565,270)):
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
		var place := Vector2(-198-60*i,248)
		if i<vans and g.minutes>=dispatch:
			var t := clampf((g.minutes-dispatch)/40.0,0,1)
			var stop := Vector2(225,284) if i==0 else Vector2(-912,284)
			place = Vector2(place.x,284).lerp(stop,sin(t*PI))
		g.draw_texture_rect_region(g.MOTORS,Rect2(place.round()-Vector2(26,31),Vector2(52,38)),Rect2(1080,142,408,297),Color.WHITE if i==0 else Color("#abb8ff"))
