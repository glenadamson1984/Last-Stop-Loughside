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
enum Room { OUTSIDE, HOME, CAFE }
const INTERIORS := preload("res://art/interiors.png")
const FARM := preload("res://art/farm.png")
const MOTORS := preload("res://art/motors.png")
const SALES := Vector2(2160, -84)
const GARAGE := Vector2(2390, -84)
const EXIT := Vector2(240, 179)
const VILLAGE := preload("res://art/village.png")
const WORLD := Rect2(-1550, -1610, 5010, 3330)
const WEST_LAND := Rect2(-1150, -425, 1408, 1480)
const EAST_LAND := Rect2(1374, -575, 1680, 1720)
const BEACON_ISLAND := Rect2(330, -1260, 898, 1000)
const ISLANDS := [WEST_LAND, EAST_LAND, BEACON_ISLAND]
const VILLAGE_HOUSES := [
	Rect2(1740, 144, 108, 54), Rect2(2010, 144, 110, 54), Rect2(2300, 144, 128, 54),
	Rect2(1810, 483, 108, 54), Rect2(2090, 483, 110, 54), Rect2(2520, 483, 128, 54)
]
const HOUSE_ART := [Rect2(1027, 45, 499, 467), Rect2(12, 543, 460, 470), Rect2(507, 621, 511, 380)]
const WEST_PIER := Rect2(242, 266, 90, 38)
const EAST_PIER := Rect2(1294, 202, 94, 38)
const WEST_BERTH := Vector2(324, 327)
const EAST_BERTH := Vector2(1304, 264)
const BEACON_PIER := Rect2(760, -283, 38, 90)
const BEACON_BERTH := Vector2(779, -169)
const BEACON_BOARDING := Vector2(779, -211)
const BEACON_DOOR := Vector2(779, -603)
const LIGHTHOUSE := Rect2(747, -754, 64, 138)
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
const CAFE_DOOR := Vector2(1500, 266)
const CAFE_WALLS := Rect2(1434, 152, 132, 99)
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
var groves: Array[Vector2] = []
var map_open := false
var map_version := 2
var room := Room.OUTSIDE
var inside := EXIT
var minutes := 480.0
var berries := 0
var picked := {}
var bushes: Array[Vector2] = []
var van_owned := false
var driving := false
var van := Vector2(2170, -43)
var mileage := 0.0
var conversation := ""
var speaker := ""
var smooth_target := Vector2.ZERO
var ground: Texture2D
var input_hint := "WASD / arrows  •  E / Space to interact"


