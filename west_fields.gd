extends RefCounted

const AREA := Rect2(-785,455,182,183)
const SIGN := Vector2(-704,627)
const WEST := [Vector2(-746,521),Vector2(-658,521),Vector2(-746,598),Vector2(-658,598)]
const INSPECT := "Read the field sign"
const CLAIM := "Take Kate's four seed packets"
# Slot zero is the original mill plot, saved under its original keys.
var crops := [0,0,0,0,0]
var remaining := [0.0,0.0,0.0,0.0,0.0]
var claimed := false


func save() -> Dictionary:
	return {"crops":crops.slice(1),"remaining":remaining.slice(1),"claimed":claimed}


func restore(state: Dictionary) -> void:
	claimed=state.get("claimed",false)
	var planted: Array = state.get("crops",[])
	var timers: Array = state.get("remaining",[])
	for i in 4:
		crops[i+1]=clampi(planted[i],0,5) if i<planted.size() else 0
		remaining[i+1]=maxf(timers[i],0) if i<timers.size() else 0.0


func near(g) -> int:
	if g.player.distance_to(g.WHEAT_PLOT)<=22:
		return 0
	for i in WEST.size():
		if g.player.distance_to(WEST[i])<=27:
			return i+1
	return -1


func prompt(g) -> String:
	if g.player.distance_to(SIGN)<18:
		return CLAIM if g.works.bridge>0 and not claimed else INSPECT
	var i := near(g)
	if i<0:
		return ""
	if i>0 and g.works.bridge==0:
		return INSPECT
	match crops[i]:
		g.Crop.EMPTY:
			return "Sow wheat" if g.seeds>0 else "Get wheat seed at the shop"
		g.Crop.NEEDS_WATER,g.Crop.NEEDS_SECOND_WATER:
			return "Water the wheat"
		g.Crop.RIPE:
			return "Harvest wheat"
	return "Wheat growing (%ds)"%ceili(remaining[i])


func signpost(g) -> void:
	if not g.works.bridge:
		g._talk("WEST FIELDS","The cart can't cross Mill Burn. Have Kelly's yard mend the bridge and I'll bring the plough round. Four beds, all yours.   — Kate")
	elif not claimed:
		if not g._space(4):
			g._show_notice("Leave four spaces for Kate's seed packets")
			return
		claimed=true
		g.seeds+=4
		g._talk("KATE'S NOTE","Four wee packets to get you going. The rain will start the seeds off, but give the shoots a second drink yourself. I promised your granny I'd keep this field going.")
	else:
		g._talk("WEST FIELDS","One seed per bed. Water at sowing and again when the blue drop appears. Follow the road east to the mill.")


func tend(g, i: int) -> void:
	if i<0 or (i>0 and not g.works.bridge):
		return
	match crops[i]:
		g.Crop.EMPTY:
			if g.seeds>0:
				g.seeds-=1
				crops[i]=g.Crop.NEEDS_WATER
		g.Crop.NEEDS_WATER,g.Crop.NEEDS_SECOND_WATER:
			if g.equipped!=g.Kit.Tool.CAN:
				g._show_notice("Up arrow for the watering can")
				return
			g.sound.play("splash",0.48,1.3)
			crops[i]+=1
			remaining[i]=duration(g)
		g.Crop.RIPE:
			if g._space():
				crops[i]=g.Crop.EMPTY
				g.wheat+=1
				g._show_notice("Harvested wheat for one bag of flour")


func duration(g) -> float:
	return g.GROW_SECONDS*(0.75 if g.book.close_to("Una") else 1.0)


func grow(g, delta: float) -> void:
	for i in crops.size():
		var elapsed := delta
		if crops[i]==g.Crop.NEEDS_WATER:
			# Find the first shower in this interval, including nights spent asleep.
			var start: float = g.minutes-2.0*delta
			for day in range(floori(start/1440.0),g._day()+1):
				var shower := maxf(start,day*1440+540)
				if shower<=g.minutes and shower<day*1440+900 and g.VillageLife.wet_day(day):
					crops[i]=g.Crop.SPROUTING
					remaining[i]=duration(g)
					elapsed=(g.minutes-shower)/2.0
					break
		if crops[i] in [g.Crop.SPROUTING,g.Crop.RIPENING]:
			remaining[i]=maxf(0,remaining[i]-elapsed)
			if remaining[i]==0:
				crops[i]+=1


func bed(g, at: Vector2, i: int) -> void:
	var source := Rect2(22,642,465,286)
	if crops[i]==g.Crop.RIPE:
		source.position.x=1039
	elif crops[i]!=g.Crop.EMPTY:
		source.position.x=532
	var corner := at-Vector2(33,41)
	g.draw_texture_rect_region(g.FARM,Rect2(corner,Vector2(67,42)),source)
	var marker := corner+Vector2(54,5)
	if crops[i] in [g.Crop.NEEDS_WATER,g.Crop.NEEDS_SECOND_WATER]:
		marker.y+=roundf(sin(g.time*3))
		g.draw_circle(marker,6,g.INK)
		for y in 7:
			var width: int = [1,1,3,5,5,5,3][y]
			g.draw_rect(Rect2(marker+Vector2(-floori(width/2.0),y-3),Vector2(width,1)),Color("#87dafb"))
	elif remaining[i]>0:
		g.draw_rect(Rect2(marker-Vector2(9,2),Vector2(18,4)),g.INK)
		g.draw_rect(Rect2(marker-Vector2(8,1),Vector2(16*clampf(1-remaining[i]/duration(g),0,1),2)),g.GOLD)


func draw(g) -> void:
	if not g._visible_area().intersects(AREA):
		return
	for y in [467,617]:
		for x in [-777,-689]:
			g.draw_rect(Rect2(x,y,62,5),Color("#673a32"))
			g.draw_rect(Rect2(x,y,62,2),Color("#d19958"))
			for dx in [0,29,59]:
				g.draw_rect(Rect2(x+dx,y-4,5,16),Color("#4b2b2b"))
				g.draw_rect(Rect2(x+dx+1,y-4,3,14),Color("#a96e40"))
				g.draw_rect(Rect2(x+dx,y-4,5,2),Color("#e2af6a"))
	for i in 4:
		if g.works.bridge:
			bed(g,WEST[i],i+1)
		else:
			for n in 4:
				g._draw_hedge(WEST[i]+Vector2(-24+16*n,-5-(i+n)%2*10))
	g.draw_rect(Rect2(SIGN-Vector2(2,23),Vector2(5,20)),Color("#583029"))
	g.draw_rect(Rect2(SIGN-Vector2(13,25),Vector2(27,16)),g.INK)
	g.draw_rect(Rect2(SIGN-Vector2(12,24),Vector2(25,14)),Color("#a46936"))
	g.Kit.icon(g,6,Rect2(SIGN-Vector2(7,25),Vector2(15,15)))
	if g.works.bridge and not claimed:
		g.draw_circle(SIGN-Vector2(0,31),4,g.INK)
		g.draw_circle(SIGN-Vector2(0,31),3,g.GOLD)
