extends RefCounted

# These values go into existing save slots. Append new steps at the end.
enum Step { QUIET, BROKEN, OVEN, SIGNAL, LETTER, ROUND, HOMEWARD, FLUE, REOPENED }
const UNA := Vector2(1804, 231)
const ISLAND := Rect2(456, 836, 746, 570)
const PIER := Rect2(810, 758, 38, 107)
const BERTH := Vector2(829, 735)
const BOARD := Vector2(829, 778)
const SHELTER := Vector2(758, 994)
const POSTBOX := Vector2(956, 1120)
const BOATHOUSE := Rect2(884, 963, 144, 74)
const ROSIE := Vector2(865, 1048)
const BELL := Vector2(743, 991)
const OLD_LANDING := "Willow Bank"
const LANDING_ART := preload("res://art/landing.png")
const SQUALL := preload("res://art/squall.png")
const TITLE := "The Fourth Stop"

# A beat holds the speaker, their line, and an optional camera or artwork cue.
const SCENES := {
	"mailbag": [
		["WILLOW BANK", "Rosie tips out the old postbag. Something rustles in the lining. Four stamped letters slip out through a torn seam.", "envelope"],
		["ROSIE", "See that one for Maeve? Her wee lad wrote it on his first day at sea. He gave it to me the day they stopped collecting here.", "rosie"],
		["ROSIE", "I turned the place upside down looking for those. All that time I was carrying them about with me.", "rosie"],
		["ROSIE", "Would you take the bag to Niall? He's still got the date stamp in the shop.", "mail"]
	],
	"postmark": [
		["NIALL", "Well, if it isn't the Friday post. Here, give us your hand with this drawer.", "shop"],
		["THE SHOP", "Niall turns the brass wheels to today's date. He tests the stamp on the back of a receipt.", "shop"],
		["NIALL", "That'll do rightly. I'll take the three for this side. You get that blue one over to Maeve.", "shop"]
	],
	"blue_letter": [
		["MAEVE", "That's our Conor's writing. I'd know that back-to-front S anywhere.", "counter"],
		["CONOR", "Dear Ma, I got the job. I've a bunk by a porthole. I can see our chimney when we go past. Leave a light on for me on Friday.", "counter"],
		["MAEVE", "All those Fridays. And me thinking he was looking out for the lighthouse.", "counter"],
		["MAEVE", "Tell Rosie I'll pay for the bags. If you'll carry them, we can have the post back. Ring the shelter bell and give her the news.", "counter"]
	],
	"post_run": [
		["ROSIE", "I thought I'd never hear that bell go for the post again.", "ring"],
		["ROSIE", "Your grandad did the run for a cup of tea. You'll get eight coins. Don't tell him I said that.", "company"],
		["THE FERRY LOG", "Willow Bank is back on the postal route. Every Friday a new bag will be waiting in the red box for Niall.", "shelter"]
	],
	"tea": [
		["ROSIE", "A wee loaf, a pot of bramble jam and the good china. Will you ring that bell for me, %s?", "rosie"],
		["FINN McCOOL", "I heard the lid come off the jam from the far side of the lough.", "tea"],
		["ROSIE", "That's your grandad's cup he's got there. Mind the handle, Finn. It's been glued twice.", "tea"],
		["FINN McCOOL", "Was he ever after telling you what he called this place?", "tea"],
		["ROSIE", "Willow Bank. Same as everybody else.", "tea"],
		["FINN McCOOL", "Last stop, Loughside, he'd say. Then he'd turn off the engine and sit here till the stars came out.", "tea"],
		["ROSIE", "Aye. We've time for another cup, haven't we?", "tea"],
		["THE FERRY LOG", "Below the three names you pencil in a fourth. Finn McCool. One loaf, cut thick.", "tea"]
	],
	"storm": [
		["EASTSHORE  /  THAT EVENING", "A warm loaf under your arm. The first few drops of rain. Then the ferry bell rings all by itself.", "westward"],
		["MAEVE", "That's no way to tie a boat, %s. Where's the other end of your rope?", "rope"],
		["THE LOUGH", "The rope goes tight. A hand the size of a hay shed comes up out of the water.", "hand"],
		["FINN McCOOL", "Easy there, wee boat. I've got ye.", "catch"],
		["THE LOUGH", "There's a crack like a tree splitting. Half the chimney lands in the cabbage patch.", "crash"],
		["FINN McCOOL", "Ah. Was that yours?", "giant"],
		["MAEVE", "The boat? No. The chimney? Aye.", "crash"],
		["FINN McCOOL", "I'll set it right. Only, I can't see the old landing in this weather. Where's the light gone?", "giant"],
		["MAEVE", "Well, that's the oven out. Find Bríd up at the garage. She's a head on her when the rest of us are flapping.", "ruin"],
	],
	"garage": [
		["BRÍD", "I've just had a man in here asking for a ladder. He was looking in through the skylight.", "workshop"],
		["BRÍD", "The old flue's cracked. There's a spare at the boat shed on Willow Bank. Your grandad made two of everything.", "tools"],
		["BRÍD", "While I get the tools together, bake a loaf in your cottage for Una. She knows the way over.", "workshop"],
		["BRÍD", "Here, a bag of flour and a bit of yeast. Mind you keep the heel on it. She'll take the head off me if you don't.", "gift"],
	],
	"una": [
		["UNA", "Would you look at that crust. Just the way he did it.", "bread"],
		["UNA", "Every Friday he'd leave two here. I paid for one. The other was wrapped in a page of the paper with the crossword left blank.", "doorstep"],
		["UNA", "That one went to Rosie, our postwoman. She'd row over from Willow Bank to collect it. Said she liked the exercise.", "letter"],
		["UNA", "After her hands got bad he took the ferry to her instead. Never put it on the timetable. She'd have paid him if he had.", "doorstep"],
		["UNA", "There's a brass plate inside the lighthouse door. Hold it up to the lamp. You'll see where to go.", "bread"],
	],
	"signal": [
		["BEACON ISLAND", "Soot wipes away beneath your thumb. A second set of bearings is scratched into the brass.", "plate"],
		["GRANDAD'S LOG", "South, past the two white stones. One bell for the post. Two if you're staying for tea.", "beam"],
		["THE LOUGH", "A light answers from beneath the willows. A fourth stop appears on your chart.", "distant"],
	],
	"willow": [
		["WILLOW BANK", "An empty post bag hangs from the shelter. Someone has put fresh flowers in both pots.", "shelter"],
		["ROSIE", "You're the spit of him, standing there wondering which way the wind's going to go.", "rosie"],
		["ROSIE", "The spare flue? Aye, I know where it is. I've a delivery for you first. That red box at the end of the path.", "mail"],
		["ROSIE", "Go on. It's addressed to you.", "rosie"],
	],
	"post": [
		["A LETTER IN PENCIL", "Dear %s, if you've found this, Rosie's probably put you to work already.", "envelope"],
		["GRANDAD", "I always said I went fishing on Fridays. Truth is, I got lonely after your granny died.", "memory"],
		["GRANDAD", "Rosie knew. She'd make a terrible hash of the crossword so I'd have to come in and help.", "memory"],
		["GRANDAD", "Sell the boat if you want to. Just call in and see her now and then. She'll be stuck on seven across.", "memory"],
		["ROSIE", "Seven letters. Somewhere a boat comes to rest. Starts with H.", "rosie"],
		["ROSIE", "I knew the answer. I just didn't want him going home yet.", "rosie"],
	],
	"bell": [
		["WILLOW BANK", "You pull the bell rope. Once for the post. Then, after a moment, once more.", "ring"],
		["FINN McCOOL", "Two! I know that one. I'll have mine with a drop of milk.", "company"],
		["ROSIE", "You can have the whole churn if you shift that flue for us.", "company"],
		["THE BOATSHED", "The flue fits the ferry deck with an inch to spare. Finn takes the chimney pots under one arm.", "flue"],
		["ROSIE", "Tell Maeve I'll be over on Friday. If there's still a boat, that is.", "rosie"],
	],
	"return": [
		["MAEVE", "There's a giant on my roof and Bríd's up there giving him orders through a funnel.", "counter"],
		["BRÍD", "Half an inch to your left, Finn. Your other left. There. Hold her there.", "repair"],
		["FINN McCOOL", "Would you ever keep me a wee bap for the road?", "repair"],
		["MAEVE", "I've put the whole tray aside for you. Mind the gutter on your way down.", "relit"],
		["EASTSHORE", "A thread of smoke curls past the new chimney pot. Someone has pinned a timetable to the door.", "relit"],
		["MAEVE", "Willow Bank. Fridays. Two for tea. Shall I put your name down as skipper, %s?", "counter"],
		["THE FOURTH STOP", "You take the FOR SALE card out of the wheelhouse window. On the back, you write the first three names on your bread round.", "timetable"],
	]
}

