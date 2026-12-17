extends RefCounted

const ART := preload("res://art/civic.png")
const CLASSROOM := preload("res://art/classroom.png")
const SCHOOL := Vector2(2640,208)
const MERCHANT := Vector2(1744,-34)
const STATION := Vector2(2690,542)
const DOORS := [SCHOOL,MERCHANT,STATION]
const TITLES := ["Eastshore Primary","Builders' merchants","Police station"]
const REGIONS := [Rect2(0,170,514,728),Rect2(516,250,521,649),Rect2(1045,224,490,680)]
const ROADS := [Rect2(2628,202,24,74),Rect2(1729,-41,235,32),Rect2(2677,531,25,54)]
const NAMES := ["Erin","Conor","Lucy","Tara","Ben","Ronan"]
const TALES := [
	"Miss says you can tell the time by the ferry. Does that mean it's always ten past the pier?",
	"Me da says he's walked to school uphill both ways. I've checked. He's telling stories.",
	"I drew the ferry in art. Miss put it on the wall upside down, so it's a submarine now.",
	"I've got a conker in my pocket that's won fourteen matches. Two of them were fair.",
	"There's a gull that knows the dinner bell. He gets in the queue ahead of me.",
	"Grandad said the bridge had a troll. Turns out it's just Owen looking for his glasses."
]
const HOMES := [Vector2(1793,207),Vector2(2065,207),Vector2(2362,207),Vector2(1864,546),Vector2(2144,546),Vector2(2583,546)]
const DESKS := [Vector2(94,79),Vector2(157,79),Vector2(323,79),Vector2(386,79),Vector2(125,129),Vector2(355,129)]


static func blocked(p: Vector2) -> bool:
	if Rect2(48,176,66,33).has_point(p):
		return true
	for door: Vector2 in DOORS:
		if Rect2(door-Vector2(69,80),Vector2(138,71)).has_point(p):
			return true
	return false


static func reserved(p: Vector2) -> bool:
	for door: Vector2 in DOORS:
		if p.distance_to(door)<110:
			return true
	return false


static func weekday(day: int) -> bool:
	# Day zero is Friday.
	return day%7 not in [1,2] and day%112 not in preload("res://festivals.gd").DATES


static func in_class(minutes: float) -> bool:
	var clock := fposmod(minutes,1440)
	return weekday(floori(minutes/1440)) and clock>=540 and clock<900


static func pupil(i: int, minutes: float) -> Vector2:
	return commute(i,minutes)[0]


static func commute(i: int, minutes: float) -> Array:
	if not weekday(floori(minutes/1440)):
		return [Vector2.INF,Vector2.DOWN,0.0]
	var clock := fposmod(minutes,1440)
	var start := 480+i*2
	var trip := (clock-start)/48.0
	if clock>=900:
		trip = 1.0-(clock-900-i*2)/48.0
	if trip<0 or trip>1:
		return [Vector2.INF,Vector2.DOWN,0.0]
	var home: Vector2 = HOMES[i]
	var path := PackedVector2Array([home])
	if i>=3:
		path.append(Vector2(home.x,578+i))
		path.append(Vector2(1950+i,578+i))
		path.append(Vector2(1950+i,271+4*i))
	else:
		path.append(Vector2(home.x,271+4*i))
	path.append(Vector2(2634+2*i,271+4*i))
	path.append(SCHOOL)
	var length := 0.0
	for k in range(1,path.size()):
		length += path[k-1].distance_to(path[k])
	var travelled := maxf(0.0,length-(1.0-trip)*48*42.0)
	if travelled==0:
		return [home,Vector2.DOWN,0.0]
	var left := travelled
	for k in range(1,path.size()):
		var segment := path[k-1].distance_to(path[k])
		if left<=segment:
			var facing := path[k-1].direction_to(path[k])
			return [path[k-1].move_toward(path[k],left).round(),-facing if clock>=900 else facing,travelled]
		left-=segment
	return [SCHOOL,Vector2.UP,0.0]