func _ready() -> void:
	# Filter the terrain once to match the number of pixels drawn per tile.
	var pixels := TERRAIN.get_image()
	pixels.resize(544, 544, Image.INTERPOLATE_LANCZOS)
	ground = ImageTexture.create_from_image(pixels)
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
	for i in range(4000):
		waves.append(Vector2(rng.randf_range(WORLD.position.x, WORLD.end.x), rng.randf_range(WORLD.position.y, WORLD.end.y)))
	for area: Rect2 in ISLANDS:
		for i in range(110):
			var centre := area.position + Vector2(rng.randf(), rng.randf()) * area.size
			for tree in range(7):
				var spot := (centre + Vector2(rng.randf_range(-65, 65), rng.randf_range(-46, 46))).round()
				if _inland(spot, area, -46) and not _reserved(spot):
					groves.append(spot)
	for road: Rect2 in ROADS:
		if maxf(road.size.x, road.size.y) < 260:
			continue
		for i in range(6):
			var spot := road.position + Vector2(road.size.x * rng.randf(), road.size.y + 20)
			if road.size.y > road.size.x:
				spot = road.position + Vector2(road.size.x + 20, road.size.y * rng.randf())
			if _can_walk(spot) and not Rect2(0, 65, 300, 414).has_point(spot) and spot.distance_to(CAFE_DOOR) > 70:
				bushes.append(spot)
	bushes.append(Vector2(13, 326))
	groves.sort_custom(func(a: Vector2, b: Vector2): return a.y < b.y)
	_register_action("chart", [KEY_M], [JOY_BUTTON_BACK])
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
	if screen == Screen.PLAY and room == Room.OUTSIDE and not _dialogue_open():
		if Input.is_action_just_pressed("chart") or (map_open and Input.is_action_just_pressed("pause_game")):
			map_open = not map_open
			_redraw()
			return
		if map_open:
			return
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
		minutes += delta * 2.0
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
	if room != Room.OUTSIDE:
		camera.position = Vector2(240, 90)
		return
	var subject := ferry if stage == Stage.SAILING else player
	var half_width := VIEW_SIZE.x / (2.0 * CAMERA_ZOOM)
	var look_ahead := 0.0 if stage == Stage.SAILING else 30.0
	if stage != Stage.SAILING:
		var focus := minf(subject.distance_to(BEACON_DOOR), subject.distance_to(CAFE_DOOR))
		look_ahead += 37.0 * (1.0 - smoothstep(28.0, 145.0, focus))
	var target := Vector2(
		clampf(subject.x, WORLD.position.x + half_width, WORLD.end.x - half_width),
		clampf(subject.y - look_ahead, WORLD.position.y + 180.0 / CAMERA_ZOOM, WORLD.end.y - 196.0 / CAMERA_ZOOM)
	)
	smooth_target = target if snap else smooth_target.lerp(target, 1.0 - exp(-10.0 * delta))
	camera.position = (smooth_target * CAMERA_ZOOM).round() / CAMERA_ZOOM


func _toggle_pause() -> void:
	screen = Screen.PAUSE if screen == Screen.PLAY else Screen.PLAY
	menu_row = 0
	menu_message = ""


