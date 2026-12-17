extends RefCounted

const SCENE := "lamp_box"
const TITLE := "The Fog Line"
const MARKS := [Vector2(515,286),Vector2(992,-76),Vector2(1148,601)]
const TASKS := ["Light the West Pier buoy","Light the Beacon buoy","Light the Willow buoy","Three lights on the lough"]
const LOG := [
	"First lamp lit. A message scratched under the lid reads 'One for the folk who go out before the light.' There's a second buoy south of Beacon.",
	"Two lamps. 'One for the folk who come home after it.' There's a wee red flag painted beside the last mark, north of Willow Bank."
]
var lit := 0


func available(g) -> bool:
	return g.cafe_open and not g.legacy.pending() and g.works.ferry>=1


func active(g) -> bool:
	return available(g) and lit<3 and g.tracked==TITLE


func offer(g) -> bool:
	return (g.stage==g.Stage.SAILING and g.ferry.distance_to(g.WEST_BERTH)<60
		and available(g) and lit<3 and not g.festival.racing(g)
		and g.pin==0 and g.mournes.tracking=="" and g.tracked in ["",g.petition.TITLE])


func entry() -> Array:
	return [TITLE,TASKS[lit],lit==3,"The three lamps are lit. Granny's pennant flies on your ferry." if lit==3 else "Take the ferry out and follow the chart. Hold Shift or LB to slow down beside the brass lamp. Use E or A to light it."]


func near(g) -> bool:
	return available(g) and lit<3 and g.ferry.distance_to(MARKS[lit])<=53


func light(g) -> void:
	if g.velocity.length()>42:
		g._show_notice("Brake beside the buoy before lighting it")
		return
	g.velocity=Vector2.ZERO
	if lit==2:
		g._start_scene(SCENE)
		g.sound.play("bell",0.6,1.34)
		return
	g._talk("THE FOG LINE   /   %d OF 3"%(lit+1),LOG[lit])
	lit+=1
	g.sound.play("bell",0.6,0.8+lit*0.18)
	if g.tracked=="" and g.pin==0 and g.mournes.tracking=="":
		g.tracked=TITLE


func finish(g) -> void:
	if lit!=2:
		return
	lit=3
	if g.tracked==TITLE:
		g.tracked=g.petition.TITLE if g.petition.started and not g.petition.renewed else ""
	g.coins+=15
	g._show_notice("Harbour fund   •   15 coins and Granny's pennant")


func chart(g, origin: Vector2, factor: float) -> void:
	if not available(g):
		return
	var o=g.overlay
	for i in 3:
		var at: Vector2 = origin+MARKS[i]*factor
		if i<2 and active(g):
			o.draw_dashed_line(at,origin+MARKS[i+1]*factor,Color("#ffe6a285"),2,5)
		o.draw_circle(at,6,g.INK)
		o.draw_circle(at,4,g.GOLD if i<lit else Color("#a5cddd"))
		o.draw_rect(Rect2(at+Vector2(-1,-9),Vector2(2,7)),g.IVORY)


