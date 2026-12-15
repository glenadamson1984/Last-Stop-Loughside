extends Node2D

enum Stage { INTRO, WALK_TO_PIER, READY_TO_BOARD, SAILING, WALK_TO_CAFE, CAFE_CUTSCENE, EXPLORE, BEACON_SCENE, SHOP_SCENE, SHOP_MENU }
enum Crop { EMPTY, NEEDS_WATER, SPROUTING, NEEDS_SECOND_WATER, RIPENING, RIPE }
enum Screen { TITLE, SLOTS, PLAY, PAUSE, CHARACTER }

const SaveSlots = preload("res://save_slots.gd")

const DEFAULT_NAME := "Glenn"
const CHARACTER_FIELDS := ["Name", "Character", "Hair", "Top", "Trousers", "Footwear", "Start game"]
const CHARACTER_OPTIONS := [
	["Girl", "Boy"],
	["Brunette", "Blond"],
	["Rust", "Moss", "Navy"],
	["Charcoal", "Denim", "Tan"],
	["White trainers", "Boots"]
]
const TOP_COLORS := [Color("#c77c53"), Color("#83975c"), Color("#537997")]
const TROUSER_COLORS := [Color("#34454b"), Color("#536e8c"), Color("#a98a67")]

const VIEW_SIZE := Vector2(960, 540)
const CAMERA_ZOOM := 2.0
const HARBOUR := preload("res://art/harbour.png")
const TERRAIN := preload("res://art/terrain.png")
const COTTAGE_ART := Rect2(16, 42, 493, 492)
const SHOP_ART := Rect2(533, 66, 486, 467)
const TREE_ART := Rect2(1041, 26, 490, 514)
const BOAT_ART := Rect2(9, 606, 541, 332)
const OVEN_ART := Rect2(574, 614, 275, 336)
const PIER_ART := Rect2(884, 646, 644, 305)
const WORLD := Rect2(0, 90, 1432, 376)
const WEST_LAND := Rect2(23, 108, 235, 341)
const EAST_LAND := Rect2(724, 90, 708, 376)
const VILLAGE_HOUSES := [Rect2(1013, 145, 91, 54), Rect2(1155, 163, 91, 54), Rect2(1288, 277, 91, 54)]
const WEST_PIER := Rect2(242, 266, 90, 38)
const EAST_PIER := Rect2(644, 202, 94, 38)
const WEST_BERTH := Vector2(324, 327)
const EAST_BERTH := Vector2(654, 264)
const BEACON_ISLAND := Rect2(390, 112, 180, 78)
const BEACON_PIER := Rect2(461, 183, 37, 35)
const BEACON_BERTH := Vector2(479, 243)
const BEACON_BOARDING := Vector2(479, 207)
const BEACON_DOOR := Vector2(480, 157)
const BERTHS := [WEST_BERTH, EAST_BERTH, BEACON_BERTH]
const COTTAGE := Rect2(47, 194, 87, 48)
const COTTAGE_DOOR := Vector2(89, 252)
const SHOP := Rect2(151, 143, 90, 54)
const SHOP_DOOR := Vector2(190, 207)
const OVEN := Vector2(146, 231)
const WHEAT_PLOT := Vector2(78, 411)
const QUERN := Vector2(159, 415)
const FLOUR_PRICE := 3
const YEAST_PRICE := 1
const SEED_PRICE := 2
const LOAF_PRICE := 7
const BIKE_PRICE := 24
const GROW_SECONDS := 10.0
const WOODPILE := Vector2(201, 373)
const BURN_DURATION := 90.0
const FLOUR := Vector2(281, 281)
const CAFE_DOOR := Vector2(850, 266)
const CAFE_WALLS := Rect2(784, 152, 132, 99)
const START := Vector2(120, 355)
const IVORY := Color("#fff0cd")
const GOLD := Color("#f5bb70")
const INK := Color("#16282f")

const CAFE_LINES := [
	"Ach, %s, there you are. I thought I'd have to shut up shop.",
	"Call in when you're passing. I'll have a wee loaf set by for you."
]

const INTRO_LINES := [
	"Your grandad ran the Loughside ferry. After he died, the route fell quiet.",
	"You came home to sell his boat. Then you found Maeve's note in the wheelhouse.",
	"There's flour down at West Pier. Any chance of one last run? — Maeve"
]
const BEACON_LINES := [
	"Grandad's log: Keep the light on. Someone always comes home late."
]

const SHOP_LINES := [
	"See that old bike? It was your grandad's. I'll keep it by for you.",
	"He used to fish down the old landing. Funny it was never on his chart."
]

var saves := SaveSlots.new()
var screen := Screen.TITLE
var menu_row := 0
var active_slot := -1
var menu_message := ""
var slot_labels: Array[String] = []
var new_game_state: Dictionary
var name_field: LineEdit
var camera := Camera2D.new()
var overlay := Node2D.new()
var pending_slot := -1
var player_name := DEFAULT_NAME
var character_style := 1
var hair_color := 0
var top_color := 0
var trouser_color := 0
var footwear := 0

var coins := 8
var flour_bags := 0
var yeast := 0
var seeds := 0
var wheat := 0
var loaves := 0
var crop := Crop.EMPTY
var growth_time := 0.0
var shop_selection := 0
var met_niall := false
var notice := ""
var notice_time := 0.0
var wood := 0
var wood_remaining := 4
var burn_time := 0.0
var return_stage := Stage.WALK_TO_PIER
var cafe_open := false
var beacon_lit := false
var docked_berth := WEST_BERTH
var dialogue_line := 0
var stage := Stage.INTRO
var player := START
var ferry := WEST_BERTH
var velocity := Vector2.ZERO
var heading := Vector2.RIGHT
var walk_direction := Vector2.DOWN
var walk_phase := 0.0
var time := 0.0
var waves: Array[Vector2] = []
var plants: Array[Vector2] = []
var input_hint := "WASD / arrows  •  E / Space to interact"


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	camera.zoom = Vector2.ONE * CAMERA_ZOOM
	add_child(camera)
	camera.make_current()
	_update_camera(0.0, true)
	var hud_layer := CanvasLayer.new()
	add_child(hud_layer)
	hud_layer.add_child(overlay)
	overlay.draw.connect(_draw_overlay)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5701
	for i in range(215):
		waves.append(Vector2(rng.randf_range(0, 960), rng.randf_range(92, 464)))
	for i in range(420):
		plants.append(Vector2(rng.randf_range(4, WORLD.end.x - 4), rng.randf_range(96, 461)))
	_register_action("move_left", [KEY_A, KEY_LEFT], [JOY_BUTTON_DPAD_LEFT])
	_register_action("move_right", [KEY_D, KEY_RIGHT], [JOY_BUTTON_DPAD_RIGHT])
	_register_action("move_up", [KEY_W, KEY_UP], [JOY_BUTTON_DPAD_UP])
	_register_action("move_down", [KEY_S, KEY_DOWN], [JOY_BUTTON_DPAD_DOWN])
	_register_axis("move_left", JOY_AXIS_LEFT_X, -1.0)
	_register_axis("move_right", JOY_AXIS_LEFT_X, 1.0)
	_register_axis("move_up", JOY_AXIS_LEFT_Y, -1.0)
	_register_axis("move_down", JOY_AXIS_LEFT_Y, 1.0)
	_register_action("interact", [KEY_E, KEY_SPACE], [JOY_BUTTON_A])
	_register_action("brake", [KEY_SHIFT], [JOY_BUTTON_LEFT_SHOULDER])
	_register_action("pause_game", [KEY_ESCAPE], [JOY_BUTTON_START])
	name_field = LineEdit.new()
	name_field.position = Vector2(344, 146)
	name_field.size = Vector2(201, 31)
	name_field.max_length = 20
	name_field.placeholder_text = DEFAULT_NAME
	name_field.accessibility_name = "Character name"
	name_field.text_submitted.connect(_finish_name_edit)
	overlay.add_child(name_field)
	name_field.hide()
	new_game_state = _game_state()
	_refresh_slots()


