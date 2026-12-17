extends RefCounted

const NAMES := ["Laura","Joshua","Sophie","Cookie"]
const LAMPS := [
	"There's fifteen coins for lighting the buoys, love. Take the Fog Line from West Pier. I'll keep an eye out for ye.",
	"Three lamps on the water. I could put three in our window. Then you'd know which house was ours.",
	"Joshua says there's a lamp for people coming home. Can we leave ours on too?",
	"At the sound of the fog bell Cookie trots over to the window, nose against the glass."
]
const LIGHTS := [
	"I waved at the wrong boat twice today. Then I saw the yellow stripe. Your granny had the right idea.",
	"The big lamp's mine. Sophie got two wee ones because apparently that's fair.",
	"I put mine on the sill and Joshua put his beside it. Cookie licked the glass so you'd see better.",
	"Three little lamps and a wet nose print on the window. Cookie looks very pleased with himself."
]
const COATS := ["b64766","3989ac","ed72aa"]
const HAIR := ["713e2e","804831","995735"]
const INSIDE := [Vector2(184,123),Vector2(278,148),Vector2(310,135),Vector2(212,149)]
const WAIT := [Vector2(-550,248),Vector2(-472,248),Vector2(-446,248),Vector2(-575,248)]
const YARD := [Vector2(-581,215),Vector2(-417,197),Vector2(-427,240),Vector2(-585,183)]
const RAILS := [
	Rect2(-630,132,238,6),Rect2(-630,137,6,131),Rect2(-398,137,6,131),
	Rect2(-630,264,103,6),Rect2(-492,264,100,6)
]
const WAITING := [
	"Found it, love. Door's locked tight. Did Maeve ever get that flour?",
	"Cookie's been sniffing round the door. Do you think he can smell Grandad's toast?",
	"There's a wee curtain in the kitchen. I thought somebody waved. It was my own hand!",
	"Cookie noses the doorstep, then looks up at you. The tail hasn't stopped once."
]
const HOME := [
	["I thought we'd come to clear the place out. Now I'm standing here wondering where to put the Christmas tree.","Tea's in the pot, love. Sit with me a wee minute. Tell me what you saw out on the water."],
	["Can we make a wee ferry out of the empty flour bags? Sophie says it'll sink. She's writing the tickets anyway.","I found a mark on the door frame. Is that how tall you were when you were my age?"],
	["I counted all the flowers on the rug. Then Cookie sat down on one and I had to start again.","Can I put my name on the first loaf tomorrow? Just in case Joshua thinks it's his."],
	["Cookie rolls over for a belly rub. A warm, freckled paw lands in your hand.","Cookie brings you a slipper. There's no telling where the other one's gone."]
]
const GARDEN := [
	"I can see the chimney from the gate. We'll plant a few sweet peas along this fence when we've time.",
	"First one to the gate wins! Cookie's gone before I even said go.",
	"There's a snail on the fence. His name's Seamus. He's been on his way to the shop since breakfast.",
	"Cookie drops a damp stick at your feet and springs backwards, ears flying."
]


const TEA := [
	"Rosie's bringing out the good china? You'd best bring a fresh loaf. There's a pot by the oven if you fancy making jam.",
	"See the road west past our gate? Turn right up into Hazel Wood. You'll get three loads of brambles round the bend.",
	"Can you ask Rosie if a giant comes for tea? Joshua says giants only drink out of rivers. I bet him my big blue marble.",
	"Cookie sniffs the wheelbarrow, then looks hopefully towards Hazel Wood."
]
const GIANT := [
	"One loaf, cut thick. Did Rosie happen to say what size of knife she thinks we've got?",
	"Try the bell by the shelter on Willow Bank. If the ground starts shaking, put the bread down and stand well back.",
	"I knew it! Joshua owes me two buttons and the big blue marble.",
	"Cookie's ears prick up when you imitate Finn's great booming laugh."
]
const HOLIDAY := [
	[
		"Erin's got a lantern walk on in Market Square. Take your coat. It's a brave night for drying washing if you can keep hold of it.",
		"I gave our turnip a fierce face. Sophie gave him a name. Hard to be scared of a Bernard.",
		"Bernard's scared of the dark. That's why I put a wee light in his head.",
		"Cookie growls at the turnip. The reflection in the window growls back."
	],[
		"Erin needs a hand with the parcels in Market Square. Leave the dishes, love. They're going nowhere.",
		"The star's cut from an old ferry ticket. Turn it round and you can still see the price.",
		"I tied a wee bow on Cookie's present. He's untied it four times already.",
		"Cookie sniffs the same parcel for the fifth time. One corner is suspiciously damp."
	]
]
const AFTER_BELLS := [
	[
		"All those wee bells, right across the water. I turned the wireless off and opened the window.",
		"I taught Bernard the tune. He's class at the quiet bits.",
		"Did you hear a tiny bell at the end? That was me with a spoon and a cup.",
		"Cookie yawns beside the lantern, finally at peace with Bernard."
	],[
		"Your grandad told me once this house was too quiet. You should've heard the three of them joining in.",
		"We rang the spoons off the mugs. I chipped mine a wee bit. Don't tell Mum.",
		"My spoon went ting and Joshua's went clunk. Cookie did the singing.",
		"Cookie gives a soft, tuneful howl. Sophie applauds from the rug."
	]
]


