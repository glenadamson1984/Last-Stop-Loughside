extends RefCounted

const TITLE := "The Star on the Water"
const WATCH := Vector2(780,342)
const PIER := Vector2(316,289)
const COATS := ["#a6a1a0","#ae7c5e","#7893a9"]
const FEATURES := ["A grey one with whiskers like Hugh's.","That brown one's wearing a necklace of seaweed.","The blue one keeps sneezing. It's making waves."]
var aboard := false
var found := false
var voyages := 0
var last := -7
var subject := 0
var lens := 0
var examined := false

func save() -> Dictionary:
	return {"aboard":aboard,"found":found,"voyages":voyages,"last":last,"subject":subject,"lens":lens}

func restore(data: Dictionary) -> void:
	aboard=data.get("aboard",false)
	found=data.get("found",false)
	voyages=data.get("voyages",0)
	last=data.get("last",-7)
	subject=data.get("subject",0)
	lens=data.get("lens",0)
	examined=false

func unlocked(g) -> bool:
	return g.book.party.cards.has("Joshua") and g.legacy.step==g.legacy.Step.HOME

func ready(g) -> bool:
	return unlocked(g) and g._day()>=last+7

func offer(g) -> bool:
	return g.room==g.Room.OUTSIDE and g.stage==g.Stage.EXPLORE and not g.riding and not g.driving and g.docked_berth==g.WEST_BERTH and g.player.distance_to(PIER)<23 and ready(g) and not g.festival.racing(g)

func entry(g) -> Array:
	var task := "Join Joshua at West Pier"
	var text := "On foot beside the ferry at West Pier, use Chat to invite Joshua. You can go again seven days after each trip."
	if aboard:
		task="Bring Joshua back to West Pier" if found else "Look for seals east of West Pier"
		text="Return to West Pier and dock to record the sighting." if found else "Slow down inside the ring by the rocks. Use Action to raise the binoculars. Look for a white star."
	elif not ready(g):
		task="Seal book   •   %d trips"%voyages
		text="The school has Joshua's sketch. In %d days you can head out again."%(last+7-g._day())
	return [TITLE,task,not ready(g),text]

func depart(g) -> void:
	g.tracked=TITLE
	g.mournes.tracking=""
	aboard=true
	subject=(voyages+2)%3
	lens=0
	examined=false
	g.stage=g.Stage.SAILING
	g.linen.sail(g)
	g._start_scene("small_skipper")

func near(g) -> bool:
	return aboard and not found and g.ferry.distance_to(WATCH)<=40

func look(g) -> void:
	if g.velocity.length()>42:
		g._show_notice("Brake inside the ring to raise the binoculars")
		return
	g.velocity=Vector2.ZERO
	examined=false
	g._start_scene("white_star")

func input(g) -> void:
	var left := Input.is_action_just_pressed("move_left")
	if left or Input.is_action_just_pressed("move_right"):
		lens=wrapi(lens+(-1 if left else 1),0,3)
		examined=false
		g.sound.play("till",0.25,1.2)
	elif Input.is_action_just_pressed("interact"):
		if lens!=subject:
			examined=true
		else:
			found=true
			g.sound.play("bell",0.45,1.27)
			g._advance_scene()

func dock(g) -> void:
	if not aboard:
		return
	aboard=false
	if found and g.docked_berth==g.WEST_BERTH:
		last=g._day()
		voyages+=1
		if g.tracked==TITLE:
			g.tracked=""
		g._start_scene("seal_log")
	else:
		g._show_notice("Joshua's ashore   •   Try again at West Pier")
	found=false

func seal(g,o,at: Vector2,id: int,s: float,sketch := false) -> void:
	var bob := 0.0 if sketch else roundf(sin(g.time*2+id)*1.5)
	o.draw_set_transform(at+Vector2(0,bob*s),0,Vector2.ONE*s)
	var fur := Color(COATS[id])
	var rows := [
		"......#######......","....##fffffff##....","...#ffhhfffffff#...",
		"..#ffhffffffffff#..","..#fffffffffffff#..",".#fffffffffffffff#.",
		".#fff##fffff##fff#.",".#ff#w#fffff#w#ff#.",".#fff##fhhhf##fff#.",
		".#ffffhh###hhffff#.","..#ffhhh###hhhff#..","...#fhhhh#hhhhf#...",
		"....#hh##h##hh#....","....#fhhhhhhhff#...","...#ffhhhhhhhfff#..",
		"..#fffhhhhhhhffff#.",".#dfffhhhhhhhffffd#"]
	g._sprite_pixels(o,Vector2(-9,-16),rows,{"#":Color("#19233a"),"f":fur,"h":fur.lightened(0.46),"d":fur.darkened(0.35),"w":Color.WHITE},false)
	for side in [-1,1]:
		for j in 2:
			o.draw_line(Vector2(4*side,-6+j),Vector2(10*side,-7+j*3),Color("#2a2939"),0.45)
	if id==subject or sketch:
		g._sprite_pixels(o,Vector2(-2,-15),["..w..",".www.","wwwww",".www.",".w.w."],{"w":Color("#fffbd2")},false)
	o.draw_rect(Rect2(-11,1,23,2),Color("#96dcd2"))
	o.draw_set_transform(Vector2.ZERO)

