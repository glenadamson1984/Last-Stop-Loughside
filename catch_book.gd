extends RefCounted

const TITLE := "Dessie's Five Landings"
const PAGES := ["West Pier","Eastshore","Beacon Island","Willow Bank","Rowan Bank"]
const HAND_IN := "Show Dessie the catch book"
const CLUES := [
	"Grandad's first catch was here. His was a boot.",
	"Look back towards the café. Dessie swears they can smell the bread.",
	"Mind the tide near the lighthouse. The deep water holds bigger fish.",
	"Rosie used to keep a spare rod in the boat shed.",
	"Listen for the school bell just over the water."
]
var lengths := [0,0,0,0,0]
var totals := [0,0,0,0,0]
var awards := 0
var opened := false


func save() -> Dictionary:
	return {"lengths":lengths.duplicate(),"totals":totals.duplicate(),"awards":awards}


func restore(state: Dictionary) -> void:
	opened=false
	awards=clampi(state.get("awards",0),0,2)
	for key in ["lengths","totals"]:
		var stored=state.get(key,[])
		for i in 5:
			get(key)[i]=maxi(0,stored[i]) if stored is Array and i<stored.size() else 0


func piers(g) -> Array:
	return [g.WEST_PIER,g.EAST_PIER,g.BEACON_PIER,g.Chapter.PIER,g.Lost.PIER]


func record(g) -> void:
	var docks := piers(g)
	for i in 5:
		if not docks[i].has_point(g.player):
			continue
		var clock := fposmod(g.minutes,1440)
		var good: bool = g._shower() or clock<540 or clock>=1080
		var cm := randi_range(16,39)+i*3+(8 if good else 0)
		var best: bool = cm>lengths[i]
		totals[i]+=1
		lengths[i]=maxi(cm,lengths[i])
		g._show_notice("%d cm trout   •   %s   •   %s" % [cm,PAGES[i],"New best!" if best else "%d in bag"%g.fish])
		return


func price() -> int:
	return 7 if awards==2 else 5


func needed() -> int:
	for i in (3 if awards==0 else 5):
		if totals[i]==0:
			return i
	return -1


func ready(g) -> bool:
	return g.mournes.lunch==3 and awards<2 and needed()<0


func available(g) -> bool:
	return g.mournes.lunch==3 and (awards!=1 or g.lost.unlocked())


func objective() -> String:
	if awards==2:
		return "Niall pays seven coins per trout"
	var i := needed()
	return "Catch a trout at "+PAGES[i] if i>=0 else "Show Dessie your catch book"


func entry() -> Array:
	var hint := "Land a trout at West Pier, Eastshore and Beacon. Earlier catches count. Open the backpack and press J / X to see your records."
	if awards==1:
		hint="Add Willow Bank and Rowan Bank to the book. You can sell every fish you catch."
	if needed()<0:
		hint="Meet Dessie on the shore below Maeve's café. He only needs to see your records."
	if awards==2:
		hint="All five landings recorded. The brass reel and better price are permanent."
	return [TITLE,objective(),awards==2,hint]


func route(g) -> Array:
	var i := needed()
	if i<0:
		return [g.EAST_BERTH,g.VillageLife.pose(7,g.minutes)[0]]
	return [g._available_berths()[i],piers(g)[i].get_center()]


func award(g) -> void:
	awards+=1
	if g.tracked==TITLE:
		g.tracked=""
	if awards==1:
		g._talk("DESSIE","Three landings! Your grandad left me this brass reel. Fits your rod a treat. Gives you a wider green mark. Try the other two landings when the ferry's running again.")
	else:
		g._talk("DESSIE","Five landings, every one of them. Niall said he'd pay seven coins a trout if I could prove they were still up at Rowan. I hope he remembers saying it.")


func draw(g) -> void:
	var o=g.overlay
	o.draw_rect(Rect2(0,0,960,540),g.INK)
	g._label(Vector2(50,56),"The catch book",29,g.GOLD)
	g._label(Vector2(529,54),("Brass reel" if awards>0 else "Standard reel")+"     •     %d coins per trout"%price(),18,g.book.MINT)
	var open: int = g._available_berths().size()
	for i in 5:
		var y := 105+i*68
		o.draw_rect(Rect2(47,y-28,866,62),g.book.PAPER)
		if totals[i]>0:
			g.Kit.icon(o,10,Rect2(59,y-24,53,53))
		else:
			g._label(Vector2(80,y+9),"?",21,g.book.MINT)
		g._label(Vector2(129,y-2),PAGES[i] if i<open else "Uncharted landing",18,g.IVORY)
		g._label(Vector2(129,y+21),CLUES[i] if i<open else "Restore the ferry route to reach this pier.",15,g.book.MINT)
		g._label(Vector2(691,y+8),"%d caught"%totals[i],16)
		g._label(Vector2(801,y+8),"%d cm"%lengths[i] if lengths[i]>0 else "—",20,g.GOLD)
	var hint := "Dawn, dusk and showers bring bigger trout."
	if ready(g):
		hint="Show Dessie your records on Eastshore."
	elif awards==1 and not g.lost.unlocked():
		hint="Find the last ferry landing to finish the book."
	g._label(Vector2(49,467),hint,18,g.GOLD)
	g._label(Vector2(49,504),"B / X   Backpack" if g.input_hint.begins_with("Stick") else "B / Esc / J   Backpack",16,g.book.MINT)
