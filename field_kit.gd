extends RefCounted

enum Tool { CAN, AXE, ROD, BARROW, NONE }
const CAPACITY := 20
const BARROW_LIMIT := 20
const TOOLS := ["Watering can", "Axe", "Fishing rod", "Wheelbarrow"]
const KEYS := ["↑", "↓", "←", "→"]
const ACTIONS := ["tool_can", "tool_axe", "tool_rod", "tool_barrow"]
const ITEMS := ["Flour", "Yeast", "Seed", "Wheat", "Loaf", "Wood", "Trout", "Jam"]
const SHEET := preload("res://art/kit.png")
const ICONS := [
	Rect2(10,15,365,350), Rect2(370,12,355,350), Rect2(721,12,344,350), Rect2(1069,15,365,350),
	Rect2(0,370,360,360), Rect2(364,370,360,360), Rect2(715,370,360,360), Rect2(1090,370,350,360),
	Rect2(0,725,360,360), Rect2(360,725,360,360), Rect2(720,725,360,360), Rect2(1080,725,360,360)
]
const INK := Color("#152932")
const GOLD := Color("#f5bb70")
const LIGHT := Color("#fff0cd")
const MINT := Color("#9edacc")
const TILE := Color("#28424a")


const PRESERVE := [
	"....########....",
	"...#yyyyyyyy#...",
	"...#ycwccwcy#...",
	"...#crrwwrrc#...",
	"..#crwwrrwwrc#..",
	"..##wpmmmmd###..",
	"..#pwpmmpmmd#...",
	"..#pwwwwwwyd#...",
	"..#pwggwwgyd#...",
	"..#pwwdrdwyd#...",
	"..#pwrdrdwyd#...",
	"..#pyyywwyyd#...",
	"..#mpmmmmrdd#...",
	"..#dppmmdddd#...",
	"...#dddddddd#...",
	"....########...."
]
const GLAZE := {"#":Color("#392338"),"y":Color("#e7a458"),"c":Color("#f79061"),"w":Color("#fff1c8"),"r":Color("#be3c40"),"p":Color("#eb7589"),"m":Color("#9a2759"),"d":Color("#621840"),"g":Color("#42724b")}


static func icon(target: Node2D, index: int, box: Rect2) -> void:
	if index==12:
		var unit := box.size/16.0
		for y in PRESERVE.size():
			var line: String = PRESERVE[y]
			for x in line.length():
				if line[x]!=".":
					target.draw_rect(Rect2((box.position+Vector2(x,y)*unit).floor(),unit.ceil()),GLAZE[line[x]])
		return
	target.draw_texture_rect_region(SHEET, box, ICONS[index])


static func label(target: Node2D, x: int, y: int, value: String, size := 16, colour := LIGHT) -> void:
	target.draw_string(ThemeDB.fallback_font, Vector2(x,y), value, HORIZONTAL_ALIGNMENT_LEFT, -1, size, colour)


static func toolbar(target: Node2D, equipped: int, used: int, controller: bool) -> void:
	for i in TOOLS.size():
		var x := 540 + i * 72
		var rect := Rect2(x, 475, 64, 55)
		target.draw_rect(rect, Color("#49625c") if i == equipped else TILE)
		if i == equipped:
			target.draw_rect(rect, GOLD, false, 2)
		label(target, x + 4, 496, KEYS[i], 16, GOLD)
		icon(target, i, Rect2(x + 15, 482, 46, 46))
	label(target, 843, 497, "B   BAG" if controller else "B   BAG", 15, GOLD)
	label(target, 843, 520, "%d / %d" % [used, CAPACITY], 17)


static func backpack(target: Node2D, amounts: Array, berries: int, equipped: int, controller: bool, pocket := false, recipe := 3) -> void:
	target.draw_rect(Rect2(0,0,960,540), Color("#0e1c26ca"))
	target.draw_rect(Rect2(62,36,836,468), INK)
	target.draw_rect(Rect2(62,36,836,468), GOLD, false, 2)
	var contents := []
	var used := 0
	for i in amounts.size():
		used += amounts[i]
		for n in mini(amounts[i], CAPACITY - contents.size()):
			contents.append(12 if i==7 else 4+i)
	if not pocket:
		label(target, 100, 91, "Backpack", 30)
		label(target, 382, 90, "%d / %d" % [used,CAPACITY], 21, GOLD)
	else:
		label(target,715,405,"Bag  %d / %d" % [used,CAPACITY],16,GOLD)
	for i in CAPACITY:
		var x := 100 + (i % 5) * 73
		var y := 119 + floori(i / 5.0) * 73
		target.draw_rect(Rect2(x,y,66,66), TILE)
		target.draw_rect(Rect2(x,y,66,66), Color("#425e5d"), false, 1)
		if i < contents.size():
			icon(target, contents[i], Rect2(x+4,y+4,58,58))
	if not pocket:
		label(target, 505, 86, "QUICK TOOLS", 17, GOLD)
	for i in TOOLS.size():
		var y := 115 + i * 51
		if i == equipped:
			target.draw_rect(Rect2(502,y,350,50), Color("#425e5d"))
		label(target, 516, y + 33, KEYS[i], 20, GOLD)
		icon(target, i, Rect2(552,y+1,48,48))
		label(target, 614, y + 32, TOOLS[i], 19)
		if i == equipped:
			label(target, 767, y + 31, "IN USE", 14, MINT)
	icon(target, 11, Rect2(500,325,66,66))
	label(target, 576, 351, "Blackberries     %d / %d" % [berries, BARROW_LIMIT], 18)
	label(target, 576, 376, "%d for jam at home • Sell at Niall’s"%recipe, 15, MINT)
	var counts := PackedStringArray()
	for i in ITEMS.size():
		counts.append(ITEMS[i] + " " + str(amounts[i]))
	label(target, 100, 433, "     ".join(counts), 16, LIGHT)
	var hint := "D-pad to equip or stow     •     B to close" if controller else "Arrow keys to equip or stow     •     B or Esc to close"
	label(target, 100, 475, hint, 16, GOLD)
