extends RefCounted

const KEEP := Rect2(228,307,213,50)
const REMOVE := Rect2(460,307,213,50)
const RED := Color("#ffa28e")
var slot := -1
var expected := ""
var confirm := false


func summary(g, index: int, at: Vector2, width: int) -> void:
	var lines: PackedStringArray=g.slot_labels[index].split("\n")
	if lines.size()==1:
		g.PauseBoard.fit(g,at,lines[0],width,18,g.IVORY)
		return
	g.PauseBoard.fit(g,at-Vector2(0,10),lines[0],width,17,g.IVORY)
	g.PauseBoard.fit(g,at+Vector2(0,10),lines[1],width,15,Color("#b2e2d6"))


func button(i: int) -> Rect2:
	return Rect2(697,159+56*i,102,36)


func ask(g, i: int) -> void:
	if not g.saves.has_slot(i):
		return
	g.menu_row=i
	g.menu_message=""
	g._refresh_slots()
	expected=g.saves.fingerprint(i)
	if expected.is_empty():
		g.menu_message="Cannot access this save."
		return
	slot=i
	confirm=false


func finish(g, erase: bool) -> void:
	if erase and slot>=0:
		var result: Error = g.saves.delete_slot(slot,expected)
		if result==OK:
			g.menu_message="Slot %d deleted. Ready for a new game." % (slot+1)
		elif result==ERR_BUSY:
			g.menu_message="Save changed. Review the slot and try again."
		else:
			g.menu_message="Could not delete the save. Check file permissions."
		g._refresh_slots()
	slot=-1
	expected=""
	confirm=false


func click(g, at: Vector2) -> void:
	if slot>=0:
		if KEEP.has_point(at) or REMOVE.has_point(at):
			finish(g,REMOVE.has_point(at))
		return
	for i in g.slot_labels.size():
		if button(i).has_point(at) and g.saves.has_slot(i):
			ask(g,i)
			return
		if Rect2(152,154+i*56,656,46).has_point(at):
			g.menu_row=i
			g._confirm_menu()
			return


func handle(g) -> bool:
	if slot<0:
		if not Input.is_action_just_pressed("delete_save"):
			return false
		ask(g,g.menu_row)
	elif Input.is_action_just_pressed("pause_game") or Input.is_action_just_pressed("bag"):
		finish(g,false)
	elif Input.is_action_just_pressed("move_right"):
		confirm=true
	elif Input.is_action_just_pressed("move_left"):
		confirm=false
	elif Input.is_action_just_pressed("interact"):
		finish(g,confirm)
	return true


func draw(g) -> void:
	var o=g.overlay
	var pad: bool=g.input_hint.begins_with("Stick")
	for i in g.slot_labels.size():
		if g.slot_labels[i]=="New game":
			continue
		var rect := button(i)
		o.draw_rect(rect,Color("#543338"))
		g._label(rect.position+Vector2(12,24),"X   Delete" if pad else "Del   Delete",15,RED)
	var guide := "D-pad   Choose    •    A   Open    •    B   Back" if pad else "Arrows   Choose    •    E   Open    •    Esc   Back"
	g._label(Vector2(156,428),g.menu_message if g.menu_message else guide,17,g.GOLD)
	if slot<0:
		return
	o.draw_rect(Rect2(0,0,960,540),Color("#08151de8"))
	o.draw_rect(Rect2(174,118,612,304),g.INK)
	o.draw_rect(Rect2(174,118,612,304),g.GOLD,false,2)
	g._label(Vector2(228,174),"Delete Slot %d?" % (slot+1),28,g.GOLD)
	summary(g,slot,Vector2(228,220),509)
	g._label(Vector2(228,264),"All progress in this slot will be lost. This can't be undone.",17,RED)
	o.draw_rect(KEEP,g.PauseBoard.SELECTED if not confirm else g.PauseBoard.PANEL)
	o.draw_rect(REMOVE,Color("#843e3a") if confirm else Color("#452d33"))
	o.draw_rect(REMOVE if confirm else KEEP,g.GOLD,false,2)
	g._label(Vector2(284,339),"Keep save",19,g.IVORY)
	g._label(Vector2(506,339),"Delete save",19,g.IVORY)
	g._label(Vector2(228,393),"Left / Right   Choose     A   Confirm     B   Back" if pad else "Left / Right   Choose     E   Confirm     Esc   Back",16,g.GOLD)
