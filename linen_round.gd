extends RefCounted

const TITLE := "The Linen Round"
const STOPS := [Vector2(1780,821),Vector2(2150,821),Vector2(2390,821),Vector2(1780,821)]
const LABELS := ["Copper Hare • Load blankets","Vets • First basket","Surgery • Second basket","Copper Hare • Collect pay"]
const ACTIONS := ["Load two baskets","Drop off fleeces","Deliver quilts","Collect 18 coins"]
const NAMES := ["Socks","Buttons"]
const CAT := Vector2(1800,794)
var stop := 0
var last := -3
var choice := 0
var rounds := 0
var scrap := false
var duet := false
var played_day := -1
var note := 0
var missed := false
var chime_time := -1.0
const BAR := [0,1,1,0,1,0]

func save() -> Dictionary:
	return {"stop":stop,"last":last,"choice":choice,"rounds":rounds,
		"scrap":scrap,"duet":duet,"played_day":played_day}

func restore(data: Dictionary) -> void:
	stop=data.stop
	last=data.last
	choice=data.choice
	rounds=data.rounds
	scrap=data.get("scrap",false)
	duet=data.get("duet",false)
	played_day=data.get("played_day",-1)
	chime_time=-1.0
	note=0
	missed=false

func due(g) -> bool:
	return g._day()>=last+3

func entry(g) -> Array:
	var hint := "Drive along High Street in south Eastshore. Stop on the road by each basket and use Action. Hugh pays 18 coins for both drops."
	return [TITLE,LABELS[stop] if due(g) else "Fresh linen in %d days"%(last+3-g._day()),not due(g),hint]

func prompt(g) -> String:
	if not g.van_owned or g.riding:
		return ""
	if g.driving and due(g) and g.player.distance_to(STOPS[stop])<29:
		return ACTIONS[stop]
	if rounds and not g.driving and g.player.distance_to(CAT)<16:
		return "Pet "+NAMES[choice]
	return ""

func visit(g) -> void:
	if not g.driving:
		if not scrap:
			scrap=true
			g._show_notice("The Missing Bar   •   Find Niamh inside")
			g._talk(NAMES[choice].to_upper(),"Out comes a paw from under the step. A scrap of music! In Grandad's writing, six wee notes and the words 'For Niamh'. She's just inside the Copper Hare.")
			return
		g._talk(NAMES[choice].to_upper(),["A paw goes straight into your pocket. Still no fish.","She hooks a claw round your sleeve. You're staying another minute.","Two slow blinks. A purr like the wee van on a cold morning."][g._day()%3])
		return
	g.tracked=TITLE
	match stop:
		0:
			g._talk("HUGH","Two baskets off the line. Fleeces for the vets, quilts for the surgery. Bring the empties back and there's eighteen coins in it for you.")
		1:
			g._talk("GRACE","That green one's for a fox cub. Won't sleep a wink unless we tuck it in round his chin." if rounds%2==0 else "See that fox over by the wall? He's wild again. Still comes back to check the washing line.")
		2:
			g._talk("JANET","Leave the empty by the fire while I fold these. Mind you, there's a funny squeak in that handle." if not rounds else "Your granny stitched this one from old school skirts. Half the waiting room can still point out their own bit.")
		3:
			if not rounds:
				g._start_scene("stowaway")
			else:
				finish(g)
				g._talk("HUGH","Both empty this time? I've counted the paws to be sure. Eighteen coins for you and a saucer of water for "+NAMES[choice]+".")
			return
	stop+=1

func finish(g) -> void:
	last=g._day()
	stop=0
	rounds+=1
	g.coins+=18
	if g.tracked==TITLE:
		g.tracked=""
	g._show_notice("Linen round   +18 coins   •   Visit "+NAMES[choice]+" by the pub" if not scrap else "Linen round   +18 coins   •   Back in three days")

func tune_entry() -> Array:
	var hint: String = "Look beside the Copper Hare step on foot. "+NAMES[choice]+" is pawing at something."
	if scrap:
		hint="Take the scrap of music to Niamh on the left inside the Copper Hare. Ring the low and high bells in the order on the page."
	if duet:
		hint="The tune plays on your first sailing each day. Niamh knows the whole piece now."
	return ["The Missing Bar","First sailing chimes" if duet else ("Find Niamh" if scrap else "Visit "+NAMES[choice]),duet,hint]

func key(g) -> void:
	var left := Input.is_action_just_pressed("move_left")
	if not left and not Input.is_action_just_pressed("move_right"):
		return
	missed=int(not left)!=BAR[note]
	if missed:
		g.sound.play("till",0.24,0.65)
		return
	ring(g,note)
	note+=1
	if note==BAR.size():
		g._advance_scene()

func ring(g,i: int) -> void:
	g.sound.play("bell",0.42,0.8 if BAR[i]==0 else 1.2)

func sail(g) -> void:
	if duet and played_day!=g._day():
		played_day=g._day()
		chime_time=0.0
		ring(g,0)

func tick(g,delta: float) -> void:
	var before := floori(chime_time/0.31)
	chime_time+=delta
	var index := floori(chime_time/0.31)
	if index>=BAR.size():
		chime_time=-1.0
	elif index>before:
		ring(g,index)

