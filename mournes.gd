extends RefCounted

const ART := preload("res://art/ridge.png")
const TENT := Vector2(2080,-332)
const PRINT := Vector2(2202,-312)
const CAIRN := Vector2(2320,-356)
const PIER := Vector2(1462,325)
const GULL := Vector2(200,443)
const CAMP := Rect2(2054,-363,49,26)
const SUMMIT := Rect2(2306,-382,28,21)
const TRAIL := [Rect2(1944,-341,20,127),Rect2(1944,-341,155,20),
	Rect2(2080,-322,250,20),Rect2(2310,-354,20,47)]
const GIANT := "Big Shoes to Fill"
const LUNCH := "The Usual Suspect"
const STEPS := [TENT,PRINT,CAIRN,TENT]
const TASKS := ["Meet Etta at the ridge tent","Inspect the enormous footprint","Listen at the summit cairn","Report back to Etta"]
const HINTS := ["Head north from Eastshore village on the road west of the car yard. Follow the mountain track east to a red tent.",
	"Etta wants proof of Finn McCool. Look for an enormous boot print east of her tent.",
	"The print points uphill. Try the pile of stones at the eastern end of the trail.",
	"Take Finn's enormous lace back to the tent. Etta has a theory about the knot."]
const MEALS := ["Meet the Eastshore angler","Find the gull by the mill","Return the sandwich tin"]
const TIPS := ["Find Dessie just south of Maeve's café on Eastshore.","Sail home. Check the grass southeast of the mill for a gull with a silver lunch tin.","Catch the ferry back to Eastshore. Dessie is still waiting south of the café."]
const FILM := "The Last Frame"
const VIEWFINDER := "ETTA'S CAMERA"
const PRINT_TITLE := "ETTA  /  THE LAST FRAME"
const ALBUM := "COTTAGE ALBUM  /  THE LAST FRAME"
const SHUTTER := "FRAME 24"
const VIEW_PRINT := "View the Mourne photograph"
const BEDSIDE := Vector2(94,112)
var zoomed := false
var shutter_at := -1.0
var frame := 0
var ready_day := 0
var giant := 0
var asked_lace := false
var lunch := 0
var tracking := ""


func save() -> Dictionary:
	return {"frame":frame,"ready_day":ready_day,"giant":giant,"lunch":lunch,"tracking":tracking,"asked_lace":asked_lace,"zoomed":zoomed}


func restore(state: Dictionary) -> void:
	giant = clampi(state.get("giant",0),0,4)
	asked_lace = state.get("asked_lace",false)
	zoomed = state.get("zoomed",false)
	shutter_at = -1.0
	lunch = clampi(state.get("lunch",0),0,3)
	frame = clampi(state.get("frame",0),0,4)
	ready_day = maxi(0,state.get("ready_day",0))
	tracking = state.get("tracking","")
	if not active(tracking):
		tracking = ""


func active(title: String) -> bool:
	return (title == FILM and giant==4 and frame<4) or (title == GIANT and giant < 4) or (title == LUNCH and lunch < 3)


func destination(title: String) -> Vector2:
	if title==FILM:
		return CAIRN if frame==1 else TENT
	if title == GIANT:
		return STEPS[mini(giant,3)]
	return GULL if lunch == 1 else PIER


func objective(day: int) -> String:
	if tracking==FILM:
		return film_task(day)
	return TASKS[giant] if tracking == GIANT else MEALS[lunch]


func prompt(at: Vector2, minutes := 480.0) -> String:
	const Walk = preload("res://village_life.gd")
	if at.distance_to(TENT) < 30 or at.distance_to(Walk.pose(6,minutes)[0])<22:
		return "Talk to Etta"
	if at.distance_to(PIER) < 23 or at.distance_to(Walk.pose(7,minutes)[0])<22:
		return "Talk to Dessie"
	if giant == 1 and (at.distance_to(PRINT)<23 or at.distance_to(PRINT+Vector2(42,4))<23):
		return "Measure the print"
	if frame==1 and at.distance_to(CAIRN)<23:
		return "Raise the camera"
	if giant == 2 and at.distance_to(CAIRN) < 23:
		return "Listen at the cairn"
	if lunch == 1 and at.distance_to(GULL) < 21:
		return "Question the gull"
	return ""


