extends RefCounted

const BIN := Vector2(135,115)
const POT := Vector2(402,119)
const JAM_PRICE := 9
const JAM_SECONDS := 15
var batch := 0
var bread_at := -1.0
var bake_seconds := 12
var jam_at := -1.0
var bread_rang := false
var jam_rang := false
const EARLY := "The Early Shift"
var rota := false
var tonight := false
var last_bake := -1


func save() -> Dictionary:
	return {"batch":batch,"bread_at":bread_at,"bake_seconds":bake_seconds,"jam_at":jam_at,"bread_rang":bread_rang,"jam_rang":jam_rang,
		"rota":rota,"last_bake":last_bake}


func restore(state: Dictionary) -> void:
	batch=clampi(state.get("batch",0),0,5)
	bread_at=state.get("bread_at",-1.0)
	bake_seconds=clampi(state.get("bake_seconds",12),4,12)
	jam_at=state.get("jam_at",-1.0)
	bread_rang=state.get("bread_rang",false)
	jam_rang=state.get("jam_rang",false)
	rota=state.get("rota",false)
	last_bake=state.get("last_bake",-1)
	tonight=false


func too_late(g) -> bool:
	var clock:=fposmod(g.minutes,1440.0)
	return clock<g.WAKE_TIME and g.WAKE_TIME-clock<2.0*g.bakery.batch_seconds()


func night_batch(g) -> int:
	if not rota or batch or g.room!=g.Room.HOME or too_late(g):
		return 0
	return mini(g.cupboard.batch(g),g.Kit.CAPACITY-g._used()+g.flour_bags+g.yeast)


func prepare(g, morning: float) -> void:
	if tonight and night_batch(g)>0:
		oven(g)
		last_bake=floori(morning/1440.0)
		# Leave the morning notice free for birthdays, festivals and repairs.
		bread_rang=true
	tonight=false


func bedtime(g) -> void:
	if not rota:
		return
	var count:=night_batch(g)
	var text: String="Oven in use" if batch else "Bring flour and yeast and leave space in your bag."
	if not batch and too_late(g):
		text="Too close to seven for another batch."
	if count>0:
		text="Left / Right    ‹  No overnight baking  ›"
		if tonight:
			text="Left / Right    ‹  Bake %d  ›    Use %d flour + %d yeast from bag or cupboard"%[count,count,count]
	g.PauseBoard.fit(g,Vector2(148,405),text,657,18,g.GOLD if tonight else g.IVORY)


func early_film(g,beat: Array) -> void:
	var o=g.overlay
	var n: int=g.chapter.beat
	o.draw_texture_rect_region(g.INTERIORS,Rect2(0,0,960,380),Rect2(320,0,716,310))
	o.draw_rect(Rect2(0,0,960,380),Color("#341f4855"))
	g.Family.actor(g,o,0,Vector2(311,247),7,Vector2.DOWN)
	g.Family.actor(g,o,3,Vector2(787,227+roundi(sin(g.time*4)*3)),5,Vector2.LEFT)
	for i in 5:
		o.draw_rect(Rect2(0,208+i*33,960,34),Color("#4a2631"))
		o.draw_rect(Rect2(0,211+i*33,960,30),Color("#96583a"))
	for j in 2:
		var x:=192+172*j
		var ink:=Color("#301930")
		var glaze:=Color("#479c7c") if j==0 else Color("#42738f")
		o.draw_circle(Vector2(x+28,276),22,ink)
		o.draw_circle(Vector2(x+28,276),18,glaze)
		o.draw_circle(Vector2(x+28,276),10,Color("#96583a"))
		o.draw_rect(Rect2(x-35,246,70,64),ink)
		o.draw_rect(Rect2(x-31,250,62,56),glaze)
		o.draw_rect(Rect2(x-31,250,62,6),g.IVORY)
		o.draw_rect(Rect2(x-24,262,6,35),Color("#ffffff55"))
		if j==0:
			o.draw_rect(Rect2(x+13,246,9,9),ink)
		for k in 10:
			var h:=fposmod(g.time*24+k*6,60)
			o.draw_rect(Rect2(x+roundi(7*sin(g.time*3+h*0.11)),238-h,5,6),Color(1,1,0.85,0.55-h/110))
	var y:=roundi(66*(1-smoothstep(0,0.45,g.chapter.elapsed))) if n==0 else 0
	o.draw_rect(Rect2(506,231+y,370,115),Color("#412134"))
	o.draw_rect(Rect2(502,226+y,370,115),Color("#fff0c7"))
	g._label(Vector2(528,259+y),"FIRST BOAT    /    07:00",20,Color("#773443"))
	if n>0:
		g._label(Vector2(528,292),"Oven     "+("Laura" if n>=2 else "________"),19,Color("#365357"))
	if n>=2:
		g.PauseBoard.fit(g,Vector2(528,322),"Kettle    "+g.player_name,320,19,Color("#365357"))
	g._draw_story(beat[0],beat[1])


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
	bake_seconds=g.bakery.batch_seconds()
	bread_at=g.minutes+2.0*bake_seconds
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