func music(g,beat: Array) -> void:
	var o=g.overlay
	o.draw_texture_rect_region(g.Town.ROOMS,Rect2(0,0,960,386),Rect2(20,22,1020,410))
	o.draw_rect(Rect2(0,0,960,386),Color("#20182077"))
	o.draw_rect(Rect2(36,65,238,238),g.GOLD)
	g.book.portrait(g,11,Rect2(40,69,230,230))
	o.draw_rect(Rect2(307,48,619,286),g.INK)
	o.draw_rect(Rect2(312,53,609,276),Color("#ffebbc"))
	g._label(Vector2(346,94),"THE LAST CROSSING     /     For Niamh",23,g.INK)
	for j in 5:
		o.draw_rect(Rect2(337,134+18*j,556,2),Color("#ad7c5e"))
	for j in BAR.size():
		var x := 350+j*92
		var y := 205-54*int(BAR[j])
		var ink: Color=Color("#196c5c") if j<note else g.INK
		if j==note and g.chapter.beat==1:
			o.draw_rect(Rect2(x-5,110,76,165),Color("#ffa34b88"))
		o.draw_circle(Vector2(x+27,y),11,ink)
		o.draw_rect(Rect2(x+34,y-39,5,40),ink)
		g._label(Vector2(x,258),"LEFT" if BAR[j]==0 else "RIGHT",18,ink)
	var label := "Low bell  /  Left                 High bell  /  Right"
	if missed:
		label="Try the marked bell again"
	elif note==BAR.size():
		label="All six notes   •   The first boat home"
	g._label(Vector2(348,307),label,19,g.INK)
	g._draw_story(beat[0],beat[1])

func draw(g) -> void:
	if not g.van_owned:
		return
	if due(g) and (g.driving or g.tracked==TITLE):
		var p: Vector2=STOPS[stop]-Vector2(10,48)
		g.draw_rect(Rect2(p,Vector2(20,12)),g.INK)
		g.draw_rect(Rect2(p+Vector2(1,2),Vector2(18,9)),Color("#c28244"))
		for i in 4:
			g.draw_rect(Rect2(p+Vector2(2+i*5,3),Vector2(2,7)),g.GOLD)
		g.draw_rect(Rect2(p+Vector2(2,-2),Vector2(16,4)),Color("#fff7de"))
	if rounds:
		cat(g,g,CAT-Vector2(9,14),1)

func cat(g,o,pos: Vector2,size: int) -> void:
	var rows := [
		"..##......##.....",
		"..#o#....#o#.....",
		"..#po####op#.....",
		"..#podoodop#.....",
		".#ooodoodooo#....",
		".#ow#owwo#wo#....",
		".#ooowppwooo#.##.",
		"..#owwwwwwo#.#oo#",
		"...##wwww##..#do#",
		"...#rrrrrr#..#oo#",
		"..#oowyywoo#.#do#",
		"..#dowwwwod##oo#.",
		"..#oowwwwooooo#..",
		"..#ww#ww#ww###...",
		"..#########......"]
	if fmod(Time.get_ticks_msec()/1000.0,3.6)<0.2:
		rows[5]=".#o##owwo##o#...."
	o.draw_set_transform(pos,0,Vector2.ONE*size)
	g._sprite_pixels(o,Vector2.ZERO,rows,{"#":Color("#432435"),"o":Color("#ee903e"),"d":Color("#af472d"),"w":Color("#fff1cb"),"p":Color("#ff9680"),"r":Color("#a22637"),"y":g.GOLD},false)
	o.draw_set_transform(Vector2.ZERO)

func film(g,beat: Array) -> void:
	var o=g.overlay
	var b: int=g.chapter.beat
	o.draw_rect(Rect2(0,0,960,540),Color("#253b40"))
	for i in 18:
		o.draw_rect(Rect2(i*54,0,51,300),Color("#375053"))
	for side in [54,730]:
		o.draw_rect(Rect2(side,32,176,194),Color("#152c36"))
		for x in 2:
			for y in 2:
				o.draw_rect(Rect2(side+12+x*80,44+y*90,72,80),Color("#ffc273" if y else "#ee9761"))
	o.draw_rect(Rect2(0,270,960,120),Color("#885038"))
	var bob := roundi(sin(Time.get_ticks_msec()/320.0)*3)
	var rise := maxf(0,150-g.chapter.elapsed*520) if b==1 else 0.0
	cat(g,o,Vector2(379,217+bob if b==0 else 68+bob+rise),12)
	for i in 5:
		o.draw_rect(Rect2(291+i*76,250-i%2*12,79,45),Color("#fff1cc"))
	o.draw_rect(Rect2(270,274,420,87),Color("#452435"))
	for y in 3:
		for x in 10:
			o.draw_rect(Rect2(278+x*40,281+y*24,38,21),Color("#d68949" if (x+y)%2 else "#a45236"))
	o.draw_rect(Rect2(260,272,440,14),g.GOLD)
	if b==1:
		for i in 2:
			var x := 307+i*178
			o.draw_rect(Rect2(x,298,157,52),g.INK)
			if choice==i:
				o.draw_rect(Rect2(x+3,301,151,46),g.GOLD)
			g._label(Vector2(x+([44,26][i]),334),NAMES[i],27,g.INK if choice==i else Color.WHITE)
	var line: String=beat[1]
	g._draw_story(beat[0],line.replace("{cat}",NAMES[choice]))
