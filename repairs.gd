extends RefCounted

const TITLE := "Grandad's legacy"
const BRIDGE := Vector2(-560,662)
const STREAM := Rect2(-585,428,50,373)
const PROJECTS := ["Grandad's cottage","Island ferry","Mill Burn bridge","Bakery"]
const LIMITS := [3,2,1,4]
const PRICES := [[18,40,80],[25,70],[45]]
const LOGS := [[2,4,6],[2,4],[5],[0,2,4,6]]
const STAGES := [
	["Patch the roof","Fit double glazing","Insulate the loft"],
	["Replace loose planks","Overhaul the engine"],
	["Rebuild the span"],
	["Double oven","Village bakery","Delivery depot","Loughside Bakehouse"]]
const DETAILS := [
	["Seal the loose slates. Each log lasts 30 seconds longer. Cupboard grows to 40 spaces.","Replace the boarded window. Add 30 seconds per log and 20 more cupboard spaces.","Insulate the loft. Double the original burn time and expand the cupboard to 80 spaces."],
	["Improve braking and unlock The Fog Line buoy route.","Refit the engine for faster crossings between the islands."],
	["Reopen the track to Grandad's timber cache. Kate will plough four wheat beds on the west bank."],
	["Make two loaves at a time.","Build west of the pier. Hire two bakers.","Add a delivery depot and a van.","Make room for five staff and a second van."]]
var house := 0
var light := 0
var paper := 1
var seasons := 0
var ferry := 0
var bridge := 0
var pending := -1
var collected := false
var opened := false
var row := 0
var confirm := false
var message := ""


func save() -> Dictionary:
	return {"house":house,"light":light,"paper":paper,"seasons":seasons,"ferry":ferry,"bridge":bridge,"pending":pending,"collected":collected}


func restore(state: Dictionary) -> void:
	house=clampi(state.get("house",0),0,3)
	light=clampi(state.get("light",0),0,2) if house>=2 else 0
	paper=clampi(state.get("paper",1),1,2)
	seasons=clampi(state.get("seasons",0),0,15) if house else 0
	ferry=clampi(state.get("ferry",0),0,2)
	bridge=clampi(state.get("bridge",0),0,1)
	pending=clampi(state.get("pending",-1),-1,3)
	collected=state.get("collected",false)
	opened=false
	confirm=false
	message=""


func tier(g, i: int) -> int:
	return [house,ferry,bridge,g.bakery.level-1][i]


func cost(g, i: int) -> int:
	var n := tier(g,i)
	if n>=LIMITS[i]:
		return 0
	return g.bakery.COST[n+1] if i==3 else PRICES[i][n]


func logs(g, i: int) -> int:
	var n := tier(g,i)
	if n>=LIMITS[i]:
		return 0
	return maxi(0,LOGS[i][n]-int(g.book.close_to("Hugh")))


func timber(g) -> int:
	return g.wood+g.cupboard.stock.get("wood",0)


func needed(g, i: int) -> String:
	var missing := PackedStringArray()
	var coins := maxi(0,cost(g,i)-g.coins)
	var wood := maxi(0,logs(g,i)-timber(g))
	if coins>0:
		missing.append("%d coin%s"%[coins,"" if coins==1 else "s"])
	if wood>0:
		missing.append("%d wood"%wood)
	return " and ".join(missing)


func complete() -> bool:
	return house==3 and ferry==2 and bridge==1 and collected


func next_job(g) -> int:
	var best := -1
	for i in 3:
		if tier(g,i)<LIMITS[i] and (best==-1 or cost(g,i)<cost(g,best)):
			best=i
	return best


func target(g) -> Vector2:
	if pending>=0:
		return g.COTTAGE_DOOR
	if bridge and not collected:
		return CACHE
	return g.Civic.MERCHANT


func objective(g) -> String:
	if complete():
		return "Cottage, ferry and bridge restored."
	if pending>=0:
		return "Sleep at home to finish work on "+PROJECTS[pending]+"."
	if bridge and not collected:
		return "Open Grandad's chest across Mill Burn."
	var job := next_job(g)
	return "Kelly's yard, Eastshore • "+STAGES[job][tier(g,job)]


