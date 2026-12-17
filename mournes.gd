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
var frame := 0
var ready_day := 0
var giant := 0
var lunch := 0
var tracking := ""


func save() -> Dictionary:
	return {"frame":frame,"ready_day":ready_day,"giant":giant,"lunch":lunch,"tracking":tracking}


func restore(state: Dictionary) -> void:
	giant = clampi(state.get("giant",0),0,4)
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
	if giant == 1 and at.distance_to(PRINT) < 23:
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
			g._talk(VIEWFINDER,"Etta waves from the tent. A hill behind her leans down to get into the picture.")
		"Measure the print":
			giant = 2
			g._talk("THE RIDGE","Nine of your trainers, heel to toe. A strand of red rope leads towards the cairn. From above comes a mighty sneeze.")
		"Listen at the cairn":
			giant = 3
			g.sound.play("bell")
			g._talk("A VOICE IN THE MIST","Bless me. Here, would ye take this lace back to Etta? Tell her Finn says thanks. And tell her I take a size eleven. In yards.")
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
		"Earned 15 coins. Visit Etta to see the picture again."][frame]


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
		g._talk("ETTA  /  +12 COINS","That's my tent rope! I lent it to a very tall fellow with one loose boot. Oh. Give us a minute here.")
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
					g._talk(PRINT_TITLE,"The chemist charged me for an enlargement. I told him the big lad came that size! Here's your share from the paper.   +15 coins")
			4:
				g._talk(PRINT_TITLE,"There he is. I sent him a copy. He keeps it in his wallet, between two sheets of plywood.")


func snap(g) -> void:
	if frame!=1:
		return
	frame = 2
	g.sound.play("chop",0.4,1.8)
	g._talk("FRAME 24","Click. A voice behind the tent says, 'Was I blinking?' The little wheel winds the film back into its case.")


func photo(g, developed: bool) -> void:
	var o = g.overlay
	o.draw_rect(Rect2(0,0,960,540),g.INK)
	var paper := Color("#ffeac4") if developed else Color("#52828b")
	o.draw_rect(Rect2(154,13,652,343),paper)
	o.draw_rect(Rect2(164,23,632,301),Color("#90c7dc"))
	o.draw_rect(Rect2(164,190,632,134),Color("#768548"))
	o.draw_texture_rect_region(ART,Rect2(164,23,632,194),Rect2(0,0,1536,479))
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
	o.draw_texture_rect_region(ART,Rect2(216,135,237,158),Rect2(5,632,518,348))
	o.draw_set_transform(Vector2(478,302),0,Vector2(3,3))
	g._draw_avatar(Vector2.ZERO,Vector2.DOWN,0,o,6)
	o.draw_set_transform(Vector2.ZERO)
	if developed:
		g._label(Vector2(184,346),"THE MOURNES      /      Etta and a passing hillwalker",16,g.INK)
		g._label(Vector2(694,346),"No. 24",15,g.INK)
	else:
		for corner in [Vector2(186,42),Vector2(774,42),Vector2(186,302),Vector2(774,302)]:
			o.draw_line(corner,corner+Vector2(34*signf(480-corner.x),0),g.IVORY,3)
			o.draw_line(corner,corner+Vector2(0,34*signf(172-corner.y)),g.IVORY,3)
		g._label(Vector2(186,346),"35 mm      •      24 / 24",16,g.IVORY)
		g._label(Vector2(632,346),"1 FRAME LEFT",16,g.IVORY)


func draw(g) -> void:
	if g._visible_area().intersects(Rect2(1840,-540,640,340)):
		for path: Rect2 in TRAIL:
			g._draw_path(path)
		g.draw_texture_rect_region(ART,Rect2(1900,-531,560,175),Rect2(0,0,1536,479))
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
			var at := PRINT+Vector2(i*30,i*10-5)
			g.draw_rect(Rect2(at,Vector2(9,10)),Color("#855834"))
			for dx in 6:
				g.draw_rect(Rect2(at+Vector2(12+dx*2,-1+abs(dx-3)),Vector2(2,13-abs(dx-3)*2)),Color("#77452f" if dx%2 else "#a16b3d"))
		g._draw_resident(6)
		if giant == 3:
			g.draw_circle(CAIRN+Vector2(0,-38),4,Color("#ffc55c"))
	g._draw_resident(7)
	if lunch == 1:
		g._sprite_pixels(g,GULL-Vector2(8,10),["..........###...",".........#wwb#..",".........#wwwyyy","........#www#...","##gggggggwww#...","..#gggggwwww#...","...#wwwwwww#....","....#######.....","......y..y......",".....yy.yy......"],{"#":Color("#40364a"),"w":Color.WHITE,"b":Color.BLACK,"g":Color("#b3bace"),"y":Color.ORANGE},false)
