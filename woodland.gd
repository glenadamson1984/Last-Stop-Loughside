extends RefCounted

const SWINGS := 5
var hits := {}
const CELL := 48
const REACH := 26.0
const REGROW_MINUTES := 3 * 1440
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


func tick(delta: float, minutes: float, player: Vector2, van: Vector2) -> void:
	fall_time = maxf(0.0, fall_time - delta)
	for point: Vector2 in felled.keys():
		if minutes >= felled[point] and point.distance_to(player) > 34 and point.distance_to(van) > 34:
			felled.erase(point)