func _register_action(action: StringName, keys: Array, buttons: Array) -> void:
	if InputMap.has_action(action):
		return
	InputMap.add_action(action, 0.22)
	for key in keys:
		var event := InputEventKey.new()
		event.physical_keycode = key
		InputMap.action_add_event(action, event)
	for button in buttons:
		var event := InputEventJoypadButton.new()
		event.button_index = button
		InputMap.action_add_event(action, event)


func _register_axis(action: StringName, axis: JoyAxis, value: float) -> void:
	var event := InputEventJoypadMotion.new()
	event.axis = axis
	event.axis_value = value
	InputMap.action_add_event(action, event)


func _input(event: InputEvent) -> void:
	if event is InputEventJoypadButton or event is InputEventJoypadMotion:
		input_hint = "Stick / D-pad  •  A to interact"
	elif event is InputEventKey:
		input_hint = "WASD / arrows  •  E / Space to interact"


func _physics_process(delta: float) -> void:
	if screen == Screen.TITLE:
		time += delta
		if Input.is_action_just_pressed("interact"):
			screen = Screen.SLOTS
			menu_row = 0
			menu_message = ""
		_redraw()
		return
	if screen == Screen.SLOTS and Input.is_action_just_pressed("pause_game"):
		screen = Screen.TITLE
		_redraw()
		return
	if screen == Screen.CHARACTER:
		_character_input()
		_redraw()
		return
	if Input.is_action_just_pressed("pause_game") and screen != Screen.SLOTS:
		_toggle_pause()
		_redraw()
		return
	if screen != Screen.PLAY:
		var row_count := SaveSlots.SLOT_COUNT if screen == Screen.SLOTS else 3
		if Input.is_action_just_pressed("move_up"):
			menu_row = wrapi(menu_row - 1, 0, row_count)
			menu_message = ""
		elif Input.is_action_just_pressed("move_down"):
			menu_row = wrapi(menu_row + 1, 0, row_count)
			menu_message = ""
		if Input.is_action_just_pressed("interact"):
			_confirm_menu()
		_redraw()
		return
	time += delta
	if not _dialogue_open():
		burn_time = maxf(0.0, burn_time - delta)
		_grow_wheat(delta)
	notice_time = maxf(0.0, notice_time - delta)
	if stage == Stage.SHOP_MENU:
		if Input.is_action_just_pressed("move_up"):
			shop_selection = wrapi(shop_selection - 1, 0, 5)
		if Input.is_action_just_pressed("move_down"):
			shop_selection = wrapi(shop_selection + 1, 0, 5)
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if stage == Stage.SAILING:
		_sail(direction, delta)
	elif not _dialogue_open():
		_walk(direction, delta)
	if Input.is_action_just_pressed("interact"):
		_interact()
	_update_camera(delta)
	_redraw()


func _redraw() -> void:
	queue_redraw()
	overlay.queue_redraw()


func _update_camera(delta: float, snap: bool = false) -> void:
	var subject := ferry if stage == Stage.SAILING else player
	var half_width := VIEW_SIZE.x / (2.0 * CAMERA_ZOOM)
	var look_ahead := 0.0 if stage == Stage.SAILING else 30.0
	var target := Vector2(
		clampf(subject.x, WORLD.position.x + half_width, WORLD.end.x - half_width),
		clampf(subject.y - look_ahead, WORLD.position.y + 180.0 / CAMERA_ZOOM, WORLD.end.y - 196.0 / CAMERA_ZOOM)
	)
	camera.position = target if snap else camera.position.lerp(target, 1.0 - exp(-10.0 * delta))


func _toggle_pause() -> void:
	screen = Screen.PAUSE if screen == Screen.PLAY else Screen.PLAY
	menu_row = 0
	menu_message = ""


func _game_state() -> Dictionary:
	return {
		"stage": stage, "player": player, "ferry": ferry, "velocity": velocity,
		"heading": heading, "walk_direction": walk_direction, "docked_berth": docked_berth,
		"cafe_open": cafe_open, "beacon_lit": beacon_lit, "dialogue_line": dialogue_line,
		"return_stage": return_stage, "shop_selection": shop_selection, "met_niall": met_niall,
		"coins": coins, "flour_bags": flour_bags, "yeast": yeast, "seeds": seeds,
		"wheat": wheat, "loaves": loaves, "crop": crop, "growth_time": growth_time,
		"wood": wood, "wood_remaining": wood_remaining, "burn_time": burn_time,
		"player_name": player_name, "character_style": character_style, "hair_color": hair_color,
		"top_color": top_color, "trouser_color": trouser_color, "footwear": footwear
	}


func _apply_game_state(state: Dictionary) -> void:
	for key in new_game_state:
		set(key, state[key])
	time = 0.0
	walk_phase = 0.0
	notice_time = 0.0
	_update_camera(0.0, true)


func _refresh_slots() -> void:
	slot_labels.clear()
	for slot in SaveSlots.SLOT_COUNT:
		var state := saves.read_slot(slot, new_game_state)
		if not state.is_empty():
			slot_labels.append("%s   /   %d coins" % [state["player_name"], state["coins"]])
		elif saves.has_slot(slot):
			slot_labels.append("Save unavailable")
		else:
			slot_labels.append("New game")


func _confirm_menu() -> void:
	if screen == Screen.SLOTS:
		var state := new_game_state
		if saves.has_slot(menu_row):
			state = saves.read_slot(menu_row, new_game_state)
			if state.is_empty():
				menu_message = "This save could not be read."
				return
		else:
			_begin_character_setup()
			return
		active_slot = menu_row
		_apply_game_state(state)
		screen = Screen.PLAY
		menu_message = ""
		return

	if menu_row == 0:
		_toggle_pause()
		return
	if saves.write_slot(active_slot, _game_state()) != OK:
		menu_message = "Could not save. You can resume and try again."
		return
	if menu_row == 1:
		menu_message = "Saved to Slot %d." % (active_slot + 1)
	else:
		menu_row = active_slot
		active_slot = -1
		_refresh_slots()
		screen = Screen.SLOTS
		menu_message = ""


func _finish_name_edit(_entry: String) -> void:
	name_field.release_focus()


func _begin_character_setup() -> void:
	pending_slot = menu_row
	_apply_game_state(new_game_state)
	name_field.text = DEFAULT_NAME
	name_field.show()
	menu_row = 0
	menu_message = ""
	screen = Screen.CHARACTER


func _character_input() -> void:
	if name_field.has_focus():
		if Input.is_action_just_pressed("pause_game"):
			name_field.release_focus()
		return
	if Input.is_action_just_pressed("pause_game"):
		name_field.hide()
		menu_row = pending_slot
		pending_slot = -1
		menu_message = ""
		screen = Screen.SLOTS
		return
	if Input.is_action_just_pressed("move_up"):
		menu_row = wrapi(menu_row - 1, 0, CHARACTER_FIELDS.size())
	elif Input.is_action_just_pressed("move_down"):
		menu_row = wrapi(menu_row + 1, 0, CHARACTER_FIELDS.size())
	if Input.is_action_just_pressed("move_left"):
		_cycle_appearance(-1)
	elif Input.is_action_just_pressed("move_right"):
		_cycle_appearance(1)
	elif Input.is_action_just_pressed("interact"):
		if menu_row == 0:
			name_field.grab_focus()
			name_field.select_all()
		elif menu_row == CHARACTER_FIELDS.size() - 1:
			_start_new_game()
		else:
			_cycle_appearance(1)


