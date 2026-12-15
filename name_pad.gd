extends RefCounted

# A controller-only keyboard avoids depending on a Steam overlay or OS keyboard.
const KEYS := "ABCDEFGHIJKLMNOPQRSTUVWXYZÁÉÍÓÚ-' "
const COLS := 9
const SIZE := 36
var opened := false
var index := 0
var text := ""
var upper := true


func begin() -> void:
	opened = true
	index = 0
	text = ""
	upper = true


func handle(g) -> void:
	if Input.is_action_just_pressed("bag") or Input.is_action_just_pressed("pause_game"):
		opened = false
	elif Input.is_action_just_pressed("move_left"):
		index = wrapi(index-1,0,SIZE)
	elif Input.is_action_just_pressed("move_right"):
		index = wrapi(index+1,0,SIZE)
	elif Input.is_action_just_pressed("move_down"):
		index = wrapi(index+COLS,0,SIZE)
	elif Input.is_action_just_pressed("move_up"):
		index = wrapi(index-COLS,0,SIZE)
	elif Input.is_action_just_pressed("skip_scene"):
		upper = not upper
	elif Input.is_action_just_pressed("journal") or (index==34 and Input.is_action_just_pressed("interact")):
		text = text.left(maxi(0,text.length()-1))
		upper = text.is_empty()
	elif Input.is_action_just_pressed("bicycle") or (index==35 and Input.is_action_just_pressed("interact")):
		if text.strip_edges()!="":
			g.name_field.text = text.strip_edges()
		opened = false
	elif Input.is_action_just_pressed("interact") and text.length()<20:
		var ch := KEYS[index]
		text += ch if upper else ch.to_lower()
		upper = ch in [" ","-","'"]


func draw(g) -> void:
	var o = g.overlay
	o.draw_rect(Rect2(0,0,960,540),g.INK)
	g._label(Vector2(148,68),"YOUR NAME",20,g.GOLD)
	g._label(Vector2(148,121),text+"_",29)
	g._label(Vector2(682,119),"%d / 20"%text.length(),17,g.GOLD)
	for i in SIZE:
		var p := Vector2(148+(i%COLS)*74,158+floori(i/float(COLS))*66)
		var selected := index==i
		o.draw_rect(Rect2(p,Vector2(66,56)),g.GOLD if selected else Color("#28474f"))
		var key: String = ["Space","Del","OK"][i-33] if i>=33 else KEYS[i]
		if i<33 and not upper:
			key = key.to_lower()
		o.draw_string(ThemeDB.fallback_font,p+Vector2(0,36),key,HORIZONTAL_ALIGNMENT_CENTER,66,16 if i>=33 else 23,g.INK if selected else g.IVORY)
	g._label(Vector2(148,465),"A   Type     •     X   Delete     •     Y   Case     •     RB   Done     •     B   Cancel",17,g.GOLD)
