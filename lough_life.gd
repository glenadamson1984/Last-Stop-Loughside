extends RefCounted

const POOLS := [Vector2(411,260),Vector2(1193,321),Vector2(711,693),Vector2(-72,-493)]
const RUNS := [Vector2(610,337),Vector2(1010,253),Vector2(827,-87),Vector2(387,573),Vector2(950,656)]
const DUCK := [
	"..........###..",".........#hhw#.",".........#hh##.",".........#hhhoo",
	".........#ww#..","#..######.bb#..",".##llmmm#bbb#..",
	"..#lllmmbbbb#..","...#mmbbbbw#...","....#######...."]
const CHICK := [".....##..","....#yw#.","....#y##o","....#yy#.","#y###yy#.",".#ymyy#..","..####..."]
const TROUT := ["........##....","......##mm##..","h..###mmhmmm#.","hh#hhhmmhhm#w#",
	"h..#pppppppp#.","....##wwwww#..","......##......"]
const WATER := Color("#bce9e58c")
const PALETTE := {"#":Color("#1c3342"),"w":Color("#fff6d5"),"o":Color("#ffa62f"),
	"m":Color("#976749"),"b":Color("#aa7348"),"l":Color("#edbd73"),"h":Color("#996444"),
	"p":Color("#ee8766"),"y":Color("#f7cb4b")}

static func path(centre: Vector2,t: float) -> Vector2:
	return centre+Vector2(49*sin(t),26*sin(2*t)*0.78+12*cos(t))

static func flock(g,centre: Vector2,index: int) -> void:
	var season: int=g._season()
	var t: float=g.time*0.43+index*3.1+g._day()
	var lead := path(centre,t)
	# The whole brood turns away together before the hull reaches them.
	var side := -1 if index in [0,2] else 1
	var avoid := Vector2(0,side*39.0*(1.0-smoothstep(18.0,104.0,g.ferry.distance_to(lead))))
	var ducks := []
	for j in [4,4,3,2][season]:
		var phase: float= t-j*(0.37 if season==0 else 0.51)
		var at := path(centre,phase)+avoid
		at.y+=roundf(0.8*sin(g.time*3+j))
		ducks.append([at.round(),cos(phase)<0,j])
	ducks.sort_custom(func(a,b):return a[0].y<b[0].y)
	for duck in ducks:
		var at: Vector2=duck[0]
		var left: bool=duck[1]
		var chick: bool=season==0 and duck[2]!=0
		var width := 5 if chick else 8
		var tail := 1 if left else -1
		var palette := PALETTE.duplicate()
		if season>=2 and duck[2]==0:
			palette.h=Color("#178276")
			palette.l=Color("#aab7c2")
		for k in 2:
			var offset := Vector2((width+4+k*5)*tail,k*2)
			g.draw_rect(Rect2(at+offset,Vector2(4,1)),WATER)
		g.draw_rect(Rect2(at-Vector2(width-1,0),Vector2(width*2-2,2)),Color("#123e5766"))
		g._sprite_pixels(g,at-Vector2(width-1,7 if chick else 10),CHICK if chick else DUCK,palette,left)
		g.draw_rect(Rect2(at-Vector2(width,1),Vector2(width*2,1)),WATER)

static func leap(g,centre: Vector2,index: int) -> void:
	var t := fposmod(g.time+index*1.37,6.8+0.5*index)
	if t>1.45 or centre.distance_to(g.ferry)<47:
		return
	var direction := -1 if index%2 else 1
	var arc := minf(t/0.8,1.0)
	if arc<1:
		var at := centre+Vector2(direction*(arc-0.5)*43,-84*arc*(1.0-arc))
		var palette := PALETTE.duplicate()
		palette.h=Color("#9bc3b0")
		palette.m=Color("#41747a")
		g.draw_rect(Rect2(at.x-5,centre.y+1,10,2),Color("#1439516b"))
		g.draw_set_transform(at.round(),direction*atan2(84*(2*arc-1),43),Vector2.ONE)
		g._sprite_pixels(g,Vector2(-7,-3),TROUT,palette,direction<0)
		g.draw_set_transform(Vector2.ZERO)
	for end in [0,1]:
		var age: float= t-end*0.8
		if age<0 or age>0.65:
			continue
		var point := centre+Vector2(direction*(end-0.5)*43,0)
		g.draw_set_transform(point,0,Vector2(1,0.35))
		g.draw_arc(Vector2.ZERO,4+age*19,0,TAU,18,Color(WATER,0.8-age),2)
		g.draw_set_transform(Vector2.ZERO)
		if age<0.35:
			for k in [-1,1]:
				g.draw_rect(Rect2(point+Vector2(k*29*age,age*(age-0.35)*180),Vector2(2,2)),WATER)

static func draw(g,view: Rect2) -> void:
	if g._night()>0.75:
		return
	for i in POOLS.size():
		if view.grow(90).has_point(POOLS[i]) and (i!=3 or g.lost.unlocked()):
			flock(g,POOLS[i],i)
	for i in RUNS.size():
		if view.grow(30).has_point(RUNS[i]):
			leap(g,RUNS[i],i)
