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
var learnt := false
const LESSON := "Read Granny's seed book"
const SAVE_SEED := "Split 1 wheat into 3 seed packets"
const SCENE := "paper_bags"


func hint(g) -> String:
	if learnt:
		return "Split one wheat into three seed packets at the west sign."
	if g.book.hearts.get("Kate",0)<2:
		return "Two hearts unlock Granny's seed book at the west fields."
	if not g.works.bridge:
		return "Mend Mill Burn bridge to reach Granny's seed book."
	return "Read Granny's seed book by the west field sign."


func save() -> Dictionary:
	return {"crops":crops.slice(1),"remaining":remaining.slice(1),"claimed":claimed,"learnt":learnt}


func restore(state: Dictionary) -> void:
	learnt=state.get("learnt",false)
	claimed=state.get("claimed",false)
	var planted: Array = state.get("crops",[])
	var timers: Array = state.get("remaining",[])
	for i in 4:
		crops[i+1]=clampi(planted[i],0,5) if i<planted.size() else 0
		remaining[i+1]=maxf(timers[i],0) if i<timers.size() else 0.0


func report(g, site := "") -> String:
	if site=="West fields" and not g.works.bridge:
		return "Repair Mill Burn bridge"
	var beds := crops
	if site=="West fields":
		beds=crops.slice(1)
	elif site=="Mill & wheat":
		beds=crops.slice(0,1)
	var thirsty := beds.count(g.Crop.NEEDS_WATER)+beds.count(g.Crop.NEEDS_SECOND_WATER)
	var ripe := beds.count(g.Crop.RIPE)
	var growing := beds.count(g.Crop.SPROUTING)+beds.count(g.Crop.RIPENING)
	var tasks := PackedStringArray()
	if thirsty:
		tasks.append("Water %d"%thirsty)
	if ripe:
		tasks.append("Harvest %d"%ripe)
	if site!="":
		if growing:
			tasks.append("%d growing"%growing)
		if tasks.is_empty():
			return "Collect Kate's seeds" if site=="West fields" and not claimed else "Ready to sow"
	return "  •  ".join(tasks)


func near(g) -> int:
	if g.player.distance_to(g.WHEAT_PLOT)<=22:
		return 0
	for i in WEST.size():
		if g.player.distance_to(WEST[i])<=27:
			return i+1
	return -1


func prompt(g) -> String:
	if g.player.distance_to(SIGN)<18:
		if claimed and g.works.bridge:
			if learnt and g.wheat>0:
				return SAVE_SEED
			if not learnt and g.book.hearts.get("Kate",0)>=2:
				return LESSON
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
		match prompt(g):
			LESSON:
				g._start_scene(SCENE)
				return
			SAVE_SEED:
				if g._space(2):
					g.wheat-=1
					g.seeds+=3
					g.sound.play("bell",0.5)
					g._show_notice("Packed three bags of seed")
				return
		if learnt:
			g._talk("GRANNY'S SEED BOOK","Keep one bundle of wheat back from the mill. Bring it here to fill three seed packets.")
			return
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


func film(g, beat: Array, pan: float) -> void:
	var o=g.overlay
	o.draw_rect(Rect2(0,0,960,540),Color("#482c31"))
	for row in 7:
		o.draw_rect(Rect2(0,78*row,960,75),Color("#845041") if row%2 else Color("#784437"))
		for i in 12:
			o.draw_rect(Rect2((i*179+row*23)%960,row*78+i*6,42+i*5,2),Color("#632e3266"))
	for i in 3:
		var x := 130+236*i+roundi(26*pan)
		var y := 76+absi(i-1)*21
		var active: bool = i==g.chapter.beat
		if active:
			y-=16
		o.draw_rect(Rect2(x+8,y+12,196,226),Color("#38223199"))
		o.draw_rect(Rect2(x,y,196,226),g.GOLD if active else Color("#c48d5d"))
		o.draw_rect(Rect2(x+6,y+6,184,214),Color("#ffe7b0") if active else Color("#ddb786"))
		for n in 10:
			o.draw_rect(Rect2(x+20+n*16,y+12,8,4),Color("#ae6844"))
		g.Kit.icon(o,6,Rect2(x+42,y+37,112,112))
		o.draw_rect(Rect2(x+18,y+165,160,40),Color("#553637"))
		g._label(Vector2(x+32,y+192),["FOR US","FOR NEXT YEAR","FOR A FRIEND"][i],17,Color("#fff1c1"))
	g._draw_story(beat[0],beat[1])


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
	if g.works.bridge and (not claimed or (not learnt and g.book.hearts.get("Kate",0)>=2)):
		g.draw_circle(SIGN-Vector2(0,31),4,g.INK)
		g.draw_circle(SIGN-Vector2(0,31),3,g.GOLD)
