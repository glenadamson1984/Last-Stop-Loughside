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
		return "Take Aoife's wheat seed" if taken[i]!=floori(g._day()/7.0) else "Read the garden sign"
	if g.player.distance_to(goal(g))>=23:
		return ""
	return ["Ask about the blue envelope","Open the biscuit tin","Show Ciaran the label","Unfold the pressed flower","Give Aoife the reply"][step]


func meet(g) -> void:
	if step==5:
		var i := garden(g)
		var week := floori(g._day()/7.0)
		if i<0:
			return
		if taken[i]==week:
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
		"A pressed pansy, wrapped in a drawing. On the back, 'You were right, pet. The purple ones DO have wee faces. I grew a whole crowd to wave you home. Mam.'",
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
