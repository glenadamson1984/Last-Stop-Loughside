extends RefCounted

# Each Christmas visits one of three shifts, one person per building.
const TEAMS := [[6,3,0],[1,7,4],[5,2,8]]
const TASKS := [[],
	["Give Niamh the fiddle strings","Give Janet the flask","Give Rory the mittens"],
	["Give Agnes the scarf","Give Hugh the tea","Give Mabel the slippers"]]
const INTRO := [[],
	["The late shift's working again. Niamh broke a string, Janet's tea goes cold and Rory's hands are blue. I've three parcels and no bicycle.",
	"Start with Niamh at the Copper Hare. Each of them's keeping a piece of something for us. Bring the bits back here."],
	["The school found a photograph of a green sky over the lough. Hugh says it was a fault with the camera. Mabel says she was there.",
	"Scarf for Agnes at the vets, tea for Hugh, slippers for Mabel at the surgery. Ask them what they saw that night."]]
const REPLIES := [[],
	["Strings! The E went in the middle of a wedding. Played the rest on three. Here's a wee glass dome. Take the flask to Janet at the surgery.",
	"Hot tea at last. Your granny left this wooden base here. Said she was waiting on a boat. Rory at the vets might know which one.",
	"Lovely warm mitts. I carved a wee ferry out of a broken clothes peg. Mind the funnel. Bring her to Erin before I change my mind."],
	["That's long enough to go round me twice. The sheep all looked up at once. Even the blind one. Ask Hugh at the Copper Hare.",
	"Tea! I was out taking the photo. A green wave came down the hill. I blamed the film till Mabel showed me her drawing. She's at the surgery.",
	"Slippers with soles! You could see the lights in the water too. I drew it twice. One for me and one for Erin. Will you take hers?"]]
const ENDING := [[],
	[["ERIN","The glass fits the base. Rory's boat goes in the middle. There's a wee brass key underneath. Give it a turn."],
	["ERIN","Look! It snows when you wind it, even over the water. Wait a minute. There's something scratched underneath."],
	["GRANNY'S HANDWRITING","For the nights the fog comes in. Set her on the sill and you can watch him come home as many times as you like."]],
	[["ERIN","Mabel drew the whole sky on the back of a prescription. Hold it up to the light."],
	["MABEL","Your grandad stopped the engine so we'd hear them. I told him lights don't make a sound."],
	["MABEL","He said he knew that. It was the first time he'd heard twenty people on that boat keep quiet."]]]

static func nearby(g) -> bool:
	return g.festival.globe>0 and g.room==g.Room.HOME and g.inside.distance_to(g.tape.RECORDER)<23

static func year(g) -> int:
	return floori(g._day()/112.0)%3

static func person(g) -> int:
	return TEAMS[year(g)][g.festival.step-1]

static func marker(g,i: int,pos: Vector2) -> void:
	if not g.festival.delivery(g,i):
		return
	var corner := pos.round()-Vector2(6,41+roundi(sin(g.time*4)))
	g.draw_rect(Rect2(corner,Vector2(13,12)),g.INK)
	g.draw_rect(Rect2(corner+Vector2.ONE,Vector2(11,10)),Color("#c54238"))
	g.draw_rect(Rect2(corner+Vector2(5,0),Vector2(3,11)),g.GOLD)
	g.draw_rect(Rect2(corner+Vector2(0,3),Vector2(13,2)),g.GOLD)
	for side in [2,8]:
		g.draw_rect(Rect2(corner+Vector2(side,-3),Vector2(3,3)),g.GOLD)

