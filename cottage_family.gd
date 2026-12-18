extends RefCounted

const NAMES := ["Laura","Joshua","Sophie","Cookie"]
const PICTURE := [
	"Your grandad had a nail there already, love. All those years and we didn't even have to move it.",
	"I've made Cookie a captain's hat out of the council envelope. Don't tell Sophie. It's a surprise.",
	"See the wee red bit on the wheel? That's where Cookie puts her paw. The other one's for waving.",
	"Cookie studies the drawing, then looks round at her own tail. Sophie has been generous."
]
const CAPTAIN := [
	"Joshua asked if a captain gets paid. I said aye, so that's another sausage out of my breakfast.",
	"One ear through each hole and the hat stays on grand. It's when she sees a gull we're in bother.",
	"Cookie wore her wee hat all the way to the pier. Ben saluted her. A proper one, too.",
	"Cookie sits very still while you ease her ears through the slits in her paper hat. Her tail's another matter."
]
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
	"Three little lamps and a wet nose print on the window. Cookie looks very pleased with herself."
]
const COATS := ["b64766","3989ac","ed72aa"]
const HAIR := ["713e2e","804831","995735"]
const INSIDE := [Vector2(184,123),Vector2(278,148),Vector2(310,135),Vector2(212,149)]
const WAIT := [Vector2(-550,248),Vector2(-472,248),Vector2(-446,248),Vector2(-575,248)]
const YARD := [Vector2(-581,215),Vector2(-417,197),Vector2(-427,240),Vector2(-585,183)]
# Includes the projector, paw prints, birthday gifts and moving family markers.
const GARDEN_VIEW := Rect2(-670,80,330,240)
const RAILS := [
	Rect2(-630,132,238,6),Rect2(-630,137,6,131),Rect2(-398,137,6,131),
	Rect2(-630,264,103,6),Rect2(-492,264,100,6)
]
const WAITING := [
	"Found it, love. Door's locked tight. Did Maeve ever get that flour?",
	"Cookie's been sniffing round the door. Do you think she can smell Grandad's toast?",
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
		"I tied a wee bow on Cookie's present. She's untied it four times already.",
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


const NOTES := [0,1,2,1,0]


static func supper_ready(g) -> bool:
	return g.room==g.Room.HOME and g.festival.today(g)==1 and g.festival.played and not g.festival.supper


static func play_mug(g) -> void:
	for i in 3:
		if Input.is_action_just_pressed(["move_left","interact","move_right"][i]):
			g.sound.play("bell",0.6,[1.0,1.2599,1.4983][i])
			if i==NOTES[g.chapter.beat-1]:
				g._advance_scene()
			return


static func mugs(g,beat: Array) -> void:
	var o=g.overlay
	var n: int=g.chapter.beat
	var t: float=g.time
	var paper := Color("#ffefc7")
	var ink := Color("#392539")
	var colours := [Color("#4788b7"),Color("#479c7c"),Color("#df6387")]
	var buttons := ["Left","A","Right"] if g.input_hint.begins_with("Stick") else ["Left","E","Right"]
	o.draw_texture_rect_region(g.INTERIORS,Rect2(0,0,960,380),Rect2(320,0,716,310))
	o.draw_rect(Rect2(0,0,960,380),Color("#40152870"))
	for i in 20:
		var p := Vector2(17+49*i,21+roundf(11*sin(i*0.55)))
		o.draw_circle(p,12+2*sin(t+i),Color("#fff19635"))
		o.draw_circle(p,5,g.GOLD if i%2 else paper)
	for i in 3:
		var x := 235+i*245
		var lift := 0.0
		if n>=2 and NOTES[n-2]==i:
			lift=14*sin(PI*minf(1,g.chapter.elapsed*3))
		actor(g,o,[1,0,2][i],Vector2(x,239-lift),7,Vector2.DOWN)
	actor(g,o,3,Vector2(880,211+roundf(3*sin(t*2))),4,Vector2.LEFT)
	o.draw_rect(Rect2(0,198,960,183),Color("#632e31"))
	for y in range(202,375,35):
		o.draw_rect(Rect2(0,y,960,32),Color("#985235"))
	for i in 3:
		var x := 235+i*245
		var hot: bool = n>0 and n<=5 and NOTES[n-1]==i
		var cup: Color=colours[i]
		if hot:
			o.draw_circle(Vector2(x,269),58+4*sin(t*5),Color("#ffe28270"))
			var spoon := Vector2(x+60,221+roundf(7*sin(t*5)))
			o.draw_line(spoon,spoon+Vector2(39,-42),ink,10)
			o.draw_line(spoon,spoon+Vector2(39,-42),Color("#d9e1e7"),5)
			o.draw_circle(spoon,13,ink)
			o.draw_circle(spoon,10,Color("#acc3cf"))
			o.draw_circle(spoon+Vector2(3,-3),4,paper)
		o.draw_rect(Rect2(x-49,288,104,9),Color("#48202a90"))
		o.draw_circle(Vector2(x+33,258),22,ink)
		o.draw_circle(Vector2(x+33,258),17,cup)
		o.draw_circle(Vector2(x+33,258),10,Color("#985235"))
		o.draw_rect(Rect2(x-36,227,72,66),ink)
		o.draw_rect(Rect2(x-32,230,64,59),cup)
		o.draw_rect(Rect2(x-31,230,62,6),paper)
		o.draw_rect(Rect2(x-27,241,6,41),Color("#ffffff44"))
		if i==0:
			o.draw_rect(Rect2(x+15,229,9,7),ink)
		for j in 5:
			o.draw_circle(Vector2(x,261)+Vector2.RIGHT.rotated(j*TAU/5)*9,5,paper)
		o.draw_circle(Vector2(x,261),6,g.GOLD)
		for j in 3:
			var age := fposmod(t*0.68+j*0.33,1)
			o.draw_circle(Vector2(x+10*sin(t*3+j),222-32*age),4+4*age,Color(1,0.94,0.81,0.45*(1-age)))
		if n in [1,2,3,4,5]:
			o.draw_rect(Rect2(x-61,312,122,37),g.GOLD if hot else ink)
			o.draw_string(ThemeDB.fallback_font,Vector2(x-61,338),buttons[i],HORIZONTAL_ALIGNMENT_CENTER,122,20,ink if hot else paper)
		elif n==6:
			o.draw_set_transform(Vector2(x,333),0,Vector2(1,0.42))
			o.draw_circle(Vector2.ZERO,74,ink)
			o.draw_circle(Vector2.ZERO,70,paper)
			o.draw_arc(Vector2.ZERO,61,0,TAU,32,cup,5)
			o.draw_set_transform(Vector2.ZERO)
			for j in 3:
				var p := Vector2(x-24+22*j,332-5*(j%2))
				o.draw_circle(p,13,Color("#ac592b"))
				o.draw_circle(p-Vector2(0,4),11,Color("#edac4a"))
				o.draw_circle(p-Vector2(3,7),5,g.GOLD)
				o.draw_circle(p+Vector2(9,9),5,Color("#549540"))
	if n in [1,2,3,4,5]:
		o.draw_rect(Rect2(0,367,960,173),g.INK)
		g._label(Vector2(32,401),beat[0]+"    /    "+str(n)+" of 5",18,g.GOLD)
		g._label(Vector2(32,441),beat[1],21,paper)
		g._label(Vector2(32,502),"Play the gold mug    •    "+("D-pad left / A / D-pad right       Y  Skip" if g.input_hint.begins_with("Stick") else "Left / E / Right       X  Skip"),17,g.GOLD)
	else:
		g._draw_story(beat[0],beat[1])


static func by_picture(g) -> bool:
	return g.petition.framed and g.room==g.Room.HOME and g.inside.distance_to(g.kitchen.BIN)<24


static func drawing(g,beat: Array,progress: float) -> void:
	var o=g.overlay
	var t: float=g.time
	var ink := Color("#453653")
	var red := Color("#c84140")
	var paper := Color("#ffecc4")
	o.draw_rect(Rect2(0,0,960,540),Color("#633a31"))
	for i in 10:
		o.draw_rect(Rect2(0,40*i,960,37),Color("#955037" if i%2 else "#a75e3d"))
		for j in 5:
			o.draw_rect(Rect2((i*321+j*197)%960,40*i+5+j*6,65+j*16,2),Color("#622f322e"))
	o.draw_rect(Rect2(106,26,766,322),Color("#32213990"))
	o.draw_rect(Rect2(98,18,766,322),paper)
	for i in 13:
		o.draw_rect(Rect2(98,40+i*24,766,1),Color("#3e799837"))
	o.draw_line(Vector2(142,18),Vector2(142,340),Color("#d2525050"),2)
	for i in 7:
		o.draw_circle(Vector2(119,44+i*45),6,Color("#623538"))
	for i in 12:
		var ray := Vector2.RIGHT.rotated(i*TAU/12+t*0.07)
		o.draw_line(Vector2(761,95)+ray*38,Vector2(761,95)+ray*53,g.GOLD,5)
	o.draw_circle(Vector2(761,95),32,Color("#ffbd37"))
	g._label(Vector2(173,63),"OUR MORNING FERRY",20,ink)
	for i in 4:
		var x := 445+i*58+roundf(5*sin(t+i))
		var y := 81-i*8+roundf(4*sin(t+i))
		o.draw_polyline(PackedVector2Array([Vector2(x,y),Vector2(x+11,y+6),Vector2(x+22,y-2)]),ink,3)
	var boat := Vector2(231,229+roundf(3*sin(t*2)))
	for i in 6:
		var at := boat+Vector2(180+49*i,-46+6*(i%3))
		var arm := 10*sin(t*3+i)
		o.draw_circle(at,13,ink)
		o.draw_circle(at,10,paper)
		for side in [-1,1]:
			o.draw_circle(at+Vector2(4*side,-1),2,ink)
			o.draw_line(at+Vector2(0,22),at+Vector2(21*side,12+side*arm),ink,3)
		o.draw_arc(at,6,0.45,2.7,8,red,2)
		o.draw_line(at+Vector2(0,12),at+Vector2(0,48),[red,ink,Color("#358055")][i%3],6)
	o.draw_rect(Rect2(boat+Vector2(25,-83),Vector2(112,85)),ink)
	o.draw_rect(Rect2(boat+Vector2(30,-78),Vector2(102,82)),Color("#ffba5a"))
	o.draw_rect(Rect2(boat+Vector2(17,-91),Vector2(127,10)),red)
	o.draw_rect(Rect2(boat+Vector2(41,-66),Vector2(80,54)),paper)
	if g.chapter.beat>=2:
		var rise := maxf(0.01,progress) if g.chapter.beat==2 else 1.0
		actor(g,o,3,boat+Vector2(82,-12),3.4*rise,Vector2.RIGHT)
	for i in 7:
		o.draw_rect(Rect2(boat+Vector2(i*8,i*7),Vector2(485-16*i,7)),ink if i in [0,6] else paper if i==2 else red)
	for i in 4:
		o.draw_circle(boat+Vector2(85+103*i,24),14,ink)
		o.draw_circle(boat+Vector2(85+103*i,24),8,paper)
	for i in 16:
		var x := 158+i*41
		var y := 286+roundf(5*sin(t*2+i))
		o.draw_polyline(PackedVector2Array([Vector2(x,y),Vector2(x+20,y+6),Vector2(x+41,y)]),Color("#3384a2"),4)
	g._label(Vector2(618,324),"Ben + Sophie" if g.chapter.beat>=2 else "Ben",17,red)
	g._draw_story(beat[0],beat[1])


static func decorate(g) -> void:
	var hour := fposmod(g.minutes,1440)/60
	var night := hour>=18 or hour<7
	# Keep the original timber frame and curtains visible around the panes.
	if night or g._cold():
		if night:
			g.draw_rect(Rect2(349,20,27,31),Color("#5f382d"))
		for row in 3:
			for col in 2:
				var pane := Vector2(350+col*14,[20,33,44][row])
				g.draw_rect(Rect2(pane,Vector2(12,[11,10,7][row])),Color("#222552dc") if night else Color("#adcbdd80"))
				if night and row==0:
					for dot in 4:
						var star := pane+Vector2(1+(dot*5)%10,1+(dot*3+col*4)%9)
						g.draw_rect(Rect2(star,Vector2.ONE),Color("#ffe9a4") if sin(dot+g.time)>0 else Color("#899fc6"))
	if g.works.light:
		g.draw_rect(Rect2(362,16,1,11),Color("#fcd392"))
		glass(g,g,Vector2(362,31),g.works.light,1)
	if g.festival.globe:
		g.festival.Winter.miniature(g,g,Vector2(349,56),0.22,g.festival.globe,true)
	if g.petition.framed:
		g.draw_rect(Rect2(124,61,34,16),Color("#412535"))
		g.draw_rect(Rect2(125,62,32,14),Color("#ce9350"))
		g.draw_rect(Rect2(126,63,30,12),Color("#ffe9b8"))
		g.draw_rect(Rect2(127,72,28,2),Color("#449caa"))
		g.draw_rect(Rect2(131,69,19,3),Color("#a63440"))
		g.draw_rect(Rect2(132,66,6,3),Color("#da8b47"))
		g.draw_rect(Rect2(133,67,4,2),Color("#784337"))
		g.draw_rect(Rect2(135,66,1,2),Color("#fff3eb"))
		g.draw_circle(Vector2(151,66),2,g.GOLD)
		for i in 6:
			g.draw_rect(Rect2(139+2*i,67,1,2),g.INK)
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


const PRINTS := [
	[".....#.....",".....###...",".....#.....","...#####...","...#.#.#...","..#######..","...........","###########",".#########.","..#######..","#..##..##.."],
	["...#...#...","..##..##...","..##..##...",".#.......#.","##..###..##","##.#####.##","...#####...","..#######..",".#########.",".####.####.","..##...##.."]
]


static func bag(g,o,at: Vector2,scale_factor: float,design: int) -> void:
	o.draw_set_transform(at,0,Vector2.ONE*scale_factor)
	o.draw_rect(Rect2(-9,-12,19,26),Color("#482b32"))
	o.draw_rect(Rect2(-8,-12,17,25),Color("#cd834f"))
	o.draw_rect(Rect2(-8,-10,16,21),Color("#edb973"))
	o.draw_rect(Rect2(-9,-13,18,3),Color("#ffda8b"))
	o.draw_rect(Rect2(-8,-10,16,1),Color("#b96d48"))
	o.draw_rect(Rect2(-7,-8,1,18),Color("#ffda8b"))
	o.draw_rect(Rect2(-5,9,11,1),Color("#ad6235"))
	if design:
		g._sprite_pixels(o,Vector2(-5,-4),PRINTS[design-1],{"#":Color("#343b59")},false)
		if g.bakery.griddle.family==7:
			for x in [-5,3]:
				for y in [-8,5]:
					o.draw_rect(Rect2(x,y,3,3),Color("#a63c30"))
					o.draw_rect(Rect2(x+1,y+1,1,1),g.GOLD)
	o.draw_set_transform(Vector2.ZERO)


static func print_bags(g,beat: Array) -> void:
	var o=g.overlay
	var n: int=g.chapter.beat
	o.draw_texture_rect_region(g.INTERIORS,Rect2(0,0,960,380),Rect2(320,0,716,310))
	o.draw_rect(Rect2(0,0,960,380),Color("#40152870"))
	actor(g,o,1,Vector2(141,272),9,Vector2.RIGHT)
	actor(g,o,2,Vector2(832,264),9,Vector2.LEFT)
	for y in range(211,541,37):
		o.draw_rect(Rect2(0,y,960,37),Color("#623237"))
		o.draw_rect(Rect2(0,y,960,34),Color("#a45838"))
		o.draw_rect(Rect2(0,y,960,3),Color("#db8451"))
		for j in 7:
			o.draw_rect(Rect2((y*7+j*179)%960,y+6+j*4,82,2),Color("#78383577"))
	for i in [1,2]:
		var selected: bool=g.bakery.design==i
		if n>1 and not selected:
			continue
		var x := 480 if n>1 else 350 if i==1 else 610
		var lift := roundi(6*sin(g.time*3)) if n==1 and selected else 0
		if n==1 and selected:
			o.draw_rect(Rect2(x-95,36+lift,198,267),g.GOLD,false,5)
		var press: float=clampf(g.chapter.elapsed/0.45,0,2)
		bag(g,o,Vector2(x,165+lift),9,0 if n==2 and press<1 else i)
		if n==2:
			var spud := Vector2(480,180-280*pow(press-1,2))
			o.draw_circle(spud,72,Color("#462536"))
			o.draw_circle(spud,67,Color("#333959"))
			o.draw_circle(spud-Vector2(0,11),64,Color("#a76138"))
			o.draw_circle(spud-Vector2(5,18),56,Color("#ebad5d"))
			for eye in [Vector2(-32,-38),Vector2(-7,-54),Vector2(19,8),Vector2(26,-23)]:
				o.draw_circle(spud+eye,6,Color("#975532"))
				o.draw_circle(spud+eye+Vector2(1,-3),4,Color("#ffda81"))
		if n==1:
			o.draw_rect(Rect2(x-82,311,170,32),Color("#392539"))
			g._label(Vector2(x-65,335),"Joshua's ferry" if i==1 else "Sophie's paw",20,g.GOLD if selected else Color.WHITE)
	if n>=2:
		actor(g,o,3,Vector2(690+roundi(90*exp(-3*g.chapter.elapsed)),336),6,Vector2.LEFT)
	g._draw_story(beat[0],beat[1])
	if n==1:
		o.draw_rect(Rect2(42,477,880,38),Color("#142832"))
		g._label(Vector2(48,502),"Left / Right    Choose a stamp       "+("A" if g.input_hint.begins_with("Stick") else "E")+"    Print the bags",18,g.GOLD)


static func measure_ready(g) -> bool:
	return g.works.house>0 and not (g.works.seasons & (1<<g._season())) and g.room==g.Room.HOME and present(g) and g.festival.today(g) not in [0,1] and (not g.petition.renewed or g.petition.framed)


static func measure(g,beat: Array) -> void:
	var o=g.overlay
	var n: int=g.chapter.beat
	var t: float=g.chapter.elapsed
	var ink := Color("#442835")
	var cream := Color("#ffdfa0")
	o.draw_texture_rect_region(g.INTERIORS,Rect2(0,0,960,381),Rect2(44,58,865,442))
	o.draw_rect(Rect2(0,0,960,381),Color("#3b1d3170"))
	for i in 4:
		var at := Vector2(181+i*199,27)
		o.draw_rect(Rect2(at-Vector2(77,17),Vector2(154,34)),ink)
		var recorded: bool=(g.works.seasons & (1<<i))!=0 or (i==g._season() and n==3)
		if i==g._season():
			o.draw_rect(Rect2(at-Vector2(77,17),Vector2(154,34)),g.GOLD,false,2)
		o.draw_string(ThemeDB.fallback_font,at+Vector2(-75,7),g.SEASONS[i],HORIZONTAL_ALIGNMENT_CENTER,150,19,cream if recorded else Color("#b89998"))
		if recorded:
			o.draw_circle(at+Vector2(55,0),5,g.GOLD)
	o.draw_rect(Rect2(383,53,194,310),ink)
	o.draw_rect(Rect2(389,53,177,310),Color("#bd7145"))
	o.draw_rect(Rect2(392,53,163,310),Color("#ebaa67"))
	for i in 23:
		o.draw_rect(Rect2(396+i*7,58+(i*47)%140,2,51+i%6*20),Color("#89463135"))
	var visits := 0
	for season in 4:
		visits+=int((g.works.seasons & (1<<season))!=0)
	for i in 3:
		var y: int=[176,137,214][i]
		if i>0:
			for previous in visits:
				o.draw_rect(Rect2(519,y-3*previous,33,2),Color("#98613c"))
			y-=3*visits
		if n<i:
			continue
		var fraction := clampf(t*2.6,0,1) if n==i else 1.0
		o.draw_rect(Rect2(395,y,158*fraction,4),ink)
		if fraction<1:
			var tip := Vector2(395+158*fraction,y)
			o.draw_line(tip,tip+Vector2(78,-51),ink,14)
			o.draw_line(tip+Vector2(9,-6),tip+Vector2(77,-50),g.GOLD,8)
		else:
			g.PauseBoard.fit(g,Vector2(402,y+23),[g.player_name,"Joshua","Sophie"][i],148,18,ink)
	if n>=1:
		actor(g,o,1,Vector2(311,349),10.5+visits*0.15,Vector2.RIGHT)
	if n>=2:
		actor(g,o,2,Vector2(645,349),8.2+visits*0.18,Vector2.LEFT)
	actor(g,o,0,Vector2(118,349),9,Vector2.RIGHT)
	actor(g,o,3,Vector2(831,349),6,Vector2.LEFT)
	var line: String=beat[1]
	if n==1 and visits==2:
		line="Cookie's up half an inch. No, hang on. She's standing on a slipper."
	if n==2 and visits==2:
		line="My wee line's catching up with yours. When I get there can I drive the ferry?"
	if n==1 and visits==3:
		line="That's the pencil down to a stub. I'll keep it for when I'm tall enough to reach the top shelf."
	if n==2 and visits==3:
		line="Mum said to take the ribbon out of my hair first. It's only a wee ribbon. It was only a wee bit cheating."
	if n==3 and (g.works.seasons | (1<<g._season()))==15:
		line="Four seasons of us, on one bit of wood. Come outside. I've trained the sweet peas up the fence, just like I promised."
		if g._season()==3:
			line="Four seasons of us, on one bit of wood. We've tied ribbons to the fence. A wee promise of the sweet peas we'll have in spring."
	g._draw_story(beat[0],line)


static func portrait(g,i: int,at := Vector2(30,374),size := 4.0,hat := false) -> void:
	var o=g.overlay
	o.draw_set_transform(at,0,Vector2.ONE*size)
	var backdrop := Color(["73384d","185473","754163","20565c"][i])
	for y in 36:
		o.draw_rect(Rect2(0,y,36,1),backdrop.lightened(y*0.008))
	var hair := Color(HAIR[mini(i,2)])
	var top := Color(COATS[mini(i,2)])
	var ink := {"#":Color("#2b1b31"),"d":hair.darkened(0.36),"h":hair,"H":hair.lightened(0.3),"S":Color("#ffdb9f"),
		"s":Color("#ffbe84"),"r":Color("#da795c"),"a":Color("#9c4844"),"p":Color("#ff9385"),"w":Color("#fff7d6"),
		"t":top,"T":top.lightened(0.33),"b":top.darkened(0.34),"B":Color("#3f868c"),"v":Color("#c8b5b7")}
	if i==3:
		g._sprite_pixels(o,Vector2(2,4),[
			"..........###########...........",
			"........##HHhhhwwhhhh##.........",
			"......##HHhhhhhwwwhhhhh##.......",
			".....#HHhhhhhhhwwwwhhHhhh#......",
			"...##hhhHHhhhhwwwwwhhhhHHh##....",
			"..#HHhhhhhddhhwwwwwhhddhhhHh#...",
			".#HHhhhhhdhddhwwwwwdhhddhhHHh#..",
			".#HhhhhhddhhhhwwwwwdhhhhddhHh#..",
			"#HHhhhhddh###hwwwwwh###hddhhHh#.",
			"#Hhhhhhdd#w##dwwwwwdw###ddhhhh#.",
			"#Hhhhhhdd####dwwwwwd####ddhhhh#.",
			"#Hhhhhhdhhddhwwwwwwwdhhhhddhhh#.",
			"#hhhhhdhhdhhwwwvvvwwwhhhdhdhhh#.",
			"#hhHhhdhdhwww#######wwwhdhdhhh#.",
			"#hHhhhddhwww#vv#####wwwwhddhhH#.",
			".#hhhhddwwwww######wwwwwwddhhh#.",
			".#hhhhh#wwdwww####wwwdwww#dhh#..",
			".#dhhhh#wwwwwww##wwwwwwww#hhh#..",
			"..#hhdh#vwwww##ww##wwwwvv#hhd#..",
			"..#dhdd#vv###pppppp###vvv#dd#...",
			"...#ddhd##vv#pprrpp#vvv##dh#....",
			"....####ww#v#ppprpp#vv#d###.....",
			"......#wwww##pppppp###wwh#......",
			".....#hhwwwww#pppp#wwwwhhh#.....",
			"....#hhhhhwwww####wwwwhhhh#.....",
			"....#ddhhhhhwwwwwwwwhhhhdh#.....",
			"...#hhdaaaaaaaaaaaaaaaaddhh#....",
			"...#hhhddrrraaaSSaaarrrddhh#....",
			"..#hhhhhddddd#SSSS#ddddhhhhd#...",
			"..#hhhhdwwwww#SwwS#wwwwdhhhd#...",
			".#hhhhhdwwwwww#SS#wwwwwdhhhhd#..",
			".#hhhhhdwwwwwww##wwwwwwdhhhhd#.."
		],ink,false)
		if hat:
			g._sprite_pixels(o,Vector2(7,0),[
				".........###.........",
				"........#wwv#........",
				"......##wwwvv##......",
				"....##wwwwwwvvv##....",
				"..##wwwww#wwwvvvv##..",
				".#wwwwww#v#wwwvvvvv#.",
				"#vvvvvv#vvv#vvvvvvvv#",
				"#wwwwwwwwwwwwwwwwwwv#",
				".#wwwwwwwrrrwwwwwwv#.",
				"..#################.."
			],ink,false)
		return
	# Each portrait has its own silhouette, with the children's eyes a little lower.
	if i==0:
		g._sprite_pixels(o,Vector2(4,1),[
			".........##########.........",
			".......##hHHHHHhhhh##.......",
			"......#hHHhhHHhhhhhhd#......",
			"....##HHhhhhhhhhhhhhh##.....",
			"...#hHhhhhhddhhdddhhhhd#....",
			"..#hHhhhhdhhdsssrrddhhhd#...",
			"..#HHhhhdhhdsSSSSsrrdhhd#...",
			".#hHhhhdhhdsSSSSSSssrdhhd#..",
			".#hHhhdhhdsSSSSSSSSssrddd#..",
			".#hhhhdhdssSSSSSSSSsssrdh#..",
			".#hhhdhdsaaaaassssaaaashh#..",
			".#hhdddssrssssSSsssssrsdh#..",
			".#hhddssssSSSSSSSSSSsssdh#..",
			".#hhdss#####ssSSss####sdh#..",
			".#hhdsrsw#w#ssSSssw#w#sdh#..",
			".#hhdssswBB#ssSSsswBB#sdh#..",
			".#hhdssswwwsssSsrsswwwsdh#..",
			".#hhdrspppssssSSrsssppsdd#..",
			".#hhdrssssssssrrssssssrdh#..",
			".#hhdhrssssssssssssssrdhh#..",
			".#hHdhhrsssaasssssassrdhh#..",
			".#hHhhhdrrsspaaaaassrdhhd#..",
			".#hHhhhhddrssppppssrdhhhd#..",
			"#hhHhhhddharrssssrrdhhhdh#..",
			"#dhhhhhhd#sraaaaaa#hhhdhd#..",
			".#dhhhhd#rsssrrrrs#dhhhhd#.."
		],ink,false)
	else:
		g._sprite_pixels(o,Vector2(6,3),[
			"........########........",
			"......##HHHhhhhh##......",
			"....##HHhhHHhhhhhh##....",
			"...#HHhhhhhHHhhhhhhh#...",
			"..#HHhhhhhhhhhhhdhhhh#..",
			".#HHhhhhdhhhhhhhddhhhh#.",
			".#Hhhhhdhhhhddhhhdhhhh#.",
			"#HHhhhddhhhdssdhhddhhhd#",
			"#HhhhdhhhdssSSsdhhddhhd#",
			"#hhhdhhddssSSSssdhhddhd#",
			"#hhdhddssssSSSsssdhddhd#",
			"#hdddsaaaassSSsaaaassdd#",
			"#hddsssssSSSSSSSSssssdd#",
			".#ds#####sSSSSSSs####sd#",
			"#rdsw#w##sSSSSSSsw#w#sr#",
			"#rssw#BB#sSSSSSSsw#BBsr#",
			"#rsssw##wsSSSSSssw##wss#",
			".#rssssssssSsrssssssssr#",
			"..#sppppsssssrrsssppps#.",
			"..#rsssssssssssssssss#..",
			"...#rssssaassssassssr#..",
			"....#rrssssaaaasssrr#...",
			".....##rrsssssssrr##....",
			".......##rrrrrrr##......"
		],ink,false)
	g._sprite_pixels(o,Vector2(2,26),[
		"...........#rsssssr#............",
		"........##tt#rrssr#tt##.........",
		"......##Ttttt#rss#tttTt##.......",
		"....##TTtttttb####btttTTt##.....",
		"...#TTttttttttbbbbttttttTTt#....",
		"..#TTttttttttttttttttttttTtt#...",
		".#TTtttbtttttttttttttttbttttb#..",
		".#Tttttbtttttttttttttttbttttb#..",
		"#Tttttbbtttttttttttttttbbttttb#.",
		"#tttttbbtttttttttttttttbbttttb#."
	],ink,false)
	if i==2:
		for side in [0,1]:
			g._sprite_pixels(o,Vector2(0 if not side else 28,11),[
				"....###.","..##hHh#",".#hHhhh#",".#Hhhh#.","#Hhhhd#.","#Hhhhd#.","#hhhhhd#",
				"#hhhhd#.","#hhhd#..",".#hhhd#.",".#hhhd#.","..#hhd#.","...#hd#.","....##.."
			],ink,side==1)
			g._sprite_pixels(o,Vector2(1 if not side else 27,9),["#TT#..#T","#TttTTtt",".#ttwwtt",".#TtTTtT",".#Tb##bT"],ink,side==1)
	elif i==1:
		g._sprite_pixels(o,Vector2(7,1),[".....#.....##","...##hh###hh#","##hhhhHHhhh#.","..#HHhhhHHh#."],ink,false)
		g._sprite_pixels(o,Vector2(15,31),["w....w","w....w","w....w","v....v","v....v"],ink,false)
	else:
		g._sprite_pixels(o,Vector2(3,22),["..#hHhhhhdd","..#hHhhhhd#",".#hHhhhhdd#",".#hHhhhdh#.","#hhhhhhdh#.","#hhhdhhd#..",".#hhdhhd#..",".#hddhd#...","..#d#dd#...","...#.#d#...","......#...."],ink,false)
		g._sprite_pixels(o,Vector2(15,31),["wwwwww","..SS..","..Sw..","..SS.."],ink,false)


static func paper_ready(g) -> bool:
	return g.works.house>=2 and not g.works.light and g.room==g.Room.HOME and present(g) and g.festival.today(g) not in [0,1] and (not g.petition.renewed or g.petition.framed) and not (g.festival.keepsakes==15 and g.festival.cinema==2)


const SUN := ["....#....",".#..y..#.","..#yyy#..","..yooyo..","#yooWoyy#","..yooyo..","..#yyy#..",".#..y..#.","....#...."]
const MOON := ["...###...","..#WW#...","..#Wb#..W",".#WWb#...",".#WWbb#..",".#WWWbb##","..#WWWWb#","...#####.","........."]


static func glass(g,o,centre: Vector2,kind: int,s: int) -> void:
	var gold := kind==1
	var glow := Color("#ffc253") if gold else Color("#89eeff")
	var pulse := fposmod(g.time,4.0)
	if s>1 or fposmod(g.minutes,1440)>=1080 or fposmod(g.minutes,1440)<420:
		for i in 3:
			o.draw_circle(centre,(6+i*2)*s,Color(glow,0.16 if pulse<0.22 or (pulse>0.5 and pulse<0.72) else 0.06))
	var colors := {"#":Color("#412645"),"W":Color("#fffad2"),"b":Color("#59ceec"),"y":Color("#ffdc46"),"o":Color("#fe8a25")}
	var rows := SUN if gold else MOON
	for y in rows.size():
		for x in rows[y].length():
			var key: String=rows[y][x]
			if key!=".":
				o.draw_rect(Rect2(centre+Vector2(x-4,y-4)*s,Vector2.ONE*s),colors[key])


static func paper_film(g,beat: Array) -> void:
	var o=g.overlay
	var n: int=g.chapter.beat
	var seconds: float=g.chapter.elapsed
	o.draw_rect(Rect2(0,0,960,540),Color("#352338"))
	for j in 20:
		o.draw_rect(Rect2(54,12+j*10,852,10),Color("#243464").lerp(Color("#fc9b81"),j/19.0))
	for i in 48:
		var star := Vector2(62+(i*233)%832,24+(i*113)%135)
		o.draw_rect(Rect2(star,Vector2(3,3)),Color("#fff7db") if sin(g.time+i)>0 else Color("#a6b4d1"))
	for i in 107:
		var h := roundi(42+19*sin(i*0.13)+5*sin(i*0.3))
		o.draw_rect(Rect2(54+i*8,214-h,8,h),Color("#5c4167"))
		if i%4==0:
			o.draw_rect(Rect2(54+i*8,198,4,6),g.GOLD)
	o.draw_rect(Rect2(54,211,852,131),Color("#244464"))
	for i in 64:
		var x := 60+(i*47)%812+roundi(5*sin(g.time+i))
		o.draw_rect(Rect2(x,215+(i*29)%119,11+i%14,3),Color("#5286a0"))
	if n>=2:
		var boat := Vector2(566+roundi(131*smoothstep(0,2,seconds)) if n==2 else 697,253+roundi(sin(g.time*3)*3))
		o.draw_texture_rect_region(g.FERRY_ART,Rect2(boat-Vector2(90,81),Vector2(180,162)),Rect2(0,0,512,512))
		glass(g,o,boat+Vector2(14,2),g.works.paper,2)
	for x in [36,464,894]:
		o.draw_rect(Rect2(x,0,32,352),Color("#593642"))
		o.draw_rect(Rect2(x+6,0,5,352),Color("#b76749"))
		o.draw_rect(Rect2(x+26,0,4,352),Color("#e69b61"))
	o.draw_rect(Rect2(0,340,960,19),Color("#a05239"))
	o.draw_rect(Rect2(0,340,960,4),Color("#e19455"))
	if n==0:
		var y := 175+roundi(210*(1-smoothstep(0,0.9,seconds)))
		o.draw_rect(Rect2(192,y-56,146,114),Color("#57dafa99"))
		for i in 7:
			o.draw_rect(Rect2(192+i*20,y-56+i%3*12,4,80),Color("#a7faff55"))
	else:
		for i in (2 if n==1 else 1):
			var p := Vector2(265+i*428,144)
			o.draw_rect(Rect2(p.x-2,0,4,101),Color("#ffcf91"))
			var kind: int=i+1 if n==1 else g.works.paper
			glass(g,o,p,kind,14)
			if n==1:
				var chosen: bool=kind==g.works.paper
				o.draw_rect(Rect2(p.x-111,245,222,43),g.GOLD if chosen else g.INK)
				g._label(p+Vector2(-74,130),"Summer sun" if i==0 else "Winter moon",22,g.INK if chosen else g.IVORY)
		if n==1:
			o.draw_rect(Rect2(248,302,469,40),g.INK)
			g._label(Vector2(285,330),"Left / Right    Choose       E / A    Make a pair",18,g.IVORY)
	g._draw_story(beat[0],beat[1])


static func stamp_ready(g) -> bool:
	return g.room==g.Room.HOME and g.bakery.level>=2 and not g.bakery.stamp and present(g) and g.festival.today(g) not in [0,1] and (not g.petition.renewed or g.petition.framed)


static func drawing_due(g) -> bool:
	return g.petition.renewed and not g.petition.framed


static func chat(g,i: int) -> void:
	if i==2 and drawing_due(g):
		g.chapter.start("seventh_passenger")
		g.notice_time=0
		return
	if g.festival.keepsakes==15:
		if i==3 and g.festival.cinema==0:
			g.festival.follow_cookie(g)
			return
		if i==2 and g.festival.cinema==2:
			g.festival.picture_house(g)
			return
	if i==0 and supper_ready(g):
		g.chapter.start("mug_song")
		g.notice_time=0
		return
	if drawing_due(g) and i in [0,1]:
		g._talk(NAMES[i].to_upper(),"Has Sophie seen the picture the council sent back? She's been rooting through the drawer for her pencils.")
		return
	if i==2 and paper_ready(g):
		g._start_scene("two_lights")
		return
	if i==0 and measure_ready(g):
		g._start_scene("doorpost" if g.works.seasons==0 else "another_mark")
		return
	if i==0 and g.bakery.terms and not g.kitchen.rota and g.room==g.Room.HOME and g.festival.today(g)<0:
		g._start_scene("early_shift")
		return
	var line: String=HOME[i][g._day()%2]
	if g.room==g.Room.OUTSIDE:
		line=WAITING[i] if g.legacy.step<g.legacy.Step.NOTE else GARDEN[i]
		if i==0 and g.works.seasons==15:
			line="Do you remember the day I said we'd plant sweet peas? It's the first thing I smell when I open the front door."
	elif g.legacy.step==g.legacy.Step.NOTE and i==0:
		line="We're in at last, love. There's something on the table by the stove. That's your grandad's writing, isn't it?"
	var kind: int=g.festival.today(g)
	if kind in [0,1]:
		line=AFTER_BELLS[kind][i] if g.festival.played else HOLIDAY[kind][i]
	elif kind==g.festival.SUMMER:
		line=[
			"Joshua took the works out of my alarm clock for the school boat. If we sleep in tomorrow you'll know why.",
			"Erin's in Market Square. Go on, race the Wee Rocket! Nine seconds flat. We timed her in the bath.",
			"I painted the roof yellow so the fish would know it's a school boat.",
			"Cookie tilts her head. There's a faint ticking from Joshua's schoolbag."
		][i]
		if g.festival.played:
			line=[
				"There's a clock back on my bedside table. It smells of seaweed and it's going backwards.",
				"I want a rematch! I had another turn left in that key." if g.festival.beat_rocket(g.festival.result) else "Did you see her go? I nearly fell in cheering!",
				"I cheered for you both. One hand each.",
				"Cookie drops a very small, very wet life ring at your feet."
			][i]
	elif g.festival.guest(g)>=0 and g._day()%7==0:
		line=["I've had half the street asking what time the pictures start. We'll need more clothes pegs.",
			"Someone's coming to the pictures this week. Take a wee look at the projector by the gate.",
			"I made tickets out of old ferry stubs. Cookie's on the door. She'll let you in for a scratch.",
			"Cookie's sitting in the laundry basket. She's guarding the screen."][i]
	elif i==0 and g.kitchen.last_bake==g._day():
		line="There's a lovely crust on those. You'd think the two of us had been at this all our lives. Now, where's that tea?"
	elif g.coast_trip.window.answered and i==2 and g.room==g.Room.HOME and fposmod(g.minutes,1440)>=1080:
		line="I saw your three! I only meant to do two back but Cookie knocked the chair. She was that pleased to see you."
	elif g.works.light and i==2 and g.room==g.Room.HOME and fposmod(g.minutes,1440)>=1080:
		line="I flashed twice and somebody flashed back three times. Do you think that means they've had their tea?"
	elif stamp_ready(g):
		if i==1:
			g._start_scene("bread_stamp")
			return
		line=["Joshua's got an idea for the bread bags. Ask him before he gets into the good potatoes.","","Joshua says I can do half of the drawing. Go and see!","Cookie has one blue paw. Joshua is looking very innocent."][i]
	elif g.bakery.stamp_day==g._day() and g.room==g.Room.HOME:
		line=["I nipped down for a pint of milk. There was our name in the window. I went round the block just to see it again.",
			"A boy asked his mum for the bread with the "+("boat" if g.bakery.stamp==1 else "paw")+" on it. And it wasn't even me.",
			"Joshua put me in charge of the waves. It's a bumpy crossing today!" if g.bakery.stamp==1 else "Cookie's famous now. I tried telling her. She brought me her lead.",
			"Cookie presents a clean paw, then the other one. The ink has finally come off."][i]
	elif g.bakery.stamp and i==1 and g.room==g.Room.HOME and g.loaves:
		line="Have you a loaf for Niall's window? He'll pay %s extra coins for the first one each day."%("three" if g.bakery.griddle.family==7 else "two")
	elif g.petition.framed and g.petition.framed_day>=0 and g._day()-g.petition.framed_day in range(0,7):
		line=PICTURE[i] if g._day()==g.petition.framed_day else CAPTAIN[i]
	elif g.orders.invitation and not g.orders.picnic:
		line=TEA[i]
	elif g.fog.available(g) and g.fog.lit<3:
		line=LAMPS[i]
	elif g.fog.lit==3 and g.room==g.Room.HOME and fposmod(g.minutes,1440)>=1080:
		line=LIGHTS[i]
	elif g.orders.picnic and not g.orders.visits.has(3):
		line=GIANT[i]
	elif g.room==g.Room.HOME and g.mournes.frame==4 and (g._day()==g.mournes.ready_day or g._day()%7==2):
		line=[
			"There's a copy of Etta's photograph beside the bed. The paper rang to ask if we'd give them his address. I said try the top half of the county.",
			"I took my ruler to Finn's picture. If that's his head, the rest of him's somewhere past the wardrobe." if g.mournes.zoomed else "I measured the tent, then I measured Finn. We'd need a circus tent just for his sleeping bag.",
			"Did you see the wee door I drew on the back of the picture? He can come in if it's raining. He'll have to turn sideways.",
			"Cookie sniffs the photograph. Her nose stops at the tent. Perhaps Etta really did leave her a biscuit."
		][i]
	if g.book.wishes.get(NAMES[i],-1)==g._day():
		line=g.book.party.THANKS[g.book.party.cards[NAMES[i]]]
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
		if g.legacy.step==g.legacy.Step.HOME and g.Calendar.due(g,NAMES[i]):
			g.book.party.gift(g,p-Vector2(0,39+roundi(sin(g.time*4))),1)
		elif (i==0 and measure_ready(g)) or (i==2 and (drawing_due(g) or paper_ready(g))) or (g.festival.keepsakes==15 and ((i==3 and g.festival.cinema==0) or (i==2 and g.festival.cinema==2))):
			var hint := p-Vector2(5,44+roundi(sin(g.time*3)))
			g.draw_rect(Rect2(hint,Vector2(10,12)),g.INK)
			g.draw_rect(Rect2(hint+Vector2(4,2),Vector2(2,5)),g.GOLD)
			g.draw_rect(Rect2(hint+Vector2(4,8),Vector2(2,2)),g.GOLD)
		var walking: bool = g.room==g.Room.OUTSIDE and g.legacy.step==g.legacy.Step.HOME
		var face := Vector2.RIGHT if walking and cos(g.time*0.68+i)>0 else Vector2.LEFT if walking else Vector2.DOWN
		if i==3 and walking:
			face=Vector2.RIGHT if cos(g.time*1.6)>0 else Vector2.LEFT
		if p.distance_to(at)<34:
			face=p.direction_to(at)
		actor(g,g,i,p,1.0,face,g.time*21 if walking else 0.0)


static func projector(g,o,at: Vector2,scale_factor: float) -> void:
	o.draw_set_transform(at,0,Vector2.ONE*scale_factor)
	var ink := Color("#281e35")
	o.draw_rect(Rect2(-8,-10,16,11),ink)
	o.draw_rect(Rect2(-7,-9,14,7),Color("#657082"))
	o.draw_rect(Rect2(-5,-7,7,1),g.GOLD)
	o.draw_rect(Rect2(7,-8,5,5),ink)
	o.draw_rect(Rect2(11,-8,2,5),g.IVORY)
	for side in [-1,1]:
		var spindle := Vector2(6*side,-14)
		o.draw_circle(spindle,6,ink)
		o.draw_circle(spindle,5,Color("#d69750"))
		for i in 4:
			o.draw_circle(spindle+Vector2.RIGHT.rotated(g.time*3+i*PI/2)*3,1.4,ink)
	o.draw_set_transform(Vector2.ZERO)


static func garden_film(g,beat: Array) -> void:
	var o=g.overlay
	var n: int=g.chapter.beat
	var t: float=floorf(g.chapter.elapsed*16)/16
	var sky := Color("#22233c")
	o.draw_rect(Rect2(0,0,960,540),sky)
	for i in 95:
		o.draw_rect(Rect2((i*137)%960,(i*17)%275,2,2),Color("#fff5bfaa"))
	for i in 28:
		var x := 36*i
		o.draw_circle(Vector2(x,257+sin(i)*28),51,Color("#121f30"))
		o.draw_rect(Rect2(x,291,32,89),Color("#472e3e"))
	o.draw_rect(Rect2(110,20,740,5),Color("#99634b"))
	var frame := Rect2(147,31,666,287)
	o.draw_rect(frame.grow(10),Color("#e5d7b5"))
	for x in [166,781]:
		o.draw_rect(Rect2(x,9,12,30),Color("#bd7642"))
		o.draw_rect(Rect2(x+2,9,3,28),g.GOLD)
	var backwards: bool=n>0 and g.festival.backwards
	var tick := -t if backwards else t
	var flicker := 1.0-0.045*absf(sin(t*73))
	o.draw_texture_rect(g.memory.DAWN,frame,false,Color(1.0,0.84,0.61)*flicker)
	var ferry_x := 374+roundi(77*sin(tick*0.55))
	o.draw_texture_rect(g.memory.BOAT,Rect2(ferry_x,80+roundi(2*sin(t*4)),247,121),false,Color("#e9ba88"))
	o.draw_rect(Rect2(147,266,371,36),Color("#553436"))
	for i in 14:
		o.draw_rect(Rect2(148+i*26,266,24,8),Color("#c98a50"))
	for x in [170,455]:
		o.draw_rect(Rect2(x,251,19,67),Color("#482936"))
		o.draw_rect(Rect2(x+2,259,5,50),Color("#8f4e3b"))
		o.draw_rect(Rect2(x+10,261,3,42),Color("#653537"))
		o.draw_rect(Rect2(x,251,15,7),Color("#e8a767"))
	for i in 33:
		var px := 521+fposmod(i*113-tick*(18+i%22),268)
		o.draw_rect(Rect2(px,230+i*23%84,11+i%11,3),Color("#ffe09388"))
	o.draw_set_transform(Vector2(293,253),0,Vector2.ONE*5)
	g._draw_avatar(Vector2.ZERO,Vector2.RIGHT,0,o,7)
	g._sprite_pixels(o,Vector2(-7,-27),g.memory.CAP,{"#":Color("#302538"),"B":Color("#566986"),"b":Color("#283a58"),"Y":g.GOLD},false)
	g._sprite_pixels(o,Vector2(-6,-15),g.memory.BEARD,{"#":Color("#483446"),"S":Color("#e6d9bb")},false)
	o.draw_set_transform(Vector2.ZERO)
	var run := smoothstep(0.1,1.9,t) if n==3 else 1.0 if n>=4 else 0.0
	if n==1:
		run=smoothstep(0.1,1.9,fposmod(t,2.6))
	if backwards:
		run=1-run
	var bob := roundi(5*sin(tick*9))
	var dog := Vector2(390+roundi(285*run),259+bob+roundi(30*run-72*sin(run*PI)))
	actor(g,o,3,dog,4,Vector2.RIGHT)
	var mail := dog+Vector2(33,-25)
	o.draw_line(mail+Vector2(0,-4),mail+Vector2(31,2),Color("#482936"),4)
	o.draw_rect(Rect2(mail,Vector2(39,28)),Color("#69342c"))
	o.draw_rect(Rect2(mail+Vector2(3,3),Vector2(33,13)),Color("#c87b34"))
	o.draw_rect(Rect2(mail+Vector2(17,11),Vector2(6,7)),g.GOLD)
	if run>0.85:
		var surface := dog+Vector2(-53,-8)
		for i in 5:
			o.draw_rect(Rect2(surface+Vector2(sin(tick*5+i)*8,i*3),Vector2(98,3)),Color("#3c696c") if i!=1 else Color("#ffdb91"))
		for i in 22:
			var age := fposmod(t*1.6+i*0.178,1.0)
			var spray := Vector2((i-11)*age*8,5-(45 if n==3 else 13)*age*(1-age)*3)
			o.draw_rect(Rect2(dog+spray,Vector2(9,4)),g.IVORY)
	for i in 13:
		o.draw_rect(Rect2(153+fposmod(83*i+271*t,646),39+fposmod(61*i+450*t,263),3,4),Color("#ffeadf77"))
	o.draw_rect(Rect2(171+fposmod(tick*13,580),32,2,285),Color("#ffffdd55"))
	o.draw_rect(frame,Color("#c7803028"))
	for i in 2:
		actor(g,o,i+1,Vector2(118+727*i,353),6,Vector2.UP)
	o.draw_colored_polygon(PackedVector2Array([Vector2(248,332),Vector2(793,226),Vector2(811,316)]),Color("#ffdc8629"))
	projector(g,o,Vector2(211,350),3)
	var visitor: int=g.festival.guest(g)
	if visitor>=0:
		o.draw_set_transform(Vector2(49,342),0,Vector2.ONE*5)
		g._draw_avatar(Vector2.ZERO,Vector2.RIGHT,0,o,[4,8,1,3][visitor])
		o.draw_set_transform(Vector2.ZERO)
	if n==5 and visitor>=0:
		g._draw_story(g.festival.GUESTS[visitor].to_upper(),g.festival.MEMORIES[visitor])
	elif n==2 and backwards:
		g._draw_story("LAURA","There's your grandad on the pier! Hold on, is that a postbag coming out of the lough?")
	elif n==3 and backwards:
		g._draw_story("SOPHIE","He's jumping out of the water backwards! He's rescued the whole island's post and he hasn't even turned round!")
	elif n==4 and backwards:
		g._draw_story("JOSHUA","Granny wrote on the film. Hang on... 'tsop eht no yad tsal dna tsriF'. Aye, I think you had that the wrong way round.")
	else:
		g._draw_story(beat[0],beat[1])
	if n==1:
		o.draw_rect(Rect2(42,477,880,38),Color("#142832"))
		var direction := "Backwards" if backwards else "Forwards"
		g._label(Vector2(48,502),direction+"    •    Left / Right    Reverse film       "+("A" if g.input_hint.begins_with("Stick") else "E")+"    Play",18,g.GOLD)


static func fence(g) -> void:
	if g.festival.cinema==1:
		for i in 6:
			var paw: Vector2=g.festival.REEL+Vector2(12*i,12+3*(i%2))
			g._sprite_pixels(g,paw,[".#.#.","#...#","..#..",".###."],{"#":Color("#80442f")},false)
		var star: Vector2=g.festival.REEL-Vector2(0,23+roundi(sin(g.time*4)*2))
		g.draw_rect(Rect2(star-Vector2(4,0),Vector2(9,2)),g.GOLD)
		g.draw_rect(Rect2(star-Vector2(0,4),Vector2(2,10)),g.IVORY)
	elif g.festival.cinema==3:
		projector(g,g,g.festival.REEL+Vector2(14,-14),1)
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
	if g.works.seasons==15:
		if g._season()==3:
			for side in [-1,1]:
				for i in 6:
					var post := Vector2(-510+side*(24+16*i),255)
					g.draw_rect(Rect2(post-Vector2(4,4),Vector2(9,2)),Color("#e7faff"))
					g._sprite_pixels(g,post-Vector2(4,2),["rr....rr","rpr..rpr",".rryyrr.","..rrrr..","..r..r..",".r....r."],{"r":Color("#b52a47"),"p":Color("#ff96ab"),"y":g.GOLD},false)
			return
		for side in [-1,1]:
			for i in 26:
				var stem := Vector2(-510+side*(26+3*i),266)
				var bud := stem-Vector2(roundi(sin(g.time*1.6+i)),10+(i*11)%9)
				g.draw_line(stem,bud,Color("#34512f"),2)
				g.draw_rect(Rect2(bud+Vector2(-3,4),Vector2(4,3)),Color("#88ab48"))
				g.draw_rect(Rect2(bud+Vector2(1,2),Vector2(3,2)),Color("#b4c558"))
				var bloom := Color(["#da538f","#ac6ed4","#ffdb91"][i%3])
				g.draw_rect(Rect2(bud-Vector2(2,1),Vector2(5,4)),Color("#612e52"))
				g.draw_rect(Rect2(bud-Vector2(2,2),Vector2(3,3)),bloom)
				g.draw_rect(Rect2(bud+Vector2(1,-1),Vector2(2,3)),bloom.darkened(0.18))
				g.draw_rect(Rect2(bud-Vector2(1,2),Vector2(2,1)),Color("#ffe6ce"))
				g.draw_rect(Rect2(bud,Vector2(1,2)),Color("#ffdc89"))


static func arrival(g, beat: int) -> void:
	var o=g.overlay
	o.draw_texture_rect(g.memory.DAWN,Rect2(0,-84,960,540),false)
	# Catch the sunlight in the wake, and let a flock cross the hills.
	for i in 22:
		var glint := Vector2(458+(i*37)%64+roundi(8*sin(g.time*1.6+i)),166+(i*23)%91)
		o.draw_rect(Rect2(glint,Vector2(3+i%14,2)),Color(1,0.96,0.72,0.35+0.32*sin(g.time*3+i)))
	for i in 3:
		var bird := Vector2(roundi(fposmod(g.time*37+77*i+150,1250))-45,63-i*14+roundi(6*sin(g.time+i)))
		var lift := roundi(2*sin(5*g.time+i*2))
		for side in [-1,1]:
			for feather in 4:
				var wing := bird+Vector2(side*feather*3,lift*feather)
				o.draw_rect(Rect2(wing,Vector2(4,3)),Color("#51354a"))
				o.draw_rect(Rect2(wing-Vector2(0,1),Vector2(4,2)),Color("#ffebcf"))
	for y in range(260,540,20):
		o.draw_rect(Rect2(0,y,960,20),Color("#663f36"))
		o.draw_rect(Rect2(0,y,960,17),Color("#b3734c"))
		o.draw_rect(Rect2(0,y,960,3),Color("#e6a668"))
		for i in 8:
			var x := (i*251+y*31)%960
			o.draw_rect(Rect2(x,y+7,62,2),Color("#965b40"))
			o.draw_rect(Rect2(x-8,y+9,4,4),Color("#633937"))
	for x in [42,894]:
		o.draw_rect(Rect2(x,195,30,82),Color("#432532"))
		o.draw_rect(Rect2(x+4,201,20,72),Color("#794236"))
		o.draw_rect(Rect2(x+6,201,5,68),Color("#ac6543"))
		o.draw_rect(Rect2(x-2,194,34,7),Color("#f2ad65"))
		for rope in 3:
			o.draw_rect(Rect2(x-3,214+rope*6,36,5),Color("#df9559"))
	for i in 2:
		var base := Vector2(68+i*62,287+i*14)
		o.draw_rect(Rect2(base+Vector2(-8,45),Vector2(90,9)),Color("#40223677"))
		o.draw_set_transform(base,0,Vector2.ONE*4)
		g._sprite_pixels(o,Vector2.ZERO,[
			".......#####.......","......#d...d#......",".#################.",
			"#HHHdHHHHHHHHHdHHH#","#HhhdhhhhhhhhhdhhH#","#hhhdhhhhhhhhhdhhh#",
			"#dddWdddddddddWddd#","#hhhdhhhhWWWhhdhhh#","#hhhdhhhhwwWhhdhhh#",
			"#hhhdhhhhwwWhhdhhh#","#dhhdhhhhhhhhhdhhd#","#ddhdddddddddddhdd#",".#################."
		],{"#":Color("#342333"),"d":Color("#54283a"),"H":Color("#faa769") if not i else Color("#8ebdb0"),
			"h":Color("#b65434") if not i else Color("#38727a"),"W":Color("#ffdc65"),"w":g.IVORY},false)
	o.draw_set_transform(Vector2(230,323),0,Vector2.ONE*5)
	g._draw_avatar(Vector2.ZERO,Vector2.RIGHT,0,o)
	o.draw_set_transform(Vector2.ZERO)
	for i in 4:
		var facing := Vector2.RIGHT if i<beat else Vector2.LEFT
		actor(g,o,i,[Vector2(403,315),Vector2(521,326),Vector2(625,319),Vector2(759,338)][i],5,facing)
	g._draw_story(["LAURA  /  YOUR WIFE","JOSHUA","SOPHIE"][beat],g.INTRO_LINES[beat+3].replace("%s",g.player_name))
