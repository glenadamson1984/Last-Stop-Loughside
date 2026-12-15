extends RefCounted

const MORNING := preload("res://art/morning.png")
const BRAND := preload("res://art/modern-software.svg")
const SHADOW := Color("#112c3e")
const CREAM := Color("#fff4d0")
const TYPE := {
	"L":["11100","01000","01000","01000","01000","01001","11111"],
	"A":["01110","11011","11011","11111","11011","11011","11011"],
	"S":["01111","11000","11000","01110","00011","00011","11110"],
	"T":["11111","10101","00100","00100","00100","00100","01110"],
	"O":["01110","11011","11011","11011","11011","11011","01110"],
	"P":["11110","11011","11011","11110","11000","11000","11000"],
	"U":["11011","11011","11011","11011","11011","11011","01110"],
	"G":["01111","11000","11000","11011","11001","11001","01111"],
	"H":["11011","11011","11011","11111","11011","11011","11011"],
	"I":["111","010","010","010","010","010","111"],
	"D":["11110","11011","11011","11011","11011","11011","11110"],
	"E":["11111","11000","11000","11110","11000","11000","11111"],
	",":["00","00","00","00","00","00","01","01","10"],
	" ":["00"]
}


static func _letters(target: Node2D, words: String, origin: Vector2, scale: int) -> void:
	for pass_index in 3:
		var x := origin.x
		for letter in words:
			var rows: Array = TYPE[letter]
			for y in rows.size():
				for col in rows[y].length():
					if rows[y][col] == "0":
						continue
					var box := Rect2(x + col * scale, origin.y + y * scale, scale, scale)
					if pass_index == 0:
						target.draw_rect(box.grow(3),SHADOW)
						box.position.y += 5
						target.draw_rect(box.grow(3),SHADOW)
					elif pass_index == 1:
						box.position.y += 3
						target.draw_rect(box,Color("#a66036"))
					else:
						target.draw_rect(box,CREAM if y < 5 else Color("#ffdb91"))
			x += scale * (rows[0].length() + 1)


static func draw(target: Node2D, time: float, controller: bool) -> void:
	target.draw_texture_rect(MORNING,Rect2(0,0,960,540),false)
	for i in 28:
		var location := Vector2(365 + sin(i*14.75)*32, 217 + fposmod(i*43.2,308))
		var sparkle := maxf(0, sin(i*8 + time*2.15))
		target.draw_rect(Rect2(location.round(), Vector2(2 + roundf(sparkle*6),2)),Color(1,1,0.82,sparkle*0.68))
	for i in 6:
		var rise := fposmod(i*10 + time*7,60)
		var drift := 724 - rise*0.67 + 2*sin(time + rise/8)
		target.draw_rect(Rect2(roundf(drift), roundf(84-rise), 6 + floorf(rise*0.2),5),Color(1,0.98,0.93,0.6 - rise*0.01))
	_letters(target,"LAST STOP,",Vector2(45,180),5)
	_letters(target,"LOUGHSIDE",Vector2(43,236),6)
	var font := ThemeDB.fallback_font
	var button := "A" if controller else "E  /  SPACE"
	target.draw_rect(Rect2(41,321,284,52),SHADOW)
	target.draw_rect(Rect2(41,318,284,50),Color("#f5ba66"))
	target.draw_rect(Rect2(44,321,278,44),Color("#14465a"))
	target.draw_string(font, Vector2(41,350),button + "    •    BEGIN",HORIZONTAL_ALIGNMENT_CENTER,284,18,CREAM)
	target.draw_texture_rect(BRAND, Rect2(40,442,56,56),false)
	target.draw_string(font,Vector2(110,461),"DEVELOPED BY",HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("#b5f4d7"))
	target.draw_string(font,Vector2(109,489),"Modern Software",HORIZONTAL_ALIGNMENT_LEFT,-1,24,Color.WHITE)