static func decorate(g) -> void:
	var date: int=g._day()%112
	var at := Vector2(376,116)
	if date in [80,81,82]:
		g.festival.token(g,at,false)
	if date<104:
		return
	var palette := {"#":Color("#293336"),"b":Color("#7f4334"),"g":Color("#156052"),"G":Color("#389358"),"y":Color("#ffcf59"),"w":Color("#fff6be"),"r":Color("#db434b")}
	g.draw_set_transform(at,0,Vector2.ONE*2)
	g._sprite_pixels(g,Vector2(-9,-25),[
		".........y.........",
		".......yywyy.......",
		"........yyy........",
		".......y.#.y.......",
		"........#G#........",
		".......#GGg#.......",
		".......#Gyg#.......",
		"......#GGggg#......",
		".....#GrggGGg#.....",
		"....#GGggGGgrg#....",
		"....###GGggg###....",
		"......#gggyg#......",
		".....#ggyygGg#.....",
		"....#yyyggGGgg#....",
		"...#GgggGGggGrg#...",
		"..####GGgrggg####..",
		"....#GrggggGGg#....",
		"...#GggggGGggyg#...",
		"..#gggGGggyyyggg#..",
		".#GGGgyyyygggGrgg#.",
		"#ggyyyggrggg#######",
		"#######bbb###......",
		"......#bbbb#.......",
		"......#bbbb#.......",
		"......######......."],palette,false)
	for p in [Vector2(-4,-16),Vector2(3,-11),Vector2(-6,-6),Vector2(4,-8)]:
		g.draw_rect(Rect2(p,Vector2.ONE),palette.w if sin(g.time*3+p.x)>0 else palette.y)
	g.draw_set_transform(Vector2.ZERO)
	g.festival.token(g,at+Vector2(-12,3),true)


static func blocked(point: Vector2) -> bool:
	for rail: Rect2 in RAILS:
		if rail.has_point(point):
			return true
	return false


static func outside(g) -> bool:
	if g.legacy.step<g.legacy.Step.NOTE:
		return true
	var hour := fposmod(g.minutes,1440.0)/60.0
	return g.legacy.step==g.legacy.Step.HOME and hour>=12 and hour<17 and not g._shower() and not g._cold()


static func present(g) -> bool:
	return g.room==(g.Room.OUTSIDE if outside(g) else g.Room.HOME)


static func position(g,i: int) -> Vector2:
	if g.room==g.Room.HOME:
		return INSIDE[i]
	if g.legacy.step<g.legacy.Step.NOTE:
		return WAIT[i]
	var p: Vector2=YARD[i]
	var offset := roundf(11*sin(g.time*1.6)) if i==3 else roundf(6*sin(g.time*0.68+i))
	return p+Vector2(offset,0)


static func near(g) -> int:
	if not present(g):
		return -1
	var at: Vector2=g.player if g.room==g.Room.OUTSIDE else g.inside
	var closest := -1
	var distance := 22.0
	for i in 4:
		var d := at.distance_to(position(g,i))
		if d<distance:
			distance=d
			closest=i
	return closest


static func chat(g,i: int) -> void:
	var line: String=HOME[i][g._day()%2]
	if g.room==g.Room.OUTSIDE:
		line=WAITING[i] if g.legacy.step<g.legacy.Step.NOTE else GARDEN[i]
	elif g.legacy.step==g.legacy.Step.NOTE and i==0:
		line="We're in at last, love. There's something on the table by the stove. That's your grandad's writing, isn't it?"
	var kind: int=g.festival.today(g)
	if kind in [0,1]:
		line=AFTER_BELLS[kind][i] if g.festival.played else HOLIDAY[kind][i]
	elif g.orders.invitation and not g.orders.picnic:
		line=TEA[i]
	elif g.fog.available(g) and g.fog.lit<3:
		line=LAMPS[i]
	elif g.fog.lit==3 and g.room==g.Room.HOME and fposmod(g.minutes,1440)>=1080:
		line=LIGHTS[i]
	elif g.orders.picnic and not g.orders.visits.has(3):
		line=GIANT[i]
	g._talk(NAMES[i].to_upper(),line)


static func spaniel(g,o,at: Vector2,flip: bool) -> void:
	var fur := {"#":Color("#392433"),"b":Color("#794432"),"B":Color("#b7744c"),"w":Color("#fff6da"),"s":Color("#c8b49f"),"r":Color("#d54a44")}
	var wag := roundi(2*sin(g.time*12))
	o.draw_rect(Rect2(at+Vector2(-9,0),Vector2(19,2)),Color("#40283266"))
	g._sprite_pixels(o,at+Vector2(-11,-13),[
		"...........#######....",
		"..........#BbbwBbb#...",
		".........#BbbwwbbBb#..",
		".........#bbbwwBbbB#..",
		".........#bbbwwb#ww##.",
		".........#bbbwwwbww##.",
		"...########bbwbbwww#..",
		"..#BBbbwww#bb#rrrr#...",
		".#Bbbbbwwww##wwww#....",
		".#bbbwwwwwbwwwwww#....",
		"..#wswwwswwwwsww#.....",
		"..#ww#####ss##ww#.....",
		"..#bw#...#ww##bw#.....",
		"..####...########....."],fur,flip)
	o.draw_line(at+Vector2(8 if flip else -8,-5),at+Vector2(14 if flip else -14,-9+wag),fur.w,2)


