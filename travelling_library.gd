extends RefCounted

const TITLE := "Overdue Since 1978"
const RETURN := "Return Mabel's book"
const ASK := "Ask Mabel about the library"
const READ := "Read the travelling book"
const DESK := Vector2(436,124)
const PLACES := ["West Pier","Eastshore","Willow Bank"]
const ROUTE := [2,0,1]
const WRITERS := ["MABEL","JANET","DR DEV","ERIN"]
const PAGES := [
	"The first book was a timetable with all the times crossed out. When your granda missed the boat, we wrote in what we thought he was up to.",
	"Tuesday. A gale took the roof off the hen house. The skipper spent an hour giving lifts to twelve hens and one terribly embarrassed fox.",
	"Wednesday. The boat was late on account of the skipper delivering a baby. Well, a doll. Little girl left it on board and wouldn't go to bed without it.",
	"Thursday. The new skipper was late because the whole school came down to read this book. It took us ages to agree how to spell embarrassed."
]
var step := 0
var selected := 0
var stamped := 0
var last := -1
var pages := 0
var retry := false


func save() -> Dictionary:
	return {"step":step,"selected":selected,"stamped":stamped,"last":last,"pages":pages}


func restore(data: Dictionary) -> void:
	step=clampi(data.get("step",0),0,2)
	selected=clampi(data.get("selected",0),0,3 if step==2 else 2)
	stamped=clampi(data.get("stamped",0),0,3)
	last=data.get("last",-1)
	pages=clampi(data.get("pages",0),0,PAGES.size())
	retry=false


func unlocked(g) -> bool:
	return step>0 or maxi(g.book.hearts.get("Dr Dev",0),g.book.hearts.get("Mabel",0))>=2


func next_day(today: int) -> int:
	if step!=2 or pages==PAGES.size():
		return -1
	return maxi(today,last+7) if pages else today


func reminder(today: int) -> String:
	var day:=next_day(today)
	if day<0:
		return ""
	if day==today:
		return "School book box   •   New page today"
	var date: String="Day %d"%(day%112+1)
	if floori(day/112.0)>floori(today/112.0):
		date+=" next year"
	return "School book box   •   "+date


func entry(g) -> Array:
	var label: String=["Find Mabel at Harbour Surgery.","Return the book at school.","%d / 4 library pages"%pages][step]
	var hint: String=["Ask Mabel about the book in the waiting room. She stands to the right of Dr Dev.",
		"Use the blue book box on the right inside Eastshore Primary. It stays open outside lessons.",
		"Read the next page at the school book box."][step]
	if step==2:
		if pages==4:
			hint="All four stories collected. Read them again at Eastshore Primary."
		elif g._day()<last+7:
			var left: int=last+7-g._day()
			hint="The next page arrives at the school book box in %d day%s."%[left,"" if left==1 else "s"]
	return [TITLE,label,pages==4,hint]


func prompt(g) -> String:
	if not step or g.inside.distance_to(DESK)>21:
		return ""
	return RETURN if step==1 else READ


func read(g) -> void:
	if step==1:
		stamped=0
		selected=0
		retry=false
		g._start_scene("library_card")
		return
	if pages<4 and (not pages or g._day()>=last+7):
		last=g._day()
		pages+=1
		selected=pages-1
		if pages==4 and g.tracked==TITLE:
			g.tracked=""
	else:
		selected=wrapi(selected+1,0,pages)
	g._talk("PAGE %d  /  "%[selected+1]+WRITERS[selected],PAGES[selected])


func stamp(g) -> void:
	var left := Input.is_action_just_pressed("move_left")
	if left or Input.is_action_just_pressed("move_right"):
		selected=wrapi(selected+(-1 if left else 1),0,3)
		retry=false
	elif Input.is_action_just_pressed("interact"):
		retry=selected!=ROUTE[stamped]
		g.sound.play("till",0.55,0.62 if retry else 1.12)
		if not retry:
			stamped+=1
			if stamped==3:
				g._advance_scene()


func finish(g) -> void:
	if step!=1:
		return
	step=2
	selected=0
	g.coins+=10
	g._show_notice("10 coins   •   Read the first page at the book box")