func film(g, beat: Array, pan: float) -> void:
	var o=g.overlay
	var clock: float = g.time
	var shift: float = (g.chapter.beat+pan)*16
	for i in 32:
		var sky := Color("#343c6a").lerp(Color("#ffa068"),i/31.0)
		o.draw_rect(Rect2(0,i*5,960,5),sky)
	var sun := Vector2(704-shift,127)
	for radius in [83,64,49]:
		o.draw_circle(sun,radius,Color("#ffd88020"))
	o.draw_circle(sun,35,Color("#ffe4a0"))
	for layer in 2:
		for x in range(0,960,4):
			var k := x+layer*151+shift*(1+layer)
			var y := 128+26*layer+floori(17*sin(k*0.015)+6*sin(k*0.049)+3*sin(k*0.12))
			if k>555 and k<810 and layer==0:
				y+=21
			o.draw_rect(Rect2(x,y,4,191-y),Color("#765571" if layer==0 else "#393951"))
	for i in 16:
		var x := roundf(62+i*24-shift*1.6)
		var y := 158+(i*19)%12
		o.draw_rect(Rect2(x,y,23,22),Color("#332f49"))
		o.draw_rect(Rect2(x+6,y-6,11,6),Color("#332f49"))
		o.draw_rect(Rect2(x+6,y+6,5,6),Color("#ffce79"))
	var cottage_x := roundf(848-shift*1.6)
	o.draw_rect(Rect2(cottage_x,146,78,35),Color("#66485a"))
	o.draw_rect(Rect2(cottage_x+57,111,10,27),Color("#3a3042"))
	for row in 9:
		o.draw_rect(Rect2(cottage_x+13-3*row,123+3*row,52+6*row,3),Color("#392e44"))
	for i in 3:
		var window := Vector2(cottage_x+15+i*24,162)
		o.draw_rect(Rect2(window-Vector2(7,8),Vector2(14,17)),g.INK)
		if g.chapter.beat==2 and g.chapter.elapsed>=0.2+0.48*i:
			for radius in [23,15,10]:
				o.draw_circle(window,radius,Color("#ffc45e35"))
			o.draw_rect(Rect2(window-Vector2(5,6),Vector2(10,13)),Color("#ffe093"))
			o.draw_rect(Rect2(window-Vector2(1,6),Vector2(2,13)),Color("#a66649"))
	for i in 12:
		var x := fposmod(i*157+clock*7,1260)-300
		o.draw_rect(Rect2(x,83+i*9,281,7),Color("#ffdbcb29"))
	o.draw_rect(Rect2(0,180,960,360),Color("#204258"))
	for i in 42:
		var y := 180+i*5
		o.draw_rect(Rect2(0,y,960,5),Color("#885769").lerp(Color("#13334b"),i/41.0))
		var wave := roundf(21*sin(i*1.6+clock*2))
		o.draw_rect(Rect2(sun.x-44+wave,y,88,3),Color("#ffbe75ad"))
		for j in 8:
			var x := fposmod(i*73+j*139-clock*(4+i*0.2),1040)-80
			o.draw_rect(Rect2(x,y+1,19+(i*j)%53,2),Color("#efc7b142"))
	for i in 3:
		var p := Vector2(154+341*i-shift,226+i*36+roundf(sin(clock*2+i)*3))
		o.draw_rect(Rect2(p.x-5,p.y-32,10,32),g.INK)
		o.draw_rect(Rect2(p.x-15,p.y-8,30,10),Color("#9d413a"))
		for r in [38,22,12]:
			o.draw_circle(p-Vector2(0,29),r,Color("#ffcd532f"))
		o.draw_rect(Rect2(p.x-5,p.y-35,10,12),Color("#fff6a5"))
		for j in 5:
			o.draw_rect(Rect2(p.x-8+roundf(sin(clock*2+j)*6),p.y+6+j*5,16,2),Color("#ffd07fab"))
	var hull := Vector2(207+shift*8,292+roundf(sin(clock*2)*4))
	for j in 7:
		o.draw_rect(Rect2(hull.x-107-j*8,hull.y+35+j*4,178-j*16,3),Color("#ffead161"))
	o.draw_texture_rect_region(g.FERRY_ART,Rect2(hull-Vector2(105,105),Vector2(210,186)),Rect2(0,512,512,512))
	if g.chapter.beat>0:
		o.draw_set_transform(hull,0,Vector2(3,3))
		flag(o,clock)
		o.draw_set_transform(Vector2.ZERO)
	g._draw_story(beat[0],beat[1].replace("{name}",g.player_name))