static func actor(g,o,i: int,at: Vector2,scale_factor: float,facing: Vector2,walk := 0.0) -> void:
	var size := scale_factor*(0.69 if i==2 else 0.84 if i==1 else 1.0)
	o.draw_set_transform(at.round(),0,Vector2.ONE*size)
	if i==3:
		spaniel(g,o,Vector2.ZERO,facing.x<0)
	else:
		g._draw_avatar(Vector2.ZERO,facing,walk,o,31+i)
		if i==2:
			var hair := {"#":Color("#392436"),"b":Color("#935533"),"B":Color("#c88149"),"p":Color("#f384b7"),"P":Color("#fff0e4")}
			var tail := ["...###.","..#BBb#",".#BBbb#","##Bbbb#","p#Bbb#.","p#Bbb#.","#.#bbb#","...#bb#","....##."]
			var bow := ["pp.pp","pPPpp","pp.pp"]
			var up := 1 if int(walk/9)%2 else 0
			for side in [-1,1]:
				if facing.x*side>0.6:
					continue
				g._sprite_pixels(o,Vector2(5 if side>0 else -12,-22-up),tail,hair,side<0)
				g._sprite_pixels(o,Vector2(4 if side>0 else -9,-22-up),bow,hair,side<0)
	o.draw_set_transform(Vector2.ZERO)


static func draw(g) -> void:
	if not present(g):
		return
	var at: Vector2=g.player if g.room==g.Room.OUTSIDE else g.inside
	for i in 4:
		var p := position(g,i)
		var walking: bool = g.room==g.Room.OUTSIDE and g.legacy.step==g.legacy.Step.HOME
		var face := Vector2.RIGHT if walking and cos(g.time*0.68+i)>0 else Vector2.LEFT if walking else Vector2.DOWN
		if i==3 and walking:
			face=Vector2.RIGHT if cos(g.time*1.6)>0 else Vector2.LEFT
		if p.distance_to(at)<34:
			face=p.direction_to(at)
		actor(g,g,i,p,1.0,face,g.time*21 if walking else 0.0)


static func fence(g) -> void:
	for box: Rect2 in RAILS:
		var across := box.size.x>box.size.y
		var start := box.position+Vector2(3,3)
		var span := box.size.x-6 if across else box.size.y-6
		var end := start+Vector2(span,0) if across else start+Vector2(0,span)
		g.draw_line(start+Vector2(2,2),end+Vector2(2,2),Color("#46302166"),5)
		for height in [4,10]:
			var h := Vector2(0,height)
			g.draw_line(start-h,end-h,Color("#543225"),4)
			g.draw_line(start-h-Vector2.DOWN,end-h-Vector2.DOWN,Color("#cd8850"),2)
		var count := ceili(span/(15.0 if across else 13.0))
		for k in count+1:
			var p := start.lerp(end,float(k)/count).round()
			g.draw_rect(Rect2(p-Vector2(3,14),Vector2(7,16)),Color("#4c3025"))
			g.draw_rect(Rect2(p-Vector2(2,13),Vector2(5,13)),Color("#b56c3b"))
			g.draw_rect(Rect2(p-Vector2(2,13),Vector2(2,12)),Color("#edac62"))
			g.draw_rect(Rect2(p-Vector2(2,14),Vector2(5,2)),Color("#ffcf82"))
			g.draw_rect(Rect2(p-Vector2(0,10),Vector2(1,2)),Color("#583929"))


static func arrival(g, beat: int) -> void:
	var o=g.overlay
	o.draw_texture_rect(g.memory.DAWN,Rect2(0,-84,960,540),false)
	for y in range(260,540,20):
		o.draw_rect(Rect2(0,y,960,20),Color("#663f36"))
		o.draw_rect(Rect2(0,y,960,17),Color("#b3734c"))
		o.draw_rect(Rect2(0,y,960,3),Color("#e6a668"))
		for i in 8:
			var x := (i*251+y*31)%960
			o.draw_rect(Rect2(x,y+7,62,2),Color("#965b40"))
			o.draw_rect(Rect2(x-8,y+9,4,4),Color("#633937"))
	o.draw_set_transform(Vector2(230,323),0,Vector2.ONE*5)
	g._draw_avatar(Vector2.ZERO,Vector2.RIGHT,0,o)
	o.draw_set_transform(Vector2.ZERO)
	for i in 4:
		actor(g,o,i,[Vector2(403,315),Vector2(521,326),Vector2(625,319),Vector2(759,338)][i],5,Vector2.LEFT)
	g._draw_story(["LAURA  /  YOUR WIFE","JOSHUA","SOPHIE"][beat],g.INTRO_LINES[beat+3].replace("%s",g.player_name))