static func child(g, i: int, at: Vector2, direction: Vector2, stride := 0.0) -> void:
	var uniform := {"#":Color("#342035"),"t":Color("#1c514e"),"g":g.GOLD,"w":g.IVORY,"r":Color("#b54439"),
		"h":Color(["6b3e2e","c47c3b","e2bc69","432a25","704728","35251d"][i])}
	var side := absf(direction.x)>absf(direction.y)
	var left := direction.x<0
	var back := not side and direction.y<0
	var bounce: int=absi([0,1,0,-1][int(stride/9)%4])
	g.draw_set_transform(at.round(),0,Vector2.ONE*[0.82,0.83,0.79,0.84,0.76,0.81][i])
	g._draw_avatar(Vector2.ZERO,direction,stride,g,25+i)
	var head := Vector2(-7,-23-bounce)
	if not side and not back:
		g._sprite_pixels(g,head+Vector2(4,12),["wwggww",".wggw.","..gg..","..tt..","..gg.."],uniform,false)
	if g.room==g.Room.OUTSIDE:
		var satchel := ["..####..",".#rrrr#.","#rggggr#","#rrwwrr#","#rrrrrr#","#r####r#","#rrrrrr#",".######."]
		if side:
			satchel=[".##.","#rr#","#gg#","#rr#","#rr#","#rr#","#rr#",".##."]
		if side or back:
			g._sprite_pixels(g,head+Vector2((12 if left else -2) if side else 3,12),satchel,uniform,left)
	match i:
		0:
			g._sprite_pixels(g,head+Vector2(8 if left else -1,2),["rr..rr","rrwwrr","rr..rr",".r..r."],uniform,left)
		1:
			if not side and not back:
				g._sprite_pixels(g,head+Vector2(2,6),[".###..###.","#...##...#","#...##...#",".###..###."],uniform,false)
		2:
			g._sprite_pixels(g,head+Vector2(11 if left else -3,3),[".###.","#hhh#","#hhh#",".#hh#",".#hh#",".#gg#","..#h#","...##"],uniform,left)
		3:
			g._sprite_pixels(g,head+Vector2(2,-2),[".##.##.##.","#hh#hh#hh#","#hhhhhhhh#",".hhhhh.hh."],uniform,false)
			g._sprite_pixels(g,head+Vector2(10 if left else 0,3),[".ww.","wggw",".ww."],uniform,false)
		4:
			g._sprite_pixels(g,head-Vector2(0,1),["....######....","..##ttggtt##..",".#ttttggtttt#.",".############.","....#ttttttt##"],uniform,left)
		5:
			g._sprite_pixels(g,head+Vector2(4,-2),[".#...#.","#hh#hh#",".hhhhh."],uniform,left)
			g.draw_rect(Rect2(head+Vector2(1,12),Vector2(12,2)),Color("#b64e39"))
	g.draw_set_transform(Vector2.ZERO)


static func school_clock(g,centre: Vector2,scale_factor: Vector2) -> void:
	g.draw_set_transform(centre,0,scale_factor)
	g.draw_circle(Vector2.ZERO,12.4,Color("#543332"))
	g.draw_circle(Vector2.ZERO,11.6,Color("#ffdfab"))
	for tick in 12:
		var axis := Vector2.UP.rotated(tick*TAU/12)
		g.draw_line(axis*10.8,axis*(8.5 if tick%3==0 else 9.7),Color("#673827"),1)
	g.draw_line(Vector2.ZERO,Vector2.UP.rotated(TAU*fposmod(g.minutes,720)/720)*6,g.INK,1.6)
	g.draw_line(Vector2.ZERO,Vector2.UP.rotated(TAU*fposmod(g.minutes,60)/60)*9,g.INK,1)
	g.draw_circle(Vector2.ZERO,1.3,Color("#9a4428"))
	g.draw_set_transform(Vector2.ZERO)


static func draw(g) -> void:
	var view: Rect2 = g._visible_area().grow(155)
	for i in 3:
		var door: Vector2 = DOORS[i]
		if view.has_point(door):
			g.draw_texture_rect_region(ART,Rect2(door-Vector2(73,147),Vector2(146,141)),REGIONS[i])
			if i==0:
				school_clock(g,SCHOOL+Vector2(0,-94),Vector2(1,0.76))
			if i==0 and g.bell_case in [1,2,3,4]:
				g.draw_rect(Rect2(door-Vector2(8,123),Vector2(16,14)),Color("#281e1c"))
				g.draw_line(door-Vector2(0,123),door-Vector2(0,118),Color("#b09274"),2)
			for side in [-1,1]:
				g._draw_hedge(door+Vector2(side*82,-1))
	for i in 6:
		var pose := commute(i,g.minutes)
		if pose[0].is_finite() and view.has_point(pose[0]):
			child(g,i,pose[0],pose[1],pose[2])


static func next_class(g) -> String:
	var day: int=g._day()
	if weekday(day) and fposmod(g.minutes,1440)<540:
		return "Class starts today at 09:00"
	for offset in range(1,8):
		if weekday(day+offset):
			return "Next class   •   %s, day %d at 09:00"%[g.RoundBook.DAYS[(day+offset)%7],(day+offset)%112+1]
	return "Weekdays   •   09:00 to 15:00"


