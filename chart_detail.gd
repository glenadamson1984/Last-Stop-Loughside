extends RefCounted

const SCALES := [0.14,0.32,0.72,1.55]
const CENTRE := Vector2(325,257)
const WINDOW := Rect2(5,58,638,418)
var offset := Vector2.ZERO


func zoom(g, change: int) -> void:
	g.zoom_level = clampi(g.zoom_level+change,0,3)
	if not g.zoom_level:
		offset = Vector2.ZERO


func pan(g, pixels: Vector2) -> void:
	if not g.zoom_level:
		return
	var focus: Vector2 = g._chart_focus()
	var destination: Vector2 = focus+offset+pixels/SCALES[g.zoom_level]
	offset = destination.clamp(Vector2(-1150,-1260),Vector2(3054,1400))-focus


func handle(g) -> bool:
	var motion := Input.get_vector("pan_left","pan_right","pan_up","pan_down",0.24)
	var keyboard: bool = Input.is_action_pressed("brake") and not g.input_hint.begins_with("Stick")
	if keyboard:
		motion = Input.get_vector("move_left","move_right","move_up","move_down")
	if motion.length()>0:
		pan(g,motion*320*g.get_physics_process_delta_time())
		g._redraw()
	return keyboard


func edge_arrow(g, target: Vector2, colour: Color) -> void:
	var centre := WINDOW.get_center()
	var ray := target-centre
	var half := WINDOW.size*0.5-Vector2(12,12)
	var tip := centre + ray/maxf(absf(ray.x)/half.x,absf(ray.y)/half.y)
	var direction := ray.normalized()
	var side := direction.orthogonal()
	g.overlay.draw_circle(tip-direction*8,12,g.INK)
	g.overlay.draw_colored_polygon(PackedVector2Array([
		tip,tip-direction*14+side*7,tip-direction*11,tip-direction*14-side*7
	]),colour)


func draw(g, origin: Vector2, factor: float) -> void:
	var o = g.overlay
	var markers := [
		[g.COTTAGE_DOOR,g.HARBOUR,g.COTTAGE_ART],[g.SHOP_DOOR,g.HARBOUR,g.SHOP_ART],
		[g.CAFE_DOOR,g.VILLAGE,Rect2(14,14,499,467)],[g.QUERN,g.FARM,Rect2(45,25,436,541)],
		[g.BEACON_DOOR,g.VILLAGE,Rect2(640,0,250,512)],[g.SALES,g.MOTORS,Rect2(20,73,505,405)],
		[g.GARAGE,g.MOTORS,Rect2(529,47,496,430)],[g.Chapter.UNA,g.VILLAGE,g.HOUSE_ART[0]],
		[g.mournes.TENT,g.mournes.ART,Rect2(5,632,518,348)],[g.mournes.CAIRN,g.mournes.ART,Rect2(539,580,467,392)],
		[g.coast_trip.PHONE,g.coast_trip.ART,Rect2(194,514,378,505)],[g.coast_trip.STEPS,g.coast_trip.ART,Rect2(0,0,765,496)],
		[g.coast_trip.DISTILLERY,g.coast_trip.ART,Rect2(770,0,766,493)]]
	if g.chapter.unlocked():
		markers.append_array([[g.Chapter.ROSIE,g.Chapter.LANDING_ART,Rect2(20,18,519,475)],
			[g.Chapter.BELL,g.Chapter.LANDING_ART,Rect2(562,65,513,424)],[g.Chapter.POSTBOX,g.Chapter.LANDING_ART,Rect2(1186,20,242,483)]])
	if g.lost.unlocked():
		markers.append([g.Lost.SCHOOL,g.Lost.ART,Rect2(0,0,512,512)])
	if g.bakery.level>=3:
		markers.append([g.bakery.DOOR,g.mournes.ART,Rect2(1029,500,502,486)])
		o.draw_rect(Rect2(origin+Vector2(-134,234)*factor,Vector2(24,39)*factor),Color("#ddbd82"))
	for pier in [g.WEST_PIER,g.EAST_PIER,g.BEACON_PIER,g.Chapter.PIER,g.Lost.PIER]:
		if pier==g.Chapter.PIER and not g.chapter.unlocked() or pier==g.Lost.PIER and not g.lost.unlocked():
			continue
		o.draw_rect(Rect2(origin+pier.position*factor,pier.size*factor),Color("#cc9367"))
	if g.zoom_level>0 and g.minutes>=g.bakery.dispatch and g.minutes<g.bakery.finish:
		for i in g.bakery.vans:
			var van_at: Vector2 = origin+g.bakery.van_position(i,g.minutes)*factor
			if WINDOW.has_point(van_at):
				o.draw_texture_rect_region(g.MOTORS,Rect2(van_at-Vector2(12,13),Vector2(24,18)),Rect2(1080,142,408,297),Color.WHITE if i==0 else Color("#abb8ff"))
	if g.zoom_level>0:
		for i in range(0,g.groves.size(),5):
			var point: Vector2 = g.groves[i]
			if g.Chapter.ISLAND.has_point(point) and not g.chapter.unlocked():
				continue
			var at := origin+point*factor
			if WINDOW.has_point(at) and not g.woods.felled.has(point):
				var r: float = 2+g.zoom_level*1.6
				o.draw_circle(at,r,Color("#4f785d"))
				o.draw_circle(at-Vector2(0,2),r*.75,Color("#629265"))
	for m in markers:
		var at: Vector2 = origin+m[0]*factor
		if not WINDOW.grow(40).has_point(at):
			continue
		var src: Rect2 = m[2]
		var size: Vector2 = src.size/maxf(src.size.x,src.size.y)*[13,26,38,53][g.zoom_level]
		o.draw_texture_rect_region(m[1],Rect2(at-Vector2(size.x/2,size.y),size),src)
