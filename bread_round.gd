extends RefCounted

# Orders belong to a day, so visiting other islands or loading a slot never resets them.
const CUSTOMERS := ["Una", "Bríd", "Rosie", "Finn McCool", "Schoolhouse"]
const PLACES := ["First house east of the café", "Eastshore garage", "Willow Bank boat shed", "Willow Bank shelter bell", "Rowan Bank school"]
const PRICES := [9, 9, 11, 12, 14]
const DAYS := ["Friday", "Saturday", "Sunday", "Monday", "Tuesday", "Wednesday", "Thursday"]
const INVITATIONS := [
	"Rosie rang while you were out. Tea at Willow Bank! Bring a loaf and jam or three loads of berries. She said to bring your appetite too.",
	"That's the round done. Rosie's after inviting you to Willow Bank. A loaf and jam or three loads of berries. Mind the grease on that note.",
	"Sit down for tea with me at Willow Bank some day, will ye? Bring a loaf and jam or three loads of berries. I'll get the good cups out."
]
const GREETINGS := [
	["You're a dote. Give us a shout next time you're passing.", "That's my lunch sorted. Have you tried it toasted with a bit of butter?"],
	["Ach, brilliant. I've a pair of clean hands here somewhere.", "Stick it on the bench there, would ye? Well away from that tin of grease."],
	["I got seven across at last. Harbour. Now stay for a cup while I get stuck on the next one.", "Set it on the windowsill there, love. I'll put the kettle on."],
	["Ah, would you look at that. A whole loaf. Mind you, I could do with a second slice.", "That's grand. Tell Bríd I haven't touched a chimney since."],
	["A warm loaf for the breakfast club. The tin on the step holds your payment.", "A small hand has left a thank-you note under the coins."]
]

var visits := {}
var sold := 0
var earnings := 0
var invitation := false
var picnic := false
var fresh_berries := false
var school := false
const TIN := "The Blue Tin"
const PIER := Vector2(1366,221)
const CLUES := ["","Search Eastshore pier","Take the tin to Bríd","Lunch at the garage"]
const NOTES := ["","Una spotted a blue lunch tin on the pier below Maeve's café. Look by the planks between the boat and the road.","The lid has Bríd's name on it. Bring the tin to her garage north of Market Street.","Bríd now pays 12 coins for each daily loaf. She and Una have lunch together again."]
var tin := 0
var lunch_day := -1
const LUNCH_ROUTES := {
	5:[Vector3(1785,231,0),Vector3(1785,275,0),Vector3(1950,275,0),Vector3(1950,-58,0),Vector3(2350,-58,65),Vector3(1950,-58,0),Vector3(1950,275,0),Vector3(1785,275,0)],
	3:[Vector3(2410,-84,0),Vector3(2390,-58,92)]
}


func lunch(g, person: int) -> bool:
	var clock := fposmod(g.minutes,1440.0)
	return tin==3 and g._day()>lunch_day and clock>=720 and clock<960 and LUNCH_ROUTES.has(person)


func price(person: int) -> int:
	return 12 if person==1 and tin==3 else PRICES[person]


func tin_prompt(g) -> String:
	if tin==1 and g.player.distance_to(PIER)<20:
		return "Lift the blue lunch tin"
	if tin==2 and g._near_resident(3,g.GARAGE,33) and g.mileage<g._service_limit():
		return "Show Bríd the blue tin"
	return ""


func find_tin(g) -> void:
	if tin==1:
		tin=2
		g._talk("THE BLUE TIN","Under a folded sandwich wrapper is a drawing of a gearbox. In a child's writing, ‘Bríd's garage. Open every day except when there's swimming.’")
		g.sound.play("bell",0.5)
	elif tin==2:
		g._start_scene("blue_tin")


