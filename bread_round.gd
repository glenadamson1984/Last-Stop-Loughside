extends RefCounted

# Orders belong to a day, so visiting other islands or loading a slot never resets them.
const CUSTOMERS := ["Una", "Bríd", "Rosie", "Finn McCool", "Schoolhouse"]
const PLACES := ["First house east of the café", "Eastshore garage", "Willow Bank boat shed", "Willow Bank shelter bell", "Rowan Bank school"]
const PRICES := [9, 9, 11, 12, 14]
const DAYS := ["Friday", "Saturday", "Sunday", "Monday", "Tuesday", "Wednesday", "Thursday"]
const INVITATIONS := [
	"Rosie rang while you were out. Tea at Willow Bank! Bring a loaf and jam or three loads of berries. She said to bring your appetite too.",
	"That's the round done. Rosie's after inviting you to Willow Bank. A loaf and jam or three loads of berries. Mind the grease on that note.",
	"Sit down for tea with me at Willow Bank some day, will ye? Bring a loaf and jam or three loads of berries. I'll get the good cups out."
]
const GREETINGS := [
	["You're a dote. Give us a shout next time you're passing.", "That's my lunch sorted. Have you tried it toasted with a bit of butter?"],
	["Ach, brilliant. I've a pair of clean hands here somewhere.", "Stick it on the bench there, would ye? Well away from that tin of grease."],
	["I got seven across at last. Harbour. Now stay for a cup while I get stuck on the next one.", "Set it on the windowsill there, love. I'll put the kettle on."],
	["Ah, would you look at that. A whole loaf. Mind you, I could do with a second slice.", "That's grand. Tell Bríd I haven't touched a chimney since."],
	["A warm loaf for the breakfast club. The tin on the step holds your payment.", "A small hand has left a thank-you note under the coins."]
]

var visits := {}
var sold := 0
var earnings := 0
var invitation := false
var picnic := false
var fresh_berries := false
var school := false


func serialise() -> Dictionary:
	return {"visits": visits.duplicate(), "sold": sold, "earnings": earnings, "invitation": invitation, "picnic": picnic, "fresh_berries":fresh_berries}


func restore(state: Dictionary) -> void:
	visits = state.get("visits", {}).duplicate()
	sold = state.get("sold", 0)
	earnings = state.get("earnings", 0)
	invitation = state.get("invitation", false)
	picnic = state.get("picnic", false)
	fresh_berries = state.get("fresh_berries",false)


func picnic_line(beat: int, original: String) -> String:
	if fresh_berries:
		if beat==0:
			return "Look at the juice on your fingers, %s! Mash those brambles onto the warm bread. I'll fetch the good china."
		if beat==1:
			return "I could smell those brambles from the far side of the lough. Have ye a slice to spare?"
	return original


func count_customers() -> int:
	return 5 if school else (4 if picnic else 3)


func due(person: int, day: int) -> bool:
	return person >= 0 and person < count_customers() and visits.get(person, -1) != day


func remaining(day: int) -> int:
	var count := 0
	for person in count_customers():
		if due(person, day):
			count += 1
	return count


# Only include bread already made or in the oven. Unmilled wheat is still optional.
func shopping(g) -> Vector2i:
	var stock: Dictionary=g.cupboard.stock
	var need: int=remaining(g._day())-g.loaves-g.kitchen.batch-stock.get("loaves",0)
	return Vector2i(maxi(0,need-g.flour_bags-stock.get("flour_bags",0)),
		maxi(0,need-g.yeast-stock.get("yeast",0)))


func quote(g, list: Vector2i) -> int:
	return list.x*g.FLOUR_PRICE+list.y*g.YEAST_PRICE


func shopping_label(g) -> String:
	var list := shopping(g)
	if list==Vector2i.ZERO:
		return "Round supplied" if remaining(g._day()) else "Round complete"
	var price := quote(g,list)
	return "Round   %d flour + %d yeast   ·   %d coin%s" % [list.x,list.y,price,"" if price==1 else "s"]


func deliver(person: int, day: int) -> int:
	if not due(person, day):
		return 0
	visits[person] = day
	sold += 1
	earnings += PRICES[person]
	if remaining(day) == 0:
		invitation = true
	return PRICES[person]


func objective(day: int) -> String:
	if invitation and not picnic:
		return "Tea with Rosie on Willow Bank"
	if remaining(day) == 0:
		return "Today's bread round is done"
	return "%s bread round    %d / %d" % [DAYS[day % 7], count_customers() - remaining(day), count_customers()]
