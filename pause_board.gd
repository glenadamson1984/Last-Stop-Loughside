extends RefCounted

const MINT := Color("#a3e2cb")
const PANEL := Color("#203d45")
const SELECTED := Color("#386060")
const ROWS := ["Resume","Save game","Save and return to slots","Music","Water and effects","Quit game…"]
const TABS := ["Game","Map","Quests","Friends","Bakery","Calendar"]
const CONTROLS := [
	["Walk, steer or drive","Left stick","WASD"],
	["Interact or confirm","A","E / Space"],
	["Chat or birthday wishes","Y","C"],
	["Backpack or back","B","B / Esc"],
	["Ferry log","X","J"],
	["Skip a scene","Y","X"],
	["Ferry chart","View","M"],
	["Brake the ferry","Hold LB","Hold Shift"],
	["Ride or stow bike","RB","R"],
	["Wait at bed for clue","Y","T"],
	["Pause or resume","Menu","Esc"]
]


static func fit(g, at: Vector2, value: String, width: int, size: int, colour: Color) -> void:
	var font := ThemeDB.fallback_font
	while size>13 and font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>width:
		size -= 1
	g.overlay.draw_string(font,at,value,HORIZONTAL_ALIGNMENT_LEFT,width,size,colour)


static func tab_rect(i: int) -> Rect2:
	return Rect2(80+134*i,4,129,38)


static func quit_rect(row: int) -> Rect2:
	return Rect2(270,202+row*44,420,40)


static func quit_prompt(g) -> void:
	var panel := Rect2(244,120,472,300)
	g.overlay.draw_rect(Rect2(0,0,960,540),Color("#08151dbb"))
	g.overlay.draw_rect(panel,g.INK)
	g.overlay.draw_rect(panel,g.GOLD,false,2)
	g._label(Vector2(282,160),"Leave Loughside?",25,g.GOLD)
	g._label(Vector2(282,186),"Slot %d   •   %s"%[g.active_slot+1,g.player_name],17,MINT)
	var choices := ["Return to game","Save and quit","Quit without saving"]
	for row in 3:
		var box := quit_rect(row)
		g.overlay.draw_rect(box,SELECTED if row==g.quit_row else PANEL)
		g._label(box.position+Vector2(12,27),choices[row],19,g.GOLD if row==g.quit_row else g.IVORY)
	var hint := "Unsaved progress will be lost." if g.quit_row==2 else "Save to keep your progress in this slot."
	fit(g,Vector2(280,362),hint if g.quit_warning=="" else g.quit_warning,404,17,g.GOLD)
	g._label(Vector2(280,396),"Up / Down    •    E / A   Select    •    Esc / B   Back",16,MINT)


static func active(g) -> int:
	return 3 if g.book.page=="Postcards" else maxi(0,TABS.find(g.book.page))


static func tabs(g) -> void:
	var pad: bool = g.input_hint.begins_with("Stick")
	g.overlay.draw_rect(Rect2(0,0,960,45),g.INK)
	g._label(Vector2(32,30),"LB" if pad else "Q",17,MINT)
	g._label(Vector2(904,30),"RB" if pad else "R",17,MINT)
	for i in TABS.size():
		var box := tab_rect(i)
		var selected := active(g)==i
		g.overlay.draw_rect(box,SELECTED if selected else PANEL)
		if selected:
			g.overlay.draw_rect(Rect2(box.position.x,39,box.size.x,3),g.GOLD)
		g.overlay.draw_string(ThemeDB.fallback_font,box.position+Vector2(0,25),TABS[i],HORIZONTAL_ALIGNMENT_CENTER,box.size.x,18,g.GOLD if selected else g.IVORY)