func draw_tin(g) -> void:
	var shared: bool = lunch(g,5) and g._neighbour_pose(5)[0]==Vector2(2350,-58)
	if tin!=1 and not shared:
		return
	var at := Vector2(2370,-64) if shared else PIER+Vector2(16,-9)
	if shared:
		g.draw_rect(Rect2(at+Vector2(-12,-2),Vector2(24,10)),Color("#522d29"))
		g.draw_rect(Rect2(at+Vector2(-11,1),Vector2(22,5)),Color("#ab6746"))
		g.draw_rect(Rect2(at+Vector2(-13,-3),Vector2(26,3)),Color("#ebbb78"))
	g.draw_rect(Rect2(at-Vector2(10,3),Vector2(21,6)),Color("#331c3666"))
	g.draw_rect(Rect2(at-Vector2(9,11),Vector2(18,12)),g.INK)
	g.draw_rect(Rect2(at-Vector2(7,8),Vector2(14,7)),Color("#2856a0"))
	g.draw_rect(Rect2(at-Vector2(8,10),Vector2(16,4)),Color("#60b5e0"))
	g.draw_rect(Rect2(at-Vector2(2,8),Vector2(4,4)),g.GOLD)
	if shared:
		return
	var p := at+Vector2(4,-18+roundf(2*sin(g.time*3)))
	g.draw_rect(Rect2(p-Vector2(0,3),Vector2(1,7)),g.IVORY)
	g.draw_rect(Rect2(p-Vector2(3,0),Vector2(7,1)),g.IVORY)


func cog(o, at: Vector2, angle: float) -> void:
	var ink := Color("#324f77")
	o.draw_arc(at,28,0,TAU,32,ink,4)
	o.draw_arc(at,10,0,TAU,16,ink,4)
	for i in 10:
		var d := Vector2.RIGHT.rotated(angle+TAU*i/10)
		o.draw_line(at+d*27,at+d*36,ink,8)


func film(g, beat: Array, progress: float) -> void:
	var o=g.overlay
	var ink := Color("#182437")
	var paper := Color("#ffedc0")
	for i in 11:
		o.draw_rect(Rect2(0,i*52,960,52),Color("#593632"))
		o.draw_rect(Rect2(0,i*52,960,49),Color("#925139" if i%2 else "#a76140"))
		for j in 8:
			o.draw_rect(Rect2((i*155+j*117)%960,i*52+4+j*6,72,2),Color("#77323766"))
	var lift: float=progress if g.chapter.beat==0 else 1.0
	var p := Vector2(473,185+roundf(22*(1-lift)))
	o.draw_rect(Rect2(p-Vector2(290,139),Vector2(610,308)),Color("#32192d90"))
	for inset in 5:
		var tint: Color=[ink,Color("#539dd4"),Color("#2a699e"),Color("#20437a"),Color("#18355d")][inset]
		o.draw_rect(Rect2(p-Vector2(300,150),Vector2(600,300)).grow(-inset*5),tint)
	o.draw_rect(Rect2(p+Vector2(-31,133),Vector2(62,24)),ink)
	o.draw_rect(Rect2(p+Vector2(-25,138),Vector2(50,15)),g.GOLD)
	o.draw_set_transform(p+Vector2(-117,0),-0.065,Vector2.ONE)
	o.draw_rect(Rect2(-140,-108,277,214),paper)
	for j in 10:
		o.draw_rect(Rect2(-140,-86+j*19,277,1),Color("#44628344"))
	o.draw_string(ThemeDB.fallback_font,Vector2(-110,-63),"Bríd's Garage",HORIZONTAL_ALIGNMENT_CENTER,220,24,ink)
	cog(o,Vector2(-34,0),g.time*0.35)
	cog(o,Vector2(31,0),-g.time*0.35+PI/10)
	o.draw_string(ThemeDB.fallback_font,Vector2(-125,81),"Closed for swimming",HORIZONTAL_ALIGNMENT_CENTER,250,18,ink)
	o.draw_set_transform(p+Vector2(150,0),0.20,Vector2.ONE)
	for i in 7:
		o.draw_rect(Rect2(-90,-119+i*34,187,34),Color("#ba5652" if i%2 else "#f9d39b"))
	for i in 6:
		o.draw_rect(Rect2(-84+i*32,-119,14,238),Color("#fffbe77d"))
	o.draw_set_transform(p+Vector2(144,12),0.54,Vector2.ONE)
	for j in 2:
		var y := 6 if j==0 else 0
		var steel := ink if j==0 else Color("#acbcc9")
		o.draw_rect(Rect2(-15,y-71,30,148),steel)
		o.draw_circle(Vector2(0,76+y),26,steel)
		o.draw_circle(Vector2(0,76+y),12,ink)
		o.draw_arc(Vector2(0,-74+y),31,-0.6,PI+0.6,26,steel,21)
	o.draw_rect(Rect2(-9,-36,5,96),Color("#e3edf6"))
	o.draw_string(ThemeDB.fallback_font,Vector2(-5,-6),"L",HORIZONTAL_ALIGNMENT_LEFT,22,21,ink)
	o.draw_set_transform(Vector2.ZERO)
	g._draw_story(beat[0],beat[1])


