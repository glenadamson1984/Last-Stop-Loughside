extends RefCounted

const TITLE := "The Penny Ferry"
const LAUNCH := Vector2(-518,662)
const DESK := Vector2(240,83)
const TASKS := ["Ask Owen about the school","Bring Owen one log","Launch her at Mill Burn","Take the boat to school","The Penny Ferry has a home."]
const CLUES := [
	"Find Owen in Hazel Wood. He's working on something small enough to fit in a lunch tin.",
	"Bring a log from the woodlot or fell a tree with five axe swings. Owen is on Home Island.",
	"Try the model on the east bank of Mill Burn, by the bridge. You can launch her even if the bridge is out.",
	"Take the ferry to Eastshore Primary. Go up the centre aisle to the front of the classroom during school hours, 09:00 to 15:00.",
	"Visit the front desk at Eastshore Primary to hear the children's latest sailing announcements."
]
const SCENES := ["penny_burn","penny_school"]
const REPORT := ["All aboard for the coat hooks. Mind the deep end of the sink.","We've a delay at the pencil case. Someone's left a ruler across the channel.","Would the owner of the blue lunch tin please move it? You're blocking the Belfast boat."]
var step := 0


func available(g) -> bool:
	return g.cafe_open and not g.legacy.pending() and (step>0 or g.book.hearts.get("Owen",0)>=3)


func entry() -> Array:
	return [TITLE,TASKS[step],step==4,CLUES[step]]


func goal(g) -> Vector2:
	if step<2:
		return g.Town.position(11,g.minutes)
	return LAUNCH if step==2 else g.Civic.SCHOOL


func prompt(g) -> String:
	if step>=3 or not available(g) or g.player.distance_to(goal(g))>24:
		return ""
	if step==2:
		return "Launch the Penny Ferry"
	if step==1:
		return "Give Owen one log" if g.wood>0 else "Ask Owen where to find wood"
	return TASKS[0]


func meet(g) -> void:
	if step==2:
		g._start_scene(SCENES[0])
		return
	var gift: bool = g.Town.ferry_gift(g,"Owen")
	if step==0:
		step=1
		g.tracked=TITLE
		g.mournes.tracking=""
		g.pin=0
		g._talk("OWEN","Ronan's been drawing your boat from memory. He's got her down to a tee, bar the four funnels. Bring us a log and we'll make him one.")
	elif g.wood<1:
		g._talk("OWEN","Try the woodpile beside the mill. One log will do. I'd only make a mess of a second.")
	else:
		g.wood-=1
		step=2
		g._talk("OWEN","There now. A penny under the mast for ballast, same as your grandad taught me. Try her in the burn before you take her to school.")
	if gift:
		g._show_notice("Owen gave five coins for the ferry fund")


func school(g) -> String:
	if step<3 or g.inside.distance_to(DESK)>24:
		return ""
	if step==4:
		return "Read the sailing board"
	return "Show Ronan the ferry" if g.Civic.in_class(g.minutes) else "Read the school hours"


func present(g) -> void:
	if step==4:
		g._talk("PENNY FERRY",REPORT[g._day()%REPORT.size()])
	elif g.Civic.in_class(g.minutes):
		g._start_scene(SCENES[1])
	else:
		g._talk("EASTSHORE PRIMARY","Come back on a school day between nine and three. The children are away home.")


func complete(g, scene: String) -> void:
	if scene==SCENES[0] and step==2:
		step=3
		g._show_notice("Take the model to Eastshore Primary")
	elif scene==SCENES[1] and step==3:
		step=4
		if g.tracked==TITLE:
			g.tracked=""
		g.sound.play("bell")
		g._show_notice("The Penny Ferry now sails from the school desk")


func boat(o, at: Vector2, scale: float) -> void:
	o.draw_set_transform(at,0,Vector2.ONE*scale)
	o.draw_rect(Rect2(-13,-6,26,4),Color("#482734"))
	o.draw_rect(Rect2(-11,-3,22,3),Color("#482734"))
	o.draw_rect(Rect2(-11,-5,22,2),Color("#e05a36"))
	o.draw_rect(Rect2(-9,-3,18,2),Color("#ac3d32"))
	o.draw_rect(Rect2(-6,-12,13,6),Color("#ffebb0"))
	o.draw_rect(Rect2(-7,-13,15,2),Color("#66394a"))
	for x in [-5,0,4]:
		o.draw_rect(Rect2(x,-10,2,3),Color("#236679"))
	o.draw_rect(Rect2(-4,-17,3,4),Color("#403d57"))
	o.draw_rect(Rect2(-4,-16,3,2),Color("#ffab49"))
	o.draw_rect(Rect2(8,-16,1,10),Color("#573337"))
	o.draw_rect(Rect2(9,-16,4,2),Color("#e9623d"))
	o.draw_rect(Rect2(-11,-4,4,1),Color("#ffbc78"))
	for x in [-8,7]:
		o.draw_rect(Rect2(x,-6,3,3),Color("#393443"))
		o.draw_rect(Rect2(x+1,-5,1,1),Color("#ffa864"))
	for x in [-5,0,4]:
		o.draw_rect(Rect2(x,-10,1,2),Color("#86cdc6"))
	o.draw_set_transform(Vector2.ZERO)


func film(g, beat: Array, pan: float) -> void:
	var o=g.overlay
	if g.chapter.scene==SCENES[0]:
		o.draw_rect(Rect2(0,0,960,540),Color("#1b646d"))
		for i in 77:
			var x := fposmod(i*193+g.time*(15+i%11),1024)-48
			o.draw_rect(Rect2(x,i*47%365,23+i%28,4),Color("#4cb5ac"))
		var at := Vector2(300+g.chapter.beat*160+pan*160,245+roundf(sin(g.time*3)*6))
		o.draw_rect(Rect2(at+Vector2(-127,-3),Vector2(256,12)),Color("#ace8ca"))
		for i in 12:
			var drift := roundf(11*sin(g.time*3+i))
			var width := 185-i*8
			o.draw_rect(Rect2(at+Vector2(-width*0.5+drift,12+i*7),Vector2(width,4)),Color("#4528497f" if i<5 else "#ffe9a63b"))
		for i in 8:
			var x := fposmod(i*193-g.time*28,1040)-40
			var y := 24+i*71%300
			o.draw_rect(Rect2(x,y,25,11),Color("#ae592c"))
			o.draw_rect(Rect2(x+5,y-6,16,19),Color("#eba747"))
			o.draw_rect(Rect2(x-6,y+4,25,3),Color("#ac6432"))
		boat(o,at,9)
	else:
		o.draw_texture_rect(g.Civic.CLASSROOM,Rect2(0,0,960,376),false)
		for i in 6:
			o.draw_set_transform(Vector2(160+i*128,266),0,Vector2(4,4))
			g._draw_avatar(Vector2.ZERO,Vector2.DOWN,0,o,25+i)
		o.draw_set_transform(Vector2.ZERO)
		o.draw_rect(Rect2(0,254,960,116),Color("#995233"))
		o.draw_rect(Rect2(0,255,960,9),Color("#edb568"))
		for i in 38:
			o.draw_rect(Rect2((i*379)%960,268+i*17%94,50+i*3,3),Color("#6c352c80"))
		boat(o,Vector2(398+g.chapter.beat*64+pan*64,326),5)
	g._draw_story(beat[0],beat[1])
