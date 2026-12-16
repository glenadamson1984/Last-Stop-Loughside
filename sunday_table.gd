extends RefCounted

const TITLE := "The Spare Chair"
const SELL := "Sell 1 loaf and 1 jam   •   20 coins"
const SUNDAY := 2
const LINES := [
	"Bert came in for one slice. He was here three hours. That's the point of the spare chair, mind.",
	"Agnes knitted a wee cosy for the jam pot. Now I can't find it among the hats.",
	"Leah's recording the café for the wireless. Would you butter that toast a bit quieter?"
]
var deliveries := 0
var last := -1


func save() -> Dictionary:
	return {"deliveries":deliveries,"last":last}


func restore(state: Dictionary) -> void:
	deliveries=maxi(0,state.get("deliveries",0))
	last=state.get("last",-1)


func recipe() -> int:
	return 2 if deliveries>=3 else 3


func available(g) -> bool:
	return g.cafe_open and not g.legacy.pending() and (deliveries>0 or g.book.hearts.get("Maeve",0)>=2)


func due(g) -> bool:
	return available(g) and (deliveries==0 or (g._day()%7==SUNDAY and last<g._day()))


func ready(g) -> bool:
	return g.loaves>0 and g.jam>0


func objective(g) -> String:
	if not due(g):
		return "Next café order on Sunday"
	if ready(g):
		return "Take bread and jam to Maeve"
	if g.loaves<1:
		return "Bake a loaf for the café"
	if g.kitchen.jam_at>=0 or g.cupboard.stock.get("jam",0)>0:
		return "Collect the jam at home"
	var need: int = recipe()
	var have: int = g.berries+g.cupboard.stock.get("berries",0)
	if have<need:
		return "Pick berries for Maeve   •   %d / %d"%[have,need]
	return "Cook jam beside the oven"


func entry(g) -> Array:
	var hint := "Maeve offers 20 coins for a loaf and a jar of jam. Take the first order any day. Return on Sundays."
	if deliveries>0:
		hint="Sunday special. Take one loaf and one jar to Maeve for 20 coins. %d orders filled."%deliveries
	return [TITLE,objective(g),not due(g),hint]


func goal(g) -> Vector2:
	if ready(g):
		return g.CAFE_DOOR
	if g.loaves==0:
		return g._bread_source()
	if g.kitchen.jam_at<0 and g.cupboard.stock.get("jam",0)==0 and g.berries+g.cupboard.stock.get("berries",0)<recipe():
		return g._berry_goal()
	return g.COTTAGE_DOOR


func sell(g) -> void:
	if not due(g) or not ready(g):
		return
	g.loaves-=1
	g.jam-=1
	g.coins+=20
	last=g._day()
	deliveries+=1
	g.book.greet("Maeve",last)
	g.sound.play("till",0.6)
	if g.tracked==TITLE:
		g.tracked=""
	if deliveries in [1,3]:
		g._start_scene("spare_chair" if deliveries==1 else "kitchen_secret")
	else:
		g._talk("MAEVE  /  +20 COINS",LINES[(deliveries-2)%LINES.size()])


func film(g, beat: Array, pan: float) -> void:
	var o=g.overlay
	var slide := 40.0*pan
	o.draw_texture_rect_region(g.INTERIORS,Rect2(0,0,960,407),Rect2(72+slide,662,1070,477))
	o.draw_rect(Rect2(0,0,960,402),Color("#351b214d"))
	# The table moves a little faster than the café during the camera pan.
	var left := roundf(290-slide*1.6)
	o.draw_rect(Rect2(left,261,448,119),Color("#68313a"))
	for i in 16:
		for j in 4:
			o.draw_rect(Rect2(left+i*28,264+j*28,28,28),Color(["#f6dcb1","#db8471","#a94845"][i%2+j%2]))
	# A low oval keeps the saucer flat against the cloth.
	for point in [Vector2(left+117,280),Vector2(left+252,283),Vector2(left+370,281)]:
		o.draw_set_transform(point,0,Vector2(1,0.22))
		o.draw_circle(Vector2.ZERO,62,Color("#5c202965"))
	o.draw_set_transform(Vector2.ZERO)
	g.Kit.icon(o,8,Rect2(left+173,168,173,136))
	g.Kit.icon(o,12,Rect2(left+65,182,105,111))
	var x := left+372
	var cup := [
		".....##########......",
		"...##cccccccccc##....",
		"..#wwttttttttttww#...",
		"..#wttttttttttttw#...",
		"..#cwttttttttttwc###.",
		"..#bwwwwwwwwwwwwb#cw#",
		"..#bccccccccccccb##w#",
		"..#bcwwwwwwwwwwbb##w#",
		"...#cwwbwbbwbwbb##c#.",
		"...#cwwwbbbbwwbb#w#..",
		"....#cwwwwwcbbb###...",
		"..####ccccbbbb####...",
		".#wwww########wwww#..",
		"..#bcwwwwwwwwwwcb#...",
		"...##bbccccccbb##....",
		".....##########......"
	]
	var colours := {"#":g.INK,"c":Color("#eedcb6"),"w":g.IVORY,"b":Color("#6b92a4"),"t":Color("#9a5431")}
	for y in cup.size():
		var line: String = cup[y]
		for col in line.length():
			if line[col]!=".":
				o.draw_rect(Rect2(x-50+col*5,215+y*5,5,5),colours[line[col]])
	for i in 6:
		var steam := fposmod(g.time*23+i*10,60)
		o.draw_circle(Vector2(x+sin(i+steam*0.1)*6,207-steam),5,Color(1,1,1,0.42-steam/160))
	g._draw_story(beat[0],beat[1])