const BELLS := "Two Rings"
const FIT := "Restore Grandad's bicycle"
const PAINTS := ["38a79c","129969","dd4136"]
var stops := 0
var paint := 0
var swatch := 1


func ride_tip(person: int) -> int:
	return 2 if paint and person in [0,1] else 0


func next_stop(g) -> int:
	for i in 2:
		if not (stops & (1<<i)) and due(i,g._day()):
			return i
	return -1


func destination(g) -> Vector2:
	if stops==3:
		return g.GARAGE
	var stop := next_stop(g)
	if stop<0 or not g.loaves:
		return g.COTTAGE_DOOR
	return g.Chapter.UNA if stop==0 else g.GARAGE


func route_label(g) -> String:
	if paint:
		return "Grandad's bell rings again"
	if stops==3:
		return "Dismount at Bríd's garage"
	var stop := next_stop(g)
	if stop<0:
		return "Cycle round   •   Rest until tomorrow"
	if not g.loaves:
		return "Pack bread for the cycle round"
	return "Cycle to "+CUSTOMERS[stop]+" with a loaf"


func cycle_entry(g) -> Array:
	var guide := "Deliver a loaf by bike to Una and one to Bríd. Different days are fine. Press E / A at each doorstep while riding. Stow the bike with R / RB to board."
	if stops==3:
		guide="Walk up to the garage and show Bríd the bell." if not paint else "Ride to Una or Bríd with bread for two extra coins per delivery. The other three customers pay their usual rates."
	return [BELLS,route_label(g),paint!=0,guide]


func bell_film(g,beat: Array) -> void:
	var o=g.overlay
	o.draw_rect(Rect2(0,0,960,540),Color("#28343e"))
	for row in 12:
		for col in 32:
			o.draw_rect(Rect2(col*30+10,row*30+6,5,5),Color("#162431"))
	for i in 3:
		cog(o,Vector2(58+i*69,51+(i%2)*55),i*0.75)
	for row in 5:
		o.draw_rect(Rect2(0,208+row*33,960,31),Color("#945037" if row%2 else "#834632"))
		for i in 9:
			o.draw_rect(Rect2((row*41+i*137)%951,216+row*33+i%4*6,36,2),Color("#60333199"))
	var kind := swatch if g.chapter.beat>0 else 0
	var colour := Color(PAINTS[kind])
	o.draw_rect(Rect2(0,127,960,33),g.INK)
	o.draw_rect(Rect2(0,130,960,27),colour)
	o.draw_rect(Rect2(0,133,960,6),colour.lightened(0.45))
	for side in [-1,1]:
		var grip := 0 if side==-1 else 736
		o.draw_rect(Rect2(grip,120,224,46),Color("#201a2a"))
		for j in 18:
			o.draw_rect(Rect2(grip+6+j*12,123,7,38),Color("#493238"))
			o.draw_rect(Rect2(grip+6+j*12,129,7,7),Color("#895341"))
	var centre := Vector2(480,131)
	var brass := Color("#ffce67") if g.chapter.beat>1 else Color("#b08356")
	for radius in [90,84,76,67,63]:
		var tint: Color = g.INK if radius==90 else Color("#864331") if radius in [84,67] else brass
		o.draw_circle(centre,radius,tint)
	o.draw_arc(centre,53,3.4,4.7,14,g.IVORY,6)
	g._label(Vector2(430,143),"1974",34,Color("#7a3c32"))
	if g.chapter.beat==1:
		for i in 2:
			var box := Rect2(169+i*347,255,275,62)
			o.draw_rect(box,Color(PAINTS[i+1]).darkened(0.3))
			o.draw_rect(box,g.GOLD if swatch==i+1 else g.INK,false,5)
			g._label(box.position+Vector2(58,39),"Hedge green" if not i else "Postbox red",24,g.IVORY)
	else:
		var tag: String = "TWO RINGS     /     BREAD AT THE DOOR" if g.chapter.beat<2 else g.player_name.to_upper()+"     /     LOUGHSIDE"
		o.draw_rect(Rect2(223,251,514,63),Color("#512734"))
		g.PauseBoard.fit(g,Vector2(252,291),tag,459,24,g.GOLD)
		if g.chapter.beat>=2:
			for side in [-1,1]:
				var start := -0.72 if side>0 else PI-0.72
				for ring in 2:
					var t := fposmod(g.chapter.elapsed*0.85+0.5*ring,1.0)
					o.draw_arc(centre,100+t*89,start,start+1.44,20,Color(g.GOLD,1-t),5)
	g._draw_story(beat[0],beat[1])


