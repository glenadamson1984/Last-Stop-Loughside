extends RefCounted

const Civic = preload("res://civic.gd")
const FILM := preload("res://art/missing_bell.png")
const TITLE := "The Silent Bell"
const SHED := Vector2(81,218)
const SPOTS := [Civic.STATION,Vector2(2586,225),Vector2(2023,779),SHED,Civic.STATION]
const TASKS := ["Call at Eastshore police station","Inspect the school gate","Look behind the fountain","Search the old net shed","Return to the police station","School bell returned"]
const HINTS := [
	"Follow Market Street east to the blue door. The constable needs the ferry skipper.",
	"Someone stole the brass bell. Look for the loose rope just left of the school door.",
	"Erin saw the trolley stop at Market Square. Check the base of the fountain for a delivery tag.",
	"The tag says West Pier. Sail home and search the net shed west of Niall's shop.",
	"Bring the crate number to Constable Kerr. The station is east of the market stalls, on the road above them.",
	"Constable Kerr presented you with a medal and 25 coins. See the medal above your cottage stove."
]
const SCENES := ["bell_theft","bell_found","bell_award"]


static func target(step: int) -> Vector2:
	return SPOTS[clampi(step,0,4)]


static func action(g) -> String:
	if g.bell_case<5 and g.player.distance_to(target(g.bell_case))<21:
		return ["Meet Constable Kerr","Examine blue rope","Read freight tag","Check crate 24","Give Kerr the evidence"][g.bell_case]
	return ""


static func investigate(g) -> void:
	g.pin = 0
	g.tracked = TITLE
	g.mournes.tracking = ""
	match g.bell_case:
		0: g._start_scene("bell_theft")
		1:
			g.bell_case=2
			g._talk("ERIN","That's not our bell rope. It's blue like the rope on a fish crate. A fella wheeled one past the fountain before school.")
		2:
			g.bell_case=3
			g._talk("A SOGGY FREIGHT TAG","Crate 24. West Pier net shed. Somebody's written 'one very heavy haddock' in pencil. The back is covered in brass polish.")
		3: g._start_scene("bell_found")
		4: g._start_scene("bell_award")


static func complete(g, scene: String) -> void:
	if scene=="bell_theft" and g.bell_case==0:
		g.bell_case=1
	elif scene=="bell_found" and g.bell_case==3:
		g.bell_case=4
	elif scene=="bell_award" and g.bell_case==4:
		g.bell_case=5
		g.coins+=25
		g.tracked=""
		g.sound.play("bell")
		g._show_notice("Community medal    •    25 coins")


static func film(g, line: Array, progress: float) -> void:
	var frame := SCENES.find(g.chapter.scene)
	var o = g.overlay
	o.draw_rect(Rect2(0,0,960,540),g.INK)
	var crop := 26*progress
	var start := 26-crop if frame==1 else crop
	o.draw_texture_rect_region(FILM,Rect2(0,0,960,380),Rect2(start,frame*468+6+crop*0.22,1120-crop,452-crop*0.4))
	o.draw_rect(Rect2(0,0,960,34),Color("#12242bcc"))
	g._label(Vector2(32,24),TITLE.to_upper(),16,g.GOLD)
	g._label(Vector2(856,24),"%d / %d" % [g.chapter.beat+1,g.Chapter.SCENES[g.chapter.scene].size()],15)
	g._draw_story(line[0],line[1].replace("{name}",g.player_name))


static func clues(g) -> void:
	if g.bell_case in [1,2,3]:
		var p := target(g.bell_case)
		if g.bell_case==1:
			g.draw_arc(p,6,0,TAU,12,Color("#226091"),3)
			g.draw_line(p+Vector2(4,4),p+Vector2(15,7),Color("#226091"),2)
		elif g.bell_case==2:
			g.draw_rect(Rect2(p-Vector2(6,4),Vector2(12,8)),g.IVORY)
			g.draw_line(p-Vector2(4,0),p+Vector2(4,0),g.INK)
		else:
			g._draw_crate(p)