static func draw(g) -> void:
	var pad: bool = g.input_hint.begins_with("Stick")
	var o = g.overlay
	o.draw_rect(Rect2(0,0,960,540),Color("#0c1b22dd"))
	o.draw_rect(Rect2(46,27,868,486),g.INK)
	o.draw_rect(Rect2(46,27,868,486),g.GOLD,false,2)
	g._label(Vector2(78,75),"PAUSED    /    SLOT %d" % (g.active_slot+1),22,g.GOLD)
	var days: int = g._day()
	var clock: int = floori(g.minutes)%1440
	g._label(Vector2(491,74),"%s    •    %s %d, %d    •    %02d:%02d" % [g.RoundBook.DAYS[days%7],g.SEASONS[g._season()],days%28+1,1992+floori(days/112.0),floori(clock/60.0),clock%60],17,MINT)
	o.draw_line(Vector2(76,93),Vector2(884,93),Color("#39565c"),1)
	for i in ROWS.size():
		var y := 128+i*34
		if i==g.menu_row:
			o.draw_rect(Rect2(76,y-23,368,34),SELECTED)
			o.draw_rect(Rect2(76,y-23,4,34),g.GOLD)
		g._label(Vector2(93,y),ROWS[i],19,g.GOLD if i==g.menu_row else g.IVORY)
		if i in [3,4]:
			var amount: int = g.sound.music if i==3 else g.sound.effects
			g._label(Vector2(320,y),"‹   %d%%   ›" % (amount*20),18,MINT)
	o.draw_rect(Rect2(76,316,368,129),PANEL)
	g._label(Vector2(94,347),"QUICK TOOLS",15,g.GOLD)
	g._label(Vector2(94,382),"↑   Watering can       ↓   Axe",17)
	g._label(Vector2(94,419),"←  Fishing rod            →  Barrow",17)
	o.draw_rect(Rect2(471,105,411,114),PANEL)
	o.draw_set_transform(Vector2(522,193),0,Vector2(3,3))
	g._draw_avatar(Vector2.ZERO,Vector2.DOWN,0,o)
	o.draw_set_transform(Vector2.ZERO)
	fit(g,Vector2(579,153),g.player_name,282,24,g.IVORY)
	g._label(Vector2(579,188),"%d coins     •     %d / 20 in bag" % [g.coins,g._used()],17,MINT)
	var heading := "ACTIVE QUEST"
	var objective: String = g.book.current(g)
	var description := "Explore the lough at your own pace."
	if g.pin>0:
		heading = "PINNED LANDMARK"
		objective = g._destinations()[g.pin][0]
		description = "Choose Follow story on the map to return to the ferry log."
	elif objective=="":
		objective = "Free afternoon" if clock>=720 and clock<1080 else "A little time off"
	else:
		for entry in g.book.quests(g):
			if entry[0]==objective:
				description = entry[1]
				break
	g._label(Vector2(477,255),heading,15,g.GOLD)
	fit(g,Vector2(477,289),objective,396,23,g.IVORY)
	g._paragraph(Vector2(477,320),description,395,17)
	o.draw_line(Vector2(477,371),Vector2(881,371),Color("#39565c"))
	if g.works.pending>=0:
		g._label(Vector2(477,400),"KELLY'S CREW    /    BOOKED",15,g.GOLD)
		var job: int = g.works.pending
		var phase: int = mini(g.works.tier(g,job),g.works.LIMITS[job]-1)
		fit(g,Vector2(477,431),g.works.STAGES[job][phase]+"    •    Ready after sleep",396,18,g.IVORY)
	else:
		g._label(Vector2(477,400),"BAKERY    /    LEVEL %d" % g.bakery.level,15,g.GOLD)
		fit(g,Vector2(477,431),g.bakery.status(g.minutes) if g.bakery.quantity else "%d loaves in bag    •    %d staff" % [g.loaves,g.bakery.staff],396,18,g.IVORY)
	var guide := "D-pad   Choose     •     A   Select     •     B   Resume" if pad else "Arrows   Choose     •     E   Select     •     Esc   Resume"
	g._label(Vector2(78,486),g.menu_message if g.menu_message else guide,16,g.GOLD if g.menu_message else MINT)
	g._label(Vector2(730,486),"Y   Controls" if pad else "F1   Controls",17,g.GOLD)


static func controls(g) -> void:
	var pad: bool = g.input_hint.begins_with("Stick")
	var o = g.overlay
	o.draw_rect(Rect2(0,0,960,540),g.INK)
	g._label(Vector2(47,51),"CONTROLS    /    "+("GAMEPAD" if pad else "KEYBOARD"),22,g.GOLD)
	for i in CONTROLS.size():
		var y := 96+i*37
		if i%2==0:
			o.draw_rect(Rect2(45,y-24,438,37),PANEL)
		g._label(Vector2(61,y),CONTROLS[i][0],18)
		g._label(Vector2(308,y),CONTROLS[i][1 if pad else 2],18,MINT)
	g._label(Vector2(528,98),"QUICK TOOLS",16,g.GOLD)
	for i in 4:
		var y := 147+i*52
		g._label(Vector2(532,y),g.Kit.KEYS[i],22,g.GOLD)
		g.Kit.icon(o,i,Rect2(568,y-30,44,44))
		g._label(Vector2(635,y),g.Kit.TOOLS[i],18)
	g._paragraph(Vector2(528,351),"Tap a direction on the D-pad to equip a tool. Press A to use it. Tap the direction again to put it away." if pad else "Tap an arrow to equip a tool. Press E to use it. Tap the arrow again to put it away.",367,17)
	g._paragraph(Vector2(528,437),"On the map, zoom with D-pad left / right and pan with the right stick." if pad else "On the map, zoom with the wheel and drag to pan.",366,17)
	g._label(Vector2(47,512),"B   Back to pause" if pad else "Esc   Back to pause",17,g.GOLD)