func album(g, page: int) -> void:
	var o=g.overlay
	var ink:=Color("#473348")
	var paper:=Color("#f8e5b6")
	var jade:=Color("#9ed3bf")
	o.draw_rect(Rect2(0,0,960,540),g.INK)
	o.draw_rect(Rect2(58,72,844,390),Color("#0d1a22"))
	o.draw_rect(Rect2(55,66,844,390),Color("#345274"))
	o.draw_rect(Rect2(69,79,330,362),paper)
	o.draw_rect(Rect2(399,79,9,362),Color("#c5915c"))
	o.draw_rect(Rect2(409,79,476,362),Color("#263c52"))
	o.draw_rect(Rect2(85,95,298,330),Color("#c5915c"),false,2)
	g._label(Vector2(113,132),"TRAVELLING LIBRARY",19,ink)
	o.draw_rect(Rect2(153,155,160,160),ink)
	if page==3:
		o.draw_texture_rect_region(g.Civic.CLASSROOM,Rect2(157,159,152,152),Rect2(135,0,190,190))
		g.penny.boat(o,Vector2(232,269),4)
	else:
		g.book.portrait(g,[18,17,16][page],Rect2(157,159,152,152))
	g._label(Vector2(119,354),WRITERS[page],23,ink)
	g._label(Vector2(119,390),"EASTSHORE   /   No. 078",15,Color("#a53240"))
	g._label(Vector2(446,139),["The timetable","Twelve hens","Special delivery","Spelling test"][page],28,g.GOLD)
	g._paragraph(Vector2(446,195),PAGES[page],397,20)
	o.draw_line(Vector2(446,367),Vector2(846,367),jade,1)
	g._label(Vector2(446,407),"Page %d    •    %d / 4 found"%[page+1,pages],17,jade)
	for i in 4:
		o.draw_rect(Rect2(750+i*25,390,15,19),g.GOLD if i==page else (jade if i<pages else Color("#516470")))
	g._label(Vector2(69,503),"Left / Right    Turn page" if pages>1 else reminder(g._day()),18,jade)
	g._label(Vector2(670,503),"Esc / B    Back to quests",17,g.GOLD)


func box(g) -> void:
	if not step:
		return
	g.draw_rect(Rect2(DESK-Vector2(17,1),Vector2(35,5)),Color("#3d1a2d77"))
	g.draw_rect(Rect2(DESK-Vector2(16,22),Vector2(32,24)),Color("#352938"))
	g.draw_rect(Rect2(DESK-Vector2(15,21),Vector2(30,22)),Color("#366aa3"))
	g.draw_rect(Rect2(DESK-Vector2(14,19),Vector2(28,13)),Color("#223249"))
	g.draw_rect(Rect2(DESK-Vector2(15,21),Vector2(30,1)),Color("#74c3e3"))
	for i in 5:
		var p:=DESK+Vector2(-12+i*5,-18+(i*7)%4)
		g.draw_rect(Rect2(p,Vector2(4,12)),[g.GOLD,Color("#5fb89b"),Color("#db6b58")][i%3])
		g.draw_rect(Rect2(p+Vector2(1,2),Vector2(2,3)),g.IVORY)
		g.draw_rect(Rect2(p+Vector2(0,6),Vector2(4,1)),Color("#633849"))
	g.draw_rect(Rect2(DESK-Vector2(14,7),Vector2(28,4)),Color("#223d62"))
	g.draw_rect(Rect2(DESK-Vector2(15,7),Vector2(30,1)),Color("#74c3e3"))
	g.draw_rect(Rect2(DESK-Vector2(5,5),Vector2(10,3)),Color("#bc7738"))
	g.draw_rect(Rect2(DESK-Vector2(4,5),Vector2(8,2)),g.GOLD)
	if step==1 or (pages<4 and (not pages or g._day()>=last+7)):
		g.draw_circle(DESK-Vector2(0,30+sin(g.time*4)*2),3,g.GOLD)


func film(g,beat: Array) -> void:
	var o=g.overlay
	var ink:=Color("#343544")
	var red:=Color("#ae3c3f")
	o.draw_texture_rect(g.Civic.CLASSROOM,Rect2(0,0,960,376),false,Color("#978292"))
	o.draw_rect(Rect2(122,18,716,331),Color("#223d62"))
	o.draw_rect(Rect2(135,29,690,309),Color("#f9e4b9"))
	g._label(Vector2(170,73),"LOUGHSIDE TRAVELLING LIBRARY",23,ink)
	g._label(Vector2(688,72),"No. 078",18,red)
	for j in 3:
		var y:=107+j*44
		o.draw_rect(Rect2(169,y-21,618,2),Color("#c39d78"))
		g._label(Vector2(185,y+7),["03 APR","10 APR","17 APR"][j],18,ink)
		g._label(Vector2(363,y+7),PLACES[ROUTE[j]],19,ink)
		if stamped>j:
			o.draw_rect(Rect2(571,y-16,156,32),red,false,2)
			g._label(Vector2(592,y+7),"RETURNED",18,red)
		elif stamped==j:
			g._label(Vector2(587,y+7),"Stamp here",17,ink)
	for i in 3:
		var x:=173+210*i
		o.draw_rect(Rect2(x,252,190,58),red if selected==i else ink)
		g._label(Vector2(x+30,288),PLACES[i],20,g.IVORY)
	g._draw_story(beat[0],"That stamp belongs to another stop. Match the next line on the card." if retry else beat[1])