static func miniature(g,o,at: Vector2,scale_factor: float,kind: int,lit: bool) -> void:
	o.draw_set_transform(at,0,Vector2.ONE*scale_factor)
	for j in 3:
		o.draw_circle(Vector2.ZERO,39-j,[g.INK,Color("#b6e9ed"),Color("#183052")][j])
	for j in 25:
		var x := (j*23)%57-28
		var y := (j*13)%34-19
		if x*x+y*y<980:
			o.draw_rect(Rect2(x,y,1,1),Color("#ffeca5"))
	o.draw_circle(Vector2(-13,-20),5,Color("#fff2c2"))
	o.draw_circle(Vector2(-11,-21),4,Color("#183052"))
	if kind==2 and lit:
		for i in range(-28,29):
			var y := -12+roundi(sin(i*0.13+g.time)*5)
			for j in 4:
				o.draw_rect(Rect2(i,y-j*3,1,3),[Color("#7affc9"),Color("#64cbbcaa"),Color("#58b7ef66"),Color("#c09cff44")][j])
	for i in range(-35,36):
		var shore := -roundi(absf(i)/5+sin(i*0.35)*2)
		o.draw_rect(Rect2(i,shore,1,7-shore),Color("#485276"))
		o.draw_rect(Rect2(i,shore,1,2),Color("#f2ebde"))
	for j in range(6,34):
		var half := floori(sqrt(36*36-j*j))
		o.draw_rect(Rect2(-half,j,half*2,1),Color("#34607d" if j%3 else "#477491"))
	for j in 9:
		var x := -28+j*7
		o.draw_rect(Rect2(x,2,4,4),Color("#884035"))
		o.draw_rect(Rect2(x+1,3,1,2),g.GOLD)
		o.draw_rect(Rect2(x-1,1,6,1),g.IVORY)
	for j in 5:
		for k in 3:
			var w := 2+roundi(sin(g.time*2+k*1.5+j))
			o.draw_rect(Rect2(-23+j*11,7+k*3,w,1),Color("#eecfa299"))
	if lit:
		for j in 64:
			var x := (j*17)%65-32
			var y := floori(fposmod(j*29+j*j*3.79+g.time*(6+j%7),64))-32
			if x*x+y*y<1180:
				o.draw_rect(Rect2(x,y,1,1),g.IVORY)
	var boat := Vector2(roundf(12*sin(g.time*0.75)) if lit else 0,17+roundf(sin(g.time*3)))
	if g.chapter.scene=="wind_globe":
		boat.x=roundf(g.festival.toy_x)
	g._sprite_pixels(o,boat-Vector2(11,10),[
		"........#.............","........r..##.........","........#..rr.........",
		".....wwwwwwwwww.......",".....wywyywyyww.......",".....wywyywyyww.......",
		"..wwwwwwwwwwwwwwwwww..","..#y#y#y#y#y#y#y#y#y..","rrrrrrrrrrrrrrrrrrrrrr",
		".rrrrrrrrrrrrrrrrrrrr.","..##################.."],{"#":g.INK,"r":Color("#ee5342"),"w":g.IVORY,"y":g.GOLD},false)
	for i in 6:
		o.draw_rect(Rect2(-29+i,-21-i,2,2),Color("#ffffffaa"))
	o.draw_rect(Rect2(-24,31,48,8),Color("#6a302b"))
	o.draw_rect(Rect2(-25,31,50,2),g.GOLD)
	o.draw_rect(Rect2(-27,38,54,3),Color("#ae6541"))
	o.draw_set_transform(Vector2.ZERO)

static func film(g,kind: int) -> void:
	var o=g.overlay
	var index: int=g.chapter.beat
	o.draw_rect(Rect2(0,0,960,540),Color("#172336"))
	for j in 8:
		o.draw_rect(Rect2(0,302+j*35,960,32),Color("#734133"))
	for side in [-1,1]:
		for j in 4:
			var c := Vector2(480+side*(220+59*j),112+93*sin(j*0.55))
			o.draw_circle(c,21,Color("#ffce5833"))
			o.draw_circle(c,7,g.GOLD)
			o.draw_circle(c,4,g.IVORY)
	for side in [-1,1]:
		for j in 45:
			var x: int=480+side*(225+j*5)
			var y := 310+((j*17)%51)
			o.draw_rect(Rect2(x,y,24,2),Color("#4b272166"))
	miniature(g,o,Vector2(480,174),4,kind,index>0)
	var angle: float=TAU*minf(1.0,g.chapter.elapsed*1.5) if index==1 else 0.0
	o.draw_set_transform(Vector2(480,316),angle,Vector2.ONE)
	o.draw_rect(Rect2(-16,-3,32,6),g.GOLD)
	for side in [-1,1]:
		o.draw_circle(Vector2(14*side,0),8,g.GOLD)
		o.draw_circle(Vector2(14*side,0),4,Color("#633526"))
	o.draw_set_transform(Vector2.ZERO)
	if g.chapter.scene=="wind_globe":
		var beat: Array=g.chapter.current()
		g._draw_story(beat[0],beat[1])
		return
	var line: Array=ENDING[kind][index]
	g._draw_story(line[0],line[1])
