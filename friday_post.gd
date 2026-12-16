extends RefCounted

enum Step { BOX, SHOP, CAFE, BELL, REGULAR }
const SCENES := ["mailbag","postmark","blue_letter","post_run"]
const GOALS := ["Check the Willow Bank postbox","Take the mailbag to Niall","Give Maeve the blue letter","Ring the Willow Bank bell"]
const COLLECT := "Collect the Friday post"
const HAND_IN := "Give Niall the Friday post"
const FEE := 8
const POSTBAG := [
	"Rosie's sent back my crossword. She's put 'harbour' in seven across and drawn a wee ferry in the margin.",
	"A postcard for the surgery cat. No stamp, just a paw print. I'll put it on Dr Dev's account.",
	"Here's one for the lighthouse keeper, care of the red phone. If you hear it ringing, will you answer it?",
	"There's a letter here addressed to the tallest man in the Mournes. I'll need a longer ladder.",
	"Erin's sent me a drawing of your boat. That's twice the council's counted me as a passenger and I've never left the shop.",
	"Another envelope full of seeds for Aoife. The postman's satchel was in bloom by the time it got here.",
	"A parcel for Bríd. It rattled the whole way over. She'll know which van it belongs to.",
	"Your grandad used to bring the post in a bread tin. For years I thought the smell of a warm loaf meant the electric bill was in."
]


func receipt(paid: int) -> String:
	return "%d coins for the run. "%paid+POSTBAG[posmod(floori(last_week/7.0),POSTBAG.size())]


func calendar(day: int, today: int) -> String:
	if step!=Step.REGULAR:
		return ""
	if day==today and collected:
		return "Mailbag aboard"
	if day%7!=0 or day<today and day!=last_week:
		return ""
	if day==last_week:
		return "Mailbag aboard" if collected else "Post delivered"
	return "Friday post"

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
