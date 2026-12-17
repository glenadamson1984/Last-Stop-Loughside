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
const RECEIPTS := [
	"Rosie slips a receipt into your log. 'The parents brought slates. First breakfast here in years and not a drop of rain in the tea.'",
	"A second receipt, signed in blue crayon. 'Hugh put the glass in. We drew faces on the windows with our breath.'",
	"The third receipt has a red thread stitched through it. 'Our old scarf made six wee flags. One for each of us. See them above the door?'"
]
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
		repair_school(world,world.petition.breakfasts)
		for point: Vector2 in [SCHOOL+Vector2(-33,-39),SCHOOL+Vector2(33,-39),BELL+Vector2(-19,-18)]:
			world.draw_circle(point,17,Color("#ffb44455"))
			sprite(world,5,point+Vector2(0,11),23)


func repair_school(g, receipts: int) -> void:
	if receipts<1:
		return
	var ink := Color("#392f34")
	var shades := [Color("#484457"),Color("#504953"),Color("#655b58"),Color("#565363")]
	for side in [-1,1]:
		for row in 6:
			var start := SCHOOL+Vector2(side*(35+row*3)-14,-116+row*5)
			for col in 5:
				var p := start+Vector2(col*6-2*(row%2),0)
				var shade: Color=shades[(col*3+row*3+col*row)%4]
				g.draw_rect(Rect2(p,Vector2(6,6)),Color("#25202c"))
				g.draw_rect(Rect2(p+Vector2(0,1),Vector2(5,4)),shade)
				g.draw_rect(Rect2(p+Vector2(1,2),Vector2(4,2)),shade.lightened(0.09))
				g.draw_rect(Rect2(p+Vector2(0,4),Vector2(4,1)),Color("#938776"))
				g.draw_rect(Rect2(p+Vector2(4,1),Vector2(1,3)),shade.darkened(0.22))
				if (col*2+row)%5==0:
					g.draw_rect(Rect2(p+Vector2(1,3),Vector2(2,1)),Color("#938334"))
	if receipts<2:
		return
	for side in [-1,1]:
		var frame := SCHOOL+Vector2(side*46-8,-72)
		g.draw_rect(Rect2(frame,Vector2(17,30)),ink)
		for row in 3:
			for col in 2:
				var pane := frame+Vector2(1+col*8,1+row*10)
				g.draw_rect(Rect2(pane,Vector2(7,8)),Color("#e99543"))
				g.draw_rect(Rect2(pane+Vector2(1,2),Vector2(5,6)),Color("#ffdd85"))
				g.draw_line(pane+Vector2(1,4),pane+Vector2(4,1),Color("#fff5c5"))
	if receipts<3:
		return
	var door := SCHOOL-Vector2(11,60)
	g.draw_rect(Rect2(door,Vector2(22,40)),ink)
	for i in 5:
		var p := door+Vector2(1+i*4,1)
		g.draw_rect(Rect2(p,Vector2(4,38)),Color("#24444a"))
		g.draw_rect(Rect2(p,Vector2(3,37)),Color("#397068"))
		g.draw_rect(Rect2(p,Vector2(1,36)),Color("#58907a"))
	for y in [3,31]:
		g.draw_rect(Rect2(door+Vector2(1,y),Vector2(7,2)),ink)
		g.draw_rect(Rect2(door+Vector2(2,y),Vector2(1,1)),Color("#c19059"))
	g.draw_rect(Rect2(door+Vector2(6,9),Vector2(10,10)),ink)
	for y in [10,14]:
		for x in [7,11]:
			g.draw_rect(Rect2(door+Vector2(x,y),Vector2(3,3)),Color("#ffda85"))
	g.draw_circle(door+Vector2(18,24),2,ink)
	g.draw_circle(door+Vector2(18,23),1.5,Color("#ffc558"))
	var last := SCHOOL+Vector2(-32,-75)
	for i in 7:
		var p := SCHOOL+Vector2(-30+10*i,-75+roundf(7*sin(PI*i/6)))
		g.draw_line(last,p,ink)
		last=p
		if i==6:
			break
		var q := p+Vector2(2,1 if i<3 else -1)
		for y in 7:
			var w := 7-y
			var at := q+Vector2(floorf(y/2.0)+roundf(y*0.24*sin(g.time*3+i)),y)
			g.draw_rect(Rect2(at,Vector2(w+1,1)),ink)
			g.draw_rect(Rect2(at,Vector2(w,1)),Color("#ff7051") if y==1 else Color("#bc2941"))
