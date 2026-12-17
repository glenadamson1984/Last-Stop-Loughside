extends RefCounted

const TITLE := "Three for Home"
const PROMPT := "Climb to the lantern room"
const PLACES := ["Grandad's cottage","The old shop","Maeve's café"]
var answered := false
var place := 1
var pan := 1.0
var flashes := 0
var reply := ""
var gleam := 0.0


func ready(g) -> bool:
	return g.works.light>0 and g.beacon_lit and g.chapter.step==g.Chapter.Step.REOPENED


func save() -> Dictionary:
	return {"answered":answered,"place":place,"flashes":flashes}


func restore(data: Dictionary) -> void:
	answered=data.get("answered",false)
	place=clampi(data.get("place",1),0,2)
	pan=place
	flashes=clampi(data.get("flashes",0),0,3)
	reply=""
	gleam=0.0


func start(g) -> void:
	restore({"answered":answered})
	g._start_scene("three_home")


func steer(g,delta: float) -> void:
	pan=move_toward(pan,place,delta*3.6)
	gleam=maxf(0,gleam-delta)
	var left := Input.is_action_just_pressed("move_left")
	if left or Input.is_action_just_pressed("move_right"):
		place=clampi(place+(-1 if left else 1),0,2)
		reply=""
		gleam=0
	elif Input.is_action_just_pressed("interact") and is_equal_approx(pan,place):
		gleam=0.19
		if place!=0:
			reply="Niall holds up a loaf. Close, but that's no lamp." if place==1 else "Maeve waves a tea towel. Try further west."
			g.sound.play("bell",0.22,0.75)
			return
		flashes+=1
		g.sound.play("bell",0.45,0.9+flashes*0.15)
		if flashes==3:
			g._advance_scene()


func compass(g) -> void:
	if not answered or g.stage!=g.Stage.SAILING or g.ferry.distance_to(g.WEST_BERTH)<70:
		return
	var direction: Vector2=g.ferry.direction_to(g.WEST_BERTH)
	var pos: Vector2=(g.ferry+direction*49).round()
	g.draw_circle(pos,7,Color("#1d293de3"))
	g.Family.glass(g,g,pos,g.works.light,1)
	g.draw_line(pos+direction*7,pos+direction*11,g.IVORY,2)


func landscape(g, beat: Array) -> void:
	var o=g.overlay
	var waiting: bool=g.chapter.beat==1
	var night: bool=fposmod(g.minutes,1440)>=1080 or fposmod(g.minutes,1440)<420
	var tint:=Color("#8882af") if night else Color.WHITE
	var season: int=g._season()
	var grass:=Color(["#64844a","#699341","#b28740","#b0c8d9"][season])*tint
	var ridge:=Color(["#879342","#90ad44","#e19d47","#f5fcff"][season])*tint
	var leaves:=Color(["#ffffff","#dfffbb","#ffab63","#89b0cd"][season])*tint
	o.draw_rect(Rect2(0,0,960,540),g.INK)
	o.draw_texture_rect(g.memory.DAWN,Rect2(-roundi(pan*360),-247,1680,945),false,tint)
	for i in 50:
		var shimmer:=Vector2((i*151+roundi(g.time*6))%960,244+i*37%114)
		o.draw_rect(Rect2(shimmer,Vector2(5+i%18,2)),Color(1,0.9,0.67,0.23+0.18*sin(g.time*2+i)))
	# Keep the stones anchored to the shore as the view turns.
	var offset:=roundi(pan*454)
	for i in range(floori(offset/5.0)-3,floori(offset/5.0)+196):
		var x:=i*5-offset
		var edge:=273+roundi(6*sin(i*0.12)+3*cos(i*0.29))
		var crest:=222+roundi(11*cos(i*0.07)+4*sin(i*0.33))
		o.draw_rect(Rect2(x,crest,5,edge-crest),grass)
		o.draw_rect(Rect2(x,crest,5,7+absi(i*29)%11),ridge)
		o.draw_rect(Rect2(x,edge-15,5,12),grass.darkened(0.26))
		o.draw_rect(Rect2(x,edge-4,5,7),Color("#342f41")*tint)
		if i%2==0:
			var h:=6+absi(i*13)%11
			o.draw_rect(Rect2(x-9,edge-h,12,h),Color("#474054")*tint)
			o.draw_rect(Rect2(x-7,edge-h,7,3),Color("#ab8375")*tint)
			o.draw_rect(Rect2(x-9,edge+3,9,2),Color("#ffdfb3")*tint)
	for site in 3:
		var x:=480+roundi((site-pan)*454)
		if x < -200 or x > 1160:
			continue
		for side in [-1,1]:
			for k in 5:
				var tree_x: int=x+side*(74+31*k)-37
				var tree_y:=148+(k*17+site*7)%12
				o.draw_texture_rect_region(g.HARBOUR,Rect2(tree_x,tree_y,78,89),g.TREE_ART,leaves)
				if season==3:
					for tuft in 20:
						var dx:=((tuft*17+k*29)%53)-26
						var dy:=6+absi(dx)/2+(tuft*7+site*17)%27
						o.draw_rect(Rect2(tree_x+35+dx,tree_y+dy,9,4),grass)
						o.draw_rect(Rect2(tree_x+37+dx,tree_y+dy-1,6,3),ridge)
				for post in 4:
					var p:=Vector2(tree_x+22+post*8,244)
					o.draw_rect(Rect2(p,Vector2(8,3)),Color("#533731")*tint)
					o.draw_rect(Rect2(p-Vector2(0,4),Vector2(3,13)),Color("#67423e")*tint)
					o.draw_rect(Rect2(p-Vector2(0,4),Vector2(3,2)),Color("#ffce86")*tint)
		var art: Rect2=[g.COTTAGE_ART,g.SHOP_ART,Rect2(14,14,518,498)][site]
		o.draw_texture_rect_region(g.VILLAGE if site==2 else g.HARBOUR,Rect2(x-76,115,152,141),art,tint)
		if site==0:
			var lamp:=Vector2(x-37,204)
			g.Family.glass(g,o,lamp,g.works.light,3)
			if g.chapter.beat>=2 and fposmod(g.chapter.elapsed,2.6)<0.85:
				o.draw_circle(lamp,26,Color(1,0.88,0.48,0.32))
				o.draw_circle(lamp,8,Color.WHITE)
	if season==3:
		for flake in 84:
			var drift:=Vector2((flake*127+roundi(8*sin(g.time+flake)))%960,roundi(fposmod(flake*43+g.time*(15+flake%13),363)))
			o.draw_rect(Rect2(drift,Vector2.ONE*(1+flake%3)),g.IVORY)
	if waiting and gleam>0:
		o.draw_circle(Vector2(480,200),52,Color(1,0.92,0.68,gleam))
	# Framing bars and engraved brass sight marks.
	for x in [14,924]:
		o.draw_rect(Rect2(x,0,22,365),Color("#2c2734"))
		o.draw_rect(Rect2(x+3,0,4,365),Color("#bc7853"))
	for i in range(-6,7):
		o.draw_rect(Rect2(479+i*35,0,3,23 if i%3==0 else 12),g.INK)
	o.draw_rect(Rect2(310,301,340,46),Color("#122430e8"))
	g._label(Vector2(331,331),PLACES[place],19,g.IVORY)
	for i in 3:
		o.draw_circle(Vector2(565+i*29,324),8,g.GOLD if flashes>i else Color("#586977"))
	g._draw_story(beat[0],reply if waiting and reply!="" else beat[1])