func interact(g, action: String) -> void:
	var hunt := action != "Talk to Dessie" and action != "Question the gull"
	var title := (FILM if giant==4 else GIANT) if hunt else LUNCH
	match action:
		"Talk to Etta":
			etta(g)
		"Raise the camera":
			g._talk(VIEWFINDER,"A hill leans down to get into the picture. One frame left. Choose the view you'll keep at home.")
		"Measure the print":
			giant = 2
			g._talk("THE RIDGE","Nine of your trainers, heel to toe. A strand of red rope leads towards the cairn. From above comes a mighty sneeze.")
		"Listen at the cairn":
			g.sound.play("bell")
			g._start_scene("eleven_yards")
		"Talk to Dessie":
			if lunch == 0:
				lunch = 1
				g._talk("DESSIE","A gull's away on the ferry with my lunch tin. The very one I saw at the mill. White head, yellow beak. You couldn't miss him.")
			elif lunch == 2:
				lunch = 3
				g.coins += 6
				g._talk("DESSIE  /  +6 COINS","There's still a sandwich in it! Ah, no. That's a note. 'Less mustard tomorrow.' Cheeky wee hallion.")
				g._show_notice("New quest   •   "+g.catches.TITLE)
			else:
				g._talk("DESSIE","Look by the mill on Home Island." if lunch == 1 else ["I'm fishing for my keys. Long story.","No bites today. I've forgotten the hook again.","I packed two lunches. He's brought a mate."].pick_random())
		"Question the gull":
			lunch = 2
			g._talk("EXHIBIT A","The gull slides a dented tin your way, wipes its beak on the grass and walks off with the dignity of a bank manager.")
	if active(title) and (title!=FILM or frame>0):
		tracking = title
		g.pin = 0
		g.tracked = ""
	elif tracking==title:
		tracking = ""


func film_task(day: int) -> String:
	if frame==3 and day>=ready_day:
		return "Collect the print from Etta"
	return ["Ask Etta about her camera","Take a picture at the cairn","Bring the film to Etta","Wait until tomorrow","Etta has her photograph."][frame]


func film_hint(day: int) -> String:
	if frame==3 and day>=ready_day:
		return "The chemist sent the prints on the ferry. Meet Etta at her red tent."
	return ["Etta trusts you with the last shot on her roll of film. Find her in the Mournes.",
		"Go east from the tent to the summit. Raise the camera and press E or A to take the shot.",
		"Take the roll back down the ridge to the red tent.",
		"The film is at the chemist's. Sleep at the cottage and return to the tent tomorrow.",
		"Earned 15 coins. View your print on the bedside table at home."][frame]