func quest(g) -> Array:
	var hint := "%d of 6 repairs finished. " % (house+ferry+bridge)
	if complete():
		hint+="Grandad's oak is yours. The ferry runs faster and the cottage holds its heat."
	elif pending>=0:
		hint+="Kelly's crew is booked. You've already paid for the work."
	elif bridge and not collected:
		hint+="Cross the bridge west of the cottage. Leave room in your bag for four logs."
	else:
		var job := next_job(g)
		hint+="Next suggestion costs %d coins and %d wood. You have %d coins and %d wood including the cupboard." % [cost(g,job),logs(g,job),g.coins,timber(g)]
	return [TITLE,objective(g),complete(),hint]


func blocked(g, i: int) -> String:
	if pending>=0:
		return "Crew booked for "+PROJECTS[pending]+". Sleep at home to finish."
	if tier(g,i)>=LIMITS[i]:
		return "All work complete."
	if g.legacy.pending():
		return "Read Grandad's note in the cottage first."
	if i==3:
		if g.bakery.quantity>0:
			return "Finish the wholesale shift first."
		if g.bakery.level==2 and (g.bakery.WALL.grow(6).has_point(g.player) or (g.van_owned and g.bakery.WALL.grow(6).has_point(g.van))):
			return "Clear the new site beside the west road."
	var shortfall := needed(g,i)
	if shortfall!="":
		return "Still needed    •    "+shortfall
	return ""


func book(g, i: int) -> bool:
	if blocked(g,i)!="":
		return false
	g.coins-=cost(g,i)
	var amount := logs(g,i)
	var carried := mini(g.wood,amount)
	g.wood-=carried
	if carried<amount:
		g.cupboard.stock["wood"]-=amount-carried
	pending=i
	g.sound.play("till",0.6)
	return true


func morning(g) -> void:
	if pending<0:
		return
	var done: String = PROJECTS[pending]
	match pending:
		0: house=mini(3,house+1)
		1: ferry=mini(2,ferry+1)
		2: bridge=1
		3: g.bakery.level=mini(5,g.bakery.level+1)
	pending=-1
	if complete() and g.tracked==TITLE:
		g.tracked=""
	g._show_notice("Bridge open   •   Kate left seeds by the west fields" if done==PROJECTS[2] else "Work complete   •   "+done)
	if done==PROJECTS[0] and house==1:
		g._show_notice("Roof repaired   •   Laura found something under the trim")
	g.sound.play("bell",0.5)


func handle(g) -> void:
	if Input.is_action_just_pressed("bag") or Input.is_action_just_pressed("pause_game"):
		if confirm:
			confirm=false
		else:
			opened=false
	elif Input.is_action_just_pressed("interact"):
		message=blocked(g,row)
		if message=="":
			if confirm:
				book(g,row)
				confirm=false
				message="Crew booked. Sleep at home to finish the work."
			else:
				confirm=true
	elif not confirm and (Input.is_action_just_pressed("move_up") or Input.is_action_just_pressed("move_down")):
		row=wrapi(row+(-1 if Input.is_action_just_pressed("move_up") else 1),0,4)
		message=""
	g._redraw()


