extends RefCounted

enum Step { LOG, FISH, ROSIE, SCHOOL, STONE, BELL, HOME }
const ISLAND := Rect2(-520,-1250,680,630)
const PIER := Rect2(-199,-655,38,102)
const BOARD := Vector2(-180,-572)
const BERTH := Vector2(-180,-527)
const SCHOOL := Vector2(-180,-980)
const STONE := Vector2(-370,-884)
const BELL := Vector2(-64,-790)
const LOG := Vector2(267,285)
const CLEAR_PIER := Vector2(400,337)
const INLET := Vector2(320,-190)
const TURN := Vector2(291,-515)
const ART := preload("res://art/rowan.png")
const PROMISE := preload("res://art/promise.png")
const SCENES := ["rowan_log","rowan_catch","rowan_rosie","rowan_school","rowan_stone","rowan_promise"]
const SEASON := [0,1,2,2,2,3,3]
const GOALS := ["Read the log at West Pier","Fish from Beacon Island pier","Show Rosie the brass tag","Visit Rowan Bank school","Find the spiral stone","Bring a loaf to the rowan bell"]
const HINTS := [
	"Look under the loose board halfway along West Pier, beside the old flour drop.",
	"Equip the rod on Beacon Island pier. Wait for a splash, then reel in the glint beneath the water.",
	"Take the brass tag to Rosie at the Willow Bank boat shed. It bears the initials R. K.",
	"Sail west from below Beacon Island, between the two northern shores. Follow the pier road to the school.",
	"Walk southwest from the school to the spiral stone. Look for a name beneath the moss.",
	"Bake a loaf at the cottage. Take it to the bell east of Rowan Bank pier. Rosie will meet you there."
]
const WALLS := [Rect2(-246,-1052,132,60), Rect2(-400,-1088,105,63), Rect2(-74,-975,108,62),
	Rect2(-386,-922,32,31), Rect2(-79,-829,30,30)]
const PATHS := [Rect2(-192,-982,24,355),Rect2(-375,-894,200,22),Rect2(-189,-800,134,22),
	Rect2(-180,-929,172,18),Rect2(-354,-1033,19,152)]
var step := Step.LOG


func unlocked() -> bool:
	return step >= Step.SCHOOL


# Rosie's directions mark the bends. The skipper still steers and brakes.
func course(g, target: Vector2) -> Vector2:
	if not unlocked() or g.stage!=g.Stage.SAILING:
		return target
	var boat: Vector2=g.ferry
	if target==BERTH:
		if boat.y>=319 and boat.x<365:
			return CLEAR_PIER
		if boat.x>358 and boat.y>-250:
			return INLET
		if boat.y>-475 or boat.x>345:
			return TURN
	elif g.docked_berth==BERTH and target in [g.WEST_BERTH,g.EAST_BERTH,g.BEACON_BERTH,g.Chapter.BERTH]:
		if boat.y<-440 and boat.x<253:
			return TURN
		if boat.y<-235:
			return INLET
		if target==g.WEST_BERTH and boat.y<320:
			return CLEAR_PIER
	return target


func ready_day() -> int:
	# A clue stays available once its first season arrives, even in later years.
	return SEASON[step] * 28


func complete(key: String) -> void:
	if step < Step.HOME and SCENES[step] == key:
		step += 1


func blocked(point: Vector2) -> bool:
	for wall: Rect2 in WALLS:
		if wall.has_point(point):
			return true
	return false


func sprite(world: Node2D, id: int, feet: Vector2, width: int, tint := Color.WHITE) -> void:
	var box := Rect2(feet - Vector2(width * 0.5,width),Vector2(width,width))
	world.draw_texture_rect_region(ART,box,Rect2(id%3*512,floori(id/3.0)*512,512,512),tint)


func draw(world: Node2D) -> void:
	sprite(world,1,Vector2(-348,-1018),120)
	sprite(world,1,Vector2(-20,-903),123)
	sprite(world,0,SCHOOL,158)
	sprite(world,3,STONE,58)
	for tree: Vector2 in world.Woodland.ROWANS:
		world._draw_tree(tree)
	sprite(world,4,BELL,69)
	if step == Step.HOME:
		for point: Vector2 in [SCHOOL+Vector2(-33,-39),SCHOOL+Vector2(33,-39),BELL+Vector2(-19,-18)]:
			world.draw_circle(point,17,Color("#ffb44455"))
			sprite(world,5,point+Vector2(0,11),23)
