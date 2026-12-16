extends RefCounted

const TITLE := "The Letter That Grew"
const HOME := Vector2(92,246)
const WILLOW := Vector2(788,1081)
const TASKS := ["Ask Aoife about the envelope","Find the tin by West Pier","Show the label to Ciaran","Find the Willow Bank garden","Bring the reply to Aoife","The two gardens are growing"]
const CLUES := [
	"Aoife keeps an old envelope in her apron. Ask her about it on Market Street.",
	"Look in the grass between the lane and the shop, west of the bicycle. Follow the little blue ribbon.",
	"Find Ciaran in Eastshore. He used to carry letters to the woman whose name is on the tin.",
	"From the shelter, walk south past the old willow. Look west of the path opposite the red postbox.",
	"Take the pressed flower to Aoife in Eastshore. There's handwriting on the back of the paper.",
	"Aoife leaves one packet of wheat seed at each garden every Friday. Lift it any day that week."
]
var step := 0
var taken := [-1,-1]


func save() -> Dictionary:
	return {"step":step,"taken":taken.duplicate()}


func restore(data: Dictionary) -> void:
	step=clampi(data.get("step",0),0,5)
	taken=data.get("taken",[-1,-1]).duplicate()


func available(g) -> bool:
	return g.cafe_open and not g.legacy.pending() and (step>0 or g.book.hearts.get("Aoife",0)>=2)


func entry() -> Array:
	return [TITLE,TASKS[step],step==5,CLUES[step]]


func berth(g) -> Vector2:
	if step==1:
		return g.WEST_BERTH
	return g.Chapter.BERTH if step==3 else g.EAST_BERTH


func goal(g) -> Vector2:
	if step==1:
		return HOME
	if step==3:
		return WILLOW
	return g.Town.position(9 if step==2 else 10,g.minutes)


func garden(g) -> int:
	for i in 2:
		if g.player.distance_to([HOME,WILLOW][i])<22:
			return i
	return -1


func prompt(g) -> String:
	if not available(g):
		return ""
	if step==5:
		var i := garden(g)
		if i<0:
			return ""
		return "Take Aoife's wheat seed" if taken[i]!=floori(g._day()/7.0) else ("Read May’s letter again" if i==1 else "Read the garden sign")
	if g.player.distance_to(goal(g))>=23:
		return ""
	return ["Ask about the blue envelope","Open the biscuit tin","Show Ciaran the label","Unfold the pressed flower","Give Aoife the reply"][step]


func meet(g) -> void:
	if step==3:
		g._start_scene("may_letter")
		return
	if step==5:
		var i := garden(g)
		var week := floori(g._day()/7.0)
		if i<0:
			return
		if taken[i]==week and i==1:
			g.chapter.start("may_letter")
		elif taken[i]==week:
			g._talk("THE SEED POST","One packet per garden. Fresh on Fridays. If a sparrow tells you otherwise, he's had his.")
		elif g._space():
			taken[i]=week
			g.seeds+=1
			g.sound.play("bell")
			g._show_notice("Wheat seed +1   •   From Aoife's garden")
		return
	var who : String = ["Aoife","WEST PIER","Ciaran","WILLOW BANK","Aoife"][step]
	var gift: bool = who in ["Aoife","Ciaran"] and g.Town.ferry_gift(g,who)
	var line : String = [
		"Mam used to post me pansy seeds in blue envelopes. I found one she never sent. It says 'Start at the tin by West Pier.' Will you look?",
		"A blue ribbon round a rusty tin. Inside, a label in pencil. 'To May, from your wee Aoife.' There's a postmark over a child's drawing of a flower.",
		"That's my first stamp! May had me post every drawing back to her wee girl. Only your man here forgot the last one. Try under the willow opposite the postbox.",
		"", # The drawing plays as a scene.
		"I was away at college. Every time I came off the boat she stood there waving like mad. We'll grow a crowd at both stops. I'll leave wheat seed there on Fridays."
	][step]
	if step==0:
		g.tracked=TITLE
		g.mournes.tracking=""
		g.pin=0
	step+=1
	if step==5:
		if g.tracked==TITLE:
			g.tracked=""
		g.sound.play("bell")
	g._talk(who.to_upper(),line)
	if gift:
		g._show_notice(who+" gave five coins for the ferry fund")


func draw(g) -> void:
	if step==0:
		return
	for i in 2:
		var p: Vector2 = [HOME,WILLOW][i]
		if step<5 and step!=1+2*i:
			continue
		g.draw_set_transform(p)
		g.draw_rect(Rect2(-10,-2,21,4),Color("#435126"))
		g.draw_rect(Rect2(-8,-8,16,8),Color("#633c31"))
		g.draw_rect(Rect2(-7,-7,14,5),Color("#c87943"))
		g.draw_rect(Rect2(-9,-9,18,3),Color("#ffd48b"))
		g.draw_rect(Rect2(-2,-9,4,9),Color("#3273ad"))
		g.draw_rect(Rect2(-1,-9,2,8),Color("#74dcf2"))
		if step<5 or taken[i]!=floori(g._day()/7.0):
			var y := -19+roundi(sin(g.minutes*3.0))
			g.draw_rect(Rect2(-6,y,12,9),g.INK)
			g.draw_rect(Rect2(-5,y+1,10,7),g.IVORY)
			g.draw_rect(Rect2(-2,y+3,4,3),Color("#bb5340"))
		if step==5:
			var petals := [Color("#ac76e7"),Color("#e576b8"),Color("#ef893a"),Color("#a1cfff")]
			for side in [-1,1]:
				for n in 6:
					var f := Vector2(side*(10+n*3),[1,-3,2,-2,3,1][n])
					g.draw_rect(Rect2(f-Vector2(4,2),Vector2(8,3)),Color("#395833"))
					g.draw_rect(Rect2(f-Vector2(3,3),Vector2(6,5)),Color("#306039"))
					g.draw_rect(Rect2(f-Vector2(2,5),Vector2(3,5)),Color("#9ac84a"))
					var petal: Color = petals[g._season()]
					f.y-=6
					for d in [Vector2(-1,-1),Vector2(1,-1),Vector2(-2,1),Vector2(2,1),Vector2(0,2)]:
						g.draw_rect(Rect2(f+d-Vector2.ONE,Vector2(3,3)),petal.darkened(0.45))
					for d in [Vector2(-1,-1),Vector2(1,-1),Vector2(-2,1),Vector2(2,1),Vector2(0,2)]:
						g.draw_rect(Rect2(f+d-Vector2.ONE,Vector2(2,2)),petal.lightened(0.35 if d.y<0 else 0.1))
					g.draw_rect(Rect2(f,Vector2(1,1)),Color("#ffdd5d"))
		g.draw_set_transform(Vector2.ZERO)