func etta(g) -> void:
	g.book.greet("Etta",g._day())
	if giant==0:
		giant = 1
		if g.bell_echo:
			g._talk("ETTA","Three rings then PRESENT, MISS? I thought it was the wireless. Look down the track. There's a boot print big enough to take a bath in. Measure it for me?")
		else:
			g._talk("ETTA","I'm here to prove Finn McCool exists. Got a photo of him yesterday. Turned out to be my thumb. Would ye measure that print down the track?")
	elif giant==3:
		giant = 4
		g.coins += 12
		g._talk("ETTA  /  +12 COINS","He remembered the knot? Your grandad taught us that one on the ferry. We used to tie up both ends in case the island got away." if asked_lace else "Eleven yards? That's my tent rope! I lent it to a very tall fellow with one loose boot. Oh. Give us a minute here.")
	elif giant<4:
		g._talk("ETTA",HINTS[giant])
	elif g.book.hearts.get("Etta",0)<3:
		g._talk("ETTA","The paper ran my photo. Caption said 'Local thumb on holiday'. I'll give it another go when I get a fresh roll.")
	else:
		match frame:
			0:
				frame = 1
				g._talk("ETTA","One shot left. Here, take my camera up to the cairn. I'll stand by the tent for scale. Mind the wee button on the top.")
			1:
				g._talk("ETTA","Get up to the cairn and point her back this way. And keep your thumb tucked in.")
			2:
				frame = 3
				ready_day = g._day()+1
				g._talk("ETTA","I'll send that roll over on the ferry. The chemist does next-day prints. That's if he's finished doing the school photos.")
			3:
				if g._day()<ready_day:
					g._talk("ETTA","Tomorrow, pet. He's still on Primary Four.")
				else:
					frame = 4
					g.coins += 15
					g.sound.play("till",0.6)
					g._talk(PRINT_TITLE,"The chemist charged me for an enlargement. I told him the big lad came that size! Fifteen coins and a copy for your bedside table.")
			4:
				g._talk(PRINT_TITLE,"There he is. I sent him a copy. He keeps it in his wallet, between two sheets of plywood.")


func snap(g) -> void:
	if frame!=1:
		return
	frame = 2
	shutter_at=g.time
	g.sound.play("chop",0.4,1.8)
	g._talk(SHUTTER,"Click. A voice behind the tent says, 'Was I blinking?' The little wheel winds the film back into its case.")


func bedside(g) -> void:
	g.draw_rect(Rect2(88,52,22,18),Color("#42242c"))
	g.draw_rect(Rect2(89,53,20,16),Color("#b6723a"))
	g.draw_rect(Rect2(89,53,20,1),Color("#ffd784"))
	g.draw_rect(Rect2(90,54,18,14),Color("#ffe6b1"))
	g.draw_rect(Rect2(91,55,16,11),Color("#89c4d2"))
	g.draw_texture_rect_region(ART,Rect2(91,55,16,9),Rect2(0,0,1536,479))
	var width := 12 if zoomed else 9
	g.draw_texture_rect_region(g.book.PORTRAITS,Rect2(107-width,55,width,9),Rect2(Vector2.ZERO,g.book.PORTRAITS.get_size()*Vector2(0.5,4.5/width)))
	g.draw_rect(Rect2(91,63,16,3),Color("#547045"))
	g.draw_rect(Rect2(93,61,3,4),Color("#e9ad43"))
	g.draw_rect(Rect2(93,60,3,2),Color("#63332a"))