func board(g) -> void:
	var o=g.overlay
	o.draw_rect(Rect2(0,0,960,540),Color("#0c1e26d8"))
	o.draw_rect(Rect2(54,48,852,444),g.INK)
	o.draw_rect(Rect2(54,48,852,444),g.GOLD,false,2)
	g._label(Vector2(88,98),"KELLY'S BUILDERS' MERCHANTS",23,g.GOLD)
	g.PauseBoard.fit(g,Vector2(478,98),"%d coins   •   Wood   %d carried + %d stored" % [g.coins,g.wood,g.cupboard.stock.get("wood",0)],394,17,g.IVORY)
	o.draw_line(Vector2(87,111),Vector2(872,111),Color("#506464"))
	for i in 4:
		var y:=142+i*54
		o.draw_rect(Rect2(86,y-24,326,45),g.PauseBoard.SELECTED if i==row else g.PauseBoard.PANEL)
		g._label(Vector2(101,y+5),PROJECTS[i],18,g.GOLD if i==row else g.IVORY)
		g._label(Vector2(346,y+5),"%d / %d" % [tier(g,i),LIMITS[i]],16)
		for j in LIMITS[i]:
			var width := floori(302.0/LIMITS[i])
			var colour: Color = g.GOLD if j<tier(g,i) else g.PauseBoard.MINT if pending==i and j==tier(g,i) else Color("#547079")
			o.draw_rect(Rect2(99+j*width,y+13,width-4,3),colour)
	var n:=tier(g,row)
	if n<LIMITS[row]:
		g._label(Vector2(443,151),STAGES[row][n],21,g.GOLD)
		g._paragraph(Vector2(443,192),DETAILS[row][n],408,18)
		g._label(Vector2(443,307),"%d coins     •     %d wood" % [cost(g,row),logs(g,row)],18,g.PauseBoard.MINT)
		if LOGS[row][n]>0 and g.book.close_to("Hugh"):
			g._label(Vector2(443,339),"Hugh's salvaged timber saves 1 wood.",16,g.GOLD)
	else:
		g._label(Vector2(443,151),"Fully restored",21,g.GOLD)
	if row==0 and house>0:
		var marks := PackedStringArray()
		for i in 4:
			if seasons & (1<<i):
				marks.append(g.SEASONS[i])
		var caption := "Ask Laura about the doorpost" if marks.is_empty() else "Doorpost   •   "+", ".join(marks)
		g.PauseBoard.fit(g,Vector2(443,268),caption,408,16,g.GOLD)
	var tip := message if message!="" else blocked(g,row)
	if tip=="":
		tip="Confirm this order?" if confirm else "The crew finishes one job while you sleep."
		if logs(g,row)>g.wood:
			tip="Kelly will collect %d wood from your cupboard."%(logs(g,row)-g.wood)
			if confirm:
				tip="Confirm order?   "+tip
	g.PauseBoard.fit(g,Vector2(90,393),tip,772,18,g.GOLD)
	var pad: bool=g.input_hint.begins_with("Stick")
	var action := "A" if pad else "E"
	var back := "B" if pad else "Esc / B"
	var controls := ("D-pad" if pad else "Up / Down")+"   Select       "+action+"   Review       "+back+"   Leave"
	if confirm:
		controls=action+"   Pay now       "+back+"   Cancel"
	o.draw_line(Vector2(87,420),Vector2(872,420),Color("#506464"))
	g._label(Vector2(90,452),controls,17,g.PauseBoard.MINT)


const CACHE := Vector2(-628,649)


func water(p: Vector2) -> bool:
	return STREAM.has_point(p) and not (bridge>0 and absf(p.y-BRIDGE.y)<=13)


func prompt(g) -> String:
	if g.player.distance_to(g.Civic.MERCHANT)<24:
		return "Visit Kelly's builders' yard"
	if bridge==0 and g.player.distance_to(BRIDGE)<45:
		return "Inspect damaged bridge"
	if bridge>0 and not collected and g.player.distance_to(CACHE)<23:
		return "Open Grandad's timber chest"
	return ""


func use(g, action: String) -> void:
	match action:
		"Visit Kelly's builders' yard":
			row=maxi(0,next_job(g)) if g.tracked==TITLE else 0
			if g.book.current(g)==g.petition.TITLE and g.petition.names==g.petition.ALL and ferry<2:
				row=1
			confirm=false
			message=""
			opened=true
		"Inspect damaged bridge":
			g._talk("MILL BURN","Half the boards went in the last flood. Kelly's yard on Eastshore can replace them for 45 coins and %d logs."%logs(g,2))
		"Open Grandad's timber chest":
			if g._space(4):
				collected=true
				if complete() and g.tracked==TITLE:
					g.tracked=""
				g.wood+=4
				g.coins+=15
				g._talk("GRANDAD'S TOOLBOX","Four lengths of seasoned oak, fifteen coins and a pencil note. 'For whoever fixes that blessed bridge.'")