func _cycle_appearance(direction: int) -> void:
	match menu_row:
		1:
			character_style = wrapi(character_style + direction, 0, CHARACTER_OPTIONS[0].size())
		2:
			hair_color = wrapi(hair_color + direction, 0, CHARACTER_OPTIONS[1].size())
		3:
			top_color = wrapi(top_color + direction, 0, TOP_COLORS.size())
		4:
			trouser_color = wrapi(trouser_color + direction, 0, TROUSER_COLORS.size())
		5:
			footwear = wrapi(footwear + direction, 0, CHARACTER_OPTIONS[4].size())


func _start_new_game() -> void:
	player_name = name_field.text.strip_edges()
	if player_name.is_empty():
		player_name = DEFAULT_NAME
	if saves.has_slot(pending_slot) or saves.write_slot(pending_slot, _game_state()) != OK:
		menu_message = "Could not create a save in this slot. Press Esc to go back."
		return
	active_slot = pending_slot
	pending_slot = -1
	name_field.hide()
	screen = Screen.PLAY


func _maeve_line() -> String:
	return CAFE_LINES[0] % player_name if dialogue_line == 0 else CAFE_LINES[dialogue_line]


func _walk(direction: Vector2, delta: float) -> void:
	var previous := player
	var step := direction * 135.0 * delta
	var next_x := player + Vector2(step.x, 0)
	if _can_walk(next_x):
		player.x = next_x.x
	var next_y := player + Vector2(0, step.y)
	if _can_walk(next_y):
		player.y = next_y.y
	walk_phase = walk_phase + previous.distance_to(player) if previous != player else 0.0
	if direction.length() > 0.05:
		walk_direction = direction


func _can_walk(point: Vector2) -> bool:
	if not WORLD.grow(-9).has_point(point):
		return false
	if CAFE_WALLS.grow(5).has_point(point) or COTTAGE.grow(5).has_point(point) or SHOP.grow(5).has_point(point):
		return false
	for house: Rect2 in VILLAGE_HOUSES:
		if house.grow(5).has_point(point):
			return false
	return _on_home_island(point) or EAST_LAND.has_point(point) or WEST_PIER.has_point(point) or EAST_PIER.has_point(point) or BEACON_ISLAND.has_point(point) or BEACON_PIER.has_point(point)


func _sail(direction: Vector2, delta: float) -> void:
	var braking := Input.is_action_pressed("brake")
	var acceleration := 310.0 if braking else 135.0
	var desired := Vector2.ZERO if braking else direction * 151.0
	velocity = velocity.move_toward(desired, acceleration * delta)
	var next := ferry + velocity * delta
	if _can_sail(Vector2(next.x, ferry.y)):
		ferry.x = next.x
	else:
		velocity.x = 0.0
	if _can_sail(Vector2(ferry.x, next.y)):
		ferry.y = next.y
	else:
		velocity.y = 0.0
	if velocity.length() > 9.0:
		heading = velocity.normalized()


func _can_sail(point: Vector2) -> bool:
	return Rect2(278, 113, 426, 333).has_point(point) and not WEST_PIER.grow(15).has_point(point) and not EAST_PIER.grow(15).has_point(point) and not BEACON_ISLAND.grow(18).has_point(point) and not BEACON_PIER.grow(15).has_point(point)


func _dialogue_open() -> bool:
	return stage == Stage.INTRO or stage == Stage.CAFE_CUTSCENE or stage == Stage.BEACON_SCENE or stage == Stage.SHOP_SCENE or stage == Stage.SHOP_MENU


func _destination() -> Vector2:
	var closest := EAST_BERTH
	if cafe_open:
		var distance := INF
		for berth: Vector2 in BERTHS:
			if berth != docked_berth and ferry.distance_squared_to(berth) < distance:
				closest = berth
				distance = ferry.distance_squared_to(berth)
	return closest


func _boarding_point() -> Vector2:
	if docked_berth == BEACON_BERTH:
		return BEACON_BOARDING
	return Vector2(672, 221) if docked_berth == EAST_BERTH else Vector2(316, 289)


func _dock_ready() -> bool:
	return ferry.distance_to(_destination()) <= 31.0 and velocity.length() <= 42.0


func _home_action() -> String:
	if stage != Stage.WALK_TO_PIER and stage != Stage.READY_TO_BOARD and stage != Stage.EXPLORE:
		return ""
	if player.distance_to(OVEN) <= 19.0:
		return "Bake one loaf" if flour_bags > 0 and yeast > 0 else "Oven recipe: 1 flour + 1 yeast"
	if player.distance_to(QUERN) <= 19.0:
		return "Grind wheat into flour" if wheat > 0 else "Mill: bring harvested wheat"
	if player.distance_to(WHEAT_PLOT) <= 22.0:
		match crop:
			Crop.EMPTY:
				return "Sow wheat" if seeds > 0 else "Get wheat seed at the shop"
			Crop.NEEDS_WATER, Crop.NEEDS_SECOND_WATER:
				return "Water the wheat"
			Crop.RIPE:
				return "Harvest wheat"
			_:
				return "Wheat growing (%ds)" % ceili(growth_time)
	if player.distance_to(WOODPILE) <= 23.0:
		return "Split a log" if wood_remaining > 0 else "No logs left in the woodlot"
	if player.distance_to(COTTAGE_DOOR) <= 23.0:
		return "Feed the wood burner" if wood > 0 else "The burner needs split wood"
	if player.distance_to(SHOP_DOOR) <= 23.0:
		return "Trade with Niall"
	return ""


func _interact() -> void:
	if not _home_action().is_empty():
		if player.distance_to(OVEN) <= 19.0:
			if flour_bags > 0 and yeast > 0:
				flour_bags -= 1
				yeast -= 1
				loaves += 1
				_show_notice("Baked one loaf")
		elif player.distance_to(QUERN) <= 19.0:
			if wheat > 0:
				wheat -= 1
				flour_bags += 1
				_show_notice("Ground one bag of flour")
		elif player.distance_to(WHEAT_PLOT) <= 22.0:
			_tend_wheat()
		elif player.distance_to(WOODPILE) <= 23.0 and wood_remaining > 0:
			wood_remaining -= 1
			wood += 1
		elif player.distance_to(COTTAGE_DOOR) <= 23.0 and wood > 0:
			wood -= 1
			burn_time += BURN_DURATION
		elif player.distance_to(SHOP_DOOR) <= 23.0:
			return_stage = stage
			shop_selection = 0
			notice_time = 0.0
			stage = Stage.SHOP_MENU if met_niall else Stage.SHOP_SCENE
			dialogue_line = 0
		return
	match stage:
		Stage.INTRO:
			dialogue_line += 1
			if dialogue_line == INTRO_LINES.size():
				stage = Stage.WALK_TO_PIER
		Stage.WALK_TO_PIER:
			if player.distance_to(FLOUR) <= 28.0:
				stage = Stage.READY_TO_BOARD
		Stage.READY_TO_BOARD:
			if player.distance_to(Vector2(316, 289)) <= 28.0:
				stage = Stage.SAILING
		Stage.SAILING:
			if _dock_ready():
				docked_berth = _destination()
				ferry = docked_berth
				velocity = Vector2.ZERO
				player = _boarding_point()
				stage = Stage.EXPLORE if cafe_open else Stage.WALK_TO_CAFE
		Stage.WALK_TO_CAFE:
			if player.distance_to(CAFE_DOOR) <= 29.0:
				cafe_open = true
				dialogue_line = 0
				stage = Stage.CAFE_CUTSCENE
		Stage.CAFE_CUTSCENE:
			dialogue_line += 1
			if dialogue_line == CAFE_LINES.size():
				stage = Stage.EXPLORE
		Stage.EXPLORE:
			if player.distance_to(_boarding_point()) <= 24.0:
				stage = Stage.SAILING
			elif not beacon_lit and player.distance_to(BEACON_DOOR) <= 25.0:
				beacon_lit = true
				stage = Stage.BEACON_SCENE
		Stage.BEACON_SCENE:
			stage = Stage.EXPLORE
		Stage.SHOP_SCENE:
			dialogue_line += 1
			if dialogue_line == SHOP_LINES.size():
				met_niall = true
				stage = Stage.SHOP_MENU
		Stage.SHOP_MENU:
			_trade()