func photo(g, developed: bool) -> void:
	var o = g.overlay
	o.draw_rect(Rect2(0,0,960,540),g.INK)
	var paper := Color("#ffeac4") if developed else Color("#52828b")
	o.draw_rect(Rect2(154,13,652,343),paper)
	o.draw_rect(Rect2(164,23,632,301),Color("#90c7dc"))
	o.draw_rect(Rect2(164,190,632,134),Color("#768548"))
	o.draw_texture_rect_region(ART,Rect2(164,23,632,194),Rect2(0,0,1536,479))
	if zoomed:
		# Only the top of Finn's portrait is in the viewfinder at 50 mm.
		var source: Vector2=g.book.PORTRAITS.get_size()*Vector2(0.5,0.35)
		o.draw_texture_rect_region(g.book.PORTRAITS,Rect2(367,21,370,259),Rect2(Vector2.ZERO,source))
	else:
		g.book.portrait(g,6,Rect2(456,32,254,254))
	# Layer the near ridge over Finn and let the tent stand in the foreground.
	for i in 158:
		var x := 164+i*4
		var y := 228+roundi(11*sin(i*0.056)+5*sin(i*0.14))
		o.draw_rect(Rect2(x,y,4,324-y),Color("#526f46"))
		o.draw_rect(Rect2(x,y,4,4),Color("#afbb60"))
		var bank := 261+roundi(9*cos(i*0.051))
		o.draw_rect(Rect2(x,bank,4,324-bank),Color("#839854"))
		if i%6==0:
			o.draw_rect(Rect2(x,y-5,3,7),Color("#657f43"))
			o.draw_rect(Rect2(x,y-6,4,4),Color("#c79ab4"))
	for i in 82:
		var p := Vector2(167+(i*83)%622,275+(i*31)%45)
		o.draw_rect(Rect2(p,Vector2(7,3)),Color("#728947"))
		o.draw_rect(Rect2(p-Vector2(0,3),Vector2(3,3)),Color("#adc464"))
	o.draw_texture_rect_region(ART,Rect2(170,135,237,158) if zoomed else Rect2(216,135,237,158),Rect2(5,632,518,348))
	o.draw_set_transform(Vector2(387,294) if zoomed else Vector2(478,302),0,Vector2.ONE*(5 if zoomed else 3))
	g._draw_avatar(Vector2.ZERO,Vector2.DOWN,0,o,6)
	o.draw_set_transform(Vector2.ZERO)
	if developed:
		g._label(Vector2(184,346),"THE MOURNES      /      "+("The man behind the hill" if zoomed else "Etta and a passing hillwalker"),16,g.INK)
		g._label(Vector2(694,346),"No. 24",15,g.INK)
	elif g.speaker==SHUTTER:
		var elapsed: float=g.time-shutter_at
		var height := 151*smoothstep(0,0.16,elapsed)
		for y in [23,324-height]:
			o.draw_rect(Rect2(164,y,632,height),Color("#151e28"))
		if elapsed>=0.16:
			o.draw_rect(Rect2(395,138,170,70),Color("#394349"))
			o.draw_rect(Rect2(400,144,160,58),Color("#18272c"))
			o.draw_string(ThemeDB.fallback_font,Vector2(400,184),"00 / 24",HORIZONTAL_ALIGNMENT_CENTER,160,30,g.GOLD)
		g._label(Vector2(186,346),"Film rewound    •    Take the roll to Etta",16,g.IVORY)
	else:
		for corner in [Vector2(186,42),Vector2(774,42),Vector2(186,302),Vector2(774,302)]:
			o.draw_line(corner,corner+Vector2(34*signf(480-corner.x),0),g.IVORY,3)
			o.draw_line(corner,corner+Vector2(0,34*signf(172-corner.y)),g.IVORY,3)
		g._label(Vector2(186,346),("50 mm   •   Close" if zoomed else "35 mm   •   Wide")+"      /      24",16,g.IVORY)
		g._label(Vector2(632,346),"1 FRAME LEFT",16,g.IVORY)


