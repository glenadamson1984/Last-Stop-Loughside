extends RefCounted

enum Step { BOX, SHOP, CAFE, BELL, REGULAR }
const SCENES := ["mailbag","postmark","blue_letter","post_run"]
const GOALS := ["Check the Willow Bank postbox","Take the mailbag to Niall","Give Maeve the blue letter","Ring the Willow Bank bell"]
const COLLECT := "Collect the Friday post"
const HAND_IN := "Give Niall the Friday post"
const FEE := 8
const POSTBAG := [
	"Rosie's sent back my crossword. She's put 'harbour' in seven across and drawn a wee ferry in the margin.",
	"A postcard for the surgery cat. No stamp, just a paw print. I'll put it on Dr Dev's account.",
	"Here's one for the lighthouse keeper, care of the red phone. If you hear it ringing, will you answer it?",
	"There's a letter here addressed to the tallest man in the Mournes. I'll need a longer ladder.",
	"Erin's sent me a drawing of your boat. That's twice the council's counted me as a passenger and I've never left the shop.",
	"Another envelope full of seeds for Aoife. The postman's satchel was in bloom by the time it got here.",
	"A parcel for Bríd. It rattled the whole way over. She'll know which van it belongs to.",
	"Your grandad used to bring the post in a bread tin. For years I thought the smell of a warm loaf meant the electric bill was in."
]


func receipt(paid: int) -> String:
	return "%d coins for the run. "%paid+POSTBAG[posmod(floori(last_week/7.0),POSTBAG.size())]


func calendar(day: int, today: int) -> String:
	if step!=Step.REGULAR:
		return ""
	if day==today and collected:
		return "Mailbag aboard"
	if day%7!=0 or day<today and day!=last_week:
		return ""
	if day==last_week:
		return "Mailbag aboard" if collected else "Post delivered"
	return "Friday post"

var step := Step.BOX
var collected := false
var last_week := -1


func serialise() -> Dictionary:
	return {"step":step, "collected":collected, "last_week":last_week}


func restore(data: Dictionary) -> void:
	step = clampi(data.get("step", 0), Step.BOX, Step.REGULAR)
	collected = data.get("collected",false)
	last_week = data.get("last_week",-1)


func available(day: int) -> bool:
	return step == Step.REGULAR and not collected and day % 7 == 0 and day > last_week


func objective(day: int) -> String:
	if step != Step.REGULAR:
		return GOALS[step]
	if collected:
		return "Deliver the post to Niall"
	if available(day):
		return "Collect mail at Willow Bank"
	return ""


func complete(key: String, day: int) -> int:
	if step == Step.REGULAR or SCENES[step] != key:
		return 0
	if key == "post_run":
		step = Step.REGULAR
		last_week = day
		return FEE
	step += 1
	return 0


func hand_in() -> int:
	if not collected:
		return 0
	collected = false
	return FEE


func light_on(minutes: float) -> bool:
	return step>=Step.BELL and floori(minutes/1440.0)%7==0 and fposmod(minutes,1440.0)>=1020


func lamp(g) -> void:
	var wick := Vector2(1473,175)
	var strength := 0.19+0.03*sin(g.time*6)
	for r in [18,12,7]:
		g.draw_circle(wick,r,Color(1,0.67,0.13,strength))
	for x in [1463,1471]:
		g.draw_rect(Rect2(x,166,6,6),Color("#ffb24ba6"))
		g.draw_rect(Rect2(x,174,6,4),Color("#ffd371d4"))
	g.draw_rect(Rect2(1472,175,3,3),Color("#fff6b7"))
	g.draw_rect(Rect2(1473,173,1,3),Color("#fffbd6"))


