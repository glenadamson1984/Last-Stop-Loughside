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
var giant := 0
var lunch := 0
var tracking := ""


func save() -> Dictionary:
	return {"giant":giant,"lunch":lunch,"tracking":tracking}


func restore(state: Dictionary) -> void:
	giant = clampi(state.get("giant",0),0,4)
	lunch = clampi(state.get("lunch",0),0,3)
	tracking = state.get("tracking","")
	if not active(tracking):
		tracking = ""


func active(title: String) -> bool:
	return (title == GIANT and giant < 4) or (title == LUNCH and lunch < 3)


func destination(title: String) -> Vector2:
	if title == GIANT:
		return STEPS[mini(giant,3)]
	return GULL if lunch == 1 else PIER


func objective() -> String:
	return TASKS[giant] if tracking == GIANT else MEALS[lunch]


func prompt(at: Vector2) -> String:
	if at.distance_to(TENT) < 30:
		return "Talk to Etta"
	if at.distance_to(PIER) < 23:
		return "Talk to Dessie"
	if giant == 1 and at.distance_to(PRINT) < 23:
		return "Measure the print"
	if giant == 2 and at.distance_to(CAIRN) < 23:
		return "Listen at the cairn"
	if lunch == 1 and at.distance_to(GULL) < 21:
		return "Question the gull"
	return ""


func interact(g, action: String) -> void:
	var hunt := action != "Talk to Dessie" and action != "Question the gull"
	var title := GIANT if hunt else LUNCH
	if active(title):
		tracking = title
		g.pin = 0
	match action:
		"Talk to Etta":
			if giant == 0:
				giant = 1
				g._talk("ETTA","I'm here to prove Finn McCool exists. Got a photo of him yesterday. Turned out to be my thumb. Would ye measure that print down the track?")
			elif giant == 3:
				giant = 4
				g.coins += 12
				g._talk("ETTA  /  +12 COINS","That's my tent rope! I lent it to a very tall fellow with one loose boot. Oh. Give us a minute here.")
			else:
				g._talk("ETTA",HINTS[giant] if giant < 4 else ["The paper ran my photo. Caption said 'Local thumb on holiday'.","That big lad left me a thank-you note. Had to fold it to get it into the tent."][g._day()%2])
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
			else:
				g._talk("DESSIE","Look by the mill on Home Island." if lunch == 1 else ["I'm fishing for my keys. Long story.","No bites today. I've forgotten the hook again.","I packed two lunches. He's brought a mate."].pick_random())
		"Question the gull":
			lunch = 2
			g._talk("EXHIBIT A","The gull slides a dented tin your way, wipes its beak on the grass and walks off with the dignity of a bank manager.")
	if not active(title):
		tracking = ""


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
		g._draw_avatar(TENT+Vector2(-23,4),Vector2.DOWN,0,g,6)
		if giant == 3:
			g.draw_circle(CAIRN+Vector2(0,-38),4,Color("#ffc55c"))
	g._draw_avatar(PIER,Vector2.DOWN,0,g,7)
	if lunch == 1:
		g._sprite_pixels(g,GULL-Vector2(8,10),["..........###...",".........#wwb#..",".........#wwwyyy","........#www#...","##gggggggwww#...","..#gggggwwww#...","...#wwwwwww#....","....#######.....","......y..y......",".....yy.yy......"],{"#":Color("#40364a"),"w":Color.WHITE,"b":Color.BLACK,"g":Color("#b3bace"),"y":Color.ORANGE},false)