const BOOT := [
	".........................#ssSssssSssSssSssSss#...",
	".........................#ssSssssSssSssSssSss#...",
	".........................#ssSssssSssSssSssSss#...",
	".........................#SSSSSSSSSSSSSSSSSSS#...",
	".......................########################..",
	"......................#bbbbbbhbbbbbbbbbbbbbbbdb#.",
	"......................#hbbbbbhbbbbbbbbbbbbbbbdb#.",
	"......................#bbdddddddddddddddddddddd#.",
	".......................########################..",
	".......................#dddddddbbggggggbbbbbd#...",
	".......................#dddddddbhhhhhhggbbbbd#...",
	"......................#dddddddbhhhhhhhhhbbbbd#...",
	"......................#dddddddbhhbhhhhhhbbbbd#...",
	".....................#dddddddbhhhbhhhhhhbbbbd#...",
	".....................#ddddddbhhhhhhhhhhhbbbbd#...",
	"....................#ddddddbhhhhhhbbbbbbhbbbd#...",
	"...................#ddddddbhhhhhbbhhhhbbbbbbd#...",
	"..................#ddddddbhhhhhhbhhhhhhhbbbbd#...",
	".................#ddddddbhhhhbbbhhhhhhhhbbbbd#...",
	"...............##ddddddbhhhhbbhhhhhhhhhhbbbbd#...",
	"...........####bbdddddbhhhbbhhhhhhhhhhbbbbbbdd#..",
	".......####gggghhbdddbhhbbhhhhhhhhhhhbbbbbbbdd#..",
	".....##hggghhhhhhhbbbhbbhhhhhhhhhhhbbbbddddddd#..",
	"...##hghhhhhhhhhhbbbbbhhhhhhhhhhbbbbdddggggbbd#..",
	"..#hghhhhhhhhhhhbbbbhhhhhhhhhhbbbbddggbbbbbbdd#..",
	".#hhhhhhhhhhhhhbbbbhhhhhhhbbbbbbddgbbbbbbbbbdd#..",
	".#bhhhhhhhhhhbbbbbbbbbbbbbbbbbbbdbbbbbbbbbbbdd#..",
	"#bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbdbbbbbbbbbbbddd#..",
	"#dbbbbbbbbbbbbbbbbbbbddddddddddddddddddddddddd#..",
	"#ddddddddddddddddddddddddddddddddddddddddddddd#..",
	"#ggggggggggggggggggggggggggggggggggggggggggggg#..",
	"###############################################..",
	"#SSSSSSSSSSSSSSSSSSSSSSSSSSSSSS########SSSSSSS#..",
	".##############################.......#########..",
	"..###.###.###.###.###.###.###.........###.###...."]


func rope(o, cord: PackedVector2Array) -> void:
	o.draw_polyline(cord,Color("#372235"),13)
	o.draw_polyline(cord,Color("#ca293b"),8)
	o.draw_polyline(cord,Color("#ff946f"),3)


