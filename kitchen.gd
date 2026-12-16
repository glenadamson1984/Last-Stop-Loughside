extends RefCounted

const BIN := Vector2(135,115)
const POT := Vector2(402,119)
const JAM_PRICE := 9
const JAM_SECONDS := 15
var batch := 0
var bread_at := -1.0
var jam_at := -1.0
var bread_rang := false
var jam_rang := false


func save() -> Dictionary:
	return {"batch":batch,"bread_at":bread_at,"jam_at":jam_at,"bread_rang":bread_rang,"jam_rang":jam_rang}


func restore(state: Dictionary) -> void:
	batch=clampi(state.get("batch",0),0,5)
	bread_at=state.get("bread_at",-1.0)
	jam_at=state.get("jam_at",-1.0)
	bread_rang=state.get("bread_rang",false)
	jam_rang=state.get("jam_rang",false)


func tick(g) -> void:
	var bread: bool = batch>0 and not bread_rang and g.minutes>=bread_at
	var jam: bool = jam_at>=0 and not jam_rang and g.minutes>=jam_at
	if bread or jam:
		bread_rang=bread_rang or bread
		jam_rang=jam_rang or jam
		g.sound.play("bell",0.6,1.3)
		g._show_notice(("Bread and jam" if bread and jam else ("Bread" if bread else "Jam"))+" ready at the cottage")


func oven_hint(g) -> String:
	if batch==0:
		return ""
	if g.minutes<bread_at:
		return "Baking   •   %ds left" % ceili((bread_at-g.minutes)/2.0)
	return "Collect one loaf" if batch==1 else "Collect %d loaves" % batch


func oven(g) -> void:
	if batch>0:
		if g.minutes<bread_at:
			g._show_notice(oven_hint(g))
			return
		var amount := mini(batch,g.Kit.CAPACITY-g._used())
		if amount<=0:
			g._show_notice("Bread ready. Make space in the bag.")
			return
		g.loaves+=amount
		batch-=amount
		g._show_notice("Collected one loaf" if amount==1 else "Collected %d loaves"%amount)
		return
	var count: int = g.cupboard.batch(g)
	if count<=0:
		g._show_notice("Bring 1 flour and 1 yeast")
		return
	if g.room!=g.Room.HOME:
		count=mini(count,mini(g.flour_bags,g.yeast))
	if count<=0:
		g._show_notice("Use the kitchen oven for stored supplies")
		return
	# Leave unconsumed ingredients alone when a batch would overfill the bag.
	count=mini(count,g.Kit.CAPACITY-g._used()+g.flour_bags+g.yeast)
	if count<=0:
		g._show_notice("Make space in the backpack first.")
		return
	for key in ["flour_bags","yeast"]:
		var carried := mini(count,g.get(key))
		g.set(key,g.get(key)-carried)
		g.cupboard.stock[key]=g.cupboard.stock.get(key,0)-(count-carried)
	batch=count
	bread_rang=false
	bread_at=g.minutes+2.0*(14-2*g.bakery.level)
	g._show_notice(oven_hint(g)+"   •   Come back to collect")


func jam_hint(g) -> String:
	if jam_at<0:
		return "Make jam   •   %d / %d berries" % [mini(g.sunday.recipe(),g.berries+g.cupboard.stock.get("berries",0)),g.sunday.recipe()]
	if g.minutes<jam_at:
		return "Jam bubbling   •   %ds left" % ceili((jam_at-g.minutes)/2.0)
	return "Collect blackberry jam"


func preserve(g) -> void:
	if jam_at>=0:
		if g.minutes<jam_at:
			g._show_notice(jam_hint(g))
		elif g._space():
			jam_at=-1
			g.jam+=1
			g._show_notice("Jar packed   •   Niall pays %d coins"%JAM_PRICE)
		return
	var needed: int = g.sunday.recipe()
	if g.berries+g.cupboard.stock.get("berries",0)<needed:
		g._show_notice("Gather %d berries with the wheelbarrow"%needed)
		return
	var carried := mini(needed,g.berries)
	g.berries-=carried
	g.cupboard.stock["berries"]=g.cupboard.stock.get("berries",0)-(needed-carried)
	jam_at=g.minutes+2.0*JAM_SECONDS
	jam_rang=false
	g._show_notice("Making jam   •   Come back in %ds"%JAM_SECONDS)