func _show_notice(message: String) -> void:
	notice = message
	notice_time = 3.0


func _trade() -> void:
	match shop_selection:
		0:
			if _pay(FLOUR_PRICE):
				flour_bags += 1
		1:
			if _pay(YEAST_PRICE):
				yeast += 1
		2:
			if _pay(SEED_PRICE):
				seeds += 1
		3:
			if loaves > 0:
				loaves -= 1
				coins += LOAF_PRICE
				_show_notice("Loaf sold for %d coins" % LOAF_PRICE)
			else:
				_show_notice("Bring a baked loaf to sell")
		4:
			notice_time = 0.0
			stage = return_stage


func _pay(price: int) -> bool:
	if coins < price:
		_show_notice("You need %d more coins" % (price - coins))
		return false
	coins -= price
	_show_notice("Bought for %d coins" % price)
	return true


func _tend_wheat() -> void:
	match crop:
		Crop.EMPTY:
			if seeds > 0:
				seeds -= 1
				crop = Crop.NEEDS_WATER
		Crop.NEEDS_WATER:
			crop = Crop.SPROUTING
			growth_time = GROW_SECONDS
		Crop.NEEDS_SECOND_WATER:
			crop = Crop.RIPENING
			growth_time = GROW_SECONDS
		Crop.RIPE:
			crop = Crop.EMPTY
			wheat += 1
			_show_notice("Harvested wheat for one bag of flour")


func _grow_wheat(delta: float) -> void:
	if crop != Crop.SPROUTING and crop != Crop.RIPENING:
		return
	growth_time = maxf(0.0, growth_time - delta)
	if growth_time == 0.0:
		crop = Crop.NEEDS_SECOND_WATER if crop == Crop.SPROUTING else Crop.RIPE


func _draw() -> void:
	draw_rect(WORLD.grow(300), INK)
	_terrain(WORLD, Vector2(0, 627), Color("#b6d5db"))
	_draw_water()
	_draw_land(WEST_LAND, true)
	_draw_land(EAST_LAND, false)
	_draw_pier(WEST_PIER)
	_draw_pier(EAST_PIER)
	_draw_beacon_island()
	_draw_cafe()
	_draw_village()
	_draw_trees()
	_draw_home_island()
	_draw_bakery_landmarks()
	_draw_ferry()
	if stage == Stage.WALK_TO_PIER:
		_draw_crate(FLOUR)
	if stage != Stage.SAILING:
		_draw_person(player)
	_draw_goal()


func _draw_overlay() -> void:
	if screen == Screen.TITLE:
		_draw_title()
		return
	_draw_hud()
	if screen == Screen.PLAY and not _dialogue_open():
		_draw_offscreen_goal()
	if screen == Screen.CHARACTER:
		_draw_character_setup()
		return
	if screen != Screen.PLAY:
		_draw_game_menu()
		return
	match stage:
		Stage.INTRO:
			_draw_story("COMING HOME  /  WEST PIER", INTRO_LINES[dialogue_line])
		Stage.CAFE_CUTSCENE:
			_draw_story("MAEVE  /  LOUGHSIDE CAFÉ", _maeve_line())
		Stage.BEACON_SCENE:
			_draw_story("THE FERRY LOG  /  BEACON ISLAND", BEACON_LINES[0])
		Stage.SHOP_SCENE:
			_draw_story("NIALL  /  ISLAND SHOP", SHOP_LINES[dialogue_line])
		Stage.SHOP_MENU:
			_draw_shop_menu()


func _draw_water() -> void:
	for i in waves.size():
		var drift := 5.0 * sin(time * 1.35 + float(i))
		var point := (waves[i] + Vector2(drift, 0)).round()
		if not WORLD.has_point(point):
			continue
		var width := 5.0 + float(i % 7) * 3.0
		var glint := Color("#bcf8ff60") if i % 3 == 0 else Color("#90e7f038")
		draw_rect(Rect2(point, Vector2(width, 2)), glint)
		if i % 5 == 0:
			draw_rect(Rect2(point + Vector2(4, 4), Vector2(width * 0.6, 2)), Color("#90e7f038"))
			draw_rect(Rect2(point + Vector2(width + 3, 0), Vector2(4, 2)), glint)
	if velocity.length() > 15.0:
		for i in range(1, 6):
			var point := (ferry - heading * float(20 + i * 5)).round()
			draw_circle(point, float(6 - i), Color(0.76, 0.89, 0.85, 0.26))


# Sample the same world-aligned tiles across overlapping paths and shoreline strips.
func _terrain(area: Rect2, tile: Vector2, tint: Color = Color.WHITE) -> void:
	const SIZE := 136
	for x in range(floori(area.position.x / SIZE) * SIZE, ceili(area.end.x), SIZE):
		for y in range(floori(area.position.y / SIZE) * SIZE, ceili(area.end.y), SIZE):
			var origin := Vector2(x, y)
			var part := area.intersection(Rect2(origin, Vector2(SIZE, SIZE)))
			var source := Rect2(tile + Vector2(4, 4) + (part.position - origin) * 4.5, part.size * 4.5)
			draw_texture_rect_region(TERRAIN, part, source, tint)


func _draw_land(area: Rect2, west: bool) -> void:
	if west:
		for y in range(int(area.position.y), int(area.end.y), 3):
			var shore := _home_shore(y)
			draw_rect(Rect2(shore.x - 9, y, shore.y - shore.x + 18, 3), Color("#53c7bc90"))
			draw_rect(Rect2(shore.x - 4, y, shore.y - shore.x + 8, 3), Color("#89724d"))
			_terrain(Rect2(shore.x, y, shore.y - shore.x, 3), Vector2.ZERO, Color("#d9e4d5"))
	else:
		draw_rect(area.grow_individual(10, 0, 0, 0), Color("#507578"))
		draw_rect(area.grow_individual(4, 0, 0, 0), Color("#b9ac84"))
		_terrain(area, Vector2.ZERO, Color("#d9e4d5"))

	for i in plants.size():
		var point := plants[i].round()
		if (_on_home_island(point) if west else area.has_point(point)):
			var tuft := Color("#789153") if i % 3 == 0 else Color("#536d47")
			draw_rect(Rect2(point, Vector2(4 + i % 3, 2)), tuft)
			draw_rect(Rect2(point + Vector2(2, -2), Vector2(2, 3)), tuft)
	var main_path := Rect2(78, 271, 180, 26) if west else Rect2(724, 204, 120, 27)
	var branch := Rect2(104, 290, 35, 70) if west else Rect2(825, 226, 48, 51)
	_draw_path(main_path)
	_draw_path(branch)
	if west:
		_draw_path(Rect2(79, 238, 22, 45))
		_draw_path(Rect2(179, 197, 24, 85))
		_draw_path(Rect2(190, 291, 22, 81))
		_draw_path(Rect2(70, 352, 121, 20))
		_draw_path(Rect2(70, 364, 20, 27))
		_draw_path(Rect2(149, 365, 20, 30))
		_draw_shore_details()
	else:
		_draw_path(Rect2(828, 248, 526, 28))
		_draw_path(Rect2(1046, 196, 22, 58))
		_draw_path(Rect2(1188, 213, 22, 45))
		_draw_path(Rect2(1321, 269, 22, 82))
		_draw_path(Rect2(1161, 349, 180, 20))