func boot_film(g,line: Array) -> void:
	var o=g.overlay
	var n: int=g.chapter.beat
	var t: float=g.chapter.elapsed
	var ink := Color("#352535")
	var leather := {"#":ink,"s":Color("#a8a06a"),"S":Color("#565447"),"g":Color("#f5b75e"),"h":Color("#c7753b"),"b":Color("#91492f"),"d":Color("#5b302c")}
	o.draw_rect(Rect2(0,0,960,540),Color("#b0ccd9"))
	o.draw_texture_rect_region(ART,Rect2(-80,0,1190,372),Rect2(0,0,1536,479))
	o.draw_rect(Rect2(0,0,960,380),Color("#bac9db66"))
	for i in 12:
		var mist := Vector2(fposmod(g.time*14+173*i,1360)-210,125+(i*61)%156)
		o.draw_set_transform(mist,0,Vector2(5,1))
		o.draw_circle(Vector2.ZERO,49,Color("#f2eee346"))
	o.draw_set_transform(Vector2.ZERO)
	for i in 160:
		var y := 280+roundi(10*cos(i*0.1))
		o.draw_rect(Rect2(i*6,y,6,400-y),Color("#556b39"))
		o.draw_rect(Rect2(i*6,y,6,6),Color("#92a74d"))
		o.draw_rect(Rect2(i*6,y+11+(43*i)%65,12,4),Color("#748543"))
		if i%4==0:
			o.draw_rect(Rect2(i*6,y-9,6,14),Color("#704869"))
			o.draw_rect(Rect2(i*6,y-13,5,8),Color("#ce93b4"))
	o.draw_texture_rect_region(ART,Rect2(233,94,283,249),Rect2(539,580,467,392))
	var fall := minf(1,t*1.1) if n==0 else 1.0
	var stone := Vector2(365-169*fall,115+212*fall*fall-33*sin(PI*fall))
	o.draw_circle(stone,12,ink)
	o.draw_circle(stone-Vector2(1,3),9,Color("#a09b96"))
	if n>0:
		var drop := smoothstep(0.0,0.42,t) if n==1 else 1.0
		var boot := Vector2(417+roundi(93*(1-drop)),-roundi(371*(1-drop)))
		o.draw_rect(Rect2(boot.x,333,465,24),Color(0.12,0.12,0.1,0.55*drop))
		o.draw_set_transform(boot,0,Vector2(10,10))
		g._sprite_pixels(o,Vector2.ZERO,BOOT,leather,false)
		o.draw_set_transform(Vector2.ZERO)
		for i in 29:
			o.draw_rect(Rect2(boot+Vector2(12+i*16,291),Vector2(9,4)),Color("#eca561"))
		for i in 11:
			o.draw_rect(Rect2(boot+Vector2(324+i*11,83),Vector2(6,3)),Color("#e59148"))
		for i in 5:
			var eye := boot+Vector2(291-6*i-4*i*i,104+24*i)
			o.draw_circle(eye,13,ink)
			o.draw_circle(eye,10,g.GOLD)
			o.draw_circle(eye,6,ink)
			var tip := eye-Vector2(54,10)
			o.draw_line(eye,tip,ink,16)
			o.draw_line(eye,tip,Color("#b62738"),11)
			o.draw_line(eye-Vector2(0,3),tip-Vector2(0,3),Color("#ff8461"),4)
		var knot := boot+Vector2(240,95)
		var cord := PackedVector2Array([knot])
		for i in 35:
			var a := i/34.0
			cord.append(knot+Vector2(-318*a-18*sin(a*4.4),244*a+9*sin(9*a+g.time*2)*sin(a*PI)))
		rope(o,cord)
		for side in [-1,1]:
			var loop := PackedVector2Array()
			for j in 33:
				var phase := j*TAU/32
				loop.append(knot+Vector2(side*38*(1-cos(phase)),17*sin(phase)-17*(1-cos(phase))))
			rope(o,loop)
		o.draw_circle(knot,14,ink)
		o.draw_circle(knot,10,Color("#d33242"))
		o.draw_circle(knot-Vector2(3,3),4,Color("#ff986b"))
		if n==4:
			var at := Vector2(228,331-23*absf(sin(t*6))*exp(-t*3))
			for j in 3:
				o.draw_arc(at-Vector2(0,j*7),20,0,TAU,24,ink,10)
				o.draw_arc(at-Vector2(0,j*7),20,0,TAU,24,Color("#cc3944"),6)
			rope(o,PackedVector2Array([at,at+Vector2(20,12),at+Vector2(52,12)]))
	o.draw_set_transform(Vector2(118,346),0,Vector2(6,6))
	g._draw_avatar(Vector2.ZERO,Vector2.RIGHT,0,o)
	o.draw_set_transform(Vector2.ZERO)
	var words: String=line[1]
	if n==3 and asked_lace:
		words="Your grandad taught me that knot. Said if I tripped on the way to school again he'd have to go and put the hills back."
	g._draw_story(line[0],words)
	if n==2:
		o.draw_rect(Rect2(40,443,880,72),g.INK)
		for i in 2:
			var x := 48+345*i
			var selected := int(asked_lace)==i
			o.draw_rect(Rect2(x,444,327,32),g.GOLD if selected else Color("#385161"))
			g._label(Vector2(x+12,467),["What size are your boots?","Who taught you that knot?"][i],18,g.INK if selected else g.IVORY)
		g._label(Vector2(48,505),"Left / Right    Choose       "+("A" if g.input_hint.begins_with("Stick") else "E")+"    Ask",16,g.GOLD)


func bootprint(g,at: Vector2,reverse: bool) -> void:
	var rows := [
		"............##########......",
		"..#####....##bbhbbhbbh###...",
		".#bbhbb#..##bhhbhhbhhbhb##..",
		"#bbbhbb#.##bhbbhbbhbbhhbb##.",
		"#hbbhbb#.#bhbbhbbhbbhbbhbb#.",
		"#hhbhhh#.#hhbhhbhhbhhbhhbh#.",
		"#bbbhbb#.#bhbbhbbhbbhbbhbb#.",
		"#bbbhbb#.##bhbbhbbhbbhhbb##.",
		".#bbhbb#..##bhhbhhbhhbhb##..",
		".hh###hh....##bhbbhbbh###...",
		"...hhh.......hhh####hhh....."]
	if reverse:
		rows.reverse()
	g._sprite_pixels(g,at,rows,{"#":Color("#69422e"),"b":Color("#895634"),"h":Color("#b77940")},false)