func draw(g) -> void:
	if not g.storage_seen and not g.legacy.reading:
		var y := 51+roundi(2*sin(g.time*3))
		g.draw_rect(Rect2(255,66,59,25),Color("#ffe397"),false,1)
		g.draw_rect(Rect2(255,y-14,56,15),g.INK)
		g.draw_string(ThemeDB.fallback_font,Vector2(255,y-3),"STORAGE",HORIZONTAL_ALIGNMENT_CENTER,56,9,g.GOLD)
		for j in 5:
			g.draw_rect(Rect2(278+j,y+2+j,10-2*j,1),g.GOLD)
	# A second access point to the cupboard on the left of the stove.
	var at := Vector2(116,78)
	g.draw_rect(Rect2(at+Vector2(1,4),Vector2(38,23)),Color("#45253088"))
	g.draw_rect(Rect2(at,Vector2(38,24)),Color("#432531"))
	g.draw_rect(Rect2(at+Vector2(2,2),Vector2(34,20)),Color("#975332"))
	for y in [2,6,12,17]:
		g.draw_rect(Rect2(at+Vector2(2,y),Vector2(34,2)),Color("#d18a48"))
	for x in [5,30]:
		g.draw_rect(Rect2(at+Vector2(x,1),Vector2(3,22)),Color("#493644"))
		g.draw_rect(Rect2(at+Vector2(x,2),Vector2(2,2)),g.GOLD)
	g.draw_rect(Rect2(at+Vector2(15,7),Vector2(8,7)),Color("#493644"))
	g.draw_rect(Rect2(at+Vector2(16,8),Vector2(6,4)),g.GOLD)
	g.draw_rect(Rect2(at+Vector2(18,9),Vector2(2,3)),g.INK)
	var pot := Vector2(394,59)
	g.draw_rect(Rect2(pot+Vector2(-2,7),Vector2(20,4)),Color("#45292b"))
	g.draw_rect(Rect2(pot+Vector2(-1,7),Vector2(18,2)),Color("#d28849"))
	g.draw_rect(Rect2(pot,Vector2(15,7)),Color("#462539"))
	g.draw_rect(Rect2(pot+Vector2(1,1),Vector2(13,5)),Color("#b45a30"))
	g.draw_rect(Rect2(pot-Vector2(3,1),Vector2(21,2)),Color("#693539"))
	g.draw_rect(Rect2(pot-Vector2(0,2),Vector2(15,2)),Color("#a62d50" if jam_at>=0 else "#432735"))
	if jam_at<0 and g.berries+g.cupboard.stock.get("berries",0)>=g.sunday.recipe():
		g.Kit.icon(g,11,Rect2(pot+Vector2(-1,-18),Vector2(16,16)))
	for i in 2:
		var due := bread_at if i==0 else jam_at
		if (i==0 and batch==0) or due<0:
			continue
		var point := Vector2(446,50) if i==0 else pot+Vector2(7,-7)
		if g.minutes>=due:
			g.Kit.icon(g,8 if i==0 else 12,Rect2(point-Vector2(10,18),Vector2(20,20)))
		else:
			for n in 3:
				var drift := fposmod(g.time*10+n*5,15)
				g.draw_circle(point+Vector2(3*sin(drift),-drift),2,Color("#fff6e2aa"))
			g.draw_rect(Rect2(point+Vector2(-13,3),Vector2(26,4)),g.INK)
			var duration: float = 14-2*g.bakery.level if i==0 else JAM_SECONDS
			g.draw_rect(Rect2(point+Vector2(-12,4),Vector2(24*clampf(1-(due-g.minutes)/(2*duration),0,1),2)),g.GOLD)