func blue_letter(g, text: String) -> void:
	var o=g.overlay
	var ink := Color("#172536")
	o.draw_rect(Rect2(0,0,960,540),Color("#102332f7"))
	g._label(Vector2(53,49),"THE FRIDAY POST    /    CONOR'S FIRST CROSSING",17,g.GOLD)
	var paper := Rect2(54,88,447,353)
	o.draw_rect(Rect2(60,96,447,353),Color("#060f19"))
	o.draw_rect(paper,Color("#d3e7e7"))
	for j in 9:
		o.draw_rect(Rect2(65,139+j*35,424,1),Color("#98bccc"))
	o.draw_rect(Rect2(92,89,1,351),Color("#d89b9a"))
	var lines := text.split("\n")
	for j in lines.size():
		g._label(Vector2(107,132+j*35),lines[j],22,Color("#234779"))
	var t: float=g.chapter.elapsed
	var centre := Vector2(719,265)
	o.draw_circle(centre+Vector2(3,7),186,Color("#060f19"))
	# Horizontal chords keep the sunset and moving water inside the glass.
	for y in range(-149,150,3):
		var half := floori(sqrt(150*150-y*y))
		var sky := Color("#464977").lerp(Color("#ffc785"),clampf((y+149)/151.0,0,1))
		var water := Color("#42627c").lerp(ink,clampf(y/150.0,0,1))
		o.draw_rect(Rect2(centre+Vector2(-half,y),Vector2(half*2,3)),sky if y<0 else water)
	var shore := centre+Vector2(roundf(15*cos(t*0.32)),roundf(3*sin(t*1.4)))
	for x in range(-165,166,6):
		var h := roundi(15+8*sin(x*0.04)+7*cos(x*0.097))
		if absf(shore.x+x+3-centre.x)>151:
			continue
		o.draw_rect(Rect2(shore+Vector2(x,-h),Vector2(6,12+h)),Color("#303952"))
	o.draw_circle(shore+Vector2(-72,-59),18,Color("#ffde96"))
	for i in 36:
		var x := (i*71)%205-102
		var y := 16+(i*17)%76
		o.draw_rect(Rect2(centre+Vector2(x+roundf(4*sin(t+i)),y),Vector2(10,2)),Color("#7794a5"))
	var lit := Color("#ffdf78").lerp(Color("#ff9b52"),0.25+0.2*sin(4*t))
	o.draw_set_transform(shore+Vector2(-45,-49),0,Vector2.ONE*5)
	g._sprite_pixels(o,Vector2.ZERO,[
		".............###..",".............#b#..",".....#########b#..",
		"....#rrrrrrrrrr#..","...#rRrRrRrRrRrr#.","..#rrrrrrrrrrrrrr#",
		".#################","..#wwwwwwwwwwwww#.","..#w###w###w###w#.",
		"..#w#y#w#b#w#y#w#.","..#w###w#b#w###w#.","..#######b#######."],
		{"#":ink,"r":Color("#974849"),"R":Color("#d9805c"),"w":Color("#d4bd9e"),"b":Color("#775052"),"y":lit},false)
	o.draw_set_transform(Vector2.ZERO)
	for i in 10:
		var phase := fposmod(t*0.4+i*0.1,1.0)
		o.draw_circle(shore+Vector2(25+phase*40,-52-phase*49).round(),3+phase*7,Color(1,0.87,0.81,0.48*(1-phase)))
		o.draw_rect(Rect2(shore+Vector2(17+roundf(6*sin(i+t*2)),18+8*i),Vector2(17-i,3)),lit)
	for ring in [[165,34,ink],[165,26,Color("#b37344")],[155,5,Color("#f2c678")],[176,4,Color("#744735")]]:
		o.draw_circle(centre,ring[0],ring[2],false,ring[1])
	for i in 12:
		var p := centre+Vector2.RIGHT.rotated(TAU*i/12)*166
		o.draw_circle(p,5,ink)
		o.draw_circle(p-Vector2.ONE,3,Color("#f3c577"))
	var pad: bool=g.input_hint.begins_with("Stick")
	g._label(Vector2(54,498),"A   Fold letter       Y   Skip scene" if pad else "E / Space   Fold letter       X   Skip scene",18,g.IVORY)
