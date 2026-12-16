extends RefCounted

const Kit := preload("res://field_kit.gd")
const GOODS := ["flour_bags","yeast","seeds","wheat","loaves","wood","fish"]
const DOOR := Vector2(283,107)
const OPEN := "Open cottage cupboard"
const FEED := "Burn a log from the cupboard"
var stock := {}
var opened := false
var row := 0
var taking := false
var message := ""


func restore(state: Dictionary) -> void:
	stock={}
	for key in GOODS:
		stock[key]=maxi(0,int(state.get(key,0)))
	opened=false
	message=""


func capacity(g) -> int:
	return Kit.CAPACITY*(1+g.works.house)


func used() -> int:
	var total := 0
	for key in GOODS:
		total+=stock.get(key,0)
	return total


func batch(g) -> int:
	var flour: int = g.flour_bags+stock.get("flour_bags",0)
	var yeast: int = g.yeast+stock.get("yeast",0)
	return mini(g.bakery.capacity(),mini(flour,yeast))


func oven_action(g) -> String:
	var count := batch(g)
	if count>mini(g.flour_bags,g.yeast):
		return "Bake with cupboard supplies"
	return "Bake bread"


func bake(g) -> void:
	var count := batch(g)
	# Ingredients in the bag are used first, making space for the baked loaves.
	var room: int = Kit.CAPACITY-g._used()+g.flour_bags+g.yeast
	count=mini(room,count)
	if count<=0:
		g._show_notice("Make space in the backpack first.")
		return
	for key in ["flour_bags","yeast"]:
		var bag: int = g.get(key)
		var carried := mini(count,bag)
		g.set(key,bag-carried)
		stock[key]=stock.get(key,0)-(count-carried)
	g.loaves+=count
	g._show_notice("Baked one loaf" if count==1 else "Baked %d loaves" % count)


func open(g) -> void:
	opened=true
	message=""
	taking=g._used()==0 and used()>0
	row=0
	for i in GOODS.size():
		if (stock.get(GOODS[i],0) if taking else g.get(GOODS[i]))>0:
			row=i
			break


func transfer(g, stack: bool) -> void:
	var key: String = GOODS[row]
	var bag: int = g.get(key)
	var shelf: int = stock.get(key,0)
	var source := shelf if taking else bag
	var space: int = Kit.CAPACITY-g._used() if taking else capacity(g)-used()
	if source<=0:
		message="None in the cupboard." if taking else "None in your backpack."
		return
	if space<=0:
		message="Your backpack is full." if taking else "The cupboard is full."
		return
	var count := mini(space,source) if stack else 1
	var change := count if taking else -count
	g.set(key,bag+change)
	stock[key]=shelf-change
	message=("Took %d" if taking else "Stored %d") % count
	if stack and count<source:
		message+="    •    No more room"
	g.sound.play("till",0.24,0.82 if taking else 1.15)


func handle(g) -> void:
	if Input.is_action_just_pressed("bag") or Input.is_action_just_pressed("pause_game"):
		opened=false
	elif Input.is_action_just_pressed("move_up") or Input.is_action_just_pressed("move_down"):
		row=wrapi(row+(-1 if Input.is_action_just_pressed("move_up") else 1),0,GOODS.size())
		message=""
	elif Input.is_action_just_pressed("move_left") or Input.is_action_just_pressed("move_right"):
		taking=Input.is_action_just_pressed("move_left")
		message=""
	elif Input.is_action_just_pressed("interact") or Input.is_action_just_pressed("journal"):
		transfer(g,Input.is_action_just_pressed("journal"))
	g._redraw()


func draw(g) -> void:
	var o=g.overlay
	var pad: bool = g.input_hint.begins_with("Stick")
	o.draw_rect(Rect2(0,0,960,540),Color("#0c1c24db"))
	o.draw_rect(Rect2(86,24,788,492),Kit.INK)
	o.draw_rect(Rect2(86,24,788,492),Kit.GOLD,false,2)
	g._label(Vector2(118,67),"Cottage cupboard",26,Kit.GOLD)
	g._label(Vector2(474,65),"Each cottage repair adds 20 spaces.",17,Kit.MINT)
	g._label(Vector2(123,111),"SUPPLIES",16,Kit.MINT)
	g._label(Vector2(319,111),"BAG    %d / %d" % [g._used(),Kit.CAPACITY],16,Kit.MINT)
	g._label(Vector2(638,111),"CUPBOARD    %d / %d" % [used(),capacity(g)],16,Kit.MINT)
	for i in GOODS.size():
		var y := 146+i*39
		var key: String = GOODS[i]
		var selected := i==row
		if selected or i%2==0:
			o.draw_rect(Rect2(114,y-26,732,38),Color("#3b6162") if selected else Kit.TILE)
		Kit.icon(o,4+i,Rect2(120,y-25,35,35))
		g._label(Vector2(169,y),Kit.ITEMS[i],18,Kit.GOLD if selected else Kit.LIGHT)
		g._label(Vector2(363,y),str(g.get(key)),18)
		g._label(Vector2(712,y),str(stock.get(key,0)),18)
		if selected:
			g._label(Vector2(482,y),"←   TAKE" if taking else "STORE   →",17,Kit.GOLD)
	g._label(Vector2(121,428),"←  Take       →  Store",17,Kit.MINT)
	g._label(Vector2(380,428),message,17,Kit.GOLD)
	o.draw_line(Vector2(116,449),Vector2(844,449),Color("#43616a"))
	g._label(Vector2(121,487),"D-pad   Choose      A   Move one      X   Move stack      B   Close" if pad else "Arrows   Choose      E   Move one      J   Move stack      Esc   Close",17,Kit.LIGHT)