func _home_shore(y: float) -> Vector2:
	var edge := minf(y - WEST_LAND.position.y, WEST_LAND.end.y - y)
	var corner := maxf(0.0, 39.0 - edge)
	var step := floorf(y / 6.0)
	var inlet := 4.0 * sin(step * 0.53) + 3.0 * sin(step * 0.22)
	var left := WEST_LAND.position.x + corner + roundf(inlet)
	var right := WEST_LAND.end.x - corner - roundf(inlet) * 0.6
	if y >= 257 and y <= 310:
		right = WEST_LAND.end.x
	return Vector2(left, right)


func _on_home_island(point: Vector2) -> bool:
	if point.y < WEST_LAND.position.y or point.y >= WEST_LAND.end.y:
		return false
	var edges := _home_shore(point.y)
	return point.x >= edges.x and point.x < edges.y


func _draw_path(area: Rect2) -> void:
	var dirt := Vector2(627, 0)
	_terrain(area, dirt)
	for x in range(int(area.position.x), int(area.end.x), 4):
		var depth := 1 + (x * 17) % 5
		_terrain(Rect2(x, area.position.y - depth, 4, depth), dirt)
		_terrain(Rect2(x, area.end.y, 4, 4 - depth + 1), dirt)
	for y in range(int(area.position.y), int(area.end.y), 4):
		var depth := 1 + (y * 7) % 5
		_terrain(Rect2(area.position.x - depth, y, depth, 4), dirt)
		_terrain(Rect2(area.end.x, y, depth, 4), dirt)


func _draw_shore_details() -> void:
	for y in range(124, 434, 11):
		var edge := _home_shore(y)
		for x: float in [edge.x - 2.0, edge.y - 5.0]:
			if x > 230 and y >= 257 and y <= 310:
				continue
			draw_rect(Rect2(x, y, 7, 5), Color("#666d62"))
			draw_rect(Rect2(x + 1, y - 2, 4, 4), Color("#a3a28e"))
	for point: Vector2 in [Vector2(38, 236), Vector2(47, 258), Vector2(139, 175), Vector2(224, 221), Vector2(155, 338), Vector2(224, 356), Vector2(117, 416)]:
		for offset in range(0, 11, 5):
			draw_rect(Rect2(point + Vector2(offset, 0), Vector2(2, 6)), Color("#405b43"))
			draw_rect(Rect2(point + Vector2(offset - 1, -2), Vector2(4, 3)), Color("#d4b77a") if offset != 5 else Color("#c88770"))


func _draw_pier(area: Rect2) -> void:
	if area != BEACON_PIER:
		draw_rect(Rect2(area.position + Vector2(0, 6), area.size), Color("#133c536e"))
		draw_texture_rect_region(HARBOUR, area.grow(3), PIER_ART)
		return
	draw_rect(Rect2(area.position + Vector2(0, 5), area.size), Color("#263d40"))
	draw_rect(area, Color("#a67b58"))
	draw_rect(Rect2(area.position, Vector2(area.size.x, 3)), Color("#cc9b6d"))
	for offset in range(2, int(area.size.x), 8):
		draw_rect(Rect2(area.position + Vector2(offset, 0), Vector2(2, area.size.y)), Color("#745640"))
	for corner in [area.position + Vector2(5, 1), area.position + Vector2(area.size.x - 10, 1), area.position + Vector2(5, area.size.y - 8), area.end - Vector2(10, 8)]:
		draw_rect(Rect2(corner, Vector2(6, 9)), Color("#4e3b32"))


func _draw_beacon_island() -> void:
	draw_rect(BEACON_ISLAND.grow(5), Color("#53c7bc90"))
	draw_rect(BEACON_ISLAND.grow(2), Color("#89724d"))
	_terrain(BEACON_ISLAND, Vector2.ZERO, Color("#d9e4d5"))
	_terrain(Rect2(399, 166, 34, 20), Vector2(627, 627))
	_draw_tree(Vector2(420, 164))
	_draw_tree(Vector2(543, 148))
	_draw_path(Rect2(468, 151, 24, 39))
	_draw_pier(BEACON_PIER)
	draw_rect(Rect2(463, 115, 33, 40), Color("#d5c7a7"))
	draw_rect(Rect2(460, 117, 39, 10), Color("#78484a"))
	draw_rect(Rect2(469, 128, 21, 9), GOLD if beacon_lit else Color("#465861"))
	draw_rect(Rect2(475, 143, 10, 12), Color("#55463b"))
	if beacon_lit:
		draw_circle(Vector2(480, 132), 28, Color(1.0, 0.74, 0.38, 0.15))
	draw_string(ThemeDB.fallback_font, Vector2(405, 107), "BEACON ISLAND", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, IVORY)


func _draw_cafe() -> void:
	draw_rect(Rect2(780, 157, 144, 102), Color("#46563e"))
	draw_rect(CAFE_WALLS, Color("#d2bd91"))
	draw_rect(Rect2(775, 147, 150, 56), Color("#733f42"))
	for offset in range(151, 195, 8):
		draw_rect(Rect2(778, offset, 144, 2), Color("#8d5150"))
	draw_rect(Rect2(782, 195, 136, 8), Color("#55343a"))
	draw_rect(Rect2(835, 220, 29, 31), Color("#624538"))
	var lamp := GOLD if cafe_open else Color("#344952")
	for x in [802, 875]:
		draw_rect(Rect2(x - 3, 213, 27, 25), Color("#624538"))
		draw_rect(Rect2(x, 216, 21, 19), lamp)
		draw_rect(Rect2(x + 9, 216, 3, 19), Color("#624538"))
		draw_rect(Rect2(x, 224, 21, 2), Color("#624538"))
	if cafe_open:
		draw_circle(Vector2(850, 258), 22, Color(0.98, 0.72, 0.39, 0.16))
		draw_rect(Rect2(841, 223, 17, 27), GOLD)


func _draw_village() -> void:
	var roofs := [Color("#6b737b"), Color("#966b50"), Color("#727653")]
	for i in VILLAGE_HOUSES.size():
		_draw_small_building(VILLAGE_HOUSES[i], roofs[i], "")
	for x in range(1044, 1265, 12):
		var pole := Color("#806749")
		draw_rect(Rect2(x, 304, 3, 13), pole)
		draw_rect(Rect2(x, 308, 12, 3), Color("#9a815d"))
	draw_rect(Rect2(982, 235, 3, 15), Color("#6f533e"))
	draw_string(ThemeDB.fallback_font, Vector2(988, 243), "EASTSHORE VILLAGE", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, IVORY)


func _draw_trees() -> void:
	for point: Vector2 in [Vector2(50, 169), Vector2(90, 151), Vector2(121, 154), Vector2(44, 370), Vector2(206, 434), Vector2(223, 427), Vector2(760, 345), Vector2(801, 392), Vector2(925, 389), Vector2(908, 323), Vector2(966, 183), Vector2(998, 395), Vector2(1037, 413), Vector2(1092, 384), Vector2(1159, 325), Vector2(1193, 406), Vector2(1234, 397), Vector2(1304, 148), Vector2(1348, 177), Vector2(1400, 391)]:
		_draw_tree(point)


func _draw_tree(point: Vector2) -> void:
	var size := 46 + int(point.x) % 16
	var base := point + Vector2(0, 11)
	draw_texture_rect_region(HARBOUR, Rect2(base - Vector2(size * 0.5, size), Vector2(size, size)), TREE_ART)