func draw_rack(g, centre: Vector2, count: int, width: int) -> void:
	var start := centre-Vector2(width/2.0,0)
	var progress := clampf(1.0-(bread_at-g.minutes)/(2.0*bake_seconds),0,1)
	var hot: bool=count>0 and g.minutes<bread_at
	g.draw_rect(Rect2(start-Vector2(0,10),Vector2(width,11)),Color("#291923"))
	for row in 3:
		for x in range(1+4*(row%2),width-1,8):
			var brick := Rect2(start+Vector2(x,row*3-9),Vector2(mini(7,width-x-1),2))
			g.draw_rect(brick,Color("#522a28") if row==1 else Color("#40212a"))
	for y in 6:
		var glow: float=0.16+0.055*y+0.035*sin(g.time*5) if hot else 0.12
		g.draw_rect(Rect2(start+Vector2(0,y-6),Vector2(width,1)),Color(1,0.32,0.04,glow))
	g.draw_rect(Rect2(start,Vector2(width,1)),Color("#b87643"))
	for i in count:
		var spacing := minf(13.0,(width-2.0)/count)
		var pos := centre+Vector2(roundf((i-0.5*(count-1))*spacing),0)
		var half := floori((spacing-1)/2)
		var h := 3+roundi(3*progress)
		var crust := Color("#f1d29b").lerp(Color("#d77327"),progress)
		g.draw_rect(Rect2(pos+Vector2(-half,-h+1),Vector2(half*2,h-1)),Color("#85381e"))
		g.draw_rect(Rect2(pos+Vector2(1-half,-h),Vector2(half*2-2,h-1)),crust)
		g.draw_rect(Rect2(pos+Vector2(2-half,-h-1),Vector2(half*2-4,2)),crust.lightened(0.25))
		for dx in [-2,1]:
			g.draw_rect(Rect2(pos+Vector2(dx,-h),Vector2(1,2)),Color("#fff1af"))
			g.draw_rect(Rect2(pos+Vector2(dx-1,1-h),Vector2(1,1)),Color("#ffdf85"))


func draw_oven(g) -> void:
	# Cover the scenery loaves even when the kitchen is empty.
	draw_rack(g,Vector2(449,65),ceili(batch/2.0) if g.bakery.level>=2 else batch,30)
	if g.bakery.level<2:
		return
	var brass := Color("#c87c39")
	g.draw_rect(Rect2(436,74,29,18),Color("#261b27"))
	g.draw_rect(Rect2(437,75,27,16),Color("#453544"))
	g.draw_rect(Rect2(438,76,25,14),brass,false,1)
	draw_rack(g,Vector2(450,88),floori(batch/2.0),22)
	for x in [437,462]:
		for y in [77,86]:
			g.draw_rect(Rect2(x,y,3,3),brass)
			g.draw_rect(Rect2(x,y,2,1),g.GOLD)
	g.draw_rect(Rect2(443,73,14,3),Color("#542836"))
	g.draw_rect(Rect2(444,73,12,2),brass)
	g.draw_rect(Rect2(445,73,10,1),g.GOLD)


func draw(g) -> void:
	draw_oven(g)
	if g.bakery.stamp:
		g.Family.bag(g,g,Vector2(380,53),1,g.bakery.stamp)
	if g.Family.stamp_ready(g):
		var p: Vector2=g.Family.INSIDE[1]-Vector2(4,35+roundi(sin(g.time*3)))
		g.draw_rect(Rect2(p,Vector2(9,11)),g.INK)
		g.draw_rect(Rect2(p+Vector2(4,2),Vector2(2,4)),g.GOLD)
		g.draw_rect(Rect2(p+Vector2(4,7),Vector2(2,2)),g.GOLD)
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
			var duration: float = bake_seconds if i==0 else JAM_SECONDS
			g.draw_rect(Rect2(point+Vector2(-12,4),Vector2(24*clampf(1-(due-g.minutes)/(2*duration),0,1),2)),g.GOLD)
