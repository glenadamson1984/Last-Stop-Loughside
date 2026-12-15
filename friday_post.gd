extends RefCounted

enum Step { BOX, SHOP, CAFE, BELL, REGULAR }
const SCENES := ["mailbag","postmark","blue_letter","post_run"]
const GOALS := ["Check the Willow Bank postbox","Take the mailbag to Niall","Give Maeve the blue letter","Ring the Willow Bank bell"]
const COLLECT := "Collect the Friday post"
const HAND_IN := "Give Niall the Friday post"
const FEE := 8

var step := Step.BOX
var collected := false
var last_week := -1


func serialise() -> Dictionary:
	return {"step":step, "collected":collected, "last_week":last_week}


func restore(data: Dictionary) -> void:
	step = clampi(data.get("step", 0), Step.BOX, Step.REGULAR)
	collected = data.get("collected",false)
	last_week = data.get("last_week",-1)


func available(day: int) -> bool:
	return step == Step.REGULAR and not collected and day % 7 == 0 and day > last_week


func objective(day: int) -> String:
	if step != Step.REGULAR:
		return GOALS[step]
	if collected:
		return "Deliver the post to Niall"
	if available(day):
		return "Collect mail at Willow Bank"
	return ""


func complete(key: String, day: int) -> int:
	if step == Step.REGULAR or SCENES[step] != key:
		return 0
	if key == "post_run":
		step = Step.REGULAR
		last_week = day
		return FEE
	step += 1
	return 0


func hand_in() -> int:
	if not collected:
		return 0
	collected = false
	return FEE
