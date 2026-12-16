extends RefCounted

const TITLE := "The Fog Line"
const MARKS := [Vector2(515,286),Vector2(992,-76),Vector2(1148,601)]
const TASKS := ["Light the West Pier buoy","Light the Beacon buoy","Light the Willow buoy","Three lights on the lough"]
const LOG := [
	"First lamp lit. A message scratched under the lid reads 'One for the folk who go out before the light.' There's a second buoy south of Beacon.",
	"Two lamps. 'One for the folk who come home after it.' There's a wee red flag painted beside the last mark, north of Willow Bank.",
	"Three lamps. 'And one for the one who waits up.' Your granny stitched this little flag. It's been waiting in the lamp box for you."
]
var lit := 0


func available(g) -> bool:
	return g.cafe_open and not g.legacy.pending() and g.works.ferry>=1


func active(g) -> bool:
	return available(g) and lit<3 and g.tracked==TITLE


func entry() -> Array:
	return [TITLE,TASKS[lit],lit==3,"The three lamps are lit. Granny's pennant flies on your ferry." if lit==3 else "Take the ferry out and follow the chart. Hold Shift or LB to slow down beside the brass lamp. Use E or A to light it."]


func near(g) -> bool:
	return available(g) and lit<3 and g.ferry.distance_to(MARKS[lit])<=53


func light(g) -> void:
	if g.velocity.length()>42:
		g._show_notice("Brake beside the buoy before lighting it")
		return
	g.velocity=Vector2.ZERO
	g._talk("THE FOG LINE   /   %d OF 3"%(lit+1),LOG[lit])
	lit+=1
	g.sound.play("bell",0.6,0.8+lit*0.18)
	if lit==3:
		if g.tracked==TITLE:
			g.tracked=""
		g.coins+=15
		g._show_notice("Harbour fund   •   15 coins and Granny's pennant")
	elif g.tracked=="" and g.pin==0 and g.mournes.tracking=="":
		g.tracked=TITLE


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
		if i<lit:
			for r in [22,14,9]:
				g.draw_circle(at-Vector2(0,18),r,Color("#ffcf521f"))
			for y in 4:
				g.draw_rect(Rect2(at+Vector2(-4+roundf(sin(g.time*3+y)*3),6+y*4),Vector2(8-y,2)),Color("#ffce6688"))


func pennant(g) -> void:
	if lit<3:
		return
	g.draw_rect(Rect2(-5,-34,1,24),g.INK)
	for i in 12:
		var y := -34+roundf(sin(g.time*5+i*0.45))+floori(i/4.0)
		g.draw_rect(Rect2(-6-i,y,1,7-floori(i/2.0)),Color("#ffd481") if i in [3,4] else Color("#f24646"))