func window_lights(g) -> void:
	var hour := fposmod(g.minutes,1440)/60.0
	if lit<3 or (hour>=7 and hour<18):
		return
	var sill: Vector2 = g.COTTAGE_DOOR+Vector2(27,-32)
	for i in 3:
		var p := sill+Vector2(4*i-4,0)
		var h := 3 if i==1 else 2
		g.draw_circle(p-Vector2(0,h),6+sin(g.time*3+i),Color("#ff9b2a35"))
		g.draw_rect(Rect2(p+Vector2(-1,-h),Vector2(2,h)),Color("#fff4be"))
		g.draw_rect(Rect2(p+Vector2(-1,-h-2),Vector2(2,2)),Color("#ff8726"))
		g.draw_rect(Rect2(p+Vector2(0,-h-2),Vector2(1,2)),Color("#fffcde"))


func draw(g) -> void:
	if not available(g):
		return
	for i in 3:
		var at: Vector2 = MARKS[i]
		if not g._visible_area().grow(48).has_point(at):
			continue
		at.y+=roundf(sin(g.time*2.6+i)*2)
		g.draw_arc(at+Vector2(0,2),15,0.25,2.9,14,Color("#88cfc6"),1)
		g.draw_rect(Rect2(at+Vector2(-10,-5),Vector2(20,7)),g.INK)
		g.draw_rect(Rect2(at+Vector2(-8,-5),Vector2(16,5)),Color("#c04c35"))
		g.draw_rect(Rect2(at+Vector2(-6,-8),Vector2(12,4)),Color("#ffe3a5"))
		g.draw_rect(Rect2(at+Vector2(-3,-16),Vector2(6,9)),g.INK)
		g.draw_rect(Rect2(at+Vector2(-5,-23),Vector2(10,11)),g.INK)
		g.draw_rect(Rect2(at+Vector2(-3,-21),Vector2(6,7)),g.GOLD if i<lit else Color("#528692"))
		g.draw_rect(Rect2(at+Vector2(-6,-24),Vector2(12,2)),Color("#de8848"))
		for side in [-1,1]:
			g.draw_line(at+Vector2(3*side,-13),at+Vector2(7*side,-5),Color("#512d32"),1)
			g.draw_rect(Rect2(at+Vector2(4*side-1,-21),Vector2(2,8)),Color("#ba6d36"))
			g.draw_rect(Rect2(at+Vector2(7*side-1,-4),Vector2(2,2)),Color("#ffac55"))
		g.draw_rect(Rect2(at+Vector2(-7,-1),Vector2(14,2)),Color("#782f34"))
		g.draw_rect(Rect2(at+Vector2(-7,-5),Vector2(9,1)),Color("#ff9760"))
		g.draw_rect(Rect2(at+Vector2(-3,-26),Vector2(6,2)),g.INK)
		g.draw_rect(Rect2(at+Vector2(-2,-26),Vector2(3,2)),g.GOLD)
		g.draw_rect(Rect2(at+Vector2(-5,-24),Vector2(6,1)),Color("#ffda83"))
		g.draw_rect(Rect2(at+Vector2(-2,-20),Vector2(1,4)),Color("#fff8bc" if i<lit else "#9ad9cb"))
		if i<lit:
			for r in [22,14,9]:
				g.draw_circle(at-Vector2(0,18),r,Color("#ffcf521f"))
			for y in 4:
				g.draw_rect(Rect2(at+Vector2(-4+roundf(sin(g.time*3+y)*3),6+y*4),Vector2(8-y,2)),Color("#ffce6688"))


func pennant(g) -> void:
	if lit<3:
		return
	flag(g,g.time)


func flag(g, clock: float) -> void:
	g.draw_rect(Rect2(-5,-34,1,24),Color("#142832"))
	for i in 12:
		var y := -34+roundf(sin(clock*5+i*0.45))+floori(i/4.0)
		g.draw_rect(Rect2(-6-i,y,1,7-floori(i/2.0)),Color("#ffd481") if i in [3,4] else Color("#f24646"))
