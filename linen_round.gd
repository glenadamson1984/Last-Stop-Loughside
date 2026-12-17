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

func save() -> Dictionary:
	return {"stop":stop,"last":last,"choice":choice,"rounds":rounds}

func restore(data: Dictionary) -> void:
	stop=data.stop
	last=data.last
	choice=data.choice
	rounds=data.rounds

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
	g._show_notice("Linen round   +18 coins   •   Back in three days")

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