func draw_ridge(g) -> void:
	# The panorama ends halfway down each slope. Cut the last few columns
	# back to the heather at the foot of the ridge.
	var scale_x := 1536.0/560
	g.draw_texture_rect_region(ART,Rect2(1932,-531,496,175),Rect2(32*scale_x,0,496*scale_x,479))
	for side in [-1,1]:
		for i in 16:
			var x := i*2 if side<0 else 558-i*2
			var top := maxi(0,162-i*8-(i*7)%9)
			var bottom := mini(175,166+2*i)
			var slice := Rect2(x*scale_x,top*479.0/175,2*scale_x,(bottom-top)*479.0/175)
			g.draw_texture_rect_region(ART,Rect2(1900+x,-531+top,2,bottom-top),slice)
		for i in 12:
			var stem := Vector2(2180+side*(283-2*i),-362+(i*7)%5)
			g.draw_rect(Rect2(stem,Vector2(3,5)),Color("#4d622c"))
			g.draw_rect(Rect2(stem-Vector2(0,4),Vector2(2,5)),Color("#894677"))
			g.draw_rect(Rect2(stem-Vector2(0,5),Vector2(2,2)),Color("#df9ac1"))


func draw(g) -> void:
	if g._visible_area().intersects(Rect2(1840,-540,640,340)):
		for path: Rect2 in TRAIL:
			g._draw_path(path)
		draw_ridge(g)
		for i in 94:
			var point := Vector2(1910+(i*79)%506,-390+(i*43)%138)
			if absf(point.y+320)<28 or absf(point.x-1954)<17 or CAMP.grow(6).has_point(point):
				continue
			for dx in 5:
				g.draw_rect(Rect2(point+Vector2(dx*2,0),Vector2(2,-3-(i+dx)%5)),Color("#435639"))
				g.draw_rect(Rect2(point+Vector2(dx*2,-4-(i+dx)%5),Vector2(2,3)),Color("#b873aa") if dx%2 else Color("#824974"))
		g.draw_texture_rect_region(ART,Rect2(TENT-Vector2(40,58),Vector2(81,55)),Rect2(5,632,518,348))
		g.draw_texture_rect_region(ART,Rect2(CAIRN-Vector2(25,46),Vector2(50,43)),Rect2(539,580,467,392))
		for i in 2:
			var at := PRINT+Vector2(i*35-6,i*12-13)
			bootprint(g,at,i==1)
		if giant==2:
			for i in 8:
				var mark := PRINT+Vector2(50+8*i,-8+roundf(3*sin(i)))
				g.draw_line(mark,mark+Vector2(5,-2),Color("#8c2734"),2)
				g.draw_line(mark-Vector2.UP,mark+Vector2(4,0),Color("#ef5443"),1)
		g._draw_resident(6)
		if giant==3:
			var glint := TENT+Vector2(0,-62+roundf(sin(g.time*3)*2))
			g.draw_rect(Rect2(glint-Vector2(4,0),Vector2(9,1)),g.GOLD)
			g.draw_rect(Rect2(glint-Vector2(0,4),Vector2(1,9)),g.IVORY)
	g._draw_resident(7)
	if lunch == 1:
		g._sprite_pixels(g,GULL-Vector2(8,10),["..........###...",".........#wwb#..",".........#wwwyyy","........#www#...","##gggggggwww#...","..#gggggwwww#...","...#wwwwwww#....","....#######.....","......y..y......",".....yy.yy......"],{"#":Color("#40364a"),"w":Color.WHITE,"b":Color.BLACK,"g":Color("#b3bace"),"y":Color.ORANGE},false)