func _game_state() -> Dictionary:
	return {
		"room": room, "inside": inside, "minutes": minutes, "picked": picked,
		"berries": berries, "van_owned": van_owned, "driving": driving,
		"van": van, "mileage": mileage, "conversation": conversation, "speaker": speaker,
		"map_version": map_version, "stage": stage, "player": player, "ferry": ferry, "velocity": velocity,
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
	picked = picked.duplicate()
	if map_version == 1:
		_migrate_location()
	time = 0.0
	walk_phase = 0.0
	notice_time = 0.0
	_update_camera(0.0, true)


func _migrate_location() -> void:
	if docked_berth == Vector2(654, 264):
		docked_berth = EAST_BERTH
		player.x += 650
	elif docked_berth == Vector2(479, 243):
		docked_berth = BEACON_BERTH
		player = BEACON_BOARDING
	if stage != Stage.SAILING:
		ferry = docked_berth
	if not _can_walk(player):
		player = _boarding_point()
	map_version = 2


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
	if room != Room.OUTSIDE:
		var before := inside
		var movement := direction * 92.0 * delta
		for offset in [Vector2(movement.x, 0), Vector2(0, movement.y)]:
			var candidate: Vector2 = inside + offset
			var floor_y := 119 if room == Room.CAFE else 102
			if room == Room.HOME and candidate.x < 84:
				floor_y = 163
			if Rect2(15, floor_y, 450, 181 - floor_y).has_point(candidate):
				inside = candidate
		walk_phase = walk_phase + before.distance_to(inside) if before != inside else 0.0
		if direction != Vector2.ZERO:
			walk_direction = direction
		return
	var previous := player
	var speed := 135.0
	if driving:
		speed = 48.0 if mileage >= 4800 else 290.0
	var step := direction * speed * delta
	var next_x := player + Vector2(step.x, 0)
	if _can_walk(next_x):
		player.x = next_x.x
	var next_y := player + Vector2(0, step.y)
	if _can_walk(next_y):
		player.y = next_y.y
	if driving:
		mileage += previous.distance_to(player)
		van = player
	walk_phase = walk_phase + previous.distance_to(player) if previous != player else 0.0
	if direction.length() > 0.05:
		walk_direction = direction


func _can_walk(point: Vector2) -> bool:
	if not WORLD.grow(-9).has_point(point):
		return false
	for base: Vector2 in [SALES, GARAGE]:
		if Rect2(base - Vector2(80, 72), Vector2(160, 63)).has_point(point):
			return false
	if LIGHTHOUSE.grow(4).has_point(point):
		return false
	if CAFE_WALLS.grow(5).has_point(point) or COTTAGE.grow(5).has_point(point) or SHOP.grow(5).has_point(point):
		return false
	for house: Rect2 in VILLAGE_HOUSES:
		if house.grow(5).has_point(point):
			return false
	for area: Rect2 in ISLANDS:
		if _inland(point, area):
			return true
	return WEST_PIER.has_point(point) or EAST_PIER.has_point(point) or BEACON_PIER.has_point(point)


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
	if not WORLD.grow(-30).has_point(point):
		return false
	for area: Rect2 in ISLANDS:
		if _inland(point, area, 19):
			return false
	return not WEST_PIER.grow(15).has_point(point) and not EAST_PIER.grow(15).has_point(point) and not BEACON_PIER.grow(15).has_point(point)


func _dialogue_open() -> bool:
	return not conversation.is_empty() or stage == Stage.INTRO or stage == Stage.CAFE_CUTSCENE or stage == Stage.BEACON_SCENE or stage == Stage.SHOP_SCENE or stage == Stage.SHOP_MENU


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
	return Vector2(1322, 221) if docked_berth == EAST_BERTH else Vector2(316, 289)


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
		return "Enter cottage"
	if player.distance_to(SHOP_DOOR) <= 23.0:
		return "Trade with Niall"
	return ""


func _talk(who: String, line: String) -> void:
	speaker = who
	conversation = line


func _room_action() -> String:
	if inside.distance_to(EXIT) <= 15:
		return "Go outside"
	if room == Room.CAFE and inside.y <= 139 and absf(inside.x - 240) < 132:
		return "Talk to Maeve" if cafe_open else "Give Maeve the flour"
	if room == Room.HOME:
		if inside.distance_to(Vector2(200, 128)) < 27:
			return "Feed the burner"
		if inside.distance_to(Vector2(450, 134)) < 26:
			return "Bake bread"
	return ""


func _bake() -> void:
	if flour_bags > 0 and yeast > 0:
		flour_bags -= 1
		yeast -= 1
		loaves += 1
		_show_notice("Baked one loaf")
	else:
		_show_notice("Bring 1 flour and 1 yeast")


func _inside_interaction() -> void:
	match _room_action():
		"Go outside":
			player = COTTAGE_DOOR if room == Room.HOME else CAFE_DOOR
			room = Room.OUTSIDE
			_update_camera(0.0, true)
		"Give Maeve the flour":
			cafe_open = true
			dialogue_line = 0
			stage = Stage.CAFE_CUTSCENE
		"Talk to Maeve":
			_talk("MAEVE", "How's the form, %s? The kettle's on." % player_name)
		"Feed the burner":
			if wood > 0:
				wood -= 1
				burn_time += BURN_DURATION
				_show_notice("The fire is going nicely")
			else:
				_show_notice("Bring split wood")
		"Bake bread":
			_bake()


func _has_berries(index: int) -> bool:
	return minutes >= picked.get(index, 0.0)


func _ripe_bush() -> int:
	for i in bushes.size():
		if player.distance_to(bushes[i]) < 24 and _has_berries(i):
			return i
	return -1


func _local_action() -> String:
	if stage == Stage.SAILING or _dialogue_open():
		return ""
	if driving:
		if player.distance_to(CAFE_DOOR) < 38 or player.distance_to(_boarding_point()) < 42 or player.distance_to(SALES) < 33 or player.distance_to(GARAGE) < 33:
			return "Move clear to park"
		return "Park the van"
	if player.distance_to(CAFE_DOOR) <= 27:
		return "Enter the café"
	if player.distance_to(SALES) < 31:
		return "Talk to Finn" if van_owned else "Buy delivery van · 45 coins"
	if player.distance_to(GARAGE) < 33:
		return "Repair van · 3 coins" if mileage >= 4800 else "Talk to Bríd"
	if van_owned and player.distance_to(van) < 14 and player.distance_to(_boarding_point()) > 24:
		return "Drive van"
	if player.distance_to(Vector2(1804, 231)) < 25:
		return "Talk to Una"
	if _ripe_bush() >= 0:
		return "Pick blackberries"
	return ""


func _interact() -> void:
	if not conversation.is_empty():
		conversation = ""
		return
	if room != Room.OUTSIDE and not _dialogue_open():
		_inside_interaction()
		return
	var action := _local_action()
	if not action.is_empty():
		match action:
			"Enter the café":
				_enter(Room.CAFE)
			"Park the van":
				driving = false
				van = player
			"Drive van":
				driving = true
			"Talk to Finn":
				_talk("FINN  /  EASTSHORE MOTORS", "That wee van will carry a fair few loaves.")
			"Buy delivery van · 45 coins":
				if _pay(45):
					van_owned = true
					_talk("FINN  /  EASTSHORE MOTORS", "There's your keys. Bríd's next door if she gives you bother.")
				else:
					_talk("FINN  /  EASTSHORE MOTORS", "Forty-five coins for the wee bread van. Call back any time.")
			"Repair van · 3 coins":
				if _pay(3):
					mileage = 0
					_talk("BRÍD  /  GARAGE", "She's running sweet as a nut again.")
			"Talk to Bríd":
				_talk("BRÍD  /  GARAGE", "If the van starts crawling, I'll sort it for three coins.")
			"Talk to Una":
				_talk("UNA", "Your grandad used to bring us a warm loaf every Friday.")
			"Pick blackberries":
				picked[_ripe_bush()] = minutes + randf_range(360.0, 1440.0)
				berries += 1
				_show_notice("Blackberries picked: %d" % berries)
		return
	if not _home_action().is_empty():
		if player.distance_to(OVEN) <= 19.0:
			_bake()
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
		elif player.distance_to(COTTAGE_DOOR) <= 23.0:
			_enter(Room.HOME)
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


func _enter(destination: Room) -> void:
	room = destination
	inside = Vector2(240, 174)
	walk_direction = Vector2.UP
	_update_camera(0, true)


func _draw_interior() -> void:
	var source_y := 0 if room == Room.HOME else 627
	draw_texture_rect_region(INTERIORS, Rect2(0, 0, 480, 188), Rect2(0, source_y, 1254, 627))
	if room == Room.CAFE:
		_draw_avatar(Vector2(147, 75), Vector2.DOWN, 0, self, 1)
		draw_texture_rect_region(INTERIORS, Rect2(130, 69, 42, 32), Rect2(340, 857, 110, 107))
	elif burn_time <= 0:
		draw_rect(Rect2(180, 59, 29, 15), Color("#251c20e5"))
	_draw_person(inside)


func _draw() -> void:
	if room != Room.OUTSIDE:
		_draw_interior()
		return
	draw_rect(WORLD.grow(300), INK)
	_terrain(_visible_area(), Vector2(0, 627), Color("#b6d5db"))
	_draw_water()
	for area: Rect2 in ISLANDS:
		_draw_land(area)
	_draw_roads()
	_draw_pier(WEST_PIER)
	_draw_pier(EAST_PIER)
	_draw_beacon_island()
	_draw_cafe()
	_draw_village()
	_draw_trees()
	_draw_home_island()
	_draw_bakery_landmarks()
	_draw_ferry()
	_draw_motor_row()
	if stage == Stage.WALK_TO_PIER:
		_draw_crate(FLOUR)
	if stage != Stage.SAILING and not driving:
		_draw_person(player)
	_draw_goal()


func _draw_overlay() -> void:
	if room == Room.OUTSIDE and screen == Screen.PLAY:
		var sunlight := cos((minutes - 780.0) * TAU / 1440.0)
		overlay.draw_rect(Rect2(0, 90, 960, 376), Color(0.05, 0.08, 0.25, clampf(0.17 - sunlight * 0.42, 0, 0.55)))
	if map_open:
		_draw_chart()
		return
	if screen == Screen.TITLE:
		_draw_title()
		return
	_draw_hud()
	if screen == Screen.PLAY and room == Room.OUTSIDE and not _dialogue_open():
		_draw_offscreen_goal()
	if screen == Screen.CHARACTER:
		_draw_character_setup()
		return
	if screen != Screen.PLAY:
		_draw_game_menu()
		return
	if not conversation.is_empty():
		_draw_story(speaker, conversation)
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
	var visible_area := _visible_area()
	for i in waves.size():
		if not visible_area.has_point(waves[i]):
			continue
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
			var source := Rect2(tile.sign() * 272 + (part.position - origin) * 2, part.size * 2)
			draw_texture_rect_region(ground, part, source, tint)


func _visible_area() -> Rect2:
	var size := VIEW_SIZE / CAMERA_ZOOM
	return Rect2(camera.position - size * 0.5, size).grow(12)


# Use the same stepped coastline for walking, sailing, the map and the ground art.
func _coast(area: Rect2, y: float) -> Vector2:
	var row := floorf(y / 4.0) * 4.0
	var t := clampf((row - area.get_center().y) / (area.size.y * 0.5), -1.0, 1.0)
	var inset := area.size.x * 0.46 * (1.0 - sqrt(1.0 - t * t))
	var ripple := 17.0 * sin(row / 73.0) + 7.0 * sin(row / 27.0) + 3.0 * cos(row / 8.0)
	var left := area.position.x + inset + ripple
	var right := area.end.x - inset + ripple
	if area == WEST_LAND:
		right = lerpf(258.0, right, smoothstep(180.0, 300.0, absf(row - 280)))
	elif area == EAST_LAND:
		left = lerpf(1374.0, left, smoothstep(80.0, 200.0, absf(row - 224)))
	return Vector2(roundf(left), roundf(right))


func _inland(point: Vector2, area: Rect2, margin := 0.0) -> bool:
	if not area.grow(margin + 25.0).has_point(point):
		return false
	if point.y < area.position.y - margin or point.y >= area.end.y + margin:
		return false
	var edges := _coast(area, clampf(point.y, area.position.y, area.end.y - 1))
	return point.x >= edges.x - margin and point.x < edges.y + margin


func _draw_land(area: Rect2) -> void:
	var view := _visible_area()
	if not view.intersects(area.grow(40)):
		return
	var first := maxi(int(area.position.y), floori(view.position.y / 4) * 4)
	var last := mini(int(area.end.y), ceili(view.end.y))
	for y in range(first, last, 4):
		var banks := _coast(area, y)
		var strip := Rect2(banks.x, y, banks.y - banks.x, 4)
		draw_rect(strip.grow_individual(11, 0, 11, 0), Color("#61cebf88"))
		draw_rect(strip.grow_individual(5, 0, 5, 0), Color("#a8865e"))
		draw_rect(strip.grow_individual(2, 0, 2, 0), Color("#dfbf7c"))
		if strip.intersects(view):
			_terrain(strip.intersection(view), Vector2.ZERO, Color("#d9e4d5"))


const ROADS := [
	Rect2(-941, 267, 1199, 36), Rect2(104, 290, 35, 70), Rect2(79, 238, 22, 45),
	Rect2(179, 197, 24, 85), Rect2(190, 291, 22, 81), Rect2(70, 352, 121, 20),
	Rect2(70, 364, 20, 27), Rect2(149, 365, 20, 30), Rect2(-369, -193, 25, 1004),
	Rect2(-842, 651, 759, 23), Rect2(1374, 209, 50, 22), Rect2(1401, 210, 23, 66),
	Rect2(1401, 254, 1364, 52), Rect2(1780, 192, 26, 80), Rect2(2053, 192, 24, 80),
	Rect2(2350, 192, 25, 78), Rect2(1930, -224, 48, 1112), Rect2(1942, -81, 582, 54), Rect2(1655, 562, 1050, 49),
	Rect2(1852, 536, 24, 39), Rect2(2132, 536, 24, 39), Rect2(2571, 536, 24, 39),
	Rect2(766, -617, 26, 348), Rect2(482, -486, 606, 22), Rect2(565, -974, 22, 507),
	Rect2(566, -974, 410, 23)
]


func _reserved(point: Vector2) -> bool:
	if Rect2(2030, -260, 470, 254).has_point(point):
		return true
	if Rect2(8, 84, 260, 369).has_point(point) or CAFE_WALLS.grow(65).has_point(point) or LIGHTHOUSE.grow(80).has_point(point):
		return true
	for house: Rect2 in VILLAGE_HOUSES:
		if house.grow(56).has_point(point):
			return true
	for road: Rect2 in ROADS:
		if road.grow(24).has_point(point):
			return true
	return false


func _draw_roads() -> void:
	var view := _visible_area()
	for road: Rect2 in ROADS:
		if road.intersects(view):
			_draw_path(road)


func _draw_path(area: Rect2) -> void:
	var dirt := Vector2(627, 0)
	_terrain(area, dirt)
	for x in range(int(area.position.x), int(area.end.x), 4):
		var depth := 1 + posmod(x * 17, 5)
		_terrain(Rect2(x, area.position.y - depth, 4, depth), dirt)
		_terrain(Rect2(x, area.end.y, 4, 4 - depth + 1), dirt)
	for y in range(int(area.position.y), int(area.end.y), 4):
		var depth := 1 + posmod(y * 7, 5)
		_terrain(Rect2(area.position.x - depth, y, depth, 4), dirt)
		_terrain(Rect2(area.end.x, y, depth, 4), dirt)


func _draw_pier(area: Rect2) -> void:
	draw_rect(Rect2(area.position + Vector2(0, 6), area.size), Color("#133c536e"))
	if area == BEACON_PIER:
		draw_set_transform(area.get_center(), PI / 2)
		draw_texture_rect_region(HARBOUR, Rect2(-48, -22, 96, 44), PIER_ART)
		draw_set_transform(Vector2.ZERO)
	else:
		draw_texture_rect_region(HARBOUR, area.grow(3), PIER_ART)


func _draw_beacon_island() -> void:
	_draw_pier(BEACON_PIER)
	draw_texture_rect_region(VILLAGE, Rect2(744, -754, 70, 140), Rect2(640, 0, 250, 512))
	if beacon_lit:
		draw_circle(Vector2(779, -726), 37, Color("#ffde7555"))
		draw_circle(Vector2(779, -726), 19, Color("#fff3ad88"))
	else:
		draw_rect(Rect2(766, -734, 27, 14), Color("#284457"))
	_draw_hedge(Vector2(710, -620))
	_draw_hedge(Vector2(845, -630))


func _draw_cafe() -> void:
	var tint := Color.WHITE if cafe_open else Color("#dbcddd")
	draw_texture_rect_region(VILLAGE, Rect2(1424, 113, 161, 141), Rect2(14, 14, 518, 498), tint)
	if cafe_open:
		for x in [1469, 1538]:
			draw_circle(Vector2(x, 223), 20, Color("#ffcb5b45"))
	_draw_hedge(Vector2(1600, 241))


func _draw_hedge(base: Vector2) -> void:
	draw_texture_rect_region(VILLAGE, Rect2(base - Vector2(25, 34), Vector2(50, 36)), Rect2(1026, 645, 497, 362))


func _draw_village() -> void:
	for i in VILLAGE_HOUSES.size():
		var house: Rect2 = VILLAGE_HOUSES[i]
		var height := 102 if i % 3 == 2 else 113
		var bounds := Rect2(house.position.x - 7, house.end.y - height, house.size.x + 14, height)
		draw_texture_rect_region(VILLAGE, bounds, HOUSE_ART[i % 3])
		_draw_hedge(house.end + Vector2(24, 2))
		_draw_hedge(Vector2(house.position.x - 22, house.end.y - 6))


func _draw_trees() -> void:
	var view := _visible_area().grow(80)
	for spot in groves:
		if view.has_point(spot):
			if int(spot.x) % 4 == 0:
				_draw_hedge(spot)
			else:
				_draw_tree(spot)
	for point: Vector2 in [Vector2(50, 169), Vector2(90, 151), Vector2(121, 154), Vector2(44, 370), Vector2(206, 434)]:
		_draw_tree(point)


func _draw_tree(point: Vector2) -> void:
	var size := 46 + posmod(int(point.x), 24)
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
	draw_texture_rect_region(FARM, Rect2(183, 334, 44, 36), Rect2(526, 211, 442, 345))
	draw_texture_rect_region(FARM, Rect2(211, 198, 35, 28), Rect2(1028, 134, 469, 390))


func _draw_bakery_landmarks() -> void:
	draw_texture_rect_region(HARBOUR, Rect2(129, 201, 32, 36), OVEN_ART)
	var bed := Rect2(22, 642, 465, 286)
	if crop == Crop.RIPE:
		bed.position.x = 1039
	elif crop != Crop.EMPTY:
		bed.position.x = 532
	draw_texture_rect_region(FARM, Rect2(45, 370, 67, 42), bed)
	draw_texture_rect_region(FARM, Rect2(123, 336, 65, 79), Rect2(45, 25, 436, 541))


func _draw_motor_row() -> void:
	draw_texture_rect_region(MOTORS, Rect2(2070, -225, 181, 134), Rect2(20, 73, 505, 405))
	draw_texture_rect_region(MOTORS, Rect2(2300, -231, 180, 141), Rect2(529, 47, 496, 430))
	_draw_avatar(SALES, Vector2.DOWN, 0, self, 2)
	_draw_avatar(GARAGE, Vector2.DOWN, 0, self, 3)
	_draw_avatar(Vector2(1804, 231), Vector2.DOWN, 0, self, 1)
	var view := _visible_area().grow(55)
	for i in bushes.size():
		var spot := bushes[i]
		if view.has_point(spot):
			if _has_berries(i):
				draw_texture_rect_region(MOTORS, Rect2(spot - Vector2(18, 26), Vector2(36, 28)), Rect2(14, 601, 470, 367))
			else:
				_draw_hedge(spot)
	draw_texture_rect_region(MOTORS, Rect2(van - Vector2(26, 31), Vector2(52, 38)), Rect2(1080, 142, 408, 297))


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


func _draw_avatar(point: Vector2, facing: Vector2, distance: float, target: Node2D = self, villager := 0) -> void:
	var hair := Color("#784434") if hair_color == 0 else Color("#efbd5f")
	var shoes := Color("#fff6de") if footwear == 0 else Color("#784535")
	var top: Color = TOP_COLORS[top_color]
	var trousers: Color = TROUSER_COLORS[trouser_color]
	if villager > 0:
		hair = [Color.WHITE, Color("#bc663f"), Color("#504335"), Color("#dfa858")][villager]
		top = TOP_COLORS[villager - 1]
		trousers = TROUSER_COLORS[0]
		shoes = Color("#503830")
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
	if villager == 1 or villager == 3 or (villager == 0 and character_style == 0):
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


func _draw_chart() -> void:
	overlay.draw_rect(Rect2(0, 0, 960, 540), Color("#173e50"))
	var font := ThemeDB.fallback_font
	var scale_factor := 0.14
	var origin := Vector2(480, 270) - WORLD.get_center() * scale_factor
	var names := ["Home Island", "Eastshore", "Beacon Island"]
	for i in ISLANDS.size():
		var area: Rect2 = ISLANDS[i]
		for y in range(int(area.position.y), int(area.end.y), 6):
			var coast := _coast(area, y)
			overlay.draw_rect(Rect2(origin + Vector2(coast.x, y) * scale_factor, Vector2((coast.y - coast.x) * scale_factor, 1.4)), Color("#83a46b"))
	for road: Rect2 in ROADS:
		overlay.draw_rect(Rect2(origin + road.position * scale_factor, road.size * scale_factor), Color("#ddb574"))
	for i in ISLANDS.size():
		var label: Vector2 = origin + ISLANDS[i].get_center() * scale_factor - Vector2(65, 35)
		overlay.draw_rect(Rect2(label, Vector2(130, 22)), INK)
		overlay.draw_string(font, label + Vector2(0, 17), names[i], HORIZONTAL_ALIGNMENT_CENTER, 130, 15, IVORY)
	for berth: Vector2 in BERTHS:
		overlay.draw_circle(origin + berth * scale_factor, 4, GOLD)
	var sites := {SALES: "Motors & garage", CAFE_DOOR: "Café", BEACON_DOOR: "Light", COTTAGE_DOOR: "Cottage"}
	for site in sites:
		var location: Vector2 = origin + site * scale_factor
		overlay.draw_circle(location, 3, IVORY)
		var caption: String = sites[site]
		var shift := Vector2(-58, 18) if site == COTTAGE_DOOR else Vector2(5, 16)
		if site == SALES:
			shift = Vector2(-10, -6)
		overlay.draw_string(font, location + shift, caption, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, IVORY)
	if van_owned:
		overlay.draw_circle(origin + van * scale_factor, 4, Color("#db6653"))
	var here := ferry if stage == Stage.SAILING else player
	overlay.draw_circle(origin + here * scale_factor, 7, INK)
	overlay.draw_circle(origin + here * scale_factor, 5, Color.WHITE)
	overlay.draw_string(font, Vector2(30, 40), "LOUGHSIDE", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, GOLD)
	overlay.draw_string(font, Vector2(30, 510), "White: you     Gold: ferry berths     •     M / Back to close", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, IVORY)


func _draw_hud() -> void:
	overlay.draw_rect(Rect2(0, 0, 960, 90), INK)
	overlay.draw_rect(Rect2(0, 466, 960, 74), INK)
	var day := int(minutes / 1440.0)
	var clock := "Year %d   Day %d   %02d:%02d" % [1 + int(day / 112.0), 1 + day % 112, int(minutes / 60.0) % 24, int(minutes) % 60]
	if room == Room.OUTSIDE:
		clock += "    M  Map"
	overlay.draw_string(ThemeDB.fallback_font, Vector2(660, 64), clock, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, GOLD)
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
	var local := _local_action()
	if not local.is_empty():
		home_action = local
	if driving:
		objective = "Van needs repairs" if mileage >= 4800 else "Delivery van"
	if room != Room.OUTSIDE:
		objective = "Home  /  Cottage" if room == Room.HOME else "Maeve's café"
		home_action = _room_action()
		detail = "Walk to the red mat to leave"
		if room == Room.CAFE and not cafe_open:
			detail = "Walk up to the counter"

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
	overlay.draw_rect(Rect2(0, 90, 960, 376), Color(0.04, 0.08, 0.10, 0.24))
	overlay.draw_rect(Rect2(28, 393, 904, 123), Color("#1c3038"))
	overlay.draw_rect(Rect2(28, 393, 904, 123), GOLD, false, 2)
	overlay.draw_string(font, Vector2(49, 422), title, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, GOLD)
	overlay.draw_string(font, Vector2(49, 457), line, HORIZONTAL_ALIGNMENT_LEFT, -1, 23, IVORY)
	var control := "A" if input_hint.begins_with("Stick") else "E / Space"
	var action := " to continue"
	overlay.draw_string(font, Vector2(49, 490), control + action, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, IVORY)