# Aoife's drawing uses a coarse crayon grid on ruled paper.
func pansy(o, at: Vector2, hat: bool, shade: Color, phase: float) -> void:
	o.draw_set_transform(at)
	var ink := Color("#56396b")
	var leaf := Color("#43875c")
	o.draw_rect(Rect2(-3,6,6,41),leaf)
	for side in [-1,1]:
		var wave := roundf(6*sin(phase+side))
		o.draw_line(Vector2(0,40),Vector2(side*22,29+wave),leaf,5)
		o.draw_rect(Rect2(18*side-6,23+wave,12,8),leaf)
	for offset in [Vector2(-10,-8),Vector2(10,-8),Vector2(-14,6),Vector2(14,6),Vector2(0,13)]:
		o.draw_rect(Rect2(offset-Vector2(12,10),Vector2(24,20)),ink)
		o.draw_rect(Rect2(offset-Vector2(9,8),Vector2(18,16)),shade)
		o.draw_rect(Rect2(offset-Vector2(7,6),Vector2(5,3)),shade.lightened(0.35))
	o.draw_rect(Rect2(-12,-7,24,21),Color("#ffe79a"))
	for eye in [-6,6]:
		o.draw_rect(Rect2(eye-2,-3,4,5),ink)
	o.draw_rect(Rect2(-4,8,8,2),ink)
	for cheek in [-6,4]:
		o.draw_rect(Rect2(cheek,5,2,3),ink)
	if hat:
		o.draw_rect(Rect2(-31,-16,62,7),Color("#ce7a32"))
		o.draw_rect(Rect2(-17,-31,34,19),Color("#e9ab30"))
		o.draw_rect(Rect2(-31,-19,62,6),Color("#ffdb50"))
		o.draw_rect(Rect2(-16,-23,32,4),Color("#c3574a"))
	o.draw_set_transform(Vector2.ZERO)


func film(g, beat: Array, pan: float) -> void:
	var o=g.overlay
	var n: int = g.chapter.beat
	var t: float = g.time
	o.draw_rect(Rect2(0,0,960,540),Color("#233646"))
	o.draw_rect(Rect2(84,23,804,335),Color("#162833"))
	o.draw_rect(Rect2(76,15,804,335),Color("#ffedbc"))
	for row in 13:
		o.draw_rect(Rect2(76,37+row*24,804,2),Color("#68989d42"))
	o.draw_rect(Rect2(116,15,2,335),Color("#b75b5155"))
	for i in 6:
		o.draw_circle(Vector2(94,47+i*54),6,Color("#283649"))
	o.draw_circle(Vector2(779,93),39,Color("#ffca4b"))
	for ray in 12:
		var v := Vector2.RIGHT.rotated(ray*PI/6)
		o.draw_line(Vector2(779,93)+v*45,Vector2(779,93)+v*55,Color("#efab46"),4)
	for i in 5:
		var x := 173+i*89
		var y := 77+(i*37)%57
		for side in [-1,1]:
			o.draw_line(Vector2(x,y),Vector2(x+side*14,y-6-sin(t*4+i)*4),Color("#626281"),4)
	for i in 6:
		for j in 12:
			var x := 131+j*60+roundf(9*sin(t+i))
			var y := 244+i*15
			o.draw_line(Vector2(x,y),Vector2(x+48,y+4),Color("#4193a6"),5)
	var boat := Vector2(247+roundf(81*(mini(n,2)+(pan if n<2 else 0.0))),211+roundf(4*sin(t*3)))
	o.draw_rect(Rect2(boat+Vector2(-98,-80),Vector2(16,87)),Color("#74436c"))
	o.draw_rect(Rect2(boat+Vector2(-104,-81),Vector2(28,11)),Color("#c35343"))
	for i in 3:
		pansy(o,boat+Vector2(-51+i*56,-42),false,Color("#aa79c9"),t*4+i)
	for i in 6:
		o.draw_rect(Rect2(boat+Vector2(-125+i*6,i*7),Vector2(250-i*12,7)),Color("#b64f42" if i!=1 else "#fff6cf"))
	for i in 4:
		o.draw_circle(boat+Vector2(-74+49*i,23),7,Color("#643c54"))
	o.draw_rect(Rect2(583,233,285,23),Color("#599952"))
	for i in 5:
		var at := Vector2(612+i*55,187+(i%2)*6)
		pansy(o,at,i==3 and n>=2,Color("#8663bc") if i%2 else Color("#bc82c4"),t*4+i)
	g._draw_story(beat[0],beat[1])