func _draw_home_island() -> void:
	for bed: Rect2 in [Rect2(40, 235, 33, 15), Rect2(108, 237, 25, 14), Rect2(206, 240, 35, 23), Rect2(154, 302, 27, 20)]:
		_terrain(bed, Vector2(627, 627))
	draw_texture_rect_region(HARBOUR, Rect2(35, 145, 109, 100), COTTAGE_ART)
	draw_texture_rect_region(HARBOUR, Rect2(140, 109, 109, 92), SHOP_ART)
	if burn_time > 0.0:
		for i in range(4):
			var rise := fposmod(time * 12.0 + i * 8.0, 32.0)
			var drift := sin(time + i) * 3.0 + rise * 0.3
			draw_circle(Vector2(126.0 + drift, 151.0 - rise), 3.0 + rise * 0.09, Color(0.9, 0.91, 0.84, 0.65 - rise * 0.015))
	draw_rect(Rect2(193, 368, 16, 11), Color("#705440"))
	for i in range(wood_remaining):
		draw_rect(Rect2(191 + i * 5, 364 - (i % 2) * 4, 10, 6), Color("#c19362"))
	draw_string(ThemeDB.fallback_font, Vector2(171, 399), "WOODLOT", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, IVORY)
	draw_string(ThemeDB.fallback_font, Vector2(38, 127), "HOME ISLAND", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, IVORY)


func _draw_bakery_landmarks() -> void:
	var font := ThemeDB.fallback_font
	draw_texture_rect_region(HARBOUR, Rect2(129, 201, 32, 36), OVEN_ART)
	draw_rect(Rect2(49, 389, 57, 18), Color("#725344"))
	for row in range(2):
		draw_rect(Rect2(51, 391 + row * 8, 53, 2), Color("#997358"))
		if crop != Crop.EMPTY:
			for x in range(54, 103, 9):
				var stalk := 3 if crop <= Crop.SPROUTING else 6
				var stalk_color := GOLD if crop == Crop.RIPE else Color("#97a65b")
				draw_rect(Rect2(x, 396 + row * 8 - stalk, 2, stalk), stalk_color)
				draw_rect(Rect2(x - 2, 396 + row * 8 - stalk, 5, 2), stalk_color)
	draw_string(font, Vector2(47, 435), "WHEAT PLOT", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, IVORY)
	draw_rect(Rect2(147, 401, 23, 12), Color("#685747"))
	draw_circle(Vector2(158, 401), 10, Color("#9e9a8a"))
	draw_circle(Vector2(158, 401), 7, Color("#c6c0a9"))
	draw_rect(Rect2(157, 393, 3, 9), Color("#785942"))
	draw_string(font, Vector2(142, 438), "MILL", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, IVORY)
	var bike := Color("#463b39")
	draw_arc(Vector2(222, 207), 5.0, 0, TAU, 12, bike, 2)
	draw_arc(Vector2(240, 207), 5.0, 0, TAU, 12, bike, 2)
	draw_polyline(PackedVector2Array([Vector2(222, 207), Vector2(230, 197), Vector2(235, 207), Vector2(222, 207), Vector2(240, 207), Vector2(237, 195)]), Color("#ac7956"), 2)
	draw_rect(Rect2(235, 195, 8, 4), Color("#d3a574"))