func serialise() -> Dictionary:
	return {"stops":stops,"paint":paint,"swatch":swatch,"tin":tin,"lunch_day":lunch_day,"visits": visits.duplicate(), "sold": sold, "earnings": earnings, "invitation": invitation, "picnic": picnic, "fresh_berries":fresh_berries}


func restore(state: Dictionary) -> void:
	stops=clampi(state.get("stops",0),0,3)
	paint=clampi(state.get("paint",0),0,2) if stops==3 else 0
	swatch=clampi(state.get("swatch",1),1,2)
	tin=clampi(state.get("tin",0),0,3)
	lunch_day=state.get("lunch_day",-1)
	visits = state.get("visits", {}).duplicate()
	sold = state.get("sold", 0)
	earnings = state.get("earnings", 0)
	invitation = state.get("invitation", false)
	picnic = state.get("picnic", false)
	fresh_berries = state.get("fresh_berries",false)


func picnic_line(beat: int, original: String) -> String:
	if fresh_berries:
		if beat==0:
			return "Look at the juice on your fingers, %s! Mash those brambles onto the warm bread. I'll fetch the good china."
		if beat==1:
			return "I could smell those brambles from the far side of the lough. Have ye a slice to spare?"
	return original


func count_customers() -> int:
	return 5 if school else (4 if picnic else 3)


func due(person: int, day: int) -> bool:
	return person >= 0 and person < count_customers() and visits.get(person, -1) != day


func remaining(day: int) -> int:
	var count := 0
	for person in count_customers():
		if due(person, day):
			count += 1
	return count


# Only include bread already made or in the oven. Unmilled wheat is still optional.
func shopping(g, deferred := 0) -> Vector2i:
	var stock: Dictionary=g.cupboard.stock
	var need: int=remaining(g._day())-g.loaves-g.kitchen.batch-stock.get("loaves",0)-deferred
	return Vector2i(maxi(0,need-g.flour_bags-stock.get("flour_bags",0)),
		maxi(0,need-g.yeast-stock.get("yeast",0)))


func quote(g, list: Vector2i) -> int:
	return list.x*g.FLOUR_PRICE+list.y*g.YEAST_PRICE


func shopping_label(g, deferred := 0) -> String:
	var list := shopping(g,deferred)
	if list==Vector2i.ZERO:
		return "Round supplied" if remaining(g._day()) else "Round complete"
	var price := quote(g,list)
	var count := maxi(list.x,list.y)
	return "Round ‹%d/%d›  %d flour + %d yeast  ·  %d coin%s" % [count,count+deferred,list.x,list.y,price,"" if price==1 else "s"]


func deliver(person: int, day: int) -> int:
	if not due(person, day):
		return 0
	visits[person] = day
	sold += 1
	earnings += price(person)
	if remaining(day) == 0:
		invitation = true
	return price(person)


func objective(day: int) -> String:
	if invitation and not picnic:
		return "Tea with Rosie on Willow Bank"
	if remaining(day) == 0:
		return "Today's bread round is done"
	return "%s bread round    %d / %d" % [DAYS[day % 7], count_customers() - remaining(day), count_customers()]