var step := Step.QUIET
var scene := ""
var beat := 0
var elapsed := 0.0

func serialise() -> Dictionary:
	return {"step": step, "scene": scene, "beat": beat, "elapsed": elapsed}


func restore(data: Dictionary) -> void:
	step = clampi(data.get("step", 0), Step.QUIET, Step.REOPENED)
	scene = data.get("scene", "")
	if not SCENES.has(scene):
		scene = ""
	beat = clampi(data.get("beat", 0), 0, SCENES[scene].size() - 1) if playing() else 0
	elapsed = maxf(data.get("elapsed", 0.0), 0.0)


func playing() -> bool:
	return not scene.is_empty()


func start(key: String) -> void:
	assert(SCENES.has(key))
	scene = key
	beat = 0
	elapsed = 0.0


func current() -> Array:
	return SCENES[scene][beat]


func advance(skip: bool) -> String:
	elapsed = 0.0
	beat += 1
	if not skip and beat < SCENES[scene].size():
		return ""
	var finished := scene
	scene = ""
	beat = 0
	return finished


func unlocked() -> bool:
	return step >= Step.LETTER


func damaged() -> bool:
	return step >= Step.BROKEN and step < Step.REOPENED


func objective() -> String:
	match step:
		Step.QUIET:
			return "Call in at Maeve's café"
		Step.BROKEN:
			return "Find Bríd at the garage"
		Step.OVEN:
			return "Bring Una a cottage loaf"
		Step.SIGNAL:
			return "Read the lighthouse plate"
		Step.LETTER:
			return "Visit Rosie at Willow Bank"
		Step.ROUND:
			return "Read the letter in the red box"
		Step.HOMEWARD:
			return "Ring the shelter bell twice"
		Step.FLUE:
			return "Take the flue to Maeve"
	return "The Friday bread round"


func draw_landing(world: Node2D, restored: bool) -> void:
	world.draw_texture_rect_region(LANDING_ART, Rect2(878, 906, 155, 134), Rect2(20, 18, 519, 475))
	world.draw_texture_rect_region(LANDING_ART, Rect2(705, 891, 113, 95), Rect2(562, 65, 513, 424))
	world.draw_texture_rect_region(LANDING_ART, Rect2(943, 1064, 28, 55), Rect2(1186, 20, 242, 483))
	world.draw_texture_rect_region(LANDING_ART, Rect2(854, 819, 32, 33), Rect2(547, 546, 426, 444))
	if restored:
		world.draw_texture_rect_region(LANDING_ART, Rect2(761, 962, 32, 26), Rect2(1037, 583, 463, 408))
