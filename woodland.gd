extends RefCounted

const SWINGS := 5
var hits := {}
const CELL := 48
const REACH := 26.0
const REGROW_MINUTES := 28 * 1440
const WILLOWS := [Vector2(683,1056),Vector2(1046,1127),Vector2(696,905)]
const ROWANS := [Vector2(-123,-839),Vector2(-289,-772)]
const HOME := [Vector2(50,169),Vector2(90,151),Vector2(121,154),Vector2(44,370),Vector2(206,434)]
var cells := {}
var felled := {}
var notched := Vector2.INF
var falling := Vector2.INF
var fall_time := 0.0


func index_trees(points: Array[Vector2]) -> void:
	for point in HOME + WILLOWS + ROWANS + points:
		if not HOME.has(point) and not WILLOWS.has(point) and not ROWANS.has(point) and int(point.x) % 4 == 0:
			continue
		var cell := Vector2i((point / CELL).floor())
		if not cells.has(cell):
			cells[cell] = []
		if not cells[cell].has(point):
			cells[cell].append(point)


func restore(data: Dictionary) -> void:
	felled = data.duplicate()
	notched = Vector2.INF
	falling = Vector2.INF
	fall_time = 0.0


func nearby(point: Vector2, collision: bool, vehicle := false) -> Vector2:
	var best := Vector2.INF
	var limit := REACH * REACH
	var cell := Vector2i((point / CELL).floor())
	for x in range(cell.x-1, cell.x+2):
		for y in range(cell.y-1, cell.y+2):
			for tree: Vector2 in cells.get(Vector2i(x,y), []):
				if felled.has(tree):
					continue
				var offset := (point - tree).abs()
				if collision:
					var radius := 15 if tree in WILLOWS else 9
					if offset.x < radius + (18 if vehicle else 0) and offset.y < 8 + (7 if vehicle else 0):
						return tree
				elif offset.length_squared() < limit:
					best = tree
					limit = offset.length_squared()
	return best


func swing(tree: Vector2, minutes: float) -> bool:
	notched = tree
	hits[tree] = hits.get(tree,0) + 1
	if hits[tree] < SWINGS:
		return false
	hits.erase(tree)
	felled[tree] = minutes + REGROW_MINUTES
	notched = Vector2.INF
	falling = tree
	fall_time = 0.38
	return true


# Compare absolute deadlines to avoid rounding the two-day boundary.
func fresh_stump(player: Vector2, minutes: float) -> Vector2:
	var target := Vector2.INF
	var nearest := REACH
	for tree: Vector2 in felled:
		var distance := player.distance_to(tree)
		if distance<nearest and minutes+26*1440<felled[tree] and (tree!=falling or fall_time<=0):
			target=tree
			nearest=distance
	return target


func water_stump(g) -> void:
	var tree := fresh_stump(g.player,g.minutes)
	if not tree.is_finite() or not g.book.close_to("Owen") or g.equipped!=g.Kit.Tool.CAN:
		return
	# Moving past the stump stage also prevents a second watering.
	felled[tree]-=7*1440
	g.walk_direction=g.player.direction_to(tree)
	g.sound.play("splash",0.48,1.3)
	g._show_notice("Owen's trick   •   New shoots a week ahead")


func growth(point: Vector2, minutes: float) -> float:
	if not felled.has(point):
		return 1.0
	var age := 28.0-(float(felled[point])-minutes)/1440.0
	if age<2:
		return 0.0
	if age<7:
		return 0.23
	if age<14:
		return 0.42
	if age<21:
		return 0.6
	return 0.8


func tick(delta: float, minutes: float, player: Vector2, van: Vector2) -> void:
	fall_time = maxf(0.0, fall_time - delta)
	for point: Vector2 in felled.keys():
		if minutes >= felled[point] and point.distance_to(player) > 34 and point.distance_to(van) > 34:
			felled.erase(point)