func _draw_shop_menu() -> void:
	var font := ThemeDB.fallback_font
	overlay.draw_rect(Rect2(263, 111, 434, 301), Color("#1c3038"))
	overlay.draw_rect(Rect2(263, 111, 434, 301), GOLD, false, 2)
	overlay.draw_string(font, Vector2(284, 144), "NIALL'S ISLAND SHOP", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, GOLD)
	overlay.draw_string(font, Vector2(284, 170), "Coins %d    •    Basket bike savings %d / %d" % [coins, coins, BIKE_PRICE], HORIZONTAL_ALIGNMENT_LEFT, -1, 17, IVORY)
	var items := [
		"Buy flour  ·  %d coins" % FLOUR_PRICE,
		"Buy yeast  ·  %d coin" % YEAST_PRICE,
		"Buy wheat seed  ·  %d coins" % SEED_PRICE,
		"Sell a loaf  ·  +%d coins" % LOAF_PRICE,
		"Leave shop"
	]
	for i in items.size():
		var y := 204 + i * 31
		if i == shop_selection:
			overlay.draw_rect(Rect2(278, y - 18, 404, 25), Color("#3d5757"))
		overlay.draw_string(font, Vector2(288, y), items[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 18, IVORY)
	var guide := "Up / Down to choose   •   Interact to confirm"
	if notice_time > 0.0:
		guide = notice
	overlay.draw_string(font, Vector2(284, 385), guide, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, GOLD)


func _draw_small_building(bounds: Rect2, roof: Color, label: String) -> void:
	draw_rect(bounds.grow(3), Color("#485743"))
	draw_rect(bounds, Color("#c6b38c"))
	draw_rect(Rect2(bounds.position.x, bounds.end.y - 8, bounds.size.x, 8), Color("#8d846b"))
	for row in range(3):
		var y := bounds.end.y - 6 - row * 5
		for x in range(int(bounds.position.x) + 3 + row % 2 * 3, int(bounds.end.x) - 6, 11):
			draw_rect(Rect2(x, y, 7, 2), Color("#aa987b"))
	draw_rect(Rect2(bounds.position - Vector2(3, 1), Vector2(bounds.size.x + 6, 24)), roof.darkened(0.23))
	for row in range(4):
		var inset := (3 - row) * 4
		var y := bounds.position.y - 7 + row * 6
		draw_rect(Rect2(bounds.position.x + inset - 1, y, bounds.size.x - 2 * inset + 2, 6), roof.lightened(0.13 - row * 0.03))
		for x in range(int(bounds.position.x) + inset + 5 + row % 2 * 5, int(bounds.end.x) - inset - 2, 10):
			draw_rect(Rect2(x, y + 4, 6, 2), roof.darkened(0.17))
	draw_rect(Rect2(bounds.position.x - 3, bounds.position.y + 17, bounds.size.x + 6, 5), roof.darkened(0.29))
	draw_rect(Rect2(bounds.get_center().x - 7, bounds.end.y - 18, 14, 18), Color("#624538"))
	draw_rect(Rect2(bounds.end.x - 18, bounds.end.y - 23, 13, 13), Color("#5e5044"))
	draw_rect(Rect2(bounds.end.x - 16, bounds.end.y - 21, 9, 9), Color("#628389"))
	draw_rect(Rect2(bounds.end.x - 13, bounds.end.y - 21, 2, 9), Color("#c2a881"))
	draw_rect(Rect2(bounds.end.x - 16, bounds.end.y - 17, 9, 2), Color("#c2a881"))
	draw_string(ThemeDB.fallback_font, bounds.position + Vector2(6, 36), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, IVORY)


func _draw_ferry() -> void:
	var bob := roundf(sin(time * 2.0))
	var mirror := -1.0 if heading.x < 0.0 else 1.0
	draw_set_transform(ferry.round() + Vector2(0, bob), 0, Vector2(mirror, 1))
	draw_texture_rect_region(HARBOUR, Rect2(-27, -19, 54, 32), BOAT_ART)
	if stage == Stage.SAILING and not cafe_open:
		_draw_crate(Vector2(7, -3))
	draw_set_transform(Vector2.ZERO)


func _draw_person(at: Vector2) -> void:
	_draw_avatar(at.round(), walk_direction, walk_phase)
	if stage == Stage.WALK_TO_CAFE:
		_draw_crate(at.round() + Vector2(8, -3))


func _draw_avatar(point: Vector2, facing: Vector2, distance: float, target: Node2D = self) -> void:
	var hair := Color("#784434") if hair_color == 0 else Color("#efbd5f")
	var shoes := Color("#fff6de") if footwear == 0 else Color("#784535")
	var top: Color = TOP_COLORS[top_color]
	var trousers: Color = TROUSER_COLORS[trouser_color]
	var palette := {
		"#": Color("#332739"), "h": hair, "H": hair.lightened(0.28), "d": hair.darkened(0.34),
		"s": Color("#ffca94"), "r": Color("#cc795f"), "t": top, "T": top.lightened(0.27),
		"b": top.darkened(0.32), "p": trousers, "P": trousers.lightened(0.24), "w": shoes
	}
	var side := absf(facing.x) > absf(facing.y)
	var back := not side and facing.y < 0
	var mirror := side and facing.x < 0
	var step: int = [0, 1, 0, -1][int(distance / 9.0) % 4]
	var bounce := absi(step)
	var head := [
		"....######....", "..##HHHhhh##..", ".#HHhhHhhhh#..", ".#Hhhhhhhhhd#.",
		".#hhddhddhhd#.", ".#hddsssshhd#.", ".#hdsssssshd#.", ".#dss#ss#ssd#.",
		"..#ss#ss#ss#..", "..#rrssssrr#..", "...#ssrrss#...", "....##rr##...."
	]
	if back:
		head = [
			"....######....", "..##HHHhhh##..", ".#HHhhHhhhh#..", ".#Hhhhhhhhhd#.",
			".#hhhhhhhhhd#.", ".#hhhhhhhhdh#.", ".#dhhhhhhhdd#.", ".#ddhhhdhhdd#.",
			"..#dhhdhhdd#..", "..#dddddddd#..", "...#dddddd#...", "....######...."
		]
	elif side:
		head = [
			"....######....", "...#HHHhhh##..", "..#HHhhhhhhh#.", ".#hhhhhhhhhd#.",
			".#hhhhhhddd##.", ".#dhhhhhdss#..", ".#ddhhhdsss#..", ".#ddhsdsss##..",
			"..#ddsrsss#s#.", "..#dddrssrr#..", "...##rsssss#..", ".....##rr##..."
		]
	var anchor := point - Vector2(7, 23 + bounce)
	_sprite_pixels(target, point + Vector2(-8, 3), ["...##########...", ".##############.", "...##########..."], {"#": Color("#30243b55")}, false)
	var leg := ["#Ppp#", "#Ppp#", "#ppp#", "#ppp#", "#www#", "#www#", ".###."]
	for sign_x in [-1, 1]:
		var offset := Vector2(4 + sign_x * 2, 20 + sign_x * step * 2)
		if side:
			offset = Vector2(4 + sign_x * (1 + step * 3) * (-1 if mirror else 1), 20 - int(sign_x * step < 0))
		_sprite_pixels(target, anchor + offset, leg, palette, mirror)
	var coat := ["...#bbbbbb#...", "..#TTtttttt#..", "..#Tttttttb#..", "..#Tttttttb#..", "..#tttttttb#..", "..#tttttttb#..", "..#bbbbbbbb#..", "...########..."]
	_sprite_pixels(target, anchor + Vector2(0, 12), coat, palette, mirror)
	var sleeve := ["#Tt#", "#tt#", "#tb#", "#bb#", "#ss#", ".##."]
	if side:
		_sprite_pixels(target, anchor + Vector2(5 - step * 2 * (-1 if mirror else 1), 13), sleeve, palette, mirror)
	else:
		_sprite_pixels(target, anchor + Vector2(0, 13 - step), sleeve, palette, false)
		_sprite_pixels(target, anchor + Vector2(10, 13 + step), sleeve, palette, false)
	_sprite_pixels(target, anchor, head, palette, mirror)
	if character_style == 0:
		var locks := ["#hd#", "#hd#", "#dd#", ".#d#", "..##"]
		_sprite_pixels(target, anchor + Vector2(1, 9), locks, palette, mirror)
		if not side:
			_sprite_pixels(target, anchor + Vector2(9, 9), locks, palette, false)


func _sprite_pixels(target: Node2D, origin: Vector2, rows: Array, palette: Dictionary, mirror: bool) -> void:
	for y in rows.size():
		var row: String = rows[y]
		for x in row.length():
			var pixel := row[x]
			if pixel != ".":
				var column := row.length() - x - 1 if mirror else x
				target.draw_rect(Rect2(origin + Vector2(column, y), Vector2.ONE), palette[pixel])


func _draw_crate(at: Vector2) -> void:
	var sack := [
		"....#haah#....",
		".....#dd#.....",
		"....#haah#....",
		"...#hahhah#...",
		"..#haaaaadh#..",
		".#haaaaaaadh#.",
		".#haaadadadh#.",
		".#haadadaadh#.",
		".#haaadaaadh#.",
		".#hhaaadaadh#.",
		".#dhhhaahhdd#.",
		"..#dddddddd#..",
		"...########..."
	]
	_sprite_pixels(self, at - Vector2(7, 7), sack, {
		"#": Color("#502f27"), "a": Color("#fff0bd"), "h": Color("#e1b879"), "d": Color("#aa7244")
	}, false)


func _goal_position() -> Vector2:
	match stage:
		Stage.WALK_TO_PIER:
			return FLOUR
		Stage.READY_TO_BOARD:
			return Vector2(316, 289)
		Stage.SAILING:
			return _destination()
		Stage.WALK_TO_CAFE:
			return CAFE_DOOR
		Stage.EXPLORE:
			if docked_berth == BEACON_BERTH and not beacon_lit:
				return BEACON_DOOR
	return Vector2.INF


func _draw_goal() -> void:
	var at := _goal_position()
	if not at.is_finite():
		return
	if stage == Stage.SAILING:
		if cafe_open:
			for berth: Vector2 in BERTHS:
				if berth != docked_berth and berth != at:
					draw_arc(berth, 29.0, 0, TAU, 26, Color("#819d9e"), 1.0, true)
		draw_arc(at, 29.0, 0, TAU, 26, IVORY if _dock_ready() else GOLD, 2.0, true)
	var marker := (at + Vector2(0, -25 + sin(time * 4.0) * 4.0)).round()
	draw_colored_polygon(PackedVector2Array([marker + Vector2(-6, -5), marker + Vector2(6, -5), marker + Vector2(0, 3)]), GOLD)


func _draw_offscreen_goal() -> void:
	var goal := _goal_position()
	if not goal.is_finite():
		return
	var point := (goal - camera.position) * CAMERA_ZOOM + VIEW_SIZE * 0.5
	var edge := Rect2(28, 115, 904, 325)
	if edge.has_point(point):
		return
	var marker := point.clamp(edge.position, edge.end)
	var forward := marker.direction_to(point)
	var side := forward.orthogonal()
	overlay.draw_circle(marker, 13.0, INK)
	overlay.draw_colored_polygon(PackedVector2Array([
		marker + forward * 8.0,
		marker - forward * 5.0 + side * 5.0,
		marker - forward * 5.0 - side * 5.0
	]), GOLD)


func _draw_hud() -> void:
	overlay.draw_rect(Rect2(0, 0, 960, 90), INK)
	overlay.draw_rect(Rect2(0, 466, 960, 74), INK)
	var objective := ""
	var detail := input_hint
	var controller := input_hint.begins_with("Stick")
	var interact := "A" if controller else "E"
	match stage:
		Stage.WALK_TO_PIER:
			objective = "Pick up the flour at West Pier"
			if player.distance_to(FLOUR) <= 28.0:
				detail = "%s   Load flour" % interact
		Stage.READY_TO_BOARD:
			objective = "Board the ferry at the end of the pier"
			if player.distance_to(Vector2(316, 289)) <= 28.0:
				detail = "%s   Board ferry" % interact
		Stage.SAILING:
			objective = "Choose a shore or visit Beacon Island" if cafe_open else "Sail east to the café berth"
			detail = "Hold %s to brake" % ("LB" if controller else "Shift")
			if _dock_ready():
				detail = "%s   Dock ferry" % interact
			elif ferry.distance_to(_destination()) <= 42.0:
				detail = "Slow down to dock   •   " + detail
		Stage.WALK_TO_CAFE:
			objective = "Deliver the flour to the café"
			if player.distance_to(CAFE_DOOR) <= 29.0:
				detail = "%s   Deliver flour" % interact
		Stage.INTRO:
			objective = "Coming home"
		Stage.BEACON_SCENE:
			objective = "The beacon is lit"
		Stage.CAFE_CUTSCENE:
			objective = "The café is open"
		Stage.EXPLORE:
			objective = "Explore the lough"
			detail = "Explore freely   •   %s to pause" % ("Start" if controller else "Esc")
			if player.distance_to(_boarding_point()) <= 24.0:
				detail = "%s   Board ferry" % interact
			elif not beacon_lit and player.distance_to(BEACON_DOOR) <= 25.0:
				detail = "%s   Light the beacon" % interact
	if notice_time > 0.0:
		overlay.draw_string(ThemeDB.fallback_font, Vector2(531, 509), notice, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, GOLD)
	var home_action := _home_action()
	if not home_action.is_empty():
		if home_action.begins_with("No ") or home_action.begins_with("The burner") or home_action.begins_with("Oven") or home_action.begins_with("Mill") or home_action.begins_with("Wheat") or home_action.begins_with("Get "):
			detail = home_action
		else:
			detail = "%s   %s" % [interact, home_action]
	var font := ThemeDB.fallback_font
	var warmth := "Warm  %02d:%02d" % [floori(ceili(burn_time) / 60.0), ceili(burn_time) % 60] if burn_time > 0.0 else "Burner out"
	overlay.draw_string(font, Vector2(753, 30), "Wood %d   /   %s" % [wood, warmth], HORIZONTAL_ALIGNMENT_LEFT, -1, 16, IVORY)
	overlay.draw_string(font, Vector2(28, 31), "LAST STOP, LOUGHSIDE", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, GOLD)
	overlay.draw_string(font, Vector2(28, 66), objective, HORIZONTAL_ALIGNMENT_LEFT, -1, 27, IVORY)
	overlay.draw_string(font, Vector2(28, 510), detail, HORIZONTAL_ALIGNMENT_LEFT, -1, 21, IVORY)
	overlay.draw_string(font, Vector2(253, 30), "Coins %d   Flour %d   Yeast %d   Seed %d   Wheat %d   Loaves %d" % [coins, flour_bags, yeast, seeds, wheat, loaves], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, IVORY)
	if stage == Stage.SAILING:
		overlay.draw_string(font, Vector2(808, 510), "%03d speed" % roundi(velocity.length()), HORIZONTAL_ALIGNMENT_LEFT, -1, 18, GOLD)


func _draw_title() -> void:
	var font := ThemeDB.fallback_font
	overlay.draw_rect(Rect2(0, 0, 960, 540), Color(0.04, 0.08, 0.10, 0.54))
	overlay.draw_rect(Rect2(178, 137, 604, 269), Color("#1b3038"))
	overlay.draw_rect(Rect2(178, 137, 604, 269), Color("#c59160"), false, 2)
	overlay.draw_string(font, Vector2(178, 208), "Last Stop,", HORIZONTAL_ALIGNMENT_CENTER, 604, 41, IVORY)
	overlay.draw_string(font, Vector2(178, 270), "Loughside", HORIZONTAL_ALIGNMENT_CENTER, 604, 57, IVORY)
	overlay.draw_line(Vector2(396, 298), Vector2(564, 298), GOLD, 2)
	var button := "A" if input_hint.begins_with("Stick") else "E / Space"
	overlay.draw_string(font, Vector2(178, 347), "Press %s to begin" % button, HORIZONTAL_ALIGNMENT_CENTER, 604, 20, GOLD)
	overlay.draw_string(font, Vector2(0, 503), "Developed by Modern Software", HORIZONTAL_ALIGNMENT_CENTER, 960, 18, IVORY)


func _draw_game_menu() -> void:
	var font := ThemeDB.fallback_font
	var slot_screen := screen == Screen.SLOTS
	var box := Rect2(234, 102, 492, 336)
	overlay.draw_rect(Rect2(0, 0, 960, 540), Color(0.04, 0.08, 0.10, 0.68))
	overlay.draw_rect(box, Color("#1c3038"))
	overlay.draw_rect(box, GOLD, false, 2)
	var title := "LAST STOP, LOUGHSIDE" if slot_screen else "PAUSED  /  SLOT %d" % (active_slot + 1)
	overlay.draw_string(font, Vector2(256, 140), title, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, GOLD)
	var rows: Array[String] = ["Resume", "Save game", "Save & return to slots"]
	if slot_screen:
		rows = slot_labels
	for i in rows.size():
		var y := 183 + i * 47
		if i == menu_row:
			overlay.draw_rect(Rect2(251, y - 20, 458, 34), Color("#3d5757"))
		var label := "Slot %d   /   %s" % [i + 1, rows[i]] if slot_screen else rows[i]
		overlay.draw_string(font, Vector2(267, y + 4), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 19, IVORY)
	if not menu_message.is_empty():
		overlay.draw_string(font, Vector2(256, 384), menu_message, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, GOLD)
	var control := "D-pad and A" if input_hint.begins_with("Stick") else "Up / Down and E or Space"
	overlay.draw_string(font, Vector2(256, 411), control, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, IVORY)


func _draw_character_setup() -> void:
	var font := ThemeDB.fallback_font
	overlay.draw_rect(Rect2(0, 0, 960, 540), Color(0.04, 0.08, 0.10, 0.72))
	overlay.draw_rect(Rect2(202, 79, 556, 388), Color("#1c3038"))
	overlay.draw_rect(Rect2(202, 79, 556, 388), GOLD, false, 2)
	overlay.draw_string(font, Vector2(223, 121), "CREATE YOUR CHARACTER", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, GOLD)
	var selections := [character_style, hair_color, top_color, trouser_color, footwear]
	for i in CHARACTER_FIELDS.size():
		var y := 169 + i * 36
		if i == menu_row:
			overlay.draw_rect(Rect2(216, y - 23, 333, 32), Color("#3d5757"))
		overlay.draw_string(font, Vector2(225, y), CHARACTER_FIELDS[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 18, IVORY)
		if i > 0 and i <= selections.size():
			var choice: String = CHARACTER_OPTIONS[i - 1][selections[i - 1]]
			overlay.draw_string(font, Vector2(351, y), choice, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, GOLD)
	overlay.draw_rect(Rect2(556, 145, 185, 233), Color("#2a4148"))
	overlay.draw_set_transform(Vector2(647, 300), 0.0, Vector2(6, 6))
	_draw_avatar(Vector2.ZERO, Vector2.DOWN, 0.0, overlay)
	overlay.draw_set_transform(Vector2.ZERO)
	var hint := "↑ / ↓ Choose a row   •   ← / → Change   •   E Confirm   •   Esc Back"
	if input_hint.begins_with("Stick"):
		hint = "D-pad to choose and change   •   A Confirm   •   Start Back"
	if name_field.has_focus():
		hint = "Type your name, then press Enter"
	if not menu_message.is_empty():
		hint = menu_message
	overlay.draw_string(font, Vector2(222, 440), hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, IVORY)


func _draw_story(title: String, line: String) -> void:
	var font := ThemeDB.fallback_font
	overlay.draw_rect(WORLD, Color(0.04, 0.08, 0.10, 0.24))
	overlay.draw_rect(Rect2(28, 393, 904, 123), Color("#1c3038"))
	overlay.draw_rect(Rect2(28, 393, 904, 123), GOLD, false, 2)
	overlay.draw_string(font, Vector2(49, 422), title, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, GOLD)
	overlay.draw_string(font, Vector2(49, 457), line, HORIZONTAL_ALIGNMENT_LEFT, -1, 23, IVORY)
	var control := "A" if input_hint.begins_with("Stick") else "E / Space"
	var action := " to continue"
	overlay.draw_string(font, Vector2(49, 490), control + action, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, IVORY)
