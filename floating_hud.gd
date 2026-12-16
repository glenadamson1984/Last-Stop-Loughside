extends RefCounted

const DARK := Color("#392330")
const PAPER := Color("#ffe4aa")
const WARM := Color("#79432c")
const LIGHT := Color("#fff4d6")
const GOLD := Color("#ffcd68")
const PANEL := Color("#31202aed")


# Stepped corners and a single pixel highlight keep text legible over water or snow.
static func plate(o, box: Rect2, fill: Color, rim := Color("#ce8c51")) -> void:
	var shadow := box.grow(2)
	shadow.position.y+=3
	o.draw_rect(shadow.grow_individual(-3,0,-3,0),Color("#1a0d2288"))
	for colour in [DARK,rim,fill]:
		o.draw_rect(box.grow_individual(-3,0,-3,0),colour)
		o.draw_rect(box.grow_individual(0,-3,0,-3),colour)
		box=box.grow(-2)


static func width(text: String, size: int) -> int:
	return ceili(ThemeDB.fallback_font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x)


static func tag(g, at: Vector2, text: String, limit: int, size: int, ink: Color, quest := false) -> void:
	if text.is_empty():
		return
	var pad := 36 if quest else 13
	var length := mini(limit,width(text,size)+pad+14)
	plate(g.overlay,Rect2(at,Vector2(length,size+18)),PANEL)
	if quest:
		var p := at+Vector2(18,19)
		g.overlay.draw_colored_polygon(PackedVector2Array([p+Vector2(0,-8),p+Vector2(6,0),p+Vector2(0,8),p-Vector2(6,0)]),GOLD)
		g.overlay.draw_rect(Rect2(p-Vector2(1,3),Vector2(2,6)),WARM)
	g.PauseBoard.fit(g,at+Vector2(pad,size+7),text,length-pad-12,size,ink)


static func status(g, clock: String, day: int) -> void:
	var o=g.overlay
	plate(o,Rect2(744,12,204,67),PAPER)
	g._label(Vector2(756,38),clock,20,DARK)
	g.PauseBoard.fit(g,Vector2(821,37),"%s %d  ·  Y%d"%[g.SEASONS[g._season()],day%112+1,1+floori(day/112.0)],116,15,WARM)
	o.draw_rect(Rect2(755,44,182,1),Color("#cc955a"))
	for i in 5:
		var w: int = [4,7,5,3,1][i]
		o.draw_rect(Rect2(764-w,51+3*i,w*2,3),Color("#b63336"))
	o.draw_rect(Rect2(762,51,4,3),PAPER)
	o.draw_rect(Rect2(760,54,3,2),LIGHT)
	g._label(Vector2(777,67),str(ceili(g.health)),17,DARK)
	o.draw_circle(Vector2(846,59),9,WARM)
	o.draw_circle(Vector2(846,58),7,Color("#f4ac29"))
	o.draw_rect(Rect2(844,53,3,9),LIGHT)
	g.PauseBoard.fit(g,Vector2(861,67),str(g.coins),75,17,DARK)
	var alert := PackedStringArray()
	if g.tired:
		alert.append("Tired")
	if g._losing_heat():
		alert.append("Cold")
	if g.burn_time>0:
		var seconds := ceili(g.burn_time)
		alert.append("Warm %02d:%02d"%[floori(seconds/60.0),seconds%60])
	elif g._cold() or g.room==g.Room.HOME:
		alert.append("Burner out")
	if not alert.is_empty():
		var line := "  ·  ".join(alert)
		tag(g,Vector2(948-mini(246,width(line,15)+27),84),line,246,15,GOLD)


static func tools(g) -> void:
	var o=g.overlay
	for i in 4:
		var x := 658+i*54
		var active: bool = i==g.equipped
		var y := 471 if active else 477
		plate(o,Rect2(x,y,51,51),Color("#ffce6b") if active else PAPER,GOLD if active else Color("#bc7c4c"))
		g.Kit.icon(o,i,Rect2(x+9,y+10,38,38))
		g._label(Vector2(x+5,y+18),g.Kit.KEYS[i],15,DARK)
	plate(o,Rect2(874,477,74,51),PANEL)
	g._label(Vector2(885,498),"B  Bag",15,GOLD)
	g._label(Vector2(885,518),"%d/%d"%[g._used(),g.Kit.CAPACITY],15,LIGHT)


static func draw(g, objective: String, detail: String, clock: String, day: int, controller: bool) -> void:
	status(g,clock,day)
	if g.stage==g.Stage.SHOP_MENU or g.room==g.Room.HOME:
		var stock := "Flour %d   Yeast %d   Seed %d   Wheat %d   Loaves %d   Wood %d"%[g.flour_bags,g.yeast,g.seeds,g.wheat,g.loaves,g.wood]
		tag(g,Vector2(12,56),stock,550,15,LIGHT)
	if g._dialogue_open():
		return
	if g.cast_time>=g.bite_at and g.cast_time>=0:
		plate(g.overlay,Rect2(12,6,478,77),PANEL)
		g._draw_reel(controller)
	else:
		tag(g,Vector2(12,12),objective,600,20,LIGHT,true)
	var indoors: bool = g.room!=g.Room.OUTSIDE
	var on_left: bool = indoors and g.inside.x<175 and g.inside.y>145
	if not indoors:
		tools(g)
	elif not on_left:
		plate(g.overlay,Rect2(840,492,108,36),PANEL)
		g._label(Vector2(851,516),"B  Bag  %d"%g._used(),16,GOLD)
	if g.notice_time>0:
		tag(g,Vector2(12,98 if indoors else 447),g.notice,570,16,GOLD)
	if detail.begins_with("Explore freely"):
		detail="View  Map    X  Log    Start  Pause" if controller else "M  Map    J  Log    Esc  Pause"
	tag(g,Vector2(948-mini(610,width(detail,18)+27) if on_left else 12,492),detail,610,18,LIGHT)