func draw(g) -> void:
	if not aboard and not voyages:
		return
	var p := WATCH-Vector2(0,56)
	for j in 3:
		var at := p+Vector2(42*(j-1),j%2*8)
		g.draw_set_transform(at-Vector2(20,12),0,Vector2.ONE*2)
		g._sprite_pixels(g,Vector2.ZERO,[
			"......hhhh..........",".....hlllmmh........","....hllllmmmh.......",
			"...hllmlmmmmmhh.....","..hmmmmmmddmllmh....","..hmmmmmddmmllmmh...",
			".hllmmmdddmmlmmmmh..","hllllmmddmmmmddmmmh.","mmmmdddmmmdddddmmmd.",
			".wdddddmmddmddddddw.","...wwdddddwwddddww..","......wwwwwwww......"],
			{"h":Color("#485368"),"m":Color("#697385"),"l":Color("#999b98"),"d":Color("#39475b"),"w":Color("#9ed5d1")},j==1)
		g.draw_set_transform(Vector2.ZERO)
		seal(g,g,at+Vector2(0,14),j,1)

func film(g,beat: Array) -> void:
	var o=g.overlay
	var watching: bool=g.chapter.scene=="white_star"
	o.draw_rect(Rect2(0,0,960,540),Color("#f7cb97"))
	o.draw_circle(Vector2(708,74),47,Color("#fff2b9"))
	for j in 60:
		var h := roundi(72+29*sin(j*0.16)+22*sin(j*0.33))
		o.draw_rect(Rect2(j*16,h,16,175-h),Color("#798b90"))
	o.draw_rect(Rect2(0,141,960,250),Color("#346983"))
	for j in 96:
		var x := fposmod(j*131+19*g.time,970)-10
		o.draw_rect(Rect2(x,143+j*43%222,15+j%22,3),Color("#6eacb3" if j%3 else "#5392a6"))
	var line: String=beat[1]
	if watching:
		seal(g,o,Vector2(478,302),lens,14)
		for x in range(0,960,4):
			var dy := sqrt(maxf(0,173*173-pow(x-480,2)))
			o.draw_rect(Rect2(x,0,4,183-dy),g.INK)
			o.draw_rect(Rect2(x,183+dy,4,187-dy),g.INK)
		o.draw_arc(Vector2(480,183),174,0,TAU,96,g.GOLD,4)
		g._label(Vector2(45,164),"SEAL WATCH",22,g.GOLD)
		g._label(Vector2(45,202),"Rock   %d / 3"%(lens+1),21,g.IVORY)
		if examined:
			line=FEATURES[lens]+" Keep looking for the star."
	else:
		o.draw_rect(Rect2(0,265,960,112),Color("#8f5437"))
		for x in 14:
			o.draw_rect(Rect2(70*x,265,3,102),Color("#63352d"))
		o.draw_rect(Rect2(0,184,960,10),g.IVORY)
		for x in 8:
			o.draw_rect(Rect2(15+x*136,190,8,87),g.IVORY)
		o.draw_rect(Rect2(268,309,128,39),Color("#532b33"))
		o.draw_rect(Rect2(273,314,118,29),Color("#b74838"))
		o.draw_rect(Rect2(265,306,135,8),g.GOLD)
		o.draw_rect(Rect2(277,334,109,4),g.GOLD)
		g.Family.actor(g,o,1,Vector2(335,280),10,Vector2.RIGHT)
		o.draw_set_transform(Vector2(602,289),0,Vector2.ONE*9)
		g._draw_avatar(Vector2.ZERO,Vector2.LEFT,0,o)
		o.draw_set_transform(Vector2.ZERO)
		var centre := Vector2(454,260)
		for i in 8:
			var spoke := Vector2.from_angle(PI*i/4+0.3*sin(g.time))
			o.draw_line(centre,centre+spoke*81,Color("#552e2e"),11)
		o.draw_arc(centre,62,0,TAU,48,Color("#d99753"),13)
		o.draw_circle(centre,16,g.GOLD)
		for side in [-1,1]:
			var shoulder := Vector2(317,191) if side<0 else Vector2(624,196)
			var hand := centre+Vector2(side*57,-24).rotated(0.3*sin(g.time))
			var elbow := shoulder.lerp(hand,0.46)+Vector2(0,20)
			var cloth := Color("#3989ac") if side<0 else Color(g.TOP_COLORS[g.top_color])
			for pass_id in 2:
				o.draw_polyline(PackedVector2Array([shoulder,elbow,hand]),Color("#352939") if pass_id==0 else cloth,30 if pass_id==0 else 21)
			o.draw_rect(Rect2(hand-Vector2(14,14),Vector2(28,28)),Color("#352939"))
			o.draw_rect(Rect2(hand-Vector2(10,10),Vector2(20,20)),Color("#ffca99"))
		if voyages>1 and g.chapter.scene=="seal_log":
			line=["There's another one for the classroom wall. We'll need a bigger wall.","I wrote the date this time. In a year we'll know which day they come back."][g.chapter.beat]
		elif voyages and g.chapter.scene=="small_skipper":
			line=["I've brought the tin again. Just in case the boat's grown.","Try the rocks again. A seal can change its favourite spot, same as Cookie."][g.chapter.beat]
	g._draw_story(beat[0],line)