static func desk(g, at: Vector2, i: int) -> void:
	var edge := Color("#432634")
	g.draw_rect(Rect2(at+Vector2(-23,7),Vector2(48,6)),Color("#64322768"))
	for x in [-20,16]:
		g.draw_rect(Rect2(at+Vector2(x,5),Vector2(5,7)),edge)
		g.draw_rect(Rect2(at+Vector2(x+1,6),Vector2(2,5)),Color("#9c5231"))
	g.draw_rect(Rect2(at+Vector2(-22,-6),Vector2(44,15)),edge)
	g.draw_rect(Rect2(at+Vector2(-21,-5),Vector2(42,13)),Color("#89472f"))
	g.draw_rect(Rect2(at+Vector2(-20,5),Vector2(40,2)),Color("#ac6034"))
	for row in 3:
		var p := at+Vector2(-21,-5+row*3)
		g.draw_rect(Rect2(p,Vector2(42,3)),Color("#d78b46") if row!=1 else Color("#c87b3f"))
		g.draw_rect(Rect2(p,Vector2(42,1)),Color("#ffc16c") if row==0 else Color("#eea857"))
		for n in 3:
			g.draw_rect(Rect2(p+Vector2((i*9+row*7+n*13)%36,2),Vector2(5,1)),Color("#a85a37"))
	for x in [-19,17]:
		g.draw_rect(Rect2(at+Vector2(x,5),Vector2(2,2)),edge)
		g.draw_rect(Rect2(at+Vector2(x,5),Vector2.ONE),g.GOLD)
	var page := at+Vector2(-10,-5)
	g.draw_rect(Rect2(page+Vector2(0,1),Vector2(16,8)),Color("#774132"))
	g.draw_rect(Rect2(page,Vector2(16,8)),Color("#ffe3a5"))
	for x in [0,8]:
		g.draw_rect(Rect2(page+Vector2(x,0),Vector2(7,7)),g.IVORY)
		for y in [1,3,5]:
			g.draw_rect(Rect2(page+Vector2(x+1,y),Vector2(4+(y+i)%2,1)),Color("#a5b4b4"))
	if g.petition.names & (1<<i):
		g.draw_line(page+Vector2(9,4),page+Vector2(11,6),Color("#126551"),1)
		g.draw_line(page+Vector2(11,6),page+Vector2(15,1),Color("#126551"),1)
	var pen := at+Vector2(9,2)
	g.draw_line(pen,pen+Vector2(7,-5),edge,2)
	g.draw_line(pen,pen+Vector2(6,-5),g.GOLD,1)
	g.draw_rect(Rect2(at+Vector2(15,-4),Vector2(2,2)),Color("#c74646"))


static func classroom(g) -> void:
	g.draw_texture_rect(CLASSROOM,Rect2(0,0,480,188),false)
	g.library.box(g)
	school_clock(g,Vector2(355,19),Vector2(0.86,0.8))
	if g.seals.voyages:
		g.draw_rect(Rect2(267,21,30,26),g.IVORY)
		g.seals.seal(g,g,Vector2(281,41),(g.seals.voyages+1)%3,1,true)
		g.draw_circle(Vector2(282,22),1.5,Color("#bb3428"))
	for i in 6:
		var at: Vector2 = DESKS[i]
		if in_class(g.minutes):
			child(g,i,at,Vector2.DOWN)
			if g.petition.unsigned(i):
				g.draw_circle(at-Vector2(0,26),4,g.INK)
				g.draw_circle(at-Vector2(0,26),3,g.GOLD)
		desk(g,at,i)
		if g.fields.club:
			var pot := at+Vector2(-16,-5)
			g.fields.shoot(g,pot,4+floori(g.fields.HEIGHTS[i]/4.0),1)
			g.draw_rect(Rect2(pot-Vector2(3,0),Vector2(7,6)),Color("#713030"))
			g.draw_rect(Rect2(pot-Vector2(2,0),Vector2(5,5)),Color("#cf5835"))
			g.draw_rect(Rect2(pot-Vector2(4,1),Vector2(9,2)),Color("#f09248"))
	if g.penny.step>=3:
		g.draw_rect(Rect2(216,68,48,9),Color("#8d5137"))
		g.draw_rect(Rect2(216,68,48,3),Color("#e6ae6e"))
		if g.penny.step==4:
			g.penny.boat(g,Vector2(240,70),1)
		else:
			g.draw_circle(Vector2(240,60),4,g.GOLD)
	g._draw_person(g.inside)


static func obstacle(at: Vector2) -> bool:
	for desk: Vector2 in DESKS:
		if absf(desk.x-at.x)<25 and absf(desk.y-at.y)<13:
			return true
	return false


static func near_child(g) -> int:
	if g.room==g.Room.SCHOOL and not in_class(g.minutes):
		return -1
	for i in 6:
		if g.room==g.Room.SCHOOL:
			if g.inside.distance_to(DESKS[i])<30:
				return i
		elif g.player.distance_to(pupil(i,g.minutes))<17:
			return i
	return -1


static func destinations(g, sites: Array) -> void:
	for i in 3:
		sites.append([TITLES[i],DOORS[i],g.EAST_BERTH])


static func icons(g,origin: Vector2,factor: float) -> void:
	for i in 3:
		var h: float = [15,28,42,54][g.zoom_level]
		g.overlay.draw_texture_rect_region(ART,Rect2(origin+DOORS[i]*factor-Vector2(h*0.5,h),Vector2(h,h)),REGIONS[i])