func draw_stream(g) -> void:
	if not g._visible_area().intersects(STREAM.grow(100)):
		return
	for i in range(0,373,4):
		var y := 428+i
		var ripple := roundf(3*sin(i*0.065)+2*cos(i*0.127))
		var edge := maxf(0,12-minf(i,372-i))
		var bank := Rect2(-585+ripple+edge,y,50-2*edge,4)
		g.draw_rect(bank.grow_individual(4,0,4,0),Color("#626344"))
		g.draw_rect(bank.grow_individual(2,0,2,0),Color("#b49a63"))
		g._terrain(bank,Vector2(0,627),Color("#99d9ca"))
		g.draw_rect(Rect2(bank.position,Vector2(3,4)),Color("#abdace73"))
		g.draw_rect(Rect2(bank.end-Vector2(3,4),Vector2(3,4)),Color("#abdace73"))
		if i%20==0 and absf(y-662)>28:
			var at := bank.position if i%40==0 else bank.end
			for j in 4:
				var leaf := at+Vector2(j*2-4,1)
				g.draw_line(leaf,leaf+Vector2(j-2,-4-(i+j)%6),Color("#456032"),2)
				g.draw_line(leaf,leaf+Vector2(j-2,-3-(i+j)%6),Color("#98af46"))
	for i in 43:
		var p := STREAM.position+Vector2(11+(i*17)%24,roundf(fposmod(i*41+g.time*6,350))+10)
		g.draw_rect(Rect2(p,Vector2(3+i%6,1)),Color("#80ced175"))
	var span := Rect2(BRIDGE-Vector2(42,17),Vector2(84,34))
	if bridge:
		g._draw_pier(span)
	else:
		for y in [-10,10]:
			g.draw_rect(Rect2(BRIDGE+Vector2(-38,y),Vector2(76,4)),Color("#50382e"))
		for side in [0,1]:
			var half := Rect2(span.position+Vector2(side*53,0),Vector2(31,34))
			var region: Rect2 = g.PIER_ART
			region.size.x*=31.0/84
			region.position.x+=(g.PIER_ART.size.x-region.size.x)*side
			g.draw_texture_rect_region(g.HARBOUR,half,region,Color("#d6b389"))
		for i in 2:
			var plank := BRIDGE+Vector2(-11+i*18,-10)
			g.draw_line(plank,plank+Vector2(4,14),Color("#543121"),6)
			g.draw_line(plank,plank+Vector2(4,14),Color("#b57b4c"),4)
	if bridge and not collected:
		g.draw_rect(Rect2(CACHE+Vector2(-13,-3),Vector2(26,6)),Color("#34233166"))
		g._sprite_pixels(g,CACHE-Vector2(12,17),[
			"....################....",
			"..##yybbhyyyyyyhbbby##..",
			".#ybmmhmmmmmmmmmmhmmby#.",
			"#ybbmhhbbbbbbbbbbhhmbby#",
			"#mmdmhhmmmmmmmmmmhhmdmm#",
			"#dddmhhddddddddddhhmddd#",
			"#bbbbhhbbbbbbbbbbhhbbbb#",
			"##########yyyy##########",
			"#mmmmhhmmmyaaymmmhhmmmm#",
			"#bbbmhhmbby##ybbmhhmbbb#",
			"#mmmdhhmmmyaaymmmhhmmmd#",
			"#ddddhhdddyyyydddhhdddd#",
			"#bbbdhhdbbbbbbbbdhhdbbb#",
			"#mmmdhhmmmmmmmmmmhhdmmm#",
			"#ddddhhddddddddddhhdddd#",
			".######################.",
			"..###..............###.."
		],{"#":Color("#342132"),"y":g.GOLD,"b":Color("#dc8e46"),"m":Color("#a65834"),"d":Color("#773335"),"h":Color("#586976"),"a":Color("#a56930")},false)
		var gleam := CACHE-Vector2(0,24+roundi(sin(g.time*3)*2))
		g.draw_rect(Rect2(gleam-Vector2(4,0),Vector2(9,1)),g.GOLD)
		g.draw_rect(Rect2(gleam-Vector2(0,4),Vector2(1,9)),g.IVORY)
	if pending==2:
		crew(g,BRIDGE+Vector2(48,-9))


func crew(g, at: Vector2) -> void:
	g._draw_avatar(at,Vector2.RIGHT,0,g,21)
	var hand := at+Vector2(6,-11)
	var head := hand+Vector2(7,-3+roundf(sin(g.time*5)*5))
	g.draw_line(hand,head,Color("#764529"),2)
	g.draw_rect(Rect2(head-Vector2(3,2),Vector2(7,4)),g.INK)


func cottage(g) -> void:
	var d: Vector2 = g.COTTAGE_DOOR
	if house==0:
		for i in 4:
			g.draw_rect(Rect2(d+Vector2(-32+i*3,-86+i*3),Vector2(11,5)),Color("#40353b"))
			g.draw_rect(Rect2(d+Vector2(-32+i*3,-82+i*3),Vector2(10,1)),Color("#937965"))
	if house<2:
		for y in [-39,-33]:
			var p := d+Vector2(-36,y)
			g.draw_line(p,p+Vector2(18,4),Color("#543326"),5)
			g.draw_line(p,p+Vector2(18,4),Color("#ba8050"),3)
	if light:
		g.Family.glass(g,g,d+Vector2(-27,-37),light,1)
	if house==3:
		for x in [-55,52]:
			g._draw_hedge(d+Vector2(x,2))
	if pending==0:
		crew(g,d+Vector2(-24,2))
	if pending==3:
		crew(g,g.bakery.DOOR)
	if pending==1:
		crew(g,Vector2(301,274))
