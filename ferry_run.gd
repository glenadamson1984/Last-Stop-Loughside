extends Node2D

enum Stage { INTRO, WALK_TO_PIER, READY_TO_BOARD, SAILING, WALK_TO_CAFE, CAFE_CUTSCENE, EXPLORE, BEACON_SCENE, SHOP_SCENE, SHOP_MENU }
enum Crop { EMPTY, NEEDS_WATER, SPROUTING, NEEDS_SECOND_WATER, RIPENING, RIPE }
enum Screen { TITLE, SLOTS, PLAY, PAUSE, CHARACTER }

const Lost = preload("res://lost_island.gd")
var lost := Lost.new()
var season_prompt := false
var sleep_prompt := false
const Post = preload("res://friday_post.gd")
var post := Post.new()
const VillageLife = preload("res://village_life.gd")
const Chapter = preload("res://fourth_stop.gd")
const TitleCard = preload("res://title_card.gd")
const PORTRAITS := preload("res://art/portraits.png")
const RoundBook = preload("res://bread_round.gd")
const PICNIC := preload("res://art/tea.png")
var orders := RoundBook.new()
var linen := preload("res://linen_round.gd").new()
var library := preload("res://travelling_library.gd").new()
var ewe_step := 0
var seals := preload("res://seal_watch.gd").new()
const LoughLife := preload("res://lough_life.gd")
const WHEELHOUSE := preload("res://art/wheelhouse.png")
const MEMORY := preload("res://art/crossword.png")
const REPAIR := preload("res://art/chimney.png")
var chapter := Chapter.new()
var journal_open := false
const Soundscape = preload("res://soundscape.gd")
var sound := Soundscape.new()
const Kit = preload("res://field_kit.gd")
const Woodland = preload("res://woodland.gd")
var woods := Woodland.new()
var equipped := int(Kit.Tool.NONE)
var bag_open := false
var cupboard := preload("res://cupboard.gd").new()
var sunday := preload("res://sunday_table.gd").new()
var kitchen := preload("res://kitchen.gd").new()
var storage_seen := false
var jam := 0
var fish := 0
var catches := preload("res://catch_book.gd").new()
var cast_time := -1.0
var bite_at := 0.0
var reel_hits := 0
var reel_pause := 0.0
var stopped_at := 0.0
const GREEN_EDGE := 0.36
const SWEEP := 1.6
var pick_at := Vector2.ZERO
var pick_time := 0.0
var swing_time := 0.0

const SaveSlots = preload("res://save_slots.gd")

const DEFAULT_NAME := "Glen"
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
const FERRY_ART := preload("res://art/ferry.png")
const OVEN_ART := Rect2(574, 614, 275, 336)
const PIER_ART := Rect2(884, 646, 644, 305)
enum Room { OUTSIDE, HOME, CAFE, PUB, VET, GP, SCHOOL }
const Civic = preload("res://civic.gd")
const Bell = preload("res://silent_bell.gd")
var pub_day := -1
var fog := preload("res://fog_line.gd").new()
var letters := preload("res://seed_letters.gd").new()
var penny := preload("res://penny_ferry.gd").new()
var tape := preload("res://leahs_tape.gd").new()
var festival := preload("res://festivals.gd").new()
var petition := preload("res://ferry_petition.gd").new()
var bell_case := 0
var bell_leads := 0
var bell_echo := false
var statement := Bell.new()
const Repairs = preload("res://repairs.gd")
var works := Repairs.new()
const Town = preload("res://eastshore.gd")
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
const ISLANDS := [WEST_LAND, EAST_LAND, BEACON_ISLAND, Chapter.ISLAND]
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
const COTTAGE := Rect2(-552, 194, 87, 48)
const COTTAGE_DOOR := Vector2(-510, 252)
const SHOP := Rect2(151, 143, 90, 54)
const SHOP_DOOR := Vector2(190, 207)
const OVEN := Vector2(-453, 231)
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
	"Your grandad left a wee envelope for you. Made me promise I'd wait till you'd done the crossing. Here, I'll slip it into your bag."
]

const Family = preload("res://cottage_family.gd")
const INTRO_LINES := [
	"Eighteen years later, the light in the kitchen window is out. Since Grandad died, the ferry hasn't made a single crossing.",
	"You came home to sell his boat. Then you found Maeve's note in the wheelhouse.",
	"%s, there's flour down at West Pier. I'm out entirely. Any chance of one last run over to the café?",
	"%s, we’re all tired from travelling. The children and I are going to find your grandad’s cottage. We’ll wait for you at the gate.",
	"Can I take Cookie’s lead, Mum? She’s after finding the cottage before any of us.",
	"Joshua, that’s a springer spaniel. If you hold on tight enough, she’ll take you the whole way there!"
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
var deletion := preload("res://slot_delete.gd").new()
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
var fields := preload("res://west_fields.gd").new()
var crop: int:
	get: return fields.crops[0]
	set(value): fields.crops[0]=value
var growth_time: float:
	get: return fields.remaining[0]
	set(value): fields.remaining[0]=value
var shop_selection := 0
var trade_count := 1
var deferred_loaves := 0
const LOT_ROWS := [0,1,2,3,4,5,6,9]
const SPARES := ["seeds","wheat","flour_bags","yeast"]
const SPARE_NAMES := ["seed","wheat","flour","yeast"]
var spare_item := 0
var met_niall := false
var notice := ""
var notice_time := 0.0
var wood := 0
var wood_remaining := 4
var burn_time := 0.0
const SEASONS := ["Spring", "Summer", "Autumn", "Winter"]
const SCENERY = preload("res://seasons.gdshader")
var season_material := ShaderMaterial.new()
var health := 100.0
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
var wake: Array[Vector4] = []
var wake_distance := 0.0
var walk_direction := Vector2.DOWN
var walk_phase := 0.0
var time := 0.0
var waves: Array[Vector2] = []
var groves: Array[Vector2] = []
var map_open := false
var pin := 0
var chart_row := 0
var map_version := 2
var room := Room.OUTSIDE
var inside := EXIT
const BEDTIME := 22 * 60
const WAKE_TIME := 7 * 60
const SLEEP_ACTION := "Sleep until 07:00"
var minutes := 480.0
var tired := false
var wake_fade := 0.0
var berries := 0
var picked := {}
var bushes: Array[Vector2] = []
var bike_owned := false
var riding := false
var pedal_distance := 0.0
var van_owned := false
var driving := false
const SHOWROOM := Vector2(2215,-84)
var van := SHOWROOM
var van_facing := Vector2.RIGHT
var mileage := 0.0
var coast_trip = preload("res://north_coast.gd").new()
const Calendar = preload("res://island_calendar.gd")
const PauseBoard = preload("res://pause_board.gd")
var name_pad = preload("res://name_pad.gd").new()
var memory = preload("res://crossing.gd").new()
var legacy = preload("res://inheritance.gd").new()
var bakery = preload("res://bakery.gd").new()
var book = preload("res://island_book.gd").new()
var mournes = preload("res://mournes.gd").new()
var tracked := ""
var chart = preload("res://chart_detail.gd").new()
var zoom_level := 0
var preview_quest := false
var pin_site := ""
var conversation := ""
var speaker := ""
var smooth_target := Vector2.ZERO
var ground: Texture2D
var input_hint := "WASD  •  E / Space to interact"
var active_pad := -1
var interruption := ""
var quit_row := -1
var quit_warning := ""
var away := false


func _ready() -> void:
	get_tree().auto_accept_quit = false
	Input.joy_connection_changed.connect(_controller_changed)
	get_window().focus_exited.connect(_focus_lost)
	get_window().focus_entered.connect(_focus_returned)
	season_material.shader = SCENERY
	add_child(sound)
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
	# Keep the original bush indices for saved harvest times.
	for road: Rect2 in ROADS.slice(0,ROADS.size()-Town.EXTENSIONS.size()-Civic.ROADS.size()):
		if maxf(road.size.x, road.size.y) < 260:
			continue
		for i in range(6):
			var spot := road.position + Vector2(road.size.x * rng.randf(), road.size.y + 20)
			if road.size.y > road.size.x:
				spot = road.position + Vector2(road.size.x + 20, road.size.y * rng.randf())
			if _can_walk(spot,true) and not Rect2(0, 65, 300, 414).has_point(spot) and spot.distance_to(CAFE_DOOR) > 70:
				if Rect2(1640,520,1030,347).has_point(spot):
					spot = Vector2(2420+int(spot.x)%140,875+int(spot.y)%35)
				bushes.append(spot)
	bushes.append(Vector2(13, 326))
	# Keep extra woods independent of the original berry and grove seeds.
	var forest := RandomNumberGenerator.new()
	forest.seed = 199209
	for i in 1050:
		var point := Vector2(forest.randi_range(-1030,-315),forest.randi_range(-295,850))
		if _inland(point,WEST_LAND,-45) and not _reserved(point):
			groves.append(point)
	for point in Town.BERRIES:
		bushes.append(point)
	groves.sort_custom(func(a: Vector2, b: Vector2): return a.y < b.y)
	woods.index_trees(groves)
	_register_axis("pan_left", JOY_AXIS_RIGHT_X, -1.0)
	_register_axis("pan_right", JOY_AXIS_RIGHT_X, 1.0)
	_register_axis("pan_up", JOY_AXIS_RIGHT_Y, -1.0)
	_register_axis("pan_down", JOY_AXIS_RIGHT_Y, 1.0)
	_register_action("controls_help",[KEY_F1],[JOY_BUTTON_Y])
	_register_action("chart_focus",[KEY_F],[JOY_BUTTON_Y])
	_register_action("prev_tab",[KEY_Q],[JOY_BUTTON_LEFT_SHOULDER])
	_register_action("next_tab",[KEY_R],[JOY_BUTTON_RIGHT_SHOULDER])
	_register_action("zoom_in",[KEY_EQUAL, KEY_KP_ADD],[JOY_BUTTON_RIGHT_SHOULDER])
	_register_action("zoom_out",[KEY_MINUS, KEY_KP_SUBTRACT],[JOY_BUTTON_LEFT_SHOULDER])
	_register_action("bicycle", [KEY_R], [JOY_BUTTON_RIGHT_SHOULDER])
	_register_action("wait_season", [KEY_T], [JOY_BUTTON_Y])
	_register_action("bag", [KEY_B, KEY_I], [JOY_BUTTON_B])
	_register_action("tool_can", [KEY_UP], [JOY_BUTTON_DPAD_UP])
	_register_action("tool_axe", [KEY_DOWN], [JOY_BUTTON_DPAD_DOWN])
	_register_action("tool_rod", [KEY_LEFT], [JOY_BUTTON_DPAD_LEFT])
	_register_action("tool_barrow", [KEY_RIGHT], [JOY_BUTTON_DPAD_RIGHT])
	_register_action("walk_left", [KEY_A], [])
	_register_action("walk_right", [KEY_D], [])
	_register_action("walk_up", [KEY_W], [])
	_register_action("walk_down", [KEY_S], [])
	_register_axis("walk_left", JOY_AXIS_LEFT_X, -1.0)
	_register_axis("walk_right", JOY_AXIS_LEFT_X, 1.0)
	_register_axis("walk_up", JOY_AXIS_LEFT_Y, -1.0)
	_register_axis("walk_down", JOY_AXIS_LEFT_Y, 1.0)
	_register_action("skip_scene", [KEY_X], [JOY_BUTTON_Y])
	_register_action("delete_save", [KEY_DELETE], [JOY_BUTTON_X])
	_register_action("journal", [KEY_J], [JOY_BUTTON_X])
	_register_action("chart", [KEY_M], [JOY_BUTTON_BACK])
	_register_action("move_left", [KEY_A, KEY_LEFT], [JOY_BUTTON_DPAD_LEFT])
	_register_action("move_right", [KEY_D, KEY_RIGHT], [JOY_BUTTON_DPAD_RIGHT])
	_register_action("move_up", [KEY_W, KEY_UP], [JOY_BUTTON_DPAD_UP])
	_register_action("move_down", [KEY_S, KEY_DOWN], [JOY_BUTTON_DPAD_DOWN])
	_register_axis("move_left", JOY_AXIS_LEFT_X, -1.0)
	_register_axis("move_right", JOY_AXIS_LEFT_X, 1.0)
	_register_axis("move_up", JOY_AXIS_LEFT_Y, -1.0)
	_register_axis("move_down", JOY_AXIS_LEFT_Y, 1.0)
	_register_action("chat", [KEY_C], [JOY_BUTTON_Y])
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
	new_game_state = _game_state().duplicate(true)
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
	if not InputMap.has_action(action):
		InputMap.add_action(action,0.24)
	var event := InputEventJoypadMotion.new()
	event.axis = axis
	event.axis_value = value
	InputMap.action_add_event(action, event)


func _pause_tab(index: int) -> void:
	if book.page=="Controls" or (book.page=="Bakery" and bakery.confirm):
		return
	book.cancel_preview(self)
	menu_row = 0
	menu_message = ""
	if index==4:
		bakery.reset_menu()
	book.open_page(self,"" if index==0 else PauseBoard.TABS[index])
	_redraw()


func _interrupt_play(reason: String) -> void:
	if screen!=Screen.PLAY or not interruption.is_empty():
		return
	interruption=reason
	sound.hold(true)
	overlay.queue_redraw()


func _controller_changed(device: int, connected: bool) -> void:
	if not connected and device==active_pad:
		active_pad=-1
		_interrupt_play("Controller disconnected")


func _focus_lost() -> void:
	away=true
	_interrupt_play("You switched away from the game.")


func _focus_returned() -> void:
	away=false


func _input(event: InputEvent) -> void:
	if event is InputEventJoypadButton or (event is InputEventJoypadMotion and absf(event.axis_value)>0.24):
		active_pad=event.device
		input_hint = "Stick  •  A to interact"
	elif event is InputEventKey and event.pressed:
		active_pad=-1
		input_hint = "WASD  •  E / Space to interact"
	if quit_row>=0:
		if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
			for row in 3:
				if PauseBoard.quit_rect(row).has_point(event.position):
					quit_row=row
					_choose_quit()
					break
		return
	if not interruption.is_empty():
		return
	if screen==Screen.SLOTS and event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		deletion.click(self,event.position)
		_redraw()
		return
	if _replaying():
		return
	if screen==Screen.PAUSE and event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		for i in PauseBoard.TABS.size():
			if PauseBoard.tab_rect(i).has_point(event.position) and i!=PauseBoard.active(self):
				_pause_tab(i)
				return
		if book.page=="Calendar":
			Calendar.click(self,event.position)
			return
	if bag_open and not catches.opened and event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		legacy.clicked = legacy.POCKET.has_point(event.position) or (legacy.showing_key and legacy.KEY_PANEL.has_point(event.position))
	if event is InputEventMouseMotion and (map_open or book.page=="Map") and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
		chart.pan(self,-event.relative)
		_redraw()
	if event is InputEventMouseButton and event.pressed and (map_open or book.page == "Map"):
		if event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			chart.zoom(self,1 if event.button_index == MOUSE_BUTTON_WHEEL_UP else -1)
			_redraw()


func _physics_process(delta: float) -> void:
	if quit_row>=0:
		if away:
			return
		if Input.is_action_just_pressed("pause_game") or Input.is_action_just_pressed("bag"):
			quit_row=0
			_choose_quit()
		elif Input.is_action_just_pressed("interact"):
			_choose_quit()
		else:
			var step := int(Input.is_action_just_pressed("move_down"))-int(Input.is_action_just_pressed("move_up"))
			if step:
				quit_row=clampi(quit_row+step,0,2)
				quit_warning=""
				overlay.queue_redraw()
		return
	# Preserve whatever was open, including timed fishing and the shop.
	# Consume the resume press here so it cannot confirm a purchase or reel.
	if not interruption.is_empty():
		if not away and (Input.is_action_just_pressed("interact") or Input.is_action_just_pressed("pause_game")):
			interruption=""
			sound.hold(false)
			_redraw()
		return
	sound.sample_wait -= delta
	if sound.sample_wait <= 0.0:
		sound.sample_wait = 0.12
		sound.shore_gain = _water_level()
	var storm := screen in [Screen.PLAY,Screen.PAUSE] and chapter.scene == "storm"
	var quiet := screen == Screen.PAUSE or (screen == Screen.PLAY and (_dialogue_open() or journal_open or cupboard.opened))
	var in_game := screen == Screen.PLAY or screen == Screen.PAUSE
	sound.update(delta, sound.shore_gain, storm, room != Room.OUTSIDE, quiet,
		_night() if in_game else 0.0, in_game and room == Room.HOME and burn_time > 0,
		in_game and _shower(), in_game and room==Room.PUB and pub_day==_day(),
		chapter.beat if in_game and chapter.scene=="tape_play" else -1)
	if screen==Screen.PLAY and cupboard.opened:
		cupboard.handle(self)
		return
	if screen==Screen.PLAY and statement.opened:
		statement.handle(self)
		return
	if screen==Screen.PLAY and works.opened:
		works.handle(self)
		return
	if screen==Screen.PLAY and stage==Stage.SHOP_MENU and Input.is_action_just_pressed("bag"):
		stage = return_stage
		_redraw()
		return
	if screen==Screen.PLAY and journal_open and Input.is_action_just_pressed("bag"):
		journal_open = false
		_redraw()
		return
	if screen == Screen.PLAY and legacy.reading:
		if Input.is_action_just_pressed("interact") or Input.is_action_just_pressed("pause_game") or Input.is_action_just_pressed("bag"):
			legacy.reading = false
			_redraw()
		return
	if screen == Screen.PAUSE:
		if _replaying():
			_play_memory(delta)
			return
		if book.page=="Controls":
			if Input.is_action_just_pressed("bag") or Input.is_action_just_pressed("pause_game") or Input.is_action_just_pressed("controls_help"):
				book.page = ""
			_redraw()
			return
		if Input.is_action_just_pressed("prev_tab") or Input.is_action_just_pressed("next_tab"):
			var step := 1 if Input.is_action_just_pressed("next_tab") else -1
			_pause_tab(wrapi(PauseBoard.active(self)+step,0,PauseBoard.TABS.size()))
			return
		if book.page=="" and Input.is_action_just_pressed("controls_help"):
			book.page = "Controls"
			_redraw()
			return
		if book.page == "Bakery":
			bakery.handle(self)
			return
		if book.page != "":
			book.handle(self)
			return
		if Input.is_action_just_pressed("bag"):
			_toggle_pause()
			_redraw()
			return
		if Input.is_action_just_pressed("chart") or Input.is_action_just_pressed("journal"):
			book.open_page(self,"Map" if Input.is_action_just_pressed("chart") else "Quests")
			_redraw()
			return
	if screen == Screen.PLAY and not _dialogue_open() and not map_open:
		if not journal_open:
			if bag_open and legacy.showing_key:
				legacy.drop = maxf(0,legacy.drop-delta)
				if legacy.clicked or Input.is_action_just_pressed("interact") or Input.is_action_just_pressed("bag") or Input.is_action_just_pressed("pause_game"):
					legacy.open(self)
				_redraw()
				return
			if bag_open and (catches.opened or Input.is_action_just_pressed("journal")):
				if Input.is_action_just_pressed("journal") or Input.is_action_just_pressed("bag") or Input.is_action_just_pressed("pause_game"):
					catches.opened=not catches.opened
					legacy.clicked=false
					_redraw()
				return
			if not bag_open and _season_input():
				return
			if Input.is_action_just_pressed("bag") or (bag_open and Input.is_action_just_pressed("pause_game")):
				legacy.clicked = false
				bag_open = not bag_open
				_redraw()
				return
			if bag_open:
				if legacy.clicked or Input.is_action_just_pressed("interact"):
					legacy.open(self)
				else:
					_tool_input()
				_redraw()
				return
		if Input.is_action_just_pressed("journal") or (journal_open and Input.is_action_just_pressed("pause_game")):
			journal_open = not journal_open
			_redraw()
			return
		if journal_open:
			return
	if screen == Screen.PLAY and room == Room.OUTSIDE and not _dialogue_open():
		if Input.is_action_just_pressed("chart") or (map_open and (Input.is_action_just_pressed("pause_game") or Input.is_action_just_pressed("bag"))):
			map_open = not map_open
			zoom_level = 0
			chart.offset = Vector2.ZERO
			preview_quest = false
			chart_row = pin
			_redraw()
			return
		if map_open:
			_chart_input()
			return
	if screen == Screen.TITLE:
		time += delta
		if Input.is_action_just_pressed("interact"):
			screen = Screen.SLOTS
			menu_row = 0
			menu_message = ""
		_redraw()
		return
	if screen==Screen.SLOTS and deletion.handle(self):
		_redraw()
		return
	if screen == Screen.SLOTS and (Input.is_action_just_pressed("pause_game") or Input.is_action_just_pressed("bag")):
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
		var row_count := SaveSlots.SLOT_COUNT if screen == Screen.SLOTS else PauseBoard.ROWS.size()
		if Input.is_action_just_pressed("move_up"):
			menu_row = wrapi(menu_row - 1, 0, row_count)
			menu_message = ""
		elif Input.is_action_just_pressed("move_down"):
			menu_row = wrapi(menu_row + 1, 0, row_count)
			menu_message = ""
		if screen == Screen.PAUSE and menu_row in [3,4]:
			if Input.is_action_just_pressed("move_left"):
				_change_volume(-1)
			elif Input.is_action_just_pressed("move_right"):
				_change_volume(1)
		if Input.is_action_just_pressed("interact"):
			_confirm_menu()
		_redraw()
		return
	time += delta
	if stage==Stage.INTRO:
		memory.elapsed += delta
		memory.shot += delta
	if stage == Stage.INTRO and Input.is_action_just_pressed("skip_scene"):
		stage = Stage.WALK_TO_PIER
		dialogue_line = 0
		_redraw()
		return
	if chapter.playing():
		if chapter.scene=="tape_play" and chapter.beat==0 and chapter.elapsed<0.44 and chapter.elapsed+delta>=0.44:
			sound.play("bell",0.45,1.42)
		if chapter.scene in festival.ENCORE:
			festival.ring(self,delta)
		chapter.elapsed += delta
		if Input.is_action_just_pressed("skip_scene"):
			_advance_scene(true)
		elif chapter.scene=="missing_bar" and chapter.beat==1:
			linen.key(self)
		elif chapter.scene=="seed_club" and chapter.beat==1 and (Input.is_action_just_pressed("move_left") or Input.is_action_just_pressed("move_right")):
			fields.guess=wrapi(fields.guess+(-1 if Input.is_action_just_pressed("move_left") else 1),0,6)
			sound.play("bell",0.28,0.8+0.1*fields.guess)
		elif chapter.scene=="mill_burn" and chapter.beat==1:
			fields.turn(self)
		elif chapter.scene=="garden_film" and chapter.beat==1 and (Input.is_action_just_pressed("move_left") or Input.is_action_just_pressed("move_right")):
			festival.backwards=not festival.backwards
			sound.play("till",0.4)
		elif chapter.scene=="birthday_card" and chapter.beat==1 and (Input.is_action_just_pressed("move_left") or Input.is_action_just_pressed("move_right")):
			book.party.choice=1-book.party.choice
			sound.play("bell",0.25,1.35)
		elif chapter.scene=="library_card" and chapter.beat==1:
			library.stamp(self)
		elif chapter.scene=="three_home" and chapter.beat==1:
			coast_trip.window.steer(self,delta)
		elif chapter.scene=="extension" and chapter.beat==1:
			coast_trip.dial(self)
		elif chapter.scene=="white_star" and chapter.beat==0:
			seals.input(self)
		elif chapter.scene=="wind_globe" and chapter.beat<2:
			festival.steer_globe(self,delta)
		elif chapter.scene=="farls" and chapter.beat==1:
			bakery.griddle.flip(self)
		elif chapter.scene=="fold_dough" and chapter.beat in [1,2,3]:
			bakery.fold(self)
		elif chapter.scene=="mug_song" and chapter.beat in [1,2,3,4,5]:
			Family.play_mug(self)
		elif chapter.scene=="eleven_yards" and chapter.beat==2 and (Input.is_action_just_pressed("move_left") or Input.is_action_just_pressed("move_right")):
			mournes.asked_lace=not mournes.asked_lace
			sound.play("bell",0.35,1.2)
		elif chapter.scene=="shop_sign" and chapter.beat==1 and (Input.is_action_just_pressed("move_left") or Input.is_action_just_pressed("move_right")):
			bakery.choice=3-bakery.choice
			sound.play("bell",0.35,1.2)
		elif chapter.scene=="stowaway" and chapter.beat==1 and (Input.is_action_just_pressed("move_left") or Input.is_action_just_pressed("move_right")):
			linen.choice=1-linen.choice
			sound.play("bell",0.4,1.4)
		elif chapter.scene=="two_rings" and chapter.beat==1 and (Input.is_action_just_pressed("move_left") or Input.is_action_just_pressed("move_right")):
			orders.swatch=3-orders.swatch
			sound.play("bell",0.45,1.25)
		elif chapter.scene=="two_lights" and chapter.beat==1 and (Input.is_action_just_pressed("move_left") or Input.is_action_just_pressed("move_right")):
			works.paper=3-works.paper
			sound.play("bell",0.35,1.2)
		elif chapter.scene=="bread_stamp" and chapter.beat==1 and (Input.is_action_just_pressed("move_left") or Input.is_action_just_pressed("move_right")):
			bakery.design=3-bakery.design
			sound.play("bell",0.35,1.2)
		elif Input.is_action_just_pressed("interact"):
			_advance_scene()
		_update_camera(delta)
		_redraw()
		return
	if not _dialogue_open():
		if linen.chime_time>=0:
			linen.tick(self,delta)
		var previous_minute := minutes
		minutes += delta * 2.0
		Bell.chime(self,previous_minute)
		_expire_pub_order()
		bakery.tick(self)
		kitchen.tick(self)
		wake_fade = maxf(0.0, wake_fade - delta)
		burn_time = maxf(0.0, burn_time - delta)
		_warmth(delta)
		if not tired and fposmod(minutes, 1440.0) >= BEDTIME:
			tired = true
			_show_notice("Getting tired. Sleep in the bed at your cottage.")
			notice_time = 6.0
		_grow_wheat(delta)
		woods.tick(delta, minutes, player, van)
		if pin > 0 and stage == Stage.EXPLORE and room == Room.OUTSIDE and player.distance_to(_destinations()[pin][1]) < 22:
			pin = 0
			_show_notice("Arrived   •   Following story")
		pick_time = maxf(0, pick_time - delta)
		swing_time = maxf(0, swing_time - delta)
		_tool_input()
		if Input.is_action_just_pressed("bicycle"):
			_toggle_bike()
	notice_time = maxf(0.0, notice_time - delta)
	if stage == Stage.SHOP_MENU:
		var first := -1 if chapter.step==Chapter.Step.REOPENED else 0
		if shop_selection == -1:
			var fewer := int(Input.is_action_just_pressed("move_left"))-int(Input.is_action_just_pressed("move_right"))
			if fewer:
				var missing := orders.shopping(self)
				deferred_loaves=clampi(deferred_loaves+fewer,0,maxi(0,maxi(missing.x,missing.y)-1))
				notice_time=0.0
		if shop_selection in LOT_ROWS:
			var change:=int(Input.is_action_just_pressed("move_right"))-int(Input.is_action_just_pressed("move_left"))
			if change:
				trade_count=clampi(trade_count+change,1,Kit.CAPACITY)
				notice_time=0.0
		if shop_selection == 7:
			if Input.is_action_just_pressed("move_left"):
				spare_item = wrapi(spare_item-1,0,SPARES.size())
				notice_time = 0
			elif Input.is_action_just_pressed("move_right"):
				spare_item = wrapi(spare_item+1,0,SPARES.size())
				notice_time = 0
		if Input.is_action_just_pressed("move_up"):
			deferred_loaves=0
			trade_count=1
			notice_time=0.0
			shop_selection = wrapi(shop_selection - 1, first, 11)
		if Input.is_action_just_pressed("move_down"):
			deferred_loaves=0
			trade_count=1
			notice_time=0.0
			shop_selection = wrapi(shop_selection + 1, first, 11)
	var direction := Input.get_vector("walk_left", "walk_right", "walk_up", "walk_down")
	_advance_fishing(delta, direction)
	if stage == Stage.SAILING and not _dialogue_open():
		_sail(direction, delta)
	elif not _dialogue_open():
		_walk(direction, delta)
	if Input.is_action_just_pressed("chat") and not _dialogue_open() and seals.offer(self):
		seals.depart(self)
		return
	if Input.is_action_just_pressed("chat") and not _dialogue_open() and festival.Winter.nearby(self):
		festival.toy_x=0.0
		_start_scene("wind_globe")
		return
	if Input.is_action_just_pressed("chat") and not _dialogue_open() and Family.by_picture(self):
		chapter.start("seventh_passenger")
		return
	if Input.is_action_just_pressed("chat") and not _dialogue_open() and fog.offer(self):
		tracked=fog.TITLE
		_show_notice("Harbour fund   •   Light three buoys for 15 coins")
		return
	var target := _chat_target() if Input.is_action_just_pressed("chat") else -1
	if speaker==mournes.VIEWFINDER and conversation!="" and mournes.frame==1 and (Input.is_action_just_pressed("move_left") or Input.is_action_just_pressed("move_right")):
		mournes.zoomed=not mournes.zoomed
		sound.play("chop",0.15,1.8)
	elif book.chatting!="" and conversation!="" and Input.is_action_just_pressed("journal"):
		book.give(self)
	elif target>=0:
		_chat(target)
	elif Input.is_action_just_pressed("interact"):
		_interact()
	_update_camera(delta)
	_redraw()


func _redraw() -> void:
	var season := _season() if room == Room.OUTSIDE else 0
	if room == Room.OUTSIDE:
		season_material.set_shader_parameter("season",season)
		season_material.set_shader_parameter("tide",time)
		material = season_material
	else:
		material = null
	queue_redraw()
	overlay.queue_redraw()


func _update_camera(delta: float, snap: bool = false) -> void:
	if room != Room.OUTSIDE:
		camera.zoom=Vector2.ONE*2.88
		var x := clampf(inside.x,167,313)
		camera.position=Vector2(x if snap else lerpf(camera.position.x,x,1.0-exp(-12*delta)),94)
		return
	camera.zoom=Vector2.ONE*CAMERA_ZOOM
	var subject := ferry if stage == Stage.SAILING else player
	var half_width := VIEW_SIZE.x / (2.0 * CAMERA_ZOOM)
	var look_ahead := 0.0 if stage == Stage.SAILING else 30.0
	if stage != Stage.SAILING:
		var focus := minf(subject.distance_to(BEACON_DOOR), subject.distance_to(CAFE_DOOR))
		look_ahead += 37.0 * (1.0 - smoothstep(28.0, 145.0, focus))
		for door: Vector2 in Town.DOORS+Civic.DOORS:
			look_ahead += 42.0*(1.0-smoothstep(45,166,subject.distance_to(door)))
		var landmark := minf(subject.distance_to(coast_trip.DISTILLERY),subject.distance_to(coast_trip.STEPS))
		landmark = minf(landmark,subject.distance_to(mournes.TENT))
		look_ahead += 55.0 * (1.0-smoothstep(24,153,landmark))
	var target := Vector2(
		clampf(subject.x, WORLD.position.x + half_width, WORLD.end.x - half_width),
		clampf(subject.y - look_ahead, WORLD.position.y + 180.0 / CAMERA_ZOOM, WORLD.end.y - 196.0 / CAMERA_ZOOM)
	)
	if chapter.playing():
		var cue: String = chapter.current()[2]
		var focus_points := {"rope": EAST_BERTH, "hand": EAST_BERTH, "ruin": CAFE_DOOR + Vector2(0,-90),
			"beam": LIGHTHOUSE.get_center(), "distant": BEACON_BOARDING, "shelter": Chapter.BELL,
			"rosie": Chapter.ROSIE, "mail": Chapter.POSTBOX, "flue": Chapter.BOATHOUSE.get_center(),
			"company": Chapter.BELL, "tools": GARAGE, "letter": Chapter.UNA}
		if focus_points.has(cue):
			target = focus_points[cue] - Vector2(0, 24)
	smooth_target = target if snap else smooth_target.lerp(target, 1.0 - exp(-10.0 * delta))
	camera.position = (smooth_target * CAMERA_ZOOM).round() / CAMERA_ZOOM


func _toggle_pause() -> void:
	screen = Screen.PAUSE if screen == Screen.PLAY else Screen.PLAY
	menu_row = 0
	menu_message = ""


func _game_state() -> Dictionary:
	return {
		"bell_echo":bell_echo,
		"northern_shore":coast_trip.save(), "inheritance_step":int(legacy.step), "bakery_state":bakery.save(), "pin_site":_destinations()[pin][0] if pin>0 else "", "friendships":book.save(), "ridge":mournes.save(), "tracked":tracked, "pin": pin, "room": room, "inside": inside, "minutes": minutes, "tired": tired, "picked": picked,
		"bike_owned": bike_owned, "riding": riding,
		"berries": berries, "van_owned": van_owned, "driving": driving,
		"linen":linen.save(),
		"library":library.save(),
		"ewe_step":ewe_step,
		"seals":seals.save(),
		"van": van, "van_facing":van_facing, "mileage": mileage, "conversation": conversation, "speaker": speaker,
		"chapter": chapter.serialise(), "orders": orders.serialise(), "lost_step": int(lost.step), "post": post.serialise(), "chops": woods.hits.duplicate(), "felled": woods.felled,
		"sunday":sunday.save(), "kitchen":kitchen.save(), "jam":jam, "storage_seen":storage_seen, "catches":catches.save(), "fish": fish, "equipped": equipped, "cast_time": cast_time, "bite_at": bite_at, "reel_hits": reel_hits,
		"cupboard":cupboard.stock.duplicate(), "lamps":fog.lit,"seed_letters":letters.save(),"penny_step":penny.step, "tape_step":tape.step, "festival":festival.save(), "petition":petition.save(), "works":works.save(), "pub_day":pub_day, "bell_leads":bell_leads, "bell_case":bell_case, "map_version": map_version, "stage": stage, "player": player, "ferry": ferry, "velocity": velocity,
		"heading": heading, "walk_direction": walk_direction, "docked_berth": docked_berth,
		"cafe_open": cafe_open, "beacon_lit": beacon_lit, "dialogue_line": dialogue_line,
		"return_stage": return_stage, "shop_selection": shop_selection, "spare_item": spare_item, "met_niall": met_niall,
		"coins": coins, "flour_bags": flour_bags, "yeast": yeast, "seeds": seeds,
		"fields":fields.save(), "wheat": wheat, "loaves": loaves, "crop": crop, "growth_time": growth_time,
		"health": health, "wood": wood, "wood_remaining": wood_remaining, "burn_time": burn_time,
		"player_name": player_name, "character_style": character_style, "hair_color": hair_color,
		"top_color": top_color, "trouser_color": trouser_color, "footwear": footwear
	}


func _apply_game_state(state: Dictionary) -> void:
	trade_count=1
	deferred_loaves=0
	for key in new_game_state:
		if key=="seals":
			seals.restore(state[key])
		elif key=="library":
			library.restore(state[key])
		elif key=="linen":
			linen.restore(state[key])
		elif key=="cupboard":
			cupboard.restore(state[key])
		elif key=="fields":
			fields.restore(state[key])
		elif key=="sunday":
			sunday.restore(state[key])
		elif key=="kitchen":
			kitchen.restore(state[key])
		elif key=="catches":
			catches.restore(state[key])
		elif key=="lamps":
			fog.lit=clampi(state[key],0,3)
		elif key=="seed_letters":
			letters.restore(state[key])
		elif key=="penny_step":
			penny.step=clampi(state[key],0,4)
		elif key=="tape_step":
			tape.step=clampi(state[key],0,5)
		elif key=="festival":
			festival.restore(state[key])
		elif key=="petition":
			petition.restore(state[key])
		elif key=="works":
			works.restore(state[key])
		elif key == "northern_shore":
			coast_trip.restore(state[key])
		elif key == "inheritance_step":
			legacy.restore(state[key])
		elif key == "bakery_state":
			bakery.restore(state[key])
		elif key == "friendships":
			book.restore(state[key])
		elif key == "ridge":
			mournes.restore(state[key])
		elif key == "lost_step":
			lost.step = clampi(state[key],0,Lost.Step.HOME)
		elif key == "chops":
			woods.hits = state[key].duplicate()
		elif key == "post":
			post.restore(state[key])
		elif key == "orders":
			orders.restore(state[key])
		elif key == "felled":
			woods.restore(state[key])
		elif key == "chapter":
			chapter.restore(state[key])
		else:
			set(key, state[key])
	reel_pause = 0.0
	reel_hits = clampi(reel_hits,0,2) if cast_time>=bite_at else 0
	memory.elapsed = 0.0
	memory.shot = 0.0
	memory.replay_line = -1
	sleep_prompt = false
	wake_fade = 0.0
	# Old saves have no fatigue flag. A player awake at night still needs sleep.
	var clock_minutes := fposmod(minutes, 1440.0)
	tired = tired or clock_minutes >= BEDTIME or clock_minutes < WAKE_TIME
	season_prompt = false
	# Previous saves could already enter the cottage after the crossing.
	if cafe_open and legacy.step == legacy.Step.LOCKED:
		legacy.restore(legacy.Step.HOME)
	orders.school = lost.step == Lost.Step.HOME
	pin = clampi(pin,0,_destinations().size()-1)
	if pin_site != "":
		var available := _destinations()
		for n in available.size():
			if available[n][0] == pin_site:
				pin = n
				break
	wake.clear()
	bag_open = false
	pick_time = 0
	swing_time = 0
	equipped = clampi(equipped, 0, Kit.Tool.NONE)
	picked = picked.duplicate()
	journal_open = false
	map_open = false
	if stage == Stage.SAILING and (_inland(ferry, Chapter.ISLAND, 19) or Chapter.PIER.grow(15).has_point(ferry)):
		ferry = Vector2(829, 690)
		velocity = Vector2.ZERO
	bell_case=clampi(bell_case,0,5)
	statement.opened=false
	_expire_pub_order()
	if map_version == 1:
		_migrate_location()
	if not van_owned:
		van=SHOWROOM
	if room == Room.OUTSIDE and stage != Stage.SAILING and (Family.blocked(player) or works.water(player) or Civic.blocked(player) or Town.blocked(player) or COTTAGE.grow(5).has_point(player) or woods.nearby(player,true,driving).is_finite()):
		player = _nearest_open(player)
		if driving:
			van = player
	if van_owned and not driving and (Family.blocked(van) or works.water(van) or Civic.blocked(van) or Town.blocked(van) or COTTAGE.grow(5).has_point(van) or woods.nearby(van,true,true).is_finite()):
		van = _nearest_open(van)
	time = 0.0
	walk_phase = 0.0
	notice_time = 0.0
	_update_camera(0.0, true)


func _nearest_open(origin: Vector2) -> Vector2:
	for radius in range(8,193,8):
		for step in 16:
			var candidate := (origin + Vector2.from_angle(step * TAU / 16) * radius).round()
			if _can_walk(candidate):
				return candidate
	return _boarding_point()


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


func _slot_summary(state: Dictionary) -> String:
	var minute := floori(state.minutes)
	var day := floori(minute/1440.0)
	var date := "%s %d   •   Year %d   •   %02d:%02d" % [
		SEASONS[floori(day%112/28.0)],day%112+1,1+floori(day/112.0),floori(minute/60.0)%24,minute%60]
	var story: String = legacy.NAME
	if state.petition.get("renewed",false):
		story="Story complete" if state.petition.get("framed",false) else "Story complete · See Sophie"
	elif state.lost_step==Lost.Step.HOME:
		story=petition.TITLE
	elif state.lost_step>Lost.Step.LOG:
		story="Rowan Bank"
	elif state.chapter.get("step",0)==Chapter.Step.REOPENED:
		story="Bread round"
	elif state.inheritance_step==legacy.Step.HOME:
		story=Chapter.TITLE
	return "%s   •   %s\nBakery Lv %d   •   %d coins   •   %s"%[state.player_name,date,state.bakery_state.get("level",1),state.coins,story]


func _refresh_slots() -> void:
	slot_labels.clear()
	for slot in SaveSlots.SLOT_COUNT:
		var state := saves.read_slot(slot, new_game_state)
		if not state.is_empty():
			slot_labels.append(_slot_summary(state))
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

	if menu_row==5:
		_prompt_quit()
		return
	if menu_row in [3,4]:
		_change_volume(1)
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


func _change_volume(direction: int) -> void:
	menu_message = "" if sound.adjust(menu_row == 3, direction) else "Volume changed for this session."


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
	if name_pad.opened:
		name_pad.handle(self)
		if not name_pad.opened:
			name_field.show()
		return
	if name_field.has_focus():
		if Input.is_action_just_pressed("pause_game") or (input_hint.begins_with("Stick") and Input.is_action_just_pressed("bag")):
			name_field.release_focus()
		return
	if Input.is_action_just_pressed("pause_game") or Input.is_action_just_pressed("bag"):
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
		if menu_row==0 and input_hint.begins_with("Stick"):
			name_field.hide()
			name_pad.begin()
		elif menu_row == 0:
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
		var movement := direction * 92.0 * delta * (0.85 if tired else 1.0)
		for offset in [Vector2(movement.x, 0), Vector2(0, movement.y)]:
			var candidate: Vector2 = inside + offset
			var floor_y := 137 if room>=Room.PUB else (119 if room == Room.CAFE else 102)
			if room==Room.SCHOOL:
				floor_y=76
				if Civic.obstacle(candidate):
					continue
			if room == Room.HOME and candidate.x < 84:
				floor_y = 163
			if Rect2(15, floor_y, 450, 181 - floor_y).has_point(candidate):
				inside = candidate
		walk_phase = walk_phase + before.distance_to(inside) if before != inside else 0.0
		if direction != Vector2.ZERO:
			walk_direction = direction
		return
	var previous := player
	var speed := 215.0 if riding else 135.0
	if (tired or health < 25) and not riding:
		speed *= 0.85
	if driving:
		speed = 48.0 if mileage >= _service_limit() else 290.0
	var step := direction * speed * delta
	var next_x := player + Vector2(step.x, 0)
	if _can_walk(next_x):
		player.x = next_x.x
	var next_y := player + Vector2(0, step.y)
	if _can_walk(next_y):
		player.y = next_y.y
	if riding:
		pedal_distance += previous.distance_to(player)
	if driving:
		var limit := _service_limit()
		var old_distance := mileage
		mileage += previous.distance_to(player)
		if previous!=player:
			van_facing=previous.direction_to(player)
		if old_distance<limit and mileage>=limit:
			_show_notice("Engine trouble   •   Park near Bríd's garage")
			sound.play("splash",0.45,0.45)
		elif old_distance<limit*0.85 and mileage>=limit*0.85:
			_show_notice("Low oil   •   Garage beside Eastshore Motors")
		van = player
	walk_phase = walk_phase + previous.distance_to(player) if previous != player else 0.0
	if direction.length() > 0.05:
		walk_direction = direction


func _can_walk(point: Vector2, generating_bushes := false) -> bool:
	if not generating_bushes and Family.blocked(point):
		return false
	# Let an older save or a midnight arrival walk out of the choir's spot.
	if not generating_bushes and festival.occupied(self,point) and not festival.occupied(self,player):
		return false
	if works.water(point) or Civic.blocked(point) or Town.blocked(point) or coast_trip.blocked(point):
		return false
	if bakery.level >= 3 and bakery.WALL.has_point(point):
		return false
	if mournes.CAMP.has_point(point) or mournes.SUMMIT.has_point(point) or Rect2(1918,-490,520,111).has_point(point):
		return false
	if lost.unlocked() and (Lost.PIER.has_point(point) or _inland(point,Lost.ISLAND)):
		return not lost.blocked(point) and not woods.nearby(point,true,driving).is_finite()
	if woods.nearby(point,true,driving).is_finite():
		return false
	if not WORLD.grow(-9).has_point(point):
		return false
	for base: Vector2 in [SALES, GARAGE]:
		if Rect2(base - Vector2(80, 72), Vector2(160, 63)).has_point(point):
			return false
	if Chapter.BOATHOUSE.has_point(point) or Rect2(710, 945, 105, 37).has_point(point):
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
	return WEST_PIER.has_point(point) or EAST_PIER.has_point(point) or BEACON_PIER.has_point(point) or Chapter.PIER.has_point(point)


func _braking_force() -> float:
	return 430.0 if works.ferry>=1 else 310.0


func _sail(direction: Vector2, delta: float) -> void:
	var braking := Input.is_action_pressed("brake")
	var acceleration := _braking_force() if braking else 135.0
	var desired := Vector2.ZERO if braking else direction * (185.0 if works.ferry==2 else 151.0)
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
	festival.pass_gate(self)
	_update_wake(delta)


func _can_sail(point: Vector2) -> bool:
	if lost.unlocked() and (_inland(point,Lost.ISLAND,19) or Lost.PIER.grow(15).has_point(point)):
		return false
	if not WORLD.grow(-30).has_point(point):
		return false
	for area: Rect2 in ISLANDS:
		if _inland(point, area, 19):
			return false
	return not WEST_PIER.grow(15).has_point(point) and not EAST_PIER.grow(15).has_point(point) and not BEACON_PIER.grow(15).has_point(point) and not Chapter.PIER.grow(15).has_point(point)


func _dialogue_open() -> bool:
	return statement.opened or chapter.playing() or not conversation.is_empty() or stage == Stage.INTRO or stage == Stage.CAFE_CUTSCENE or stage == Stage.BEACON_SCENE or stage == Stage.SHOP_SCENE or stage == Stage.SHOP_MENU


func _destination() -> Vector2:
	var closest := EAST_BERTH
	if cafe_open:
		if ferry.distance_to(docked_berth) <= 31.0:
			return docked_berth
		var distance := INF
		for berth: Vector2 in _available_berths():
			if berth != docked_berth and ferry.distance_squared_to(berth) < distance:
				closest = berth
				distance = ferry.distance_squared_to(berth)
	return closest


func _boarding_point() -> Vector2:
	if docked_berth == Lost.BERTH:
		return Lost.BOARD
	if docked_berth == Chapter.BERTH:
		return Chapter.BOARD
	if docked_berth == BEACON_BERTH:
		return BEACON_BOARDING
	return Vector2(1322, 221) if docked_berth == EAST_BERTH else Vector2(316, 289)


func _dock_ready() -> bool:
	return ferry.distance_to(_destination()) <= 31.0 and velocity.length() <= 42.0


func _sailing_tip(controller: bool) -> String:
	var action := "A" if controller else "E"
	var brake := "LB" if controller else "Shift"
	var speed := velocity.length()
	if seals.near(self):
		return action+"   Raise binoculars" if speed<=42 else "Hold "+brake+" to watch the seals"
	if fog.near(self):
		return action+"   Light buoy" if speed<=42 else "Hold "+brake+" to brake beside buoy"
	var berth := _destination()
	if _dock_ready():
		return action+("   Step back ashore" if berth==docked_berth else "   Dock ferry")
	var distance := ferry.distance_to(berth)
	if speed<=42 and distance<=58:
		return "Move closer to the landing ring"
	# Leave reaction time before a full stop, accounting for hull repairs.
	var approach := velocity.dot(ferry.direction_to(berth))
	var braking_distance := speed*speed/(2.0*_braking_force())
	if speed>42 and (distance<=31 or (approach>0 and distance<=braking_distance+speed*0.18+10)):
		return "Brake now   •   Hold %s   •   Speed %03d"%[brake,roundi(speed)]
	return "Speed %03d   •   Hold %s to brake"%[roundi(speed),brake]


func _at_cottage_door() -> bool:
	# Include the doorstep and the junction with the lane on the first visit.
	if legacy.step<legacy.Step.KEY:
		return Rect2(COTTAGE_DOOR-Vector2(39,7),Vector2(78,49)).has_point(player)
	return player.distance_to(COTTAGE_DOOR)<=23.0


func _home_action() -> String:
	if stage != Stage.WALK_TO_PIER and stage != Stage.READY_TO_BOARD and stage != Stage.EXPLORE:
		return ""
	if player.distance_to(OVEN) <= 19.0:
		if kitchen.batch>0:
			return kitchen.oven_hint(self)
		var count := mini(mini(flour_bags,yeast),bakery.capacity())
		return ("Bake one loaf" if count==1 else "Bake %d loaves" % count) if count>0 else "Oven recipe: 1 flour + 1 yeast"
	if player.distance_to(QUERN) <= 19.0:
		return "Grind wheat into flour" if wheat > 0 else "Mill: bring harvested wheat"
	var farm_action := fields.prompt(self)
	if farm_action!="":
		return farm_action
	if player.distance_to(WOODPILE) <= 23.0:
		return "Split a log" if wood_remaining > 0 else "No logs left in the woodlot"
	if _at_cottage_door():
		if legacy.step < legacy.Step.KEY:
			return "Try locked cottage"
		return "Unlock cottage" if legacy.step == legacy.Step.KEY else "Enter cottage"
	if _near_resident(8,SHOP_DOOR,23):
		return "Trade with Niall"
	return ""


func _talk(who: String, line: String) -> void:
	var offer := who=="MAEVE" and not sunday.available(self)
	book.greet(who,_day())
	if offer and sunday.available(self):
		line+=" I'll pay twenty coins for a loaf and a jar of jam."
	speaker = who
	conversation = line


func _room_action() -> String:
	if inside.distance_to(EXIT) <= 15:
		return "Go outside"
	if room==Room.SCHOOL:
		if library.prompt(self)!="":
			return library.prompt(self)
		if penny.school(self)!="":
			return penny.school(self)
		var child := Civic.near_child(self)
		if child>=0 and petition.unsigned(child):
			return "Ask "+Civic.NAMES[child]+" to sign"
		if child>=0 and bell_case in [1,2,3,4]:
			return "Ask "+Civic.NAMES[child]+" about the bell"
		return "Talk to "+Civic.NAMES[child] if child>=0 else ""
	if room>=Room.PUB:
		var visitor := Town.contact(self)
		if festival.delivery(self,visitor):
			return festival.objective(self)
		if visitor==8 and not library.step and library.unlocked(self):
			return library.ASK
		if visitor==0 and Town.ready(self):
			return "Sell two loaves for 16 coins"
		if visitor==1 and linen.scrap and not linen.duet:
			return "Show Niamh the music"
		return "Talk to "+Town.NAMES[visitor] if visitor>=0 else ""
	if room==Room.CAFE and (inside.distance_to(VillageLife.pose(1,minutes)[0])<27 or (inside.y<=139 and absf(inside.x-240)<132)):
		if orders.picnic and post.step == Post.Step.CAFE:
			return "Give Maeve the blue letter"
		if chapter.step == Chapter.Step.FLUE:
			return "Bring Maeve the flue"
		if sunday.due(self) and sunday.ready(self):
			return sunday.SELL
		return "Talk to Maeve" if cafe_open else "Give Maeve the flour"
	if room == Room.HOME:
		if tape.step>=4 and inside.distance_to(tape.RECORDER)<25:
			return tape.PLAY
		if legacy.step==legacy.Step.NOTE and inside.distance_to(legacy.DESK)<25:
			return "Read Grandad's note"
		if inside.x < 96 and inside.y >= 138:
			return SLEEP_ACTION
		if mournes.frame==4 and inside.distance_to(mournes.BEDSIDE)<16:
			return mournes.VIEW_PRINT
		if inside.distance_to(kitchen.BIN)<24:
			return "Open storage bin"
		if inside.distance_to(kitchen.POT)<21:
			return kitchen.jam_hint(self)
		if inside.distance_to(cupboard.DOOR)<29:
			return cupboard.OPEN
		if inside.distance_to(Vector2(200, 128)) < 27:
			if wood==0 and cupboard.stock.get("wood",0)>0:
				return cupboard.FEED
			return "Feed the burner"
		if inside.distance_to(Vector2(450, 134)) < 26:
			return kitchen.oven_hint(self) if kitchen.batch>0 else cupboard.oven_action(self)
	return ""


func _bread_source() -> Vector2:
	return _loaf_plan()[0]


func _bake() -> void:
	kitchen.oven(self)


func _inside_interaction() -> void:
	if room==Room.HOME and inside.distance_to(kitchen.POT)<21:
		kitchen.preserve(self)
		return
	if room==Room.HOME and inside.distance_to(Vector2(450,134))<26:
		_bake()
		return
	if room==Room.SCHOOL and _room_action()!="Go outside":
		if library.prompt(self)!="":
			library.read(self)
			return
		if penny.school(self)!="":
			penny.present(self)
			return
		var child := Civic.near_child(self)
		if child>=0 and petition.unsigned(child):
			petition.sign(self,child)
		elif child>=0:
			Bell.interview(self,child)
		return
	if room>=Room.PUB and _room_action()!="Go outside":
		var visitor := Town.contact(self)
		if festival.delivery(self,visitor):
			festival.give(self,visitor)
		elif _room_action()==library.ASK:
			library.step=1
			if not tracked and not pin and not mournes.tracking:
				tracked=library.TITLE
			_talk("MABEL","I borrowed this in 1978. I daren't take it back. Would you pop it in the blue box on the right inside Eastshore Primary? Don't ask about the fine.")
		elif visitor==1 and linen.scrap and not linen.duet:
			linen.note=0
			linen.missed=false
			_start_scene("missing_bar")
		elif visitor>=0:
			Town.speak(self,visitor)
		return
	match _room_action():
		mournes.VIEW_PRINT:
			_talk(mournes.ALBUM,"Joshua's measured the mountain with a ruler. Sophie's drawn a little door on the back in case Finn wants to come in.")
		"Play Leah's cassette":
			_start_scene("tape_play")
			sound.play("bell",0.5,1.35)
		"Read Grandad's note":
			legacy.step = legacy.Step.HOME
			legacy.reading = true
			pin = 0
		"Give Maeve the blue letter":
			_start_scene("blue_letter")
		SLEEP_ACTION:
			if wake_fade<=0:
				kitchen.tonight=false
				sleep_prompt=true
		"Bring Maeve the flue":
			_start_scene("return")
		"Go outside":
			var from_cafe := room == Room.CAFE
			if room==Room.SCHOOL:
				player=Civic.SCHOOL
			elif room>=Room.PUB:
				player=Town.DOORS[room-Room.PUB]
			else:
				player=CAFE_DOOR if from_cafe else COTTAGE_DOOR
			room = Room.OUTSIDE
			_update_camera(0.0, true)
			if from_cafe and cafe_open and not legacy.pending() and chapter.step == Chapter.Step.QUIET:
				_start_scene("storm")
		"Give Maeve the flour":
			book.greet("Maeve",_day())
			cafe_open = true
			legacy.step = legacy.Step.LETTER
			dialogue_line = 0
			stage = Stage.CAFE_CUTSCENE
		sunday.SELL:
			sunday.sell(self)
		"Talk to Maeve":
			if sunday.due(self):
				_talk("MAEVE","I'm keeping a table for the Sunday ferry. Bring me a loaf and a jar of bramble jam and I'll give you twenty coins.")
			elif chapter.damaged():
				_talk("MAEVE", "Every time I sweep up, I find another bit of chimney. Any word on that flue, %s?" % player_name)
			elif chapter.step == Chapter.Step.REOPENED:
				_talk("MAEVE", "There's a loaf in the window and smoke coming out the right end of the chimney. Happy days, %s." % player_name)
			else:
				_talk("MAEVE", "How's the form, %s? The kettle's on." % player_name)
		cupboard.OPEN, "Open storage bin":
			cupboard.open(self)
		"Feed the burner", cupboard.FEED:
			if wood>0 or cupboard.stock.get("wood",0)>0:
				if wood>0:
					wood-=1
				else:
					cupboard.stock.wood-=1
				burn_time += BURN_DURATION + works.house*30 + (30 if book.close_to("Maeve") else 0)
				_show_notice("The fire is going nicely")
			else:
				_show_notice("Bring split wood")


func _has_berries(index: int) -> bool:
	return minutes >= picked.get(index, 0.0)


func _ripe_bush() -> int:
	for i in bushes.size():
		if player.distance_to(bushes[i]) < 24 and _has_berries(i):
			return i
	return -1


func _start_scene(key: String) -> void:
	var contacts := {"garage":"Bríd","una":"Una","willow":"Rosie","return":"Maeve","tea":"Finn McCool","bell":"Finn McCool","postmark":"Niall","rowan_rosie":"Rosie","rowan_promise":"Finn McCool"}
	if contacts.has(key):
		book.greet(contacts[key],_day())
	pin = 0
	chapter.start(key)
	if key in ["bell","rowan_promise"]:
		sound.play("bell")
	notice_time = 0.0
	walk_phase = 0.0
	_update_camera(0, true)


func _replaying() -> bool:
	return memory.replay_line>=0 or festival.replay>=0 or petition.replay or book.party.replay


# Replays leave the clock, rewards, quest tracking and player position untouched.
func _play_memory(delta: float) -> void:
	var cancel := Input.is_action_just_pressed("bag") or Input.is_action_just_pressed("pause_game") or Input.is_action_just_pressed("skip_scene")
	if memory.replay_line>=0:
		memory.play_replay(self,delta,cancel)
		overlay.queue_redraw()
		return
	time+=delta
	if chapter.scene in festival.ENCORE:
		festival.ring(self,delta)
	chapter.elapsed+=delta
	if cancel:
		chapter.advance(true)
	elif Input.is_action_just_pressed("interact"):
		chapter.advance(false)
	if not chapter.playing():
		festival.replay=-1
		petition.replay=false
		book.party.replay=false
	_redraw()


func _advance_scene(skip: bool = false) -> void:
	if chapter.scene=="library_card" and chapter.beat==1 and not skip and library.stamped<3:
		return
	if chapter.scene=="three_home" and chapter.beat==1 and not skip and coast_trip.window.flashes<3:
		return
	if chapter.scene=="extension" and chapter.beat==1 and not skip and coast_trip.dialled!=coast_trip.EXTENSION:
		return
	if chapter.scene=="farls" and chapter.beat==1 and not skip and bakery.griddle.turned<4:
		return
	if chapter.scene=="missing_bar" and chapter.beat==1 and not skip and linen.note<linen.BAR.size():
		return
	if skip and chapter.scene=="eleven_yards" and chapter.beat<3:
		chapter.beat=2
		chapter.elapsed=0.0
		return
	# Skipping dialogue still leaves the design choice to the player.
	if skip and chapter.scene in ["bread_stamp","shop_sign","two_lights","two_rings","stowaway","birthday_card"] and chapter.beat<2:
		chapter.beat=1
		chapter.elapsed=0.0
		return
	if chapter.scene=="seed_club" and chapter.beat==1 and not skip:
		fields.prize=fields.HEIGHTS[fields.guess]==fields.HEIGHTS.max()
	var folded := chapter.scene=="fold_dough" and chapter.beat==4
	var watched := chapter.scene=="garden_film" and chapter.beat==5
	var completed := chapter.advance(skip)
	if completed.is_empty():
		match chapter.current()[2]:
			"handlebars":
				if chapter.beat>=2:
					sound.play("bell",0.6,1.25)
			"echo":
				if chapter.beat<=4:
					sound.play("bell",0.7,0.55 if chapter.beat==4 else 1.15)
			"tea":
				if chapter.beat == 1:
					sound.play("bell",0.6)
			"rope", "company":
				sound.play("bell", 0.5)
			"crash":
				if chapter.beat == 4:
					sound.play("bricks")
			"relit":
				if chapter.beat == 3:
					sound.play("bell", 0.5, 1.5)
		return
	if completed=="library_card":
		library.finish(self)
	if completed=="early_shift":
		kitchen.rota=true
		if tracked==kitchen.EARLY:
			tracked=""
	if completed=="good_for_it":
		bakery.terms=true
		book.greet("Niall",_day())
		if tracked==bakery.SLATE:
			tracked=""
	if completed=="three_home":
		coast_trip.window.answered=true
		if tracked==coast_trip.window.TITLE:
			tracked=""
	if completed=="extension":
		coast_trip.connected=true
		if tracked==coast_trip.CALL:
			tracked=coast_trip.TITLE if coast_trip.step==3 else ""
		book.greet("Malachy",_day())
	if completed in ["doorpost","another_mark"]:
		works.seasons |= 1<<_season()
		sound.play("bell",0.5,1.2)
		if works.seasons==15:
			_show_notice("Winter ribbons   •   Sweet peas in spring" if _season()==3 else "Sweet peas along the cottage fence")
		else:
			_show_notice("Family heights recorded   •   Visit Laura next season")
		return
	if completed=="garden_film":
		festival.finish_film(self,watched)
		return
	if completed=="birthday_card":
		book.party.finish(self)
		return
	if completed=="farls":
		bakery.griddle.pack_lunch(self)
		return
	if completed=="fold_dough":
		if folded:
			bakery.help_moira(self)
		return
	if completed=="shop_sign":
		if not bakery.sign_id:
			bakery.sign_id=bakery.choice
			coins+=15
			sound.play("till",0.5)
			_show_notice("15 coins   •   Manage the bakery at the door")
		return
	if completed=="missing_bar":
		if linen.note==linen.BAR.size():
			linen.duet=true
			book.greet("Niamh",_day())
			if tracked=="The Missing Bar":
				tracked=""
			_show_notice("Niamh's tune   •   First ferry each day")
		else:
			_show_notice("Come back to Niamh to finish the tune")
		return
	if completed=="stowaway":
		linen.finish(self)
		return
	if completed=="two_rings":
		orders.paint=orders.swatch
		if tracked==orders.BELLS:
			tracked=""
		_show_notice("Cycle deliveries   •   Una and Bríd tip 2 extra coins")
		return
	if completed=="two_lights":
		works.light=works.paper
		sound.play("bell",0.5)
		_show_notice("Matching lights   •   Cottage and ferry")
		return
	if completed=="bread_stamp":
		bakery.stamp=bakery.design
		sound.play("till",0.5)
		_show_notice("Niall pays 2 extra coins for the first loaf each day")
		return
	if completed=="blue_tin":
		orders.tin=3
		orders.lunch_day=_day()
		book.greet("Bríd",_day())
		if tracked==orders.TIN:
			tracked=""
		_show_notice("Lunch at the garage   •   12 coins per loaf")
		return
	if completed=="mug_song":
		if Family.supper_ready(self):
			festival.supper=true
			health=100
			_show_notice("Christmas dinner   •   Health restored")
		return
	if completed=="seventh_passenger":
		if not petition.framed:
			petition.framed=true
			petition.framed_day=_day()
			_show_notice("The seventh passenger   •   Picture hung at home")
		return
	if completed in ["council_notice","council_return"]:
		petition.complete(self,completed)
		return
	if completed in ["spare_chair","kitchen_secret"]:
		_show_notice("20 coins   •   "+("Sunday café orders" if completed=="spare_chair" else "Jam now uses two berries"))
		return
	if completed=="bakers_dozen":
		bakery.tale=2
		if tracked==bakery.DOZEN:
			tracked=""
		_show_notice("Spare bread   •   Lift a loaf from the mill basket")
		return
	if completed=="mill_burn":
		if fields.connected()==4 and not fields.working:
			fields.working=true
			if tracked==fields.TITLE:
				tracked=""
			book.greet("Kate",_day())
			fields.pull(self)
		else:
			_show_notice("Return to the wheel to finish the pipes")
		return
	if completed=="seed_club":
		fields.club=true
		book.greet("Kate",_day())
		if tracked==fields.FRIEND:
			tracked=""
		_show_notice("Seed library open   •   "+fields.club_action(self))
		return
	if completed==fields.SCENE:
		fields.learnt=true
		if tracked=="" and mournes.tracking=="":
			tracked=fields.FRIEND
		_show_notice("West sign   •   Split one wheat into three seed packets")
		return
	if completed==fog.SCENE:
		fog.finish(self)
		return
	if completed=="may_letter":
		if letters.step==3:
			letters.step=4
			_show_notice("Take the drawing to Aoife in Eastshore")
		return
	if completed in penny.SCENES:
		penny.complete(self,completed)
		return
	if completed in tape.SCENES:
		tape.complete(self,completed)
		return
	if completed in festival.OPEN or completed in festival.END or completed in festival.ENCORE:
		festival.complete(self,completed)
		return
	if completed=="pub_reel":
		_show_notice("16 coins    •    Friday orders at the Copper Hare")
		return
	if completed=="eleven_yards":
		mournes.giant=3
		_show_notice("Return the red rope to Etta's tent")
		return
	if completed=="roll_call":
		bell_echo=true
		_show_notice("A voice in the Mournes   •   Look for Etta's tent" if mournes.giant==0 else "Roll call   •   Seven present, six desks")
		return
	if completed in Bell.SCENES:
		Bell.complete(self,completed)
		return
	if completed in Lost.SCENES:
		lost.complete(completed)
		orders.school = lost.step == Lost.Step.HOME
		_show_notice("New notice at West Pier    •    School orders open" if orders.school else _rowan_objective())
	match completed:
		"mailbag", "postmark", "blue_letter", "post_run":
			var fee := post.complete(completed,_day())
			coins += fee
			if fee > 0:
				_show_notice("Friday post restored   •   +8 coins")
				sound.play("bell")
		"tea":
			orders.picnic = true
			if tracked=="Tea on Willow Bank":
				tracked=""
			_show_notice("New customer   •   Finn McCool")
		"storm":
			chapter.step = Chapter.Step.BROKEN
			_show_notice("Find Bríd at the garage")
		"garage":
			chapter.step = Chapter.Step.OVEN
			flour_bags += 1
			yeast += 1
			_show_notice("Received flour and yeast")
		"una":
			chapter.step = Chapter.Step.SIGNAL
			coins += 10
			_show_notice("Una paid 10 coins")
		"signal":
			chapter.step = Chapter.Step.LETTER
			_show_notice("New stop on the chart")
		"willow":
			chapter.step = Chapter.Step.ROUND
		"post":
			chapter.step = Chapter.Step.HOMEWARD
		"bell":
			chapter.step = Chapter.Step.FLUE
			_show_notice("Spare flue loaded")
		"return":
			chapter.step = Chapter.Step.REOPENED
			coins += 12
			_show_notice("Maeve paid 12 coins")
	_update_camera(0, true)


func _chapter_action() -> String:
	if stage==Stage.EXPLORE and room==Room.OUTSIDE and not _at_van():
		var errand := linen.prompt(self)
		if not errand.is_empty():
			return errand
	if _at_van():
		# A parked van can be on a pupil's spot when the winter choir arrives.
		if festival.today(self) in [0,1] and festival.step==5 and not festival.played:
			var singer := festival.singer(self)
			if singer>=0 and (festival.voices & (1<<singer))==0:
				return festival.prompt(self)
		return ""
	if riding and stage==Stage.EXPLORE and room==Room.OUTSIDE and chapter.step==Chapter.Step.REOPENED:
		var person := _order_target()
		if person in [0,1] and loaves>0 and orders.due(person,_day()):
			return "Deliver to %s   +%d coins"%[RoundBook.CUSTOMERS[person],orders.price(person)+orders.ride_tip(person)]
	if stage != Stage.EXPLORE or room != Room.OUTSIDE or driving or riding:
		return ""
	if bike_owned and orders.stops==3 and not orders.paint and player.distance_to(GARAGE)<22:
		return orders.FIT
	var screening := festival.cinema_prompt(self)
	if screening!="":
		return screening
	if bakery.hamper(self) and player.distance_to(bakery.HAMPER)<21:
		return bakery.OPEN_HAMPER
	if bakery.griddle.open(self) and player.distance_to(bakery.griddle.AT)<19 and player.distance_to(bakery.griddle.AT)<player.distance_to(bakery.BENCH):
		return bakery.griddle.COOK if bakery.griddle.available(self) else "Talk to Colm"
	if bakery.on_shift(self) and player.distance_to(bakery.BENCH)<21:
		return bakery.HELP if bakery.helped!=bakery.day_started else "Talk to Moira"
	if bakery.level >= 3 and player.distance_to(bakery.DOOR)<23:
		return "Manage bakery" if bakery.sign_id else bakery.OPENING
	if bakery.awaiting_drop(minutes) and player.distance_to(SHOP_DOOR)<23:
		return "Deliver wholesale crate"
	if bakery.delivered>=12 and not bakery.terms and player.distance_to(bakery.BOOK)<17:
		return bakery.OFFER
	var bread_story := bakery.dozen_action(self)
	if bread_story!="":
		return bread_story
	if legacy.pending():
		return ""
	if cafe_open:
		var fest := festival.prompt(self)
		if fest!="":
			return fest
		var tin := orders.tin_prompt(self)
		if tin!="":
			return tin
		var envelope := letters.prompt(self)
		if envelope!="":
			return envelope
		var recording := tape.prompt(self)
		if recording!="":
			return recording
		if penny.prompt(self)!="":
			return penny.prompt(self)
		var school_box := fields.club_action(self)
		if school_box!="":
			return school_box
		var wheel := fields.wheel_action(self)
		if wheel!="":
			return wheel
		var repair := works.prompt(self)
		if repair!="":
			return repair
		var clue := Bell.action(self)
		if clue!="":
			return clue
		if player.distance_to(Civic.SCHOOL)<22:
			return "Enter Eastshore Primary"
		if player.distance_to(Civic.STATION)<22:
			return "Speak to Constable Kerr"
		var child := Civic.near_child(self)
		if child>=0:
			return "Greet "+Civic.NAMES[child]
	var council := petition.prompt(self)
	if council!="":
		return council
	var shore: String = coast_trip.action(self)
	if cafe_open and shore!="":
		return shore
	var side: String = mournes.prompt(player,minutes)
	if cafe_open and not side.is_empty():
		if side=="Talk to Dessie" and catches.ready(self):
			return catches.HAND_IN
		return side
	match chapter.step:
		Chapter.Step.QUIET:
			if player.distance_to(CAFE_DOOR) <= 30:
				return "Watch the weather turn"
		Chapter.Step.BROKEN:
			if _near_resident(3, GARAGE, 33):
				return "Ask Bríd about the chimney"
		Chapter.Step.OVEN:
			if _near_resident(5, Chapter.UNA, 27):
				return "Deliver a loaf" if loaves > 0 else "Ask Una about the bread"
		Chapter.Step.SIGNAL:
			if player.distance_to(BEACON_DOOR) <= 26:
				return "Read the plate" if beacon_lit else "Light the beacon"
		Chapter.Step.LETTER:
			if _near_resident(4, Chapter.ROSIE, 29):
				return "Meet Rosie"
		Chapter.Step.ROUND:
			if player.distance_to(Chapter.POSTBOX) <= 24:
				return "Open the red postbox"
		Chapter.Step.HOMEWARD:
			if player.distance_to(Chapter.BELL) <= 26:
				return "Ring the bell for tea"
		Chapter.Step.REOPENED:
			var clue := _rowan_action()
			if not clue.is_empty():
				return clue
			if orders.picnic:
				if player.distance_to(Chapter.POSTBOX) <= 24 and (post.step == Post.Step.BOX or post.available(_day())):
					return Post.COLLECT
				if player.distance_to(SHOP_DOOR) < 23 and (post.step == Post.Step.SHOP or post.collected):
					return Post.HAND_IN
				if post.step == Post.Step.BELL and player.distance_to(Chapter.BELL) < 26:
					return "Tell Rosie the news"
			var order := _order_action()
			if not order.is_empty():
				return order
	if chapter.unlocked() and _near_resident(4, Chapter.ROSIE, 27):
		return "Talk to Rosie"
	return ""


func _chapter_interact(action: String) -> void:
	if action!="" and action==linen.prompt(self):
		linen.visit(self)
		return
	if action==orders.FIT:
		_start_scene("two_rings")
		return
	if action==bakery.OFFER:
		_start_scene("good_for_it")
		return
	if action in [bakery.ASK,bakery.LIFT,bakery.TAKE]:
		bakery.dozen_meet(self)
		return
	if action!="" and action==festival.cinema_prompt(self):
		festival.picture_house(self)
		return
	if action==bakery.OPEN_HAMPER:
		bakery.unwrap(self)
		return
	if action!="" and action==orders.tin_prompt(self):
		orders.find_tin(self)
		return
	if action==catches.HAND_IN:
		catches.award(self)
		return
	if action!="" and action==festival.prompt(self):
		festival.interact(self)
		return
	if action!="" and action==letters.prompt(self):
		letters.meet(self)
		return
	if action!="" and action==tape.prompt(self):
		tape.meet(self)
		return
	if action!="" and action==penny.prompt(self):
		penny.meet(self)
		return
	if action!="" and action==fields.club_action(self):
		fields.garden(self)
		return
	if action!="" and action==fields.wheel_action(self):
		fields.pull(self)
		return
	if action!="" and action==works.prompt(self):
		works.use(self,action)
		return
	if action==Bell.action(self) and action!="":
		Bell.investigate(self)
		return
	if action=="Speak to Constable Kerr":
		var line: String=Bell.HINTS[bell_case]
		if bell_case==5:
			line="Erin wants you to try the new rope left of the school door. Go during class, nine to three. It's her science project."
			if bell_echo:
				line="I've had three reports of a missing pupil, thirty feet tall and wearing one boot. Tell Erin the experiment worked."
		_talk("CONSTABLE KERR",line)
		return
	if action=="Enter Eastshore Primary":
		_enter(Room.SCHOOL)
		return
	if action.begins_with("Greet "):
		var child := Civic.near_child(self)
		if child>=0:
			Bell.interview(self,child)
		return
	if action in [bakery.griddle.COOK,"Talk to Colm"]:
		bakery.griddle.visit(self)
		return
	if action==bakery.HELP:
		_start_scene("fold_dough")
		return
	if action=="Talk to Moira":
		_talk("MOIRA","Paddy has the van today. Take a wee break." if bakery.vans else "Take the crate to Niall's door when the loaves are ready. He'll pay you there.")
		return
	if action==bakery.OPENING:
		_start_scene("shop_sign")
		return
	if action == "Manage bakery":
		_toggle_pause()
		_pause_tab(4)
		return
	if action == "Deliver wholesale crate":
		bakery.settle(self)
		book.greet("Niall",_day())
		return
	if action in [petition.READ,petition.HAND_IN]:
		_start_scene("council_notice" if action==petition.READ else "council_return")
		return
	if action==coast_trip.action(self):
		coast_trip.interact(self,action)
		return
	if action == mournes.prompt(player,minutes):
		mournes.interact(self,action)
		return
	if not action.is_empty() and action == _rowan_action():
		if lost.step == Lost.Step.BELL:
			loaves -= 1
		_start_scene(Lost.SCENES[lost.step])
		return
	if action.begins_with("Deliver to ") or action == "Ask about the order":
		_fill_order()
		return
	match action:
		Post.COLLECT:
			if post.step == Post.Step.BOX:
				_start_scene("mailbag")
			elif post.available(_day()):
				post.collected = true
				post.last_week = _day()
				_show_notice("Mailbag aboard   •   Take it to Niall")
		Post.HAND_IN:
			if post.step == Post.Step.SHOP:
				_start_scene("postmark")
			elif post.collected:
				var paid := post.hand_in() + (2 if book.close_to("Rosie") else 0)
				coins += paid
				_talk("NIALL",post.receipt(paid))
		"Tell Rosie the news":
			sound.play("bell")
			_start_scene("post_run")
		"Share 1 loaf and 3 berries for tea", "Share 1 loaf and jam for tea":
			loaves -= 1
			orders.fresh_berries=action=="Share 1 loaf and 3 berries for tea"
			if orders.fresh_berries:
				berries-=3
			else:
				jam-=1
			_start_scene("tea")
		"Watch the weather turn":
			_start_scene("storm")
		"Ask Bríd about the chimney":
			if _space(2):
				_start_scene("garage")
		"Deliver a loaf":
			loaves -= 1
			_start_scene("una")
		"Ask Una about the bread":
			_talk("UNA", "A warm loaf from your own oven would be grand. I'll give you a tenner for it.")
		"Read the plate", "Light the beacon":
			beacon_lit = true
			_start_scene("signal")
		"Meet Rosie":
			_start_scene("willow")
		"Open the red postbox":
			_start_scene("post")
		"Ring the bell for tea":
			_start_scene("bell")
		"Talk to Rosie":
			if orders.picnic:
				_talk("ROSIE", "I'll have to get a bigger teapot if you keep bringing that great lump with you.")
			elif orders.invitation:
				if loaves==0:
					_talk("ROSIE", "No rush, love. Bring another loaf and a jar of jam or three loads of blackberries. Tomorrow's grand too.")
				else:
					_talk("ROSIE", "That's the bread sorted. A jar of jam or three loads of berries now. Try the bushes round your cottage with the barrow.")
			else:
				_talk("ROSIE", "Your grandad never sat down till the last loaf was delivered. Then he'd spend two hours here telling me how busy he was.")


func _available_berths() -> Array:
	if lost.unlocked():
		return [WEST_BERTH,EAST_BERTH,BEACON_BERTH,Chapter.BERTH,Lost.BERTH]
	if chapter.unlocked():
		return [WEST_BERTH, EAST_BERTH, BEACON_BERTH, Chapter.BERTH]
	return BERTHS


func _objective_berth() -> Vector2:
	if tracked==seals.TITLE:
		return WEST_BERTH
	if legacy.pending():
		return WEST_BERTH
	if tracked==orders.TIN:
		return EAST_BERTH
	if tracked==sunday.TITLE:
		return EAST_BERTH if sunday.ready(self) else WEST_BERTH
	if tracked==catches.TITLE:
		return catches.route(self)[0]
	if tracked==letters.TITLE:
		return letters.berth(self)
	if tracked==penny.TITLE:
		return WEST_BERTH if penny.step<3 else EAST_BERTH
	if tracked==tape.TITLE:
		return tape.berth(self)
	if tracked==festival.CINEMA:
		return WEST_BERTH
	if book.current(self) in festival.TASKS:
		return EAST_BERTH
	if book.current(self)==petition.TITLE:
		return petition.route(self)[0]
	if tracked in [library.TITLE,Town.EWE]:
		return EAST_BERTH
	if tracked==Town.SESSION:
		return WEST_BERTH if loaves<2 else EAST_BERTH
	if tracked in [linen.TITLE,"The Missing Bar"]:
		return EAST_BERTH
	if tracked==orders.BELLS:
		return WEST_BERTH if orders.destination(self)==COTTAGE_DOOR else EAST_BERTH
	if tracked==fields.FRIEND:
		return EAST_BERTH
	if tracked in [fields.TITLE,bakery.DOZEN,bakery.SLATE,bakery.griddle.TITLE,kitchen.EARLY]:
		return WEST_BERTH
	if tracked==works.TITLE:
		return EAST_BERTH if works.target(self)==Civic.MERCHANT else WEST_BERTH
	if tracked==Bell.TITLE:
		return WEST_BERTH if bell_case==3 else EAST_BERTH
	if tracked in [coast_trip.CALL,coast_trip.window.TITLE]:
		return BEACON_BERTH
	if tracked==coast_trip.TITLE:
		return WEST_BERTH if coast_trip.step==3 and loaves==0 else BEACON_BERTH
	if mournes.tracking != "":
		return WEST_BERTH if mournes.destination(mournes.tracking) == mournes.GULL else EAST_BERTH
	if book.current(self)=="Tea on Willow Bank" and orders.invitation:
		return Chapter.BERTH if (jam>0 or berries>=3) and loaves>0 else WEST_BERTH
	if book.current(self) == "Bread round":
		if bakery.shift_goal(self).is_finite():
			return WEST_BERTH
		return _order_berth()
	if _mystery() and book.current(self) != "The Friday Post":
		return _rowan_route()[0]
	match chapter.step:
		Chapter.Step.OVEN:
			return WEST_BERTH if loaves == 0 else EAST_BERTH
		Chapter.Step.SIGNAL:
			return BEACON_BERTH
		Chapter.Step.LETTER, Chapter.Step.ROUND, Chapter.Step.HOMEWARD:
			return Chapter.BERTH
		Chapter.Step.REOPENED:
			if _post_active():
				if post.step == Post.Step.CAFE:
					return EAST_BERTH
				return WEST_BERTH if post.step == Post.Step.SHOP or post.collected else Chapter.BERTH
			return _order_berth()
	return EAST_BERTH


func _chapter_goal(remote := false) -> Vector2:
	if tracked==seals.TITLE:
		return seals.PIER if remote else _boarding_point()
	if festival.guided(self):
		return festival.target(self) if remote else _boarding_point()
	if fog.active(self):
		return fog.MARKS[fog.lit] if remote else _boarding_point()
	var berth := _objective_berth()
	if not berth.is_finite():
		return Vector2.INF
	if not remote and docked_berth != berth:
		return _boarding_point()
	if legacy.pending():
		return COTTAGE_DOOR
	if tracked==festival.CINEMA:
		return festival.cinema_goal(self)
	if tracked==orders.TIN:
		return orders.PIER if orders.tin==1 else GARAGE
	if tracked==sunday.TITLE:
		return sunday.goal(self)
	if tracked==catches.TITLE:
		return catches.route(self)[1]
	if tracked==letters.TITLE:
		return letters.goal(self)
	if tracked==penny.TITLE:
		return penny.goal(self)
	if tracked==tape.TITLE:
		return tape.target(self)
	if book.current(self) in festival.TASKS:
		return festival.target(self)
	if book.current(self)==petition.TITLE:
		return petition.route(self)[1]
	if tracked==Town.SESSION:
		return COTTAGE_DOOR if loaves<2 else Town.DOORS[0]
	if tracked==library.TITLE:
		return Civic.SCHOOL if library.step else Town.DOORS[2]
	if tracked==Town.EWE:
		return Town.ewe_pose(self)[0] if ewe_step==1 else Town.DOORS[1]
	if tracked==kitchen.EARLY:
		return COTTAGE_DOOR
	if tracked==bakery.SLATE:
		return bakery.BOOK
	if tracked==bakery.DOZEN:
		return bakery.dozen_goal(self)
	if tracked==bakery.griddle.TITLE:
		return COTTAGE_DOOR if bakery.griddle.parcel else bakery.griddle.AT
	if tracked=="The Missing Bar":
		return Town.DOORS[0] if linen.scrap else linen.CAT
	if tracked==linen.TITLE:
		return linen.STOPS[linen.stop] if driving else van
	if tracked==orders.BELLS:
		return orders.destination(self)
	if tracked==fields.FRIEND:
		return fields.SCHOOL_BOX
	if tracked==fields.TITLE:
		return fields.PUMP if fields.claimed else fields.SIGN
	if tracked==works.TITLE:
		return works.target(self)
	if tracked==Bell.TITLE:
		return Bell.target(bell_case)
	if tracked==coast_trip.window.TITLE:
		return BEACON_DOOR
	if tracked==coast_trip.CALL:
		return coast_trip.PHONE
	if tracked==coast_trip.TITLE:
		return coast_trip.goal(self)
	if mournes.tracking != "":
		return mournes.destination(mournes.tracking)
	if book.current(self)=="Tea on Willow Bank" and orders.invitation:
		return _tea_goal()
	if book.current(self) == "Bread round":
		if bakery.shift_goal(self).is_finite():
			return bakery.shift_goal(self)
		return _order_goal(berth)
	if _mystery() and book.current(self) != "The Friday Post":
		return _rowan_route()[1]
	match chapter.step:
		Chapter.Step.REOPENED:
			if _post_active():
				if post.step == Post.Step.CAFE:
					return CAFE_DOOR
				if post.step == Post.Step.BELL:
					return Chapter.BELL
				return SHOP_DOOR if post.step == Post.Step.SHOP or post.collected else Chapter.POSTBOX
			return _order_goal(berth)
		Chapter.Step.BROKEN:
			return GARAGE
		Chapter.Step.OVEN:
			if loaves > 0:
				return Chapter.UNA
			return _bread_source()
		Chapter.Step.SIGNAL:
			return BEACON_DOOR
		Chapter.Step.LETTER:
			return Chapter.ROSIE
		Chapter.Step.ROUND:
			return Chapter.POSTBOX
		Chapter.Step.HOMEWARD:
			return Chapter.BELL
	return CAFE_DOOR


func _at_van() -> bool:
	return van_owned and stage==Stage.EXPLORE and room==Room.OUTSIDE and not riding and not driving and player.distance_to(van)<14


func _local_action() -> String:
	if stage == Stage.SAILING or _dialogue_open():
		return ""
	if riding:
		return "Dismount bike"
	if _at_van():
		return "Drive van"
	if driving:
		if player.distance_to(CAFE_DOOR) < 38 or player.distance_to(_boarding_point()) < 42 or _near_resident(2, SALES, 33) or _near_resident(3, GARAGE, 33):
			return "Move clear to park"
		return "Park the van"
	if room==Room.OUTSIDE and stage in [Stage.WALK_TO_PIER,Stage.READY_TO_BOARD,Stage.EXPLORE]:
		if _at_cottage_door():
			return ""
		if stage!=Stage.EXPLORE and player.distance_to(Town.position(13,minutes))<28 and player.distance_to(FLOUR)>28 and _home_action()=="":
			return "Talk to Bert"
	if room==Room.OUTSIDE and stage==Stage.EXPLORE:
		var greeting := Town.prompt(self)
		# Owen walks past the Hazel Wood bushes. C/Y still starts a chat.
		if greeting.begins_with("Talk to ") and equipped==Kit.Tool.BARROW and _ripe_bush()>=0:
			return "Pick blackberries"
		if greeting!="":
			return greeting
	if player.distance_to(CAFE_DOOR) <= 27:
		return "Enter the café"
	if player.distance_to(SALES) < 31:
		return "Talk to Finn" if van_owned else "Buy delivery van · 45 coins"
	if player.distance_to(GARAGE) < 33:
		return ("Repair van · 1 coin" if book.close_to("Bríd") else "Repair van · 3 coins") if mileage >= _service_limit() else "Talk to Bríd"
	if player.distance_to(VillageLife.pose(2,minutes)[0]) < 22:
		return "Talk to Finn"
	if player.distance_to(_neighbour_pose(3)[0]) < 22:
		return "Talk to Bríd"
	if _near_resident(5, Chapter.UNA, 25):
		return "Talk to Una"
	if equipped == Kit.Tool.ROD and _by_water():
		if cast_time >= 0.0:
			return "Reel in!" if cast_time >= bite_at else "Wait for a splash"
		return "Cast line  •  Left to stow"
	if equipped==Kit.Tool.CAN and book.close_to("Owen") and woods.fresh_stump(player,minutes).is_finite():
		return "Water stump  •  Save 7 days"
	if _ripe_bush() >= 0:
		return "Pick blackberries"
	if woods.nearby(player, false).is_finite():
		return "Chop tree"
	return ""


func _interact() -> void:
	if chapter.playing():
		_advance_scene()
		return
	if conversation!="" and speaker==mournes.VIEWFINDER and mournes.frame==1:
		mournes.snap(self)
		return
	if not conversation.is_empty():
		book.chatting=""
		conversation = ""
		return
	if room != Room.OUTSIDE and not _dialogue_open():
		_inside_interaction()
		return
	if stage!=Stage.SAILING and cast_time>=0 and equipped==Kit.Tool.ROD and _by_water():
		_fish()
		return
	var quest_action := _chapter_action()
	if not quest_action.is_empty():
		_chapter_interact(quest_action)
		return
	var action := _local_action()
	if not action.is_empty():
		if Town.street_action(self,action):
			return
		match action:
			"Enter the café":
				_enter(Room.CAFE)
			"Park the van":
				driving = false
				van = player
				for offset in [Vector2(0,17),Vector2(-28,2),Vector2(28,2),Vector2(0,-20)]:
					if _can_walk(van+offset):
						player=van+offset
						break
			"Dismount bike":
				_toggle_bike()
			"Drive van":
				driving = true
				player=van
				equipped=Kit.Tool.NONE
				cast_time=-1
			"Talk to Finn":
				_talk("FINN  /  EASTSHORE MOTORS", "That wee van will carry a fair few loaves.")
			"Buy delivery van · 45 coins":
				if _pay(45):
					van_owned = true
					if tracked=="":
						tracked=linen.TITLE
					_talk("FINN  /  EASTSHORE MOTORS", "There's your keys. She's parked at the right of the showroom. Bríd's next door if she gives you bother.")
				else:
					_talk("FINN  /  EASTSHORE MOTORS", "Forty-five coins for the wee bread van. Call back any time.")
			"Repair van · 3 coins", "Repair van · 1 coin":
				if _pay(1 if book.close_to("Bríd") else 3):
					mileage = 0
					_talk("BRÍD  /  GARAGE", "She's running sweet as a nut again.")
			"Talk to Bríd":
				_talk("BRÍD  /  GARAGE", "If the van starts crawling, I'll sort it for three coins.")
			"Talk to Una":
				_talk("UNA", "Your grandad used to bring us a warm loaf every Friday.")
			"Pick blackberries":
				_pick()
			"Water stump  •  Save 7 days":
				woods.water_stump(self)
			"Chop tree":
				_chop()
			"Cast line  •  Left to stow", "Reel in!", "Wait for a splash":
				_fish()
		return
	if not _home_action().is_empty():
		if player.distance_to(OVEN) <= 19.0:
			_bake()
		elif player.distance_to(QUERN) <= 19.0:
			if wheat > 0:
				wheat -= 1
				flour_bags += 1
				_show_notice("Ground one bag of flour")
		elif fields.prompt(self) in [fields.INSPECT,fields.CLAIM,fields.LESSON,fields.SAVE_SEED]:
			fields.signpost(self)
		elif fields.near(self)>=0:
			fields.tend(self,fields.near(self))
		elif player.distance_to(WOODPILE) <= 23.0 and wood_remaining > 0:
			if equipped != Kit.Tool.AXE:
				_show_notice("Down arrow for the axe")
			elif _space():
				sound.play("chop")
				wood_remaining -= 1
				wood += 1
				swing_time = 0.25
				_show_notice("Split a log")
		elif _at_cottage_door():
			if legacy.step < legacy.Step.KEY:
				_talk("THE COTTAGE","The cottage seems locked. I wonder how we get inside." if legacy.step==legacy.Step.LOCKED else "That envelope Maeve gave me feels heavy. I should open my backpack with B.")
				return
			if legacy.step == legacy.Step.KEY:
				legacy.step = legacy.Step.NOTE
				sound.play("bell",0.35)
			_enter(Room.HOME)
		elif _near_resident(8,SHOP_DOOR,23):
			return_stage = stage
			shop_selection = 0
			deferred_loaves = 0
			trade_count = 1
			notice_time = 0.0
			book.greet("Niall",_day())
			stage = Stage.SHOP_MENU if met_niall else Stage.SHOP_SCENE
			dialogue_line = 0
		return
	match stage:
		Stage.INTRO:
			memory.advance(self)
			if dialogue_line == INTRO_LINES.size()+memory.LINE_COUNT:
				stage = Stage.WALK_TO_PIER
		Stage.WALK_TO_PIER:
			if player.distance_to(FLOUR) <= 28.0:
				stage = Stage.READY_TO_BOARD
		Stage.READY_TO_BOARD:
			if player.distance_to(Vector2(316, 289)) <= 28.0:
				stage = Stage.SAILING
		Stage.SAILING:
			if seals.near(self):
				seals.look(self)
			elif fog.near(self):
				fog.light(self)
			elif _dock_ready():
				sound.play("bell", 0.5)
				wake.clear()
				docked_berth = _destination()
				ferry = docked_berth
				velocity = Vector2.ZERO
				player = _boarding_point()
				stage = Stage.EXPLORE if cafe_open else Stage.WALK_TO_CAFE
				seals.dock(self)
		Stage.CAFE_CUTSCENE:
			dialogue_line += 1
			if dialogue_line == CAFE_LINES.size():
				stage = Stage.EXPLORE
		Stage.EXPLORE:
			if player.distance_to(_boarding_point()) <= 24.0:
				stage = Stage.SAILING
				linen.sail(self)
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


func _service_limit() -> int:
	return 6000 if book.close_to("Finn") else 4800


func _sale_price() -> int:
	return LOAF_PRICE+int(book.close_to("Niall"))+bakery.stamp_bonus(_day())


func _lot_price() -> int:
	# Only one loaf per day can earn the window premium.
	if shop_selection==3:
		return trade_count*(_sale_price()-bakery.stamp_bonus(_day()))+bakery.stamp_bonus(_day())
	var prices: Array=[FLOUR_PRICE,YEAST_PRICE,SEED_PRICE,0,catches.price(),2,1,1,BIKE_PRICE,kitchen.JAM_PRICE]
	return prices[shop_selection]*trade_count


func _trade() -> void:
	if shop_selection == -1:
		if chapter.step!=Chapter.Step.REOPENED:
			return
		var list := orders.shopping(self,deferred_loaves)
		if list==Vector2i.ZERO:
			_show_notice("No more ingredients needed for today's round")
		elif _space(list.x+list.y) and _pay(orders.quote(self,list)):
			flour_bags+=list.x
			yeast+=list.y
			deferred_loaves=0
			_show_notice("Packed %d flour and %d yeast for the round" % [list.x,list.y])
		return
	if shop_selection < 3 and not _space(trade_count):
		return
	match shop_selection:
		0,1,2:
			if _pay(_lot_price()):
				var item: String=["flour_bags","yeast","seeds"][shop_selection]
				set(item,get(item)+trade_count)
				trade_count=1
		3:
			if loaves >= trade_count:
				loaves -= trade_count
				sound.play("till", 0.55)
				var price := _lot_price()
				coins += price
				if bakery.stamp_bonus(_day()):
					bakery.stamp_day=_day()
					_show_notice("Window loaf sold for %d coins"%price)
				else:
					_show_notice("Loaf sold for %d coins"%price)
				if trade_count>1:
					_show_notice("Sold %d loaves for %d coins"%[trade_count,price])
				trade_count=1
			else:
				_show_notice("Bring a baked loaf to sell" if not loaves else "Only %d in your bag"%loaves)
		4:
			_sell("fish", "trout", catches.price())
		5:
			_sell("berries", "berries", 2)
		6:
			_sell("wood", "wood", 1)
		7:
			_sell(SPARES[spare_item], SPARE_NAMES[spare_item], 1)
		8:
			if bike_owned:
				_show_notice("Already yours   •   R / RB to ride")
			elif _pay(BIKE_PRICE):
				bike_owned = true
				if chapter.step==Chapter.Step.REOPENED and tracked in ["","Bread round"] and not pin and mournes.tracking=="":
					tracked=orders.BELLS
				_show_notice("Bike bought   •   R / RB to ride")
		9:
			_sell("jam","blackberry jam",kitchen.JAM_PRICE)
		10:
			notice_time = 0.0
			stage = return_stage


func _sell(item: String, caption: String, price: int) -> void:
	if get(item) >= trade_count:
		set(item, get(item) - trade_count)
		sound.play("till", 0.55)
		coins += price*trade_count
		_show_notice("Sold %s   +%d" % [caption,price*trade_count])
		trade_count=1
	else:
		_show_notice("No %s to sell" % caption if not get(item) else "Only %d in your bag"%get(item))


func _pay(price: int) -> bool:
	if coins < price:
		_show_notice("You need %d more coins" % (price - coins))
		return false
	sound.play("till", 0.55)
	coins -= price
	_show_notice("Bought for %d coins" % price)
	return true


func _tend_wheat() -> void:
	fields.tend(self,0)


func _grow_wheat(delta: float) -> void:
	fields.grow(self,delta)


func _enter(destination: Room) -> void:
	room = destination
	inside = Vector2(240, 174)
	walk_direction = Vector2.UP
	_update_camera(0, true)


func _draw_interior() -> void:
	if room==Room.SCHOOL:
		Civic.classroom(self)
		return
	if room>=Room.PUB:
		Town.interior(self)
		return
	var source_y := 0 if room == Room.HOME else 627
	draw_texture_rect_region(INTERIORS, Rect2(0, 0, 480, 188), Rect2(0, source_y, 1254, 627))
	if room == Room.CAFE:
		_draw_resident(1)
	elif burn_time <= 0:
		draw_rect(Rect2(180, 59, 29, 15), Color("#251c20e5"))
	if room==Room.HOME:
		for i in 2:
			if festival.keepsakes & (1<<i):
				var shelf := Vector2(165+i*56,54)
				draw_rect(Rect2(shelf-Vector2(10,0),Vector2(20,3)),Color("#452632"))
				draw_rect(Rect2(shelf-Vector2(10,0),Vector2(20,1)),Color("#cc854b"))
				festival.token(self,shelf,i==1)
	if room==Room.HOME and festival.keepsakes & 8:
		draw_rect(Rect2(232,54,23,3),Color("#452632"))
		draw_rect(Rect2(232,54,23,1),Color("#cc854b"))
		festival.flag(self,Vector2(244,50),GOLD)
	if room==Room.HOME and festival.keepsakes & 4:
		festival.ribbon(self,Vector2(146,49))
	if room==Room.HOME and bell_case==5:
		draw_rect(Rect2(190,24,8,11),Color("#257869"))
		draw_circle(Vector2(194,37),6,GOLD)
		draw_circle(Vector2(194,37),3,IVORY)
	if room==Room.HOME:
		kitchen.draw(self)
		Family.decorate(self)
		if mournes.frame==4:
			mournes.bedside(self)
	if room==Room.HOME and tape.step>=4:
		tape.desk(self)
	if room==Room.HOME and legacy.step==legacy.Step.NOTE:
		legacy.desk(self)
	if room == Room.HOME and tired:
		for i in 3:
			var drift := roundf(sin(time * 2 + i) * 1.5)
			var pos := Vector2(32 + 8*i, 91 - 7*i + drift)
			draw_string(ThemeDB.fallback_font, pos + Vector2(1,1), "Z", HORIZONTAL_ALIGNMENT_LEFT, -1, 9 + i, INK)
			draw_string(ThemeDB.fallback_font, pos, "Z", HORIZONTAL_ALIGNMENT_LEFT, -1, 9 + i, IVORY)
	Family.draw(self)
	_draw_person(inside)


func _draw() -> void:
	if screen == Screen.TITLE:
		return
	if room != Room.OUTSIDE:
		_draw_interior()
		return
	draw_rect(WORLD.grow(300), INK)
	_terrain(_visible_area(), Vector2(0, 627), Color("#b6d5db"))
	_draw_water()
	for area: Rect2 in ISLANDS:
		_draw_land(area)
	_draw_roads()
	works.draw_stream(self)
	mournes.draw(self)
	if lost.unlocked() and _visible_area().intersects(Lost.ISLAND.grow(150)):
		_draw_land(Lost.ISLAND)
		for path: Rect2 in Lost.PATHS:
			_draw_path(path)
		_draw_pier(Lost.PIER)
		lost.draw(self)
	_draw_pier(WEST_PIER)
	_draw_pier(EAST_PIER)
	_draw_beacon_island()
	coast_trip.draw(self)
	petition.board(self)
	_draw_pier(Chapter.PIER)
	chapter.draw_landing(self, chapter.step == Chapter.Step.REOPENED)
	if chapter.scene in ["bell","post_run"]:
		_scene_actor(Chapter.ROSIE, 4, Vector2(-89,-44), 0)
	else:
		_scene_actor(Chapter.ROSIE, 4, Vector2(-17,9), 1)
	_draw_cafe()
	_draw_village()
	_draw_trees()
	Town.draw(self)
	festival.draw(self)
	if penny.step==2:
		penny.boat(self,penny.LAUNCH-Vector2(12,5),0.8)
	Civic.draw(self)
	Bell.clues(self)
	var garden_visible := _visible_area().intersects(Family.GARDEN_VIEW)
	if garden_visible:
		Family.fence(self)
	_draw_home_island()
	_draw_resident(8)
	works.cottage(self)
	fog.window_lights(self)
	_draw_bakery_landmarks()
	bakery.draw_shop(self)
	if garden_visible:
		Family.draw(self)
	letters.draw(self)
	orders.draw_tin(self)
	Town.draw_walkers(self)
	fog.draw(self)
	seals.draw(self)
	_draw_ferry()
	if chapter.scene == "storm" and chapter.current()[2] in ["rope","hand"]:
		var end := ferry + Vector2(-172, 40)
		var dip := 26.0 * (1.0 - smoothstep(0.0,1.3,chapter.elapsed))
		for j in 17:
			var start := ferry.lerp(end, j / 17.0)
			var stop := ferry.lerp(end, (j+1) / 17.0)
			start.y += sin(j / 17.0 * PI) * dip
			stop.y += sin((j+1) / 17.0 * PI) * dip
			draw_line(start,stop,Color("#edc383"),1.8)
	_draw_motor_row()
	linen.draw(self)
	if stage == Stage.WALK_TO_PIER:
		_draw_crate(FLOUR)
	if driving or stage==Stage.SAILING or player.y>=van.y:
		_draw_delivery_van()
	if stage != Stage.SAILING and not driving:
		_draw_person(player)
		if player.y<van.y:
			_draw_delivery_van()
	if not chapter.playing():
		_draw_goal()


func _draw_overlay() -> void:
	if quit_row>=0:
		PauseBoard.quit_prompt(self)
		return
	if memory.replay_line>=0:
		memory.draw(self)
		return
	_draw_contents()
	if not interruption.is_empty():
		overlay.draw_rect(Rect2(0,0,960,540),Color("#08151dbb"))
		overlay.draw_rect(Rect2(222,192,516,156),INK)
		overlay.draw_rect(Rect2(222,192,516,156),GOLD,false,2)
		_label(Vector2(259,239),"PAUSED",24,GOLD)
		_label(Vector2(259,277),interruption,19,IVORY)
		_label(Vector2(259,316),"E or Esc    /    A or Start     •     Resume",17,PauseBoard.MINT)
		return
	if _replaying():
		_draw_cutscene()
		return
	if screen==Screen.PAUSE and book.page!="Controls":
		PauseBoard.tabs(self)


func _draw_contents() -> void:
	if cupboard.opened:
		cupboard.draw(self)
		return
	if statement.opened:
		statement.draw(self)
		return
	if works.opened:
		works.board(self)
		return
	if legacy.reading:
		legacy.draw_note(self)
		return
	if screen==Screen.PAUSE and book.page=="Controls":
		PauseBoard.controls(self)
		return
	if screen == Screen.PAUSE and book.page == "Bakery":
		bakery.draw(self)
		return
	if screen == Screen.PAUSE and book.page != "":
		book.draw(self)
		return
	if room == Room.OUTSIDE and screen == Screen.PLAY:
		_atmosphere()
	if sleep_prompt:
		_draw_sleep_prompt()
		return
	if season_prompt:
		_draw_season_prompt()
		return
	if bag_open:
		if catches.opened:
			catches.draw(self)
			return
		Kit.backpack(overlay, _items(), berries, equipped, input_hint.begins_with("Stick"),legacy.step>0,sunday.recipe())
		if not legacy.showing_key:
			_label(Vector2(685,475),"X   Catch book" if input_hint.begins_with("Stick") else "J   Catch book",16,GOLD)
		if legacy.step>0:
			legacy.draw_pocket(self,input_hint.begins_with("Stick"))
		return
	if journal_open:
		_draw_journal()
		return
	if map_open:
		_draw_chart()
		return
	if screen == Screen.TITLE:
		_draw_title()
		return
	if screen == Screen.SLOTS or screen == Screen.CHARACTER:
		overlay.draw_texture_rect(TitleCard.MORNING,Rect2(0,0,960,540),false)
		if screen == Screen.SLOTS:
			_draw_game_menu()
		else:
			_draw_character_setup()
		return
	if stage == Stage.INTRO and screen == Screen.PLAY:
		_draw_intro()
		return
	if chapter.playing() and screen == Screen.PLAY:
		_draw_cutscene()
		return
	if wake_fade > 0.0 and screen == Screen.PLAY:
		overlay.draw_rect(Rect2(0,0,960,540), Color(0.03,0.06,0.12,wake_fade))
	if stage!=Stage.SHOP_MENU:
		_draw_hud()
	if screen == Screen.PLAY and room == Room.OUTSIDE and not _dialogue_open():
		_draw_offscreen_goal()
	if screen != Screen.PLAY:
		_draw_game_menu()
		return
	if not conversation.is_empty():
		if speaker in [mournes.VIEWFINDER,mournes.PRINT_TITLE,mournes.ALBUM,mournes.SHUTTER]:
			mournes.photo(self,speaker in [mournes.PRINT_TITLE,mournes.ALBUM])
		_draw_story(speaker, conversation)
		return
	match stage:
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
	LoughLife.draw(self,visible_area)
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
	if stage == Stage.SAILING:
		for i in wake.size():
			var froth: Vector4 = wake[i]
			var alpha := maxf(0.0,1.0-froth.z / 1.15)
			var pos := Vector2(froth.x,froth.y) + Vector2.from_angle(froth.w) * froth.z * 16.0
			draw_rect(Rect2(pos.round(),Vector2(3+floorf(froth.z*3),2)),Color(0.82,1,1,alpha*0.67))
			if i % 2 == 0:
				draw_rect(Rect2(pos.round()+Vector2(3,-2),Vector2(2,1)), Color(0.6,0.96,1,alpha*0.58))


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
	# Inland, consecutive four-pixel coastline strips share one grass surface.
	var grass_start := first
	for y in range(first, last, 4):
		var banks := _coast(area, y)
		if banks.x < view.position.x-16 and banks.y > view.end.x+16:
			continue
		if y>grass_start:
			_draw_grass_band(view,grass_start,y)
		grass_start=y+4
		var strip := Rect2(banks.x, y, banks.y - banks.x, 4)
		draw_rect(strip.grow_individual(11, 0, 11, 0), Color("#61cebf88"))
		draw_rect(strip.grow_individual(5, 0, 5, 0), Color("#a8865e"))
		draw_rect(strip.grow_individual(2, 0, 2, 0), Color("#dfbf7c"))
		if posmod(y, 28) == 0:
			var ebb := sin(time*1.6 + y*0.12)
			for side: int in [-1,1]:
				var edge := banks.x if side < 0 else banks.y
				var foam := Vector2(edge + side * (11.0+roundf(4.0*ebb)),y)
				draw_rect(Rect2(foam,Vector2(2,7)),Color(0.8,1,1,0.33+0.17*ebb))
				draw_rect(Rect2(foam+Vector2(2*side,7),Vector2(1,3)),Color("#c1f3eb4f"))
		if strip.intersects(view):
			_terrain(strip.intersection(view), Vector2.ZERO, Color("#d9e4d5"))
	if last>grass_start:
		_draw_grass_band(view,grass_start,last)


func _draw_grass_band(view: Rect2, top: int, bottom: int) -> void:
	var band := Rect2(view.position.x,top,view.size.x,bottom-top).intersection(view)
	_terrain(band,Vector2.ZERO,Color("#d9e4d5"))


const ROADS := [
	Rect2(818, 850, 23, 289), Rect2(733, 987, 110, 21), Rect2(821, 1041, 174, 23), Rect2(822, 1114, 157, 22),
	Rect2(-941, 267, 1199, 36), Rect2(104, 290, 35, 70), Rect2(-521, 238, 22, 45),
	Rect2(179, 197, 24, 85), Rect2(190, 291, 22, 81), Rect2(70, 352, 121, 20),
	Rect2(70, 364, 20, 27), Rect2(149, 365, 20, 30), Rect2(-369, -193, 25, 1004),
	Rect2(-842, 651, 759, 23), Rect2(1374, 209, 50, 22), Rect2(1401, 210, 23, 66),
	Rect2(1401, 254, 1364, 52), Rect2(1780, 192, 26, 80), Rect2(2053, 192, 24, 80),
	Rect2(2350, 192, 25, 78), Rect2(1930, -224, 48, 1112), Rect2(1942, -81, 582, 54), Rect2(1655, 562, 1050, 49),
	Rect2(1852, 536, 24, 39), Rect2(2132, 536, 24, 39), Rect2(2571, 536, 24, 39),
	Rect2(766, -617, 26, 348), Rect2(482, -486, 606, 22), Rect2(565, -974, 22, 507),
	Rect2(566, -974, 410, 23)
] + Town.EXTENSIONS + Civic.ROADS


func _reserved(point: Vector2) -> bool:
	if fields.AREA.has_point(point):
		return true
	if Repairs.STREAM.grow(29).has_point(point) or Civic.reserved(point) or Town.reserved(point) or Rect2(-615,82,252,185).has_point(point):
		return true
	if Rect2(521,-1175,528,249).has_point(point):
		return true
	if Rect2(-315,74,310,197).has_point(point) or Rect2(1870,-510,590,295).has_point(point):
		return true
	if Rect2(632, 804, 450, 358).has_point(point):
		return true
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
	var view := _visible_area().grow(6)
	if not area.intersects(view):
		return
	var dirt := Vector2(627, 0)
	var part := area.intersection(view)
	_terrain(part, dirt)
	# Keep the ragged edges aligned to the road, even as the camera scrolls.
	var first := area.position+((part.position-area.position)/4.0).floor()*4
	for x in range(int(first.x), ceili(part.end.x), 4):
		var depth := 1 + posmod(x * 17, 5)
		if area.position.y>=view.position.y:
			_terrain(Rect2(x, area.position.y - depth, 4, depth), dirt)
		if area.end.y<=view.end.y and depth<5:
			_terrain(Rect2(x, area.end.y, 4, 5 - depth), dirt)
	for y in range(int(first.y), ceili(part.end.y), 4):
		var depth := 1 + posmod(y * 7, 5)
		if area.position.x>=view.position.x:
			_terrain(Rect2(area.position.x - depth, y, depth, 4), dirt)
		if area.end.x<=view.end.x:
			_terrain(Rect2(area.end.x, y, depth, 4), dirt)


func _draw_pier(area: Rect2) -> void:
	draw_rect(Rect2(area.position + Vector2(0, 6), area.size), Color("#133c536e"))
	if area == BEACON_PIER or area == Chapter.PIER or area == Lost.PIER:
		draw_set_transform(area.get_center(), PI / 2)
		draw_texture_rect_region(HARBOUR, Rect2(-area.size.y / 2.0 - 3, -22, area.size.y + 6, 44), PIER_ART)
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
	var ruined := chapter.damaged() or (chapter.scene == "storm" and chapter.beat >= 4)
	if ruined:
		# Leave the top of the left chimney missing but keep the roofline.
		draw_texture_rect_region(VILLAGE, Rect2(1424,133,161,121), Rect2(14,85,518,427), Color("#dbcddd"))
		draw_texture_rect_region(VILLAGE, Rect2(1470,113,115,20), Rect2(162,14,370,71), Color("#dbcddd"))
		_draw_storm_damage()
	else:
		var tint := Color.WHITE if cafe_open else Color("#dbcddd")
		draw_texture_rect_region(VILLAGE, Rect2(1424,113,161,141), Rect2(14,14,518,498), tint)
		if cafe_open:
			if post.light_on(minutes):
				post.lamp(self)
			for x in [1469, 1538]:
				draw_circle(Vector2(x,223), 20, Color("#ffcb5b45"))
			for i in 6:
				var rise := fposmod(time * 10 + i * 7, 42)
				var drift := rise * 0.45 + sin(time * 2 + rise * 0.19) * 2
				draw_circle(Vector2(1457 + drift,116 - rise), 2 + rise * 0.13, Color(1,0.97,0.89,0.68 - rise * 0.016))
	if chapter.scene == "storm":
		_scene_actor(CAFE_DOOR + Vector2(0,-11), 1, Vector2(25,11), 0)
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
	# Allow the tallest willow to rotate all the way down during a chop.
	var canopy := _visible_area().grow(150)
	for point: Vector2 in Woodland.HOME + Woodland.WILLOWS:
		if canopy.has_point(point):
			_draw_tree(point)


func _draw_tree(point: Vector2) -> void:
	var willow := point in Woodland.WILLOWS
	var rowan := Woodland.ROWANS.find(point)
	var size := 46 + posmod(int(point.x), 24)
	var tint := Color.WHITE
	var scale_factor := woods.growth(point,minutes)
	if scale_factor>0.0 and scale_factor<1.0:
		draw_set_transform(point,0,Vector2.ONE*scale_factor)
		point = Vector2.ZERO
	elif scale_factor==0.0:
		_sprite_pixels(self,point-Vector2(9,5),[
			"....##########....",
			"...#yyyyyyyyyy#...",
			"..#yyrrrrrrryyy#..",
			"..#yryyrrryyryy#..",
			"..#yyrrrrrrryyy#..",
			"..#bbyyyyyyyybb#..",
			"..#dbbbrbbbrbbd#..",
			".#dbbrbdbrrbdbbd#.",
			"#dbbrrbdbbrbbdbbd#",
			"###ddbb##ddbbdd###",
			"...###....####...."
		], {"#":Color("#482832"),"y":Color("#f8c679"),"r":Color("#bf763f"),"b":Color("#8b4e31"),"d":Color("#65372e")},false)
		if woods.falling != point or woods.fall_time <= 0:
			return
		var progress := 1.0 - woods.fall_time / 0.38
		draw_set_transform(point, progress * progress * 1.5)
		tint.a = 1.0 - progress * progress
		point = Vector2.ZERO
	elif woods.notched == point:
		point.x += roundf(2 * sin(swing_time * 52) * swing_time / 0.25)
	if rowan >= 0:
		lost.sprite(self,2,point,121 if rowan == 0 else 103,tint)
	elif willow:
		draw_texture_rect_region(Chapter.LANDING_ART, Rect2(point - Vector2(69,128), Vector2(138,128)), Rect2(14,517,509,480), tint)
	else:
		var base := point + Vector2(0, 11)
		draw_texture_rect_region(HARBOUR, Rect2(base - Vector2(size * 0.5, size), Vector2(size, size)), TREE_ART, tint)
	if scale_factor<1.0 or tint.a < 1 or woods.fall_time > 0:
		draw_set_transform(Vector2.ZERO)


func _draw_home_island() -> void:
	for bed: Rect2 in [Rect2(-559, 235, 33, 15), Rect2(-491, 237, 25, 14), Rect2(206, 240, 35, 23), Rect2(154, 302, 27, 20)]:
		_terrain(bed, Vector2(627, 627))
	draw_texture_rect_region(Chapter.LANDING_ART,Rect2(Bell.SHED-Vector2(39,76),Vector2(78,68)),Rect2(20,18,519,475))
	draw_texture_rect_region(HARBOUR, Rect2(-564, 145, 109, 100), COTTAGE_ART)
	bakery.draw_hamper(self)
	draw_texture_rect_region(HARBOUR, Rect2(140, 109, 109, 92), SHOP_ART)
	if bakery.stamp and bakery.stamp_day==_day():
		Family.bag(self,self,Vector2(216,168),0.5,bakery.stamp)
	if burn_time > 0.0:
		for i in range(4):
			var rise := fposmod(time * 12.0 + i * 8.0, 32.0)
			var drift := sin(time + i) * 3.0 + rise * 0.3
			draw_circle(Vector2(-473.0 + drift, 151.0 - rise), 3.0 + rise * 0.09, Color(0.9, 0.91, 0.84, 0.65 - rise * 0.015))
	draw_texture_rect_region(FARM, Rect2(183, 334, 44, 36), Rect2(526, 211, 442, 345))
	if not bike_owned:
		draw_texture_rect_region(FARM, Rect2(211, 198, 35, 28), Rect2(1028, 134, 469, 390))


func _draw_bakery_landmarks() -> void:
	draw_texture_rect_region(HARBOUR, Rect2(-470, 201, 32, 36), OVEN_ART)
	fields.bed(self,WHEAT_PLOT,0)
	fields.draw(self)
	fields.planter(self)
	draw_texture_rect_region(FARM, Rect2(123, 336, 65, 79), Rect2(45, 25, 436, 541))
	bakery.draw_basket(self)
	bakery.ledger(self)


func _draw_motor_row() -> void:
	draw_texture_rect_region(MOTORS, Rect2(2070, -225, 181, 134), Rect2(20, 73, 505, 405))
	draw_texture_rect_region(MOTORS, Rect2(2300, -231, 180, 141), Rect2(529, 47, 496, 430))
	_draw_resident(2)
	_scene_actor(GARAGE, 3, Vector2(-21,14), 0)
	_scene_actor(Chapter.UNA, 5, Vector2(21,8), 0)
	var view := _visible_area().grow(55)
	for i in bushes.size():
		var spot := bushes[i]
		if view.has_point(spot):
			draw_texture_rect_region(VILLAGE, Rect2(spot - Vector2(18,26),Vector2(36,28)), Rect2(1026,645,497,362))
			if _has_berries(i) or (pick_time > 0 and spot == pick_at):
				for fruit: Vector2 in [Vector2(-10,-9),Vector2(-5,-17),Vector2(3,-10),Vector2(10,-7),Vector2(4,-21)]:
					var at := spot + fruit
					if spot == pick_at and pick_time > 0:
						var t := 1.0 - pick_time * 2.0
						at.y += t * t * 21
						at = at.lerp(player + Vector2(0,-8), smoothstep(0.55,1,t))
					Kit.icon(self, 11, Rect2(at.round()-Vector2(4,4),Vector2(9,9)))


func _draw_delivery_van() -> void:
	if not _visible_area().grow(60).has_point(van):
		return
	var side := absf(van_facing.x)>=absf(van_facing.y)
	draw_set_transform(van.round(),0,Vector2(-1 if side and van_facing.x<0 else 1,1))
	var width := 44 if side else 28
	draw_rect(Rect2(-width/2.0,3,width,4),Color("#37213158"))
	if side:
		draw_texture_rect_region(MOTORS,Rect2(-26,-31,52,38),Rect2(1080,142,408,297))
		if driving and walk_phase>0:
			for x in [-12,18]:
				var hub := Vector2(x,2)
				var spoke := Vector2.from_angle(mileage/5)*2
				draw_line(hub-spoke,hub+spoke,Color("#7e5248"),1)
		if driving:
			_van_driver(Vector2(7,-23),true)
	else:
		_van_end(van_facing.y<0)
	if driving and mileage>=_service_limit():
		for i in 3:
			var age := fposmod(time*1.1+i/3.0,1)
			draw_circle(Vector2(21 if side else 10,-8)-Vector2(8*age,age*36),2+age*4,Color(0.21,0.2,0.23,0.8-age*0.8))
	draw_set_transform(Vector2.ZERO)


func _van_driver(at: Vector2,side: bool) -> void:
	var colours := {"#":Color("#382433"),"f":Color("#e7a875"),"s":Color("#ffd09c"),
		"h":Color("#734030") if not hair_color else Color("#e5b963"),"t":TOP_COLORS[top_color]}
	var front := ["..####..",".#hhhh#.","#hhhhh#.","#hssssh#",".s#ss#s.",".fssssf.","..#ff#..",".#tttt#.","#t####t#"]
	var profile := ["..####..",".#hhhh#.","#hhhhh#.","#hhfsss.","#hhss#s.",".#hfsss#","..#fff..",".#ttt#..","..ttttff"]
	_sprite_pixels(self,at,profile if side else front,colours,false)
	draw_rect(Rect2(at,Vector2(8,9)),Color("#8cb8cd36"))


func _van_end(rear: bool) -> void:
	var edge := Color("#3d2932")
	var cream := Color("#edc889")
	var tan := Color("#bb8659")
	var chrome := Color("#8197a3")
	draw_rect(Rect2(-14,-30,28,31),edge)
	draw_rect(Rect2(-12,-31,24,2),edge)
	draw_rect(Rect2(-13,-28,26,17),cream)
	draw_rect(Rect2(-12,-30,24,2),Color("#ffedb6"))
	draw_rect(Rect2(-13,-27,26,1),tan)
	draw_rect(Rect2(-13,-26,2,15),Color("#ffdda1"))
	draw_rect(Rect2(11,-26,2,15),Color("#d59664"))
	draw_rect(Rect2(-10,-29,20,1),cream)
	draw_rect(Rect2(-13,-11,26,9),Color("#4b9191"))
	draw_rect(Rect2(-13,-11,26,1),Color("#90c9be"))
	draw_rect(Rect2(-13,-4,26,2),Color("#326471"))
	draw_rect(Rect2(-13,-10,1,6),Color("#a2d6c5"))
	draw_rect(Rect2(12,-10,1,6),Color("#275264"))
	draw_rect(Rect2(-15,-2,30,4),edge)
	draw_rect(Rect2(-14,-1,28,2),chrome)
	draw_rect(Rect2(-14,-1,28,1),Color("#d2e2da"))
	for x in ([-11,11] if rear else [0]):
		draw_rect(Rect2(x-3,2,6,5),edge)
		draw_rect(Rect2(x-2,2,3,4),Color("#383746"))
	if rear:
		for x in [-11,1]:
			draw_rect(Rect2(x,-24,10,12),tan,false,1)
		draw_rect(Rect2(-1,-26,1,22),tan)
		draw_rect(Rect2(1,-16,4,1),edge)
		_sprite_pixels(self,Vector2(-10,-23),["...yy..","..yy...","y..y.y.","yy.yyy.","..yy...","yy.y.yy",".yyyyy.","...y...","...y..."],{"y":Color("#bc6228")},false)
		draw_rect(Rect2(-5,-7,10,4),edge)
		draw_rect(Rect2(-4,-6,8,2),GOLD)
	else:
		draw_rect(Rect2(-12,-24,24,13),edge)
		draw_rect(Rect2(-11,-23,22,11),Color("#536577"))
		draw_rect(Rect2(-11,-23,22,2),Color("#3e3d49"))
		if driving:
			_van_driver(Vector2(-10,-21),false)
		for x in [-9,2]:
			draw_line(Vector2(x,-13),Vector2(x+6,-22),Color(chrome,0.55),2)
			draw_line(Vector2(x+3,-13),Vector2(x+9,-22),Color("#bbdcee50"),1)
		draw_rect(Rect2(-1,-24,2,13),cream)
		draw_rect(Rect2(-5,-9,10,6),edge)
		for y in [-8,-6,-4]:
			draw_rect(Rect2(-4,y,8,1),chrome)
	for sign_x in [-1,1]:
		draw_rect(Rect2(sign_x*15-2,-19,4,5),edge)
		draw_rect(Rect2(sign_x*15-1,-18,2,3),chrome)
		draw_circle(Vector2(sign_x*10,-6),3,edge)
		draw_circle(Vector2(sign_x*10,-6),2,Color("#bc3834") if rear else IVORY)
		draw_rect(Rect2(sign_x*10-1,-7,1,1),Color.WHITE)
		if driving and not rear and _night()>0.45:
			draw_circle(Vector2(sign_x*10,-6),6,Color("#ffdc703a"))


func _draw_shop_menu() -> void:
	var font := ThemeDB.fallback_font
	overlay.draw_rect(Rect2(0,0,960,540),Color("#111c2890"))
	var extra := 24 if chapter.step==Chapter.Step.REOPENED else 0
	overlay.draw_rect(Rect2(263, 92-extra, 434, 355+extra), Color("#1c3038"))
	overlay.draw_rect(Rect2(263, 92-extra, 434, 355+extra), GOLD, false, 2)
	overlay.draw_string(font, Vector2(284, 124-extra), "NIALL'S ISLAND SHOP", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, GOLD)
	if bakery.stamp:
		Family.bag(self,overlay,Vector2(655,129-extra),2,bakery.stamp)
	overlay.draw_string(font, Vector2(284, 151-extra), "Coins %d    •    Backpack %d / 20" % [coins, _used()], HORIZONTAL_ALIGNMENT_LEFT, -1, 17, IVORY)
	var items := [
		"Buy flour  ·  %d coins  (%d)" % [FLOUR_PRICE,flour_bags],
		"Buy yeast  ·  %d coin  (%d)" % [YEAST_PRICE,yeast],
		"Buy wheat seed  ·  %d coins  (%d)" % [SEED_PRICE,seeds],
		("Window loaf" if bakery.stamp_bonus(_day()) else "Sell a loaf")+"  ·  +%d coins  (%d)" % [_sale_price(),loaves],
		"Sell trout  ·  +%d coins  (%d)" % [catches.price(),fish],
		"Sell berries  ·  +2 coins  (%d)" % berries,
		"Sell wood  ·  +1 coin  (%d)" % wood,
		"Sell  ‹ %s ›  ·  +1 coin  (%d)" % [SPARE_NAMES[spare_item], get(SPARES[spare_item])],
		"Basket bike   •   Owned" if bike_owned else "Buy basket bike   ·   24 coins",
		"Sell blackberry jam  ·  +%d coins  (%d)" % [kitchen.JAM_PRICE,jam],
		"Leave shop"
	]
	if extra:
		items.push_front(orders.shopping_label(self,deferred_loaves))
	if shop_selection in LOT_ROWS and trade_count>1:
		var names:=["Flour","Yeast","Seed","Bread","Trout","Berries","Wood","","","Jam"]
		var held: Array=[flour_bags,yeast,seeds,loaves,fish,berries,wood,0,0,jam]
		items[shop_selection+int(extra>0)]="%s %s  ‹ %d ›    %d coins    (%d)"%["Buy" if shop_selection<3 else "Sell",names[shop_selection],trade_count,_lot_price(),held[shop_selection]]
	for row in items.size():
		var i: int=row-int(extra>0)
		var y := 176 + i * 22
		if i == shop_selection:
			overlay.draw_rect(Rect2(278, y - 18, 404, 22), Color("#3d5757"))
		overlay.draw_string(font, Vector2(288, y), items[row], HORIZONTAL_ALIGNMENT_LEFT, -1, 18, IVORY)
	var guide := "Up / Down to choose   •   Interact to confirm"
	if shop_selection==-1:
		guide="Buy only what's missing for today's deliveries"
		var missing := orders.shopping(self)
		if maxi(missing.x,missing.y)>1:
			guide="Left / Right   Loaves to supply    •    "+("A" if input_hint.begins_with("Stick") else "E")+"   Buy"
	if shop_selection == 7:
		guide = "Left / Right   Change ingredient"
	if shop_selection in LOT_ROWS:
		guide="Left / Right   Quantity     •     "+("A" if input_hint.begins_with("Stick") else "E")+"   Confirm"
		if shop_selection==3 and bakery.stamp_bonus(_day()):
			guide="Left / Right   Quantity     •     First loaf +%d"%bakery.stamp_bonus(_day())
		elif shop_selection==3 and bakery.stamp:
			guide="Left / Right   Quantity     •     Window loaf sold"
	if notice_time > 0.0:
		guide = notice
	PauseBoard.fit(self,Vector2(284,429),guide,398,16,GOLD)


func _draw_ferry() -> void:
	var bob := roundf(sin(time * 2.0))
	var mirror := -1.0 if heading.x < 0.0 else 1.0
	draw_set_transform(ferry.round() + Vector2(0, bob), 0, Vector2(mirror, 1))
	# The bow points down in the front view. Mirror east-facing frames for west.
	var frame := Vector2(0,0)
	var box := Rect2(-35,-35,70,62)
	if absf(heading.y) > 0.92:
		frame = Vector2(2, 1 if heading.y < 0 else 0)
		box = Rect2(-32,-40,64,66)
	elif absf(heading.y) > 0.38:
		frame = Vector2(1,1 if heading.y < 0 else 0)
		box = Rect2(-35,-37,70,66)
	elif stage == Stage.SAILING:
		frame = Vector2(0,1)
	draw_circle(Vector2(0,7),12,Color("#0e344764"))
	draw_texture_rect_region(FERRY_ART,box,Rect2(frame*512,Vector2(512,512)),Color("#d5b798") if works.ferry==0 else Color.WHITE)
	fog.pennant(self)
	if works.light:
		Family.glass(self,self,Vector2(5,-2),works.light,1)
	if festival.gold_flag:
		draw_rect(Rect2(-5,-35,1,23),Color("#302234"))
		for stripe in 11:
			var y := -25+roundi(sin(time*5+stripe*0.46))
			draw_rect(Rect2(-6-stripe,y,1,6-floori(stripe/2.0)),IVORY if stripe==2 else GOLD)
	if works.ferry==0 and frame.x==0:
		draw_line(Vector2(-11,9),Vector2(1,10),Color("#623c29"),4)
		draw_line(Vector2(-11,8),Vector2(1,9),Color("#a47349"),2)
	if chapter.step == Chapter.Step.FLUE:
		draw_rect(Rect2(-18,-5,31,7), Color("#413a42"))
		draw_rect(Rect2(-17,-4,30,3), Color("#bcb5a2"))
		for x in [-16,9]:
			draw_rect(Rect2(x,-6,3,9), Color("#c28357"))
	if stage == Stage.SAILING and not cafe_open:
		_draw_crate(Vector2(-12, -3))
	draw_set_transform(Vector2.ZERO)


func _draw_person(at: Vector2) -> void:
	if riding:
		_draw_bicycle(at.round())
		return
	_draw_avatar(at.round(), walk_direction, walk_phase)
	_draw_tool(at.round())
	if stage == Stage.WALK_TO_CAFE:
		_draw_crate(at.round() + Vector2(8, -3))


func _draw_avatar(point: Vector2, facing: Vector2, distance: float, target: Node2D = self, villager := 0, crew := false, mounted := false) -> void:
	var hair := Color("#784434") if hair_color == 0 else Color("#efbd5f")
	var shoes := Color("#fff6de") if footwear == 0 else Color("#784535")
	var top: Color = TOP_COLORS[top_color]
	var trousers: Color = TROUSER_COLORS[trouser_color]
	if villager>=31:
		hair=Color(Family.HAIR[villager-31])
		top=Color(Family.COATS[villager-31])
		trousers=Color("#35445c")
		shoes=Color("#643925")
	elif villager>=25:
		hair = Color(["6b3e2e","c47c3b","e2bc69","432a25","704728","35251d"][villager-25])
		top = Color("#2f6465")
		trousers = Color("#32425b")
		shoes = Color("#423235")
	elif villager>=10:
		hair = Color(Town.HAIR[villager-10])
		top = Color(Town.COATS[villager-10])
		trousers = TROUSER_COLORS[0]
		shoes = Color("#503830")
	elif villager in [8,9]:
		hair = Color("#65453a") if villager==8 else Color("#bcaca0")
		top = Color("#7d4738") if villager==8 else Color("#55723b")
		trousers = TROUSER_COLORS[0]
		shoes = Color("#503830")
	elif villager > 0:
		hair = [Color.WHITE, Color("#bc663f"), Color("#504335"), Color("#dfa858"), Color("#a7a7a0"), Color("#e6d9c6"),Color("#632e39"),Color("#cec3a5")][villager]
		top = [Color.WHITE, Color("#b64437"), Color("#357574"), Color("#345679"), Color("#2560a6"), Color("#814678"),Color("#e3a831"),Color("#39854c")][villager]
		trousers = TROUSER_COLORS[0]
		shoes = Color("#503830")
	var palette := {
		"#": Color("#332739"), "h": hair, "H": hair.lightened(0.28), "d": hair.darkened(0.34),
		"s": Color("#ffca94"), "r": Color("#cc795f"), "t": top, "T": top.lightened(0.27),
		"b": top.darkened(0.32), "p": trousers, "P": trousers.lightened(0.24), "w": shoes
	}
	if villager==2 and not crew:
		palette.s=Color("#b96c45")
		palette.r=Color("#874128")
	if villager in [13,16,24,28]:
		palette.s = Color("#a75d3e")
		palette.r = Color("#763f33")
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
	if not mounted:
		_sprite_pixels(target, point + Vector2(-8, 3), ["...##########...", ".##############.", "...##########..."], {"#": Color("#30243b55")}, false)
	var leg := ["#Ppp#", "#Ppp#", "#ppp#", "#ppp#", "#www#", "#www#", ".###."]
	for sign_x in [-1, 1]:
		if mounted:
			break
		var offset := Vector2(4 + sign_x * 2, 20 + sign_x * step * 2)
		if side:
			offset = Vector2(4 + sign_x * (1 + step * 3) * (-1 if mirror else 1), 20 - int(sign_x * step < 0))
		_sprite_pixels(target, anchor + offset, leg, palette, mirror)
	var coat := ["...#bbbbbb#...", "..#TTtttttt#..", "..#Tttttttb#..", "..#Tttttttb#..", "..#tttttttb#..", "..#tttttttb#..", "..#bbbbbbbb#..", "...########..."]
	_sprite_pixels(target, anchor + Vector2(0, 12), coat, palette, mirror)
	var sleeve := ["#Tt#", "#tt#", "#tb#", "#bb#", "#ss#", ".##."]
	if mounted and side:
		var arm := [".###.......","#TTt##.....","#Ttttt#####",".#bbttttss#","..########."]
		_sprite_pixels(target,anchor+Vector2(-3 if mirror else 6,12),arm,palette,mirror)
	elif side:
		_sprite_pixels(target, anchor + Vector2(5 - step * 2 * (-1 if mirror else 1), 13), sleeve, palette, mirror)
	else:
		_sprite_pixels(target, anchor + Vector2(0, 13 - step), sleeve, palette, false)
		_sprite_pixels(target, anchor + Vector2(10, 13 + step), sleeve, palette, false)
	_sprite_pixels(target, anchor, head, palette, mirror)
	if villager in [1,3,4,11,13,17,20,22,24,25,27,28,31,33] or (villager == 0 and character_style == 0):
		var locks := ["#hd#", "#hd#", "#dd#", ".#d#", "..##"]
		_sprite_pixels(target, anchor + Vector2(1, 9), locks, palette, mirror)
		if not side:
			_sprite_pixels(target, anchor + Vector2(9, 9), locks, palette, false)
	if not crew and villager in [1,2,3,4,5,8]:
		_islander_details(target,anchor,villager,side,mirror,back,palette)
	if villager==0 and target==self and _wearing_scarf():
		var scarf := ["..#RRrrrrrr#..","..#rrrddddr#..","...###rrr##...",".....#rrr#....",".....#yyy#....",".....#rdr#....","......#.#....."]
		if side:
			scarf=["..#RRrrrrrr#..",".#rrrddddrr#..",".#rrr######...","#rrr#.........","#yyy#.........","#rdr#.........",".#.#.........."]
		elif back:
			scarf.resize(2)
		_sprite_pixels(target,anchor+Vector2(0,12),scarf,{"#":Color("#492530"),"R":Color("#ff9470"),"r":Color("#d83e39"),"d":Color("#972234"),"y":GOLD},mirror)


func _islander_details(o: Node2D,a: Vector2,id: int,side: bool,left: bool,back: bool,p: Dictionary) -> void:
	p.merge({"y":GOLD,"c":Color("#fff0c8"),"a":Color("#b34737"),"f":Color("#633842")})
	match id:
		1: # Maeve's high knot and café apron
			_sprite_pixels(o,a+Vector2(1 if not left else 5,-4),["..####..",".#HHhh#.","#Hhhddh#","#hhHhhh#",".#hhdhd."],p,left)
			if not back:
				_sprite_pixels(o,a+Vector2(5 if not side else 3 if left else 7,13),["c..c","c..c","cccc","cccc","cccc","cccc","cccc"],p,false)
		2: # Finn's striped jacket, curls and close beard
			_sprite_pixels(o,a+Vector2(0,-1),["...####.###...","..#dHdHdhhd#..",".#HdhhHhddhH#.","..hHdhdhdhhd.."],p,left)
			if not back:
				_sprite_pixels(o,a+Vector2(4 if not side else 2 if left else 6,9),["dssssd","hdrsdh",".#dd#."],p,left)
				_sprite_pixels(o,a+Vector2(5 if not side else 3 if left else 7,12),["cyyc",".yy.","..c."],p,left)
		3: # Bríd's tied headscarf
			_sprite_pixels(o,a+Vector2(0,-2),["..##..##......",".#ac##ca#.....","..#aaaa#......","..aacaaacaa...","..a.......aa.."],p,left)
			var pony := ["..###..",".#HHh#.","#Hhhdd#","#hhd#.#","#hh#...","#hd#...",".#h#...","..##..."]
			_sprite_pixels(o,a+Vector2(12 if left else -5,3),pony,p,left)
			if not back:
				o.draw_rect(Rect2(a+Vector2(4 if left else 8,14),Vector2(2,2)),GOLD)
		4: # Rosie's braid and yellow scarf
			_sprite_pixels(o,a+Vector2(0,11),["..fycycycycf..","...fyyyyyyf...",".....fycyf....","......fyf....."],p,left)
			_sprite_pixels(o,a+Vector2(11 if left or back else 0,7),["#Hhd#","#hHd#",".#hd#","#Hhd#",".#Hd#",".#hh#","..yy.","..hd."],p,left)
		5: # Una wears her reading glasses on a chain
			_sprite_pixels(o,a+Vector2(0,-1),["..##..####....",".#HH#HhhHH##..","#HHhhHhhhhhH#.","#hdhhdhdhdhhH#",".#hh..hh..#hd#"],p,left)
			if not side and not back:
				_sprite_pixels(o,a+Vector2(3,12),["y......y",".y....y.","..yyyy..",".#c##c#.",".#H##H#."],p,false)
		8: # Niall's tweed cap, moustache and green waistcoat
			_sprite_pixels(o,a+Vector2(-1,-3),[".....#######....","...##HhHhHhh##..","..#HhHhHhHhHhh#.",".#hhhhhhhhhhhd#.",".#dddddddddddd##","..###########..."],p,left)
			if not back:
				_sprite_pixels(o,a+Vector2(4 if not side else 1 if left else 7,9),[".dddd.","dd..dd"],p,left)
			var waistcoat := ["vvccccvv","vvvccvvv","vvvvvvvv","vvvvyvvv","vvvvvvvv","vvvvyvvv"]
			if side:
				waistcoat=["v.cccc.v","v.ccccvv","v.ccccvy","v.ccccvv","v.ccccvy","v.ssssvv"]
			elif back:
				waistcoat=["vvccccvv","vvvvvvvv","vvvvvvvv","vvvvvvvv","vvvvvvvv","vvvvvvvv"]
			_sprite_pixels(o,a+Vector2(3,13),waistcoat,{"v":Color("#4b5437"),"c":IVORY,"y":GOLD,"s":p.s},left)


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
	if pin > 0 and cafe_open and not legacy.pending():
		return _pinned_goal()
	return _story_goal()


func _story_goal() -> Vector2:
	match stage:
		Stage.WALK_TO_PIER:
			return FLOUR
		Stage.READY_TO_BOARD:
			return Vector2(316, 289)
		Stage.SAILING:
			if seals.aboard:
				return WEST_BERTH if seals.found else seals.WATCH
			if festival.guided(self):
				return festival.target(self)
			if festival.step==4 and tracked==festival.TITLES[festival.SUMMER]:
				return EAST_BERTH
			if fog.active(self):
				return fog.MARKS[fog.lit]
			var target := _objective_berth()
			if _dock_ready() and _destination() != docked_berth:
				return _destination()
			if target.is_finite() and target != docked_berth:
				return target
			return _destination()
		Stage.WALK_TO_CAFE:
			return CAFE_DOOR
		Stage.EXPLORE:
			return _chapter_goal()
	return Vector2.INF


func _draw_goal() -> void:
	coast_trip.window.compass(self)
	var destination := _goal_position()
	var at := lost.course(self,destination)
	if not at.is_finite():
		return
	if stage == Stage.SAILING:
		if cafe_open:
			for berth: Vector2 in _available_berths():
				if berth != docked_berth and berth != at:
					draw_arc(berth, 29.0, 0, TAU, 26, Color("#819d9e"), 1.0, true)
		if festival.guided(self):
			return
		if at!=destination:
			draw_arc(at,18,0,TAU,24,Color("#8effcf"),2,true)
			draw_arc(at,12+3*sin(time*3),0,TAU,24,IVORY,1,true)
			return
		draw_arc(at, 29.0, 0, TAU, 26, IVORY if _dock_ready() else GOLD, 2.0, true)
	if stage==Stage.EXPLORE and festival.today(self)>=0:
		if at==festival.SQUARE or (at-festival.SQUARE) in festival.CHOIR:
			if festival.step==5 or (festival.today(self)==festival.SPRING and at!=festival.SQUARE):
				return
			at+=festival.STAND
	var marker := (at + Vector2(0, -25 + sin(time * 4.0) * 4.0)).round()
	if stage==Stage.EXPLORE and absf(marker.x-player.x)<15 and marker.y>player.y-41 and marker.y<player.y+6:
		marker.y=player.y-43
	draw_colored_polygon(PackedVector2Array([marker + Vector2(-6, -5), marker + Vector2(6, -5), marker + Vector2(0, 3)]), GOLD)


func _draw_offscreen_goal() -> void:
	var destination := _goal_position()
	var goal := lost.course(self,destination)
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
	]), GOLD if destination==goal else Color("#8effcf"))


func _destinations() -> Array:
	var places := [
		["Follow story", Vector2.INF, Vector2.INF],
		["Cottage", COTTAGE_DOOR, WEST_BERTH],
		["Niall's shop", SHOP_DOOR, WEST_BERTH],
		["Mill & wheat", QUERN, WEST_BERTH],
		["Woodlot", WOODPILE, WEST_BERTH],
		["West Pier", Vector2(316,289), WEST_BERTH],
		["Maeve's café", CAFE_DOOR, EAST_BERTH],
		["Una's house", Chapter.UNA, EAST_BERTH],
		["Eastshore Motors", SALES, EAST_BERTH],
		["Bríd's garage", GARAGE, EAST_BERTH],
		["Lighthouse", BEACON_DOOR, BEACON_BERTH]
	]
	if chapter.unlocked():
		places.append_array([
			["Rosie's boat shed", Chapter.ROSIE, Chapter.BERTH],
			["Red postbox", Chapter.POSTBOX, Chapter.BERTH],
			["Shelter bell", Chapter.BELL, Chapter.BERTH]
		])
	if lost.unlocked():
		places.append(["Rowan Bank",Lost.SCHOOL,Lost.BERTH])
	places.append_array([["Mourne tent",mournes.TENT,EAST_BERTH],["Summit cairn",mournes.CAIRN,EAST_BERTH],["Dessie's shore",mournes.PIER,EAST_BERTH]])
	places.append_array([["Red payphone",coast_trip.PHONE,BEACON_BERTH],["Giant's Steps",coast_trip.STEPS,BEACON_BERTH],["Ballybracken",coast_trip.DISTILLERY,BEACON_BERTH]])
	# These positions follow the same clock as the walkers and their interactions.
	for actor in [5,3,2,4]:
		if actor==4 and not chapter.unlocked():
			continue
		var neighbour: String = {5:"Una",3:"Bríd",2:"Finn",4:"Rosie"}[actor]
		places.append([neighbour,_neighbour_pose(actor)[0],Chapter.BERTH if actor==4 else EAST_BERTH])
	# Append unlocks so buying the bakehouse cannot shift a live north coast pin.
	if bakery.level>=3:
		places.append(["Bakehouse",bakery.DOOR,WEST_BERTH])
	Town.destinations(self,places)
	Civic.destinations(self,places)
	places.append(["Mill Burn bridge",Repairs.BRIDGE+Vector2(33,0),WEST_BERTH])
	places.append(["Net shed",Bell.SHED,WEST_BERTH])
	places.append(["West fields",fields.SIGN,WEST_BERTH])
	return places


func _chart_input() -> void:
	if Input.is_action_just_pressed("chart_focus"):
		var here := ferry if stage==Stage.SAILING else player
		var to_player := here-_chart_focus()
		var at_player: bool = zoom_level>0 and chart.offset.distance_to(to_player)<1.0
		zoom_level = maxi(1,zoom_level)
		chart.offset = Vector2.ZERO if at_player else to_player
		_redraw()
		return
	if chart.handle(self):
		return
	var count := _destinations().size()
	if Input.is_action_just_pressed("move_right") or Input.is_action_just_pressed("zoom_in"):
		chart.zoom(self,1)
	elif Input.is_action_just_pressed("move_left") or Input.is_action_just_pressed("zoom_out"):
		chart.zoom(self,-1)
	elif Input.is_action_just_pressed("move_up") or Input.is_action_just_pressed("move_down"):
		chart.offset = Vector2.ZERO
		chart_row = wrapi(chart_row+(-1 if Input.is_action_just_pressed("move_up") else 1),0,count)
	elif Input.is_action_just_pressed("interact") and (cafe_open or chart_row == 0):
		pin = chart_row
		if not preview_quest or chart_row>0:
			mournes.tracking = ""
			tracked = ""
		preview_quest = false
		map_open = false
		book.prior.clear()
		book.page = ""
		if screen == Screen.PAUSE:
			_toggle_pause()
		_show_notice("Tracking quest" if pin == 0 else "Pinned   •   " + _destinations()[pin][0])
	_redraw()


func _chart_focus() -> Vector2:
	if chart_row > 0:
		return _destinations()[chart_row][1]
	if mournes.tracking != "":
		return mournes.destination(mournes.tracking)
	if not cafe_open:
		return FLOUR if stage in [Stage.INTRO,Stage.WALK_TO_PIER] else CAFE_DOOR
	var target := _chapter_goal(true)
	return target if target.is_finite() else player


func _pinned_goal() -> Vector2:
	var location: Array = _destinations()[pin]
	if stage == Stage.SAILING:
		return location[2]
	if location[2] != docked_berth:
		return _boarding_point()
	return location[1]


func _draw_chart() -> void:
	var font := ThemeDB.fallback_font
	var scale_factor: float = chart.SCALES[zoom_level]
	var focus := _chart_focus()
	var origin: Vector2 = Vector2(196,250) if zoom_level == 0 else chart.CENTRE-(focus+chart.offset)*scale_factor
	var names := ["Home Island","Eastshore","Beacon Island","Willow Bank","Rowan Bank"]
	var islands := ISLANDS.duplicate()
	if lost.unlocked():
		islands.append(Lost.ISLAND)
	var sites := _destinations()
	overlay.draw_rect(Rect2(0,0,960,540), Color("#153c4b"))
	for i in 12:
		overlay.draw_line(Vector2(24,60+i*37),Vector2(638,60+i*37), Color("#71afbb15"))
	for i in 17:
		overlay.draw_line(Vector2(36+i*37,54),Vector2(36+i*37,470), Color("#71afbb15"))
	_label(Vector2(34,40), "LOUGHSIDE    /    FERRY CHART", 21,GOLD)
	for i in islands.size():
		var area: Rect2 = islands[i]
		var unknown := i == 3 and not chapter.unlocked()
		for y in range(int(area.position.y), int(area.end.y), 4):
			var coast := _coast(area,y)
			var strip := Rect2(origin + Vector2(coast.x,y)*scale_factor,Vector2((coast.y-coast.x)*scale_factor,ceilf(4*scale_factor)))
			overlay.draw_rect(strip.grow_individual(3,0,3,0), Color("#356774") if unknown else Color("#e0c587"))
			overlay.draw_rect(strip, Color("#244c58") if unknown else Color("#7d9a64"))
	var routes := ROADS.duplicate()
	routes.append_array(mournes.TRAIL)
	if lost.unlocked():
		routes.append_array(Lost.PATHS)
	for road: Rect2 in routes:
		if Chapter.ISLAND.has_point(road.position) and not chapter.unlocked():
			continue
		overlay.draw_rect(Rect2(origin + road.position*scale_factor,road.size*scale_factor),Color("#ddbd82"))
	overlay.draw_rect(Rect2(origin+Repairs.STREAM.position*scale_factor,Repairs.STREAM.size*scale_factor),Color("#25677a"))
	overlay.draw_rect(Rect2(origin+(Repairs.BRIDGE-Vector2(39,11))*scale_factor,Vector2(78,22)*scale_factor),Color("#e8b873") if works.bridge else Color("#a2725a"))
	for bed in fields.WEST:
		overlay.draw_rect(Rect2(origin+(bed-Vector2(33,41))*scale_factor,Vector2(67,42)*scale_factor),Color("#c78747" if works.bridge else "#617547"))
	chart.draw(self,origin,scale_factor)
	Town.map_icons(self,origin,scale_factor)
	Civic.icons(self,origin,scale_factor)
	fog.chart(self,origin,scale_factor)
	if seals.aboard or seals.voyages:
		var at := origin+seals.WATCH*scale_factor
		overlay.draw_circle(at,6,INK)
		overlay.draw_circle(at,4,GOLD if seals.aboard else IVORY)
	festival.chart(self,origin,scale_factor)
	for i in islands.size():
		if zoom_level > 0:
			continue
		var offset: Vector2 = [Vector2(0,-65),Vector2(0,66),Vector2(0,-55),Vector2(0,21),Vector2(0,-29)][i]
		var label: Vector2 = origin + islands[i].get_center()*scale_factor + offset - Vector2(61,11)
		var caption: String = "?" if i == 3 and not chapter.unlocked() else names[i]
		overlay.draw_rect(Rect2(label,Vector2(122,22)),INK)
		overlay.draw_string(font,label+Vector2(0,16),caption,HORIZONTAL_ALIGNMENT_CENTER,122,15,IVORY)
	for berth: Vector2 in _available_berths():
		overlay.draw_circle(origin + berth*scale_factor,5,INK)
		overlay.draw_circle(origin + berth*scale_factor,4,GOLD)
	for i in range(1,sites.size()):
		overlay.draw_circle(origin+sites[i][1]*scale_factor,2.4,INK)
	for person in [2,3,4,5]:
		if person == 4 and not chapter.unlocked():
			continue
		var feet: Vector2 = _neighbour_pose(person)[0]
		overlay.draw_circle(origin + feet*scale_factor,3,Color("#aef8ee"))
	if van_owned:
		overlay.draw_circle(origin + van*scale_factor,4,Color("#de7354"))
	var here := ferry if stage == Stage.SAILING else player
	var current := origin + here*scale_factor
	overlay.draw_circle(current,7,INK)
	overlay.draw_circle(current,5,Color.WHITE)
	var goal := focus
	if zoom_level > 0:
		var marker := origin+focus*scale_factor
		var walker := -1
		if chart_row>0:
			walker = book.PEOPLE.find(sites[chart_row][0])
		var occupied := [Rect2(marker-Vector2(82,77),Vector2(164,35))]
		if walker>=0:
			occupied.append(Rect2(marker-Vector2(24,56),Vector2(48,50)))
		for k in range(1,sites.size()):
			var feet: Vector2 = origin+sites[k][1]*scale_factor
			occupied.append(Rect2(feet-Vector2(16,31),Vector2(32,37)))
		for i in range(1,sites.size()):
			var at: Vector2 = origin+sites[i][1]*scale_factor
			if not Rect2(7,70,630,395).has_point(at) or at.distance_to(marker)<12:
				continue
			var width := font.get_string_size(sites[i][0],HORIZONTAL_ALIGNMENT_LEFT,-1,15).x+14
			for shift: Vector2 in [Vector2(0,9),Vector2(0,-60),Vector2(25+width/2,-13),Vector2(-25-width/2,-13),Vector2(0,35),Vector2(0,-86)]:
				var tag := Rect2(clampf(at.x+shift.x-width/2,9,636-width),at.y+shift.y,width,23)
				if tag.position.y<64 or tag.end.y>472 or occupied.any(func(other): return other.intersects(tag)):
					continue
				occupied.append(tag)
				overlay.draw_line(at,tag.get_center(),INK,1)
				overlay.draw_rect(tag,INK)
				_label(tag.position+Vector2(7,17),sites[i][0],15)
				break
		var text: String = sites[chart_row][0] if chart_row else book.current(self)
		if text in ["Mill & wheat","West fields"]:
			text+="   /   "+fields.report(self,text)
		elif text in [Civic.TITLES[0],fields.FRIEND] and fields.learnt:
			text+="   /   "+fields.club_goal(self)
		if text == "":
			text = "You"
		var w := font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x+24
		if chart.WINDOW.has_point(marker):
			var label_at := Vector2(clampf(marker.x-w/2,8,638-w),marker.y-74 if marker.y>138 else marker.y+17)
			if walker>=0 and marker.y>151 and marker.x>32 and marker.x<615:
				label_at.y = marker.y-89
				var portrait_at := marker-Vector2(22,58)
				overlay.draw_rect(Rect2(portrait_at,Vector2(44,44)),INK)
				book.portrait(self,walker,Rect2(portrait_at+Vector2(2,2),Vector2(40,40)))
			overlay.draw_rect(Rect2(label_at,Vector2(w,29)),INK)
			_label(label_at+Vector2(12,21),text,17,GOLD)
	if goal.is_finite():
		var there := origin + goal*scale_factor
		if chart.WINDOW.grow(-10).has_point(there):
			overlay.draw_arc(there,11,0,TAU,32,INK,4)
			overlay.draw_arc(there,11,0,TAU,32,Color("#ff9972"),2)
		else:
			chart.edge_arrow(self,there,Color("#ff9972"))
	if not chart.WINDOW.grow(-6).has_point(current):
		chart.edge_arrow(self,current,Color.WHITE)
	overlay.draw_rect(Rect2(0,0,960,57),INK)
	overlay.draw_rect(Rect2(0,478,960,62),INK)
	overlay.draw_rect(Rect2(648,0,312,540),INK)
	if screen==Screen.PLAY:
		_label(Vector2(31,37),"LOUGHSIDE    /    FERRY CHART",20,GOLD)
		_label(Vector2(466,37),"ZOOM    %d / 4" % (zoom_level+1),17)
		_label(Vector2(675,49),"DESTINATIONS",17,GOLD)
	overlay.draw_rect(Rect2(656,55,280,418),GOLD,false,1)
	var first := clampi(chart_row-8,0,maxi(0,sites.size()-15))
	for row in range(first,mini(sites.size(),first+15)):
		var y := 79 + (row-first)*27
		if row == chart_row:
			overlay.draw_rect(Rect2(669,y-19,253,25),Color("#3b5958"))
		_label(Vector2(684,y),("Track quest" if preview_quest and row==0 else sites[row][0]),16,GOLD if row == chart_row else IVORY)
		if row == pin:
			overlay.draw_circle(Vector2(906,y-6),4,Color("#ff9972"))
	var centred := zoom_level>0 and current.distance_to(chart.CENTRE)<2
	var shortcut := "Y" if input_hint.begins_with("Stick") else "F"
	_label(Vector2(430,500),shortcut+("  Find goal" if centred else "  Find me"),15,GOLD)
	_label(Vector2(550,500),"Zoom %d / 4" % (zoom_level+1),15,PauseBoard.MINT)
	_label(Vector2(24,500),"White  You    Gold  Berths    Mint  People    Coral  Pin",15,IVORY)
	_label(Vector2(687,500),"%d / %d    destinations" % [chart_row+1,sites.size()],15,GOLD)
	var hint := "A   Set route" if cafe_open else "Deliver flour to pin"
	if not input_hint.begins_with("Stick") and cafe_open:
		hint = "E   Set route"
	var pad := input_hint.begins_with("Stick")
	var guide := "D-pad   Choose    •    LB / RB   Zoom    •    Right stick   Pan" if pad else "Up / Down   Choose    •    Left / Right   Zoom    •    Drag or Shift + arrows   Pan"
	if pad and screen==Screen.PAUSE:
		guide = "Up / Down   Choose    •    Left / Right   Zoom    •    Right stick   Pan"
	_label(Vector2(32,525),guide+"    •    "+hint+("    •    B   Back" if pad else "    •    Esc   Back"),15,GOLD)


const Hud = preload("res://floating_hud.gd")


func _draw_hud() -> void:
	var day := _day()
	var controller := input_hint.begins_with("Stick")
	var clock := "%02d:%02d" % [int(minutes / 60.0) % 24, int(minutes) % 60]
	var objective := ""
	var detail := input_hint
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
			if cafe_open:
				var ports := {WEST_BERTH:"West Pier", EAST_BERTH:"Eastshore", BEACON_BERTH:"Beacon Island", Chapter.BERTH:"Willow Bank", Lost.BERTH:"Rowan Bank"}
				var target := _goal_position()
				if ports.has(target):
					objective = "Sail to " + ports[target]
					var bend := lost.course(self,target)
					if bend!=target:
						var directions := {Lost.CLEAR_PIER:"Round West Pier",Lost.INLET:"Head for the channel",Lost.TURN:"Follow the channel"}
						objective=ports[target]+"   •   "+directions[bend]
			detail = _sailing_tip(controller)
			if fog.offer(self):
				detail += ("    Y" if controller else "    C")+"   Follow the Fog Line"
			if seals.aboard:
				objective=seals.entry(self)[1]
			elif festival.guided(self):
				objective=festival.objective(self)
			elif fog.active(self) and pin==0:
				objective=fog.TASKS[fog.lit]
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
			objective = orders.objective(_day()) if chapter.step == Chapter.Step.REOPENED else chapter.objective(self)
			if tracked==seals.TITLE:
				objective=seals.entry(self)[1]
			elif fog.active(self):
				objective="Board ferry   •   The Fog Line"
			elif tracked==orders.TIN:
				objective=orders.CLUES[orders.tin]
			elif tracked==sunday.TITLE:
				objective=sunday.objective(self)
			elif tracked==catches.TITLE:
				objective=catches.objective()
			elif tracked==letters.TITLE:
				objective=letters.TASKS[letters.step]
			elif tracked==penny.TITLE:
				objective=penny.TASKS[penny.step]
			elif tracked==tape.TITLE:
				objective=tape.TASKS[tape.step]
			elif tracked==festival.CINEMA:
				objective=festival.HUNT[festival.cinema]
			elif book.current(self) in festival.TASKS:
				objective=festival.objective(self)
			elif book.current(self)==petition.TITLE:
				objective=petition.objective(self)
			elif tracked==Town.SESSION:
				objective=Town.order_goal(self)
			elif tracked==library.TITLE:
				objective=library.entry(self)[1]
			elif tracked==Town.EWE:
				objective=Town.ewe_entry(self)[1]
			elif tracked==kitchen.EARLY:
				objective="Talk to Laura in the cottage"
			elif tracked==bakery.SLATE:
				objective="Read Niall's ledger"
			elif tracked==bakery.DOZEN:
				objective=bakery.dozen_entry()[1]
			elif tracked==bakery.griddle.TITLE:
				objective=bakery.griddle.entry(self)[1]
			elif tracked=="The Missing Bar":
				objective=linen.tune_entry()[1]+"   •   Copper Hare"
			elif tracked==linen.TITLE:
				objective="Pick up the van • Linen round"
			elif tracked==orders.BELLS:
				objective=orders.route_label(self)
			elif tracked==fields.FRIEND:
				objective=fields.club_goal(self)
			elif tracked==fields.TITLE:
				objective=fields.objective()
			elif tracked==works.TITLE:
				objective=works.objective(self)
			elif tracked==Bell.TITLE:
				objective=Bell.TASKS[bell_case]
			elif tracked==coast_trip.window.TITLE:
				objective="Climb Beacon lighthouse"
			elif tracked==coast_trip.CALL:
				objective="Ring the old malt house"
			elif tracked==coast_trip.TITLE:
				objective = coast_trip.GOALS[coast_trip.step]
			elif mournes.tracking != "":
				objective = mournes.objective(_day())
			elif book.current(self)=="Tea on Willow Bank":
				objective=_tea_task()
			elif book.current(self) == "Bread round":
				if bakery.shift_goal(self).is_finite():
					objective=bakery.shift_hint(self)
				else:
					objective = _loaf_task() if loaves==0 else "Bread round    •    %d deliveries left" % orders.remaining(_day())
			elif _mystery() and book.current(self) != "The Friday Post":
				objective = _rowan_objective()
			elif _post_active():
				objective = post.objective(_day())
			detail = "View  Map    X  Log    Start  Pause" if controller else "M  Map    J  Log    Esc  Pause"
			if player.distance_to(_boarding_point()) <= 24.0:
				detail = "%s   Board ferry" % interact
			elif not beacon_lit and player.distance_to(BEACON_DOOR) <= 25.0:
				detail = "%s   Light the beacon" % interact
	var home_action := _home_action()
	var local := _local_action()
	if not local.is_empty():
		home_action = local
	var chapter_action := _chapter_action()
	if not chapter_action.is_empty():
		home_action = chapter_action
	if pin > 0 and cafe_open:
		objective = "Route   /   " + _destinations()[pin][0]
	if bike_owned and not driving and not riding and room == Room.OUTSIDE and stage == Stage.EXPLORE:
		detail += "   •   RB Bike" if controller else "   •   R Bike"
	if driving:
		var condition := maxi(0,ceili(100*(1.0-mileage/_service_limit())))
		objective = "Van needs repairs   •   Bríd's garage" if not condition else "Delivery van   •   %d%% condition"%condition
		if condition and tracked==linen.TITLE:
			objective=linen.LABELS[linen.stop]+"   %d%%"%condition
	if room != Room.OUTSIDE:
		objective = "Home  /  Cottage" if room == Room.HOME else "Maeve's café"
		home_action = _room_action()
		detail = "Walk to the red mat to leave"
		if room==Room.SCHOOL:
			objective=Civic.TITLES[0]
			detail="Class ends at 15:00   •   Exit on red mat"
			if petition.started and not petition.renewed:
				objective+="   •   %d / 6 signatures"%petition.signed_count()
				detail=petition.objective(self) if petition.names==petition.ALL else "Ask the pupils with gold marks before 15:00"
			if not Civic.in_class(minutes):
				detail=Civic.next_class(self)
				objective+="   •   School holiday" if festival.today(self)>=0 else "   •   Closed"
				if library.step:
					objective="Eastshore Primary   •   Book box open"
		elif room>=Room.PUB:
			objective = Town.TITLES[room-Room.PUB]
			detail = "Walk to the counter or a visitor  •  Exit on red mat"
			if room==Room.VET and ewe_step==2:
				detail="Tell Agnes on the right about the ribbon"
			if festival.today(self)==1 and festival.step in [1,2,3]:
				objective=festival.objective(self)
				detail="Look for the red parcel   •   Exit on red mat"
		if room==Room.HOME:
			if petition.renewed and not petition.framed:
				objective="Find Sophie in the garden" if Family.outside(self) else "Show Sophie the drawing"
			if Family.supper_ready(self):
				objective="Christmas dinner with Laura"
			if chapter.step==Chapter.Step.OVEN and book.current(self)==Chapter.TITLE:
				objective=chapter.objective(self)
			detail="Cupboard    %d / %d    •    Above the rug" % [cupboard.used(),cupboard.capacity(self)]
			if not storage_seen:
				detail="Store supplies in the cupboard above the rug"
			elif kitchen.batch>0 or kitchen.jam_at>=0:
				detail=kitchen.oven_hint(self)
				if kitchen.jam_at>=0:
					detail+=("    •    " if detail!="" else "")+kitchen.jam_hint(self)
			if tired:
				detail="Walk left to the bed to sleep"
		if room == Room.CAFE and not cafe_open:
			detail = "Talk to Maeve or walk up to the counter"

	if not home_action.is_empty():
		if home_action == SLEEP_ACTION and _waiting():
			detail = "%s   Sleep    •    %s   Rest until %s" % [interact,"Y" if controller else "T",SEASONS[Lost.SEASON[lost.step]]]
		elif home_action == SLEEP_ACTION and orders.school:
			detail = "%s   Sleep    •    %s   Next festival" % [interact,"Y" if controller else "T"]
		elif home_action == "Pick blackberries" and equipped != Kit.Tool.BARROW:
			detail = "→   Equip wheelbarrow to gather berries"
		elif home_action in ["Chop tree","Split a log"] and equipped != Kit.Tool.AXE:
			detail = "↓   Equip axe for firewood"
		elif home_action == "Water the wheat" and equipped != Kit.Tool.CAN:
			detail = "↑   Equip watering can"
		elif home_action in ["Wait for a splash","Move clear to park"]:
			detail = home_action
		elif home_action.begins_with("No ") or home_action.begins_with("The burner") or home_action.begins_with("Oven") or home_action.begins_with("Mill") or home_action.begins_with("Wheat") or home_action.begins_with("Get "):
			detail = home_action
		else:
			detail = "%s   %s" % [interact, home_action]
	if legacy.pending() and stage==Stage.EXPLORE:
		objective = legacy.GOALS[legacy.step]
		if legacy.step==legacy.Step.LETTER:
			detail = "1) B - Open Backpack"
		elif legacy.step==legacy.Step.NOTE and room==Room.HOME and home_action.is_empty():
			detail = "Read the note on the table by the stove"
	if cast_time>=bite_at and cast_time>=0:
		detail = "Brass reel   •   Three green stops" if catches.awards>0 else "Three green stops land the catch"
	var neighbour := _chat_target()
	if seals.offer(self):
		detail+=("    Y" if controller else "    C")+"   Sail with Joshua"
	elif festival.Winter.nearby(self):
		detail+=("    Y  " if controller else "    C  ")+"Wind snow globe"
	elif Family.by_picture(self):
		detail+=("    Y  " if controller else "    C  ")+"View picture"
	elif neighbour>=0:
		var greeting := "Birthday wishes" if Calendar.due(self,_resident_name(neighbour)) else "Chat"
		if neighbour>=31:
			greeting="Pet Cookie" if neighbour==34 else "Talk to "+_resident_name(neighbour)
			if neighbour<34 and bakery.griddle.parcel:
				greeting="Share farls with "+_resident_name(neighbour)
			if neighbour==33 and Family.drawing_due(self):
				greeting="Show Sophie the drawing"
			if Calendar.due(self,_resident_name(neighbour)):
				greeting="Birthday card for "+_resident_name(neighbour)
		detail += ("    Y  " if controller else "    C  ")+greeting
	Hud.draw(self,objective,detail,clock,day,controller)


func _draw_title() -> void:
	TitleCard.draw(overlay,time,input_hint.begins_with("Stick"))


func _draw_game_menu() -> void:
	if screen==Screen.PAUSE:
		PauseBoard.draw(self)
		return
	overlay.draw_rect(Rect2(0,0,960,540),Color("#0c1b22bc"))
	overlay.draw_rect(Rect2(120,76,720,388),INK)
	overlay.draw_rect(Rect2(120,76,720,388),GOLD,false,2)
	_label(Vector2(155,126),"LAST STOP, LOUGHSIDE    /    SAVE SLOTS",22,GOLD)
	for i in slot_labels.size():
		var y := 184+i*56
		overlay.draw_rect(Rect2(152,y-30,656,46),PauseBoard.SELECTED if i==menu_row else PauseBoard.PANEL)
		_label(Vector2(166,y),"Slot %d" % (i+1),18,GOLD)
		deletion.summary(self,i,Vector2(238,y),447)
	deletion.draw(self)


func _draw_character_setup() -> void:
	if name_pad.opened:
		name_pad.draw(self)
		return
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


func _draw_storm_damage() -> void:
	for i in 7:
		var at := Vector2(1440 + i * 6, 255 + (i * 13) % 9)
		draw_rect(Rect2(at, Vector2(6,4)), Color("#593836"))
		draw_rect(Rect2(at, Vector2(5,2)), Color("#cf7950"))
	draw_line(Vector2(1451,140), Vector2(1465,156), INK, 3)
	draw_line(Vector2(1465,156), Vector2(1459,161), INK, 3)
	draw_line(Vector2(1459,161), Vector2(1473,177), INK, 3)


func _label(at: Vector2, value: String, size := 18, colour := IVORY) -> void:
	overlay.draw_string(ThemeDB.fallback_font, at, value, HORIZONTAL_ALIGNMENT_LEFT, -1, size, colour)


func _paragraph(at: Vector2, value: String, width: int, size := 20) -> void:
	var line := ""
	for word in value.split(" "):
		var longer := word if line.is_empty() else line + " " + word
		if ThemeDB.fallback_font.get_string_size(longer, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > width:
			_label(at, line, size)
			at.y += size + 5
			line = word
		else:
			line = longer
	_label(at, line, size)


func _draw_journal() -> void:
	var notes := [
		"Take Grandad's ferry from West Pier to Eastshore. Carry the flour to Maeve's counter and step back outside.",
		"Finn McCool saved the ferry but knocked the chimney off the bakery. Follow the road east past Una's house, then north to the garage.",
		"Bríd has given you flour and yeast. Sail home, bake at the cottage oven, then visit Una at the first house east of the café.",
		"Grandad made a delivery every Friday to a stop missing from the chart. Look for a brass plate at the lighthouse on Beacon Island.",
		"Follow the new light south from Beacon Island. Rosie is waiting by the boat shed beyond the pier at Willow Bank.",
		"Rosie kept one last letter for you. Check the red postbox down the path southeast of her boat shed.",
		"One bell for the post. Two for tea. Find the shelter northwest of the red postbox and ring for Finn.",
		"The spare flue is on board. Sail back to Eastshore and bring it to Maeve at the café counter.",
		"The café chimney is smoking again. Grandad's quiet Friday crossing is back on the timetable."
	]
	overlay.draw_rect(Rect2(0,0,960,540), Color("#0d1f26cb"))
	overlay.draw_rect(Rect2(120,62,720,416), INK)
	overlay.draw_rect(Rect2(120,62,720,416), GOLD, false, 2)
	_label(Vector2(160,110), "FERRY LOG     /     " + player_name, 16, GOLD)
	if legacy.pending():
		_label(Vector2(160,161),legacy.NAME,36)
		_label(Vector2(160,226),legacy.GOALS[legacy.step],24,GOLD)
		_paragraph(Vector2(160,278),legacy.HINTS[legacy.step],620)
		_label(Vector2(160,437),"J / X    Close log",16,GOLD)
		return
	if chapter.step == Chapter.Step.REOPENED:
		_round_log()
		return
	_label(Vector2(160,161), Chapter.TITLE, 36)
	overlay.draw_line(Vector2(160,184), Vector2(800,184), Color("#546d70"), 2)
	_label(Vector2(160,233), chapter.objective(self), 25, GOLD)
	_paragraph(Vector2(160,279), notes[chapter.step], 620)
	_label(Vector2(160,437), "J  /  X    Close log", 16, GOLD)


func _draw_cutscene() -> void:
	var beat := chapter.current()
	if chapter.scene=="library_card":
		library.film(self,beat)
		return
	if chapter.scene=="early_shift":
		kitchen.early_film(self,beat)
		return
	if chapter.scene=="good_for_it":
		bakery.ledger_film(self,beat)
		return
	if chapter.scene=="three_home":
		coast_trip.window.landscape(self,beat)
		return
	if chapter.scene=="extension":
		coast_trip.exchange(self,beat)
		return
	if chapter.scene=="blue_letter" and chapter.beat==1:
		post.blue_letter(self,beat[1])
		return
	var cue: String = beat[2]
	var progress := smoothstep(0.0, 2.8, chapter.elapsed)
	if cue=="homecoming":
		petition.credits(self)
		return
	if cue=="crossing":
		memory.draw(self,true)
		return
	if cue=="cafe_table":
		sunday.film(self,beat,progress)
		return
	if cue=="echo":
		Bell.echo_film(self,beat)
		return
	if cue=="boot":
		mournes.boot_film(self,beat)
		return
	if cue=="laundry":
		linen.film(self,beat)
		return
	if cue=="handlebars":
		orders.bell_film(self,beat)
		return
	if cue=="paper":
		Family.paper_film(self,beat)
		return
	if cue=="measure":
		Family.measure(self,beat)
		return
	if cue=="projector":
		Family.garden_film(self,beat)
		return
	if cue=="dough":
		bakery.dough_film(self,beat)
		return
	if cue=="sign":
		bakery.opening_film(self,beat)
		return
	if cue=="stamp":
		Family.print_bags(self,beat)
		return
	if cue=="mugs":
		Family.mugs(self,beat)
		return
	if cue=="tin":
		orders.film(self,beat,progress)
		return
	if cue=="drawing":
		Family.drawing(self,beat,progress)
		return
	if cue=="fog":
		fog.film(self,beat,progress)
		return
	if cue=="may":
		letters.film(self,beat,progress)
		return
	if cue=="penny":
		penny.film(self,beat,progress)
		return
	if cue=="tape":
		tape.film(self,beat)
		return
	if cue=="dozen":
		bakery.dozen_film(self,beat)
		return
	if cue=="sluice":
		fields.wheel_film(self,beat)
		return
	if cue=="sprouts":
		fields.class_film(self,beat)
		return
	if cue=="seed_book":
		fields.film(self,beat,progress)
		return
	if cue=="seal":
		seals.film(self,beat)
		return
	if cue=="cards":
		book.party.film(self)
		return
	if cue=="snowglass":
		festival.Winter.film(self,festival.globe)
		return
	if cue=="festival":
		festival.film(self,beat,progress)
		return
	if chapter.scene=="farls":
		bakery.griddle.film(self,beat)
		return
	if chapter.scene=="missing_bar":
		linen.music(self,beat)
		return
	if chapter.scene=="pub_reel":
		Town.performance(self,beat,progress)
		return
	if chapter.scene in Bell.SCENES:
		Bell.film(self,beat,progress)
		return
	if cue in ["catch", "crash", "giant", "repair", "relit", "memory", "tea", "lantern", "log", "notice"]:
		var picture := REPAIR if cue in ["repair", "relit"] else Chapter.SQUALL
		if cue == "memory":
			picture = MEMORY
		elif cue == "tea":
			picture = PICNIC
		elif cue == "lantern":
			picture = Lost.PROMISE
		elif cue in ["log","notice"]:
			picture = WHEELHOUSE
		var zoom := 1.0 + 0.035 * progress
		var centre := Vector2(480,270)
		if cue == "memory":
			centre.y -= 9 * progress
		if picture==Chapter.SQUALL:
			# Frame the ferry first, then follow Finn's elbow to the chimney.
			var top := -40.0
			if cue=="crash":
				zoom += 0.13
				centre.x -= 60
				top = -32.0
			elif cue=="giant":
				zoom += 0.08
				centre.x += 36
				top = -16.0
			centre.y = 270*zoom+top
		var size := Vector2(960,540) * zoom
		overlay.draw_texture_rect(picture, Rect2((centre - size / 2).round(), size.round()), false)
	if chapter.scene == "storm":
		if cue in ["westward","hand","rope","ruin"]:
			overlay.draw_rect(Rect2(0,0,960,540), Color("#18223c78"))
		for i in 86:
			var at := Vector2(fposmod(i * 137 - time * 118, 960), fposmod(i * 53 + time * 320, 540))
			overlay.draw_line(at, at + Vector2(-4,12), Color("#b2dcf675"), 1)
	overlay.draw_rect(Rect2(0,0,960,39), Color("#101f29eb"))
	var title := "THE FRIDAY POST" if chapter.scene in Post.SCENES else "THE FOURTH STOP"
	if chapter.scene=="tea":
		title="TEA ON WILLOW BANK"
	elif cue=="notice":
		title=petition.TITLE.to_upper()
		petition.notice(self,progress)
	elif chapter.scene in Lost.SCENES:
		title = "THE LOST ISLAND"
	_label(Vector2(32,26), title, 15, GOLD)
	_label(Vector2(855,26), "%02d   /   %02d" % [chapter.beat + 1, Chapter.SCENES[chapter.scene].size()], 15)
	var line: String = beat[1]
	if chapter.scene=="tea":
		line=orders.picnic_line(chapter.beat,line)
	if cue in ["catch","crash","giant"]:
		overlay.draw_rect(Rect2(0,438,960,102),INK)
		overlay.draw_rect(Rect2(0,438,960,2),GOLD)
		_label(Vector2(32,468),beat[0],17,GOLD)
		var hint := "A   Continue     Y   Skip" if input_hint.begins_with("Stick") else "E / Space   Continue     X   Skip"
		_label(Vector2(693,468),hint,15,PauseBoard.MINT)
		_paragraph(Vector2(32,497),line,892,19)
		return
	_draw_story(beat[0], line % player_name if "%s" in line else line)


func _draw_story(title: String, line: String) -> void:
	var portraits: Array = book.PEOPLE.map(func(person): return person.to_upper())
	var face := portraits.find(title.get_slice("  /",0))
	var top := -348 if stage == Stage.INTRO and dialogue_line == memory.LINE_COUNT+2 else 0
	overlay.draw_set_transform(Vector2(0,top))
	overlay.draw_rect(Rect2(24,367,912,156), Color("#142832fa"))
	overlay.draw_rect(Rect2(24,367,912,156), GOLD, false, 2)
	var left := 48
	var relative := Family.NAMES.find(title.get_slice("  /",0).capitalize())
	if relative>=0 and chapter.scene!="birthday_card":
		Family.portrait(self,relative,Vector2(30,374),4.0,conversation==Family.CAPTAIN[3])
		overlay.draw_set_transform(Vector2(0,top))
		left=185
	if face >= 0 and chapter.scene not in ["pub_reel","missing_bar"]:
		book.portrait(self,face,Rect2(30,374,144,144))
		left = 185
	_label(Vector2(left,397), title, 17, GOLD)
	_paragraph(Vector2(left,428), line, 909 - left,18 if relative>=0 and line.length()>177 else 20)
	var controller := input_hint.begins_with("Stick")
	var hint := "A  Continue" if controller else "E / Space  Continue"
	if chapter.scene in ["two_rings","two_lights","stowaway","birthday_card"] and chapter.beat==1:
		hint="Left / Right   Choose       "+("A" if controller else "E")+"   Confirm"
	if chapter.scene=="seed_club" and chapter.beat==1:
		hint="Left / Right   Choose a shoot       "+("A" if controller else "E")+"   Pick"
	if chapter.scene=="missing_bar" and chapter.beat==1:
		hint="D-pad left / right   Play bells" if controller else "Left / Right   Play bells"
	if chapter.scene=="mill_burn" and chapter.beat==1:
		hint="Left / Right   Select bend       "+("A" if controller else "E")+"   Turn clockwise"
	if chapter.scene=="library_card" and chapter.beat==1:
		hint="Left / Right    Pick stamp      "+("A" if controller else "E")+"    Stamp card"
	if chapter.scene=="three_home" and chapter.beat==1:
		hint="Left / Right   Scan shore       "+("A" if controller else "E")+"   Flash mirror"
	if chapter.scene=="extension" and chapter.beat==1:
		hint="Left / Right   Choose number     "+("A" if controller else "E")+"   Dial"
	if chapter.scene=="white_star" and chapter.beat==0:
		hint="Left / Right   Scan     "+("A" if controller else "E")+"   Look closer"
	if chapter.scene=="wind_globe" and chapter.beat<2:
		hint="Hold right   Sail to Eastshore" if chapter.beat==0 else "Hold left   Sail home"
	if chapter.scene=="farls" and chapter.beat==1:
		hint="D-pad   Turn a farl" if controller else "Arrow keys   Turn a farl"
	if chapter.scene=="fold_dough" and chapter.beat in [1,2,3]:
		hint=["Left   Fold","Right   Fold","A   Press" if controller else "E   Press"][chapter.beat-1]
	if chapter.scene=="roll_call" and chapter.beat<3:
		hint="A   Pull rope" if controller else "E / Space   Pull rope"
	if title==mournes.VIEWFINDER:
		hint = "D-pad left / right   Change lens      A   Take photo" if controller else "Left / Right   Change lens      E / Space   Take photo"
	if memory.replay_line>=0:
		hint += "       B  Return to Quests" if controller else "       Esc  Return to Quests"
	elif chapter.playing() or stage == Stage.INTRO:
		hint += "       Y  Skip scene" if controller else "       X  Skip scene"
	if book.chatting!="" and not conversation.is_empty():
		hint+="       "+book.gift_hint(self,book.chatting,controller)
	_label(Vector2(left,507), hint, 15, Color("#9edacc"))
	overlay.draw_set_transform(Vector2.ZERO)

func _items() -> Array:
	return [flour_bags, yeast, seeds, wheat, loaves, wood, fish, jam]


func _used() -> int:
	return flour_bags + yeast + seeds + wheat + loaves + wood + fish + jam


func _space(count := 1) -> bool:
	if _used() + count > Kit.CAPACITY:
		var needed := _used()+count-Kit.CAPACITY
		_show_notice("Free %d bag space%s   •   Store at home or sell to Niall" % [needed,"" if needed==1 else "s"])
		return false
	return true


func _tool_input() -> void:
	for i in Kit.ACTIONS.size():
		if Input.is_action_just_pressed(Kit.ACTIONS[i]):
			riding = false
			equipped = Kit.Tool.NONE if equipped == i else i
			cast_time = -1.0
			if equipped == Kit.Tool.NONE:
				_show_notice("Tool put away")
			elif equipped == Kit.Tool.BARROW:
				_show_notice("Wheelbarrow   %d / 20 berries" % berries)
			else:
				_show_notice(Kit.TOOLS[i])


func _by_water() -> bool:
	return (lost.unlocked() and Lost.PIER.has_point(player)) or WEST_PIER.has_point(player) or EAST_PIER.has_point(player) or BEACON_PIER.has_point(player) or Chapter.PIER.has_point(player)


func _advance_fishing(delta: float, direction: Vector2) -> void:
	if cast_time < 0.0:
		return
	if direction != Vector2.ZERO:
		reel_hits = 0
		cast_time = -1.0
		_show_notice("Cast cancelled")
		return
	if reel_pause>0:
		reel_pause = maxf(0,reel_pause-delta)
		return
	if cast_time < bite_at and cast_time + delta >= bite_at:
		sound.play("bell",0.6,1.65)
		sound.play("splash")
	cast_time += delta
	if cast_time > bite_at + (10.0 if book.close_to("Dessie") else 8.0):
		cast_time = -1.0
		_show_notice("The trout got away")


func _fish() -> void:
	if cast_time < 0.0:
		if _rowan_catch() or _space():
			sound.play("splash", 0.42)
			reel_hits = 0
			reel_pause = 0
			cast_time = 0.0
			bite_at = randf_range(1.5, 3.5)
			notice_time = 0
		return
	if cast_time < bite_at:
		_show_notice("Wait for the splash.")
		return
	if reel_pause>0:
		return
	stopped_at = _reel_position()
	reel_pause = 0.32
	if stopped_at < _green_edge() or stopped_at > 1.0-_green_edge():
		reel_hits = 0
		sound.play("splash",0.45,0.7)
		return
	reel_hits += 1
	sound.play("bell",0.48,1.0+0.2*reel_hits)
	cast_time = bite_at
	if reel_hits<3:
		return
	reel_pause = 0
	if _rowan_catch():
		_start_scene("rowan_catch")
	elif _space():
		fish += 1
		catches.record(self)
	cast_time = -1.0


func _green_edge() -> float:
	return 0.30 if catches.awards>0 else GREEN_EDGE


func _reel_position() -> float:
	return stopped_at if reel_pause>0 else pingpong((cast_time-bite_at)/SWEEP,1.0)


func _cast_offset() -> Vector2:
	# Cast diagonally off the pier, clear of the moored ferry.
	if WEST_PIER.has_point(player):
		return Vector2(115,-65)
	if EAST_PIER.has_point(player):
		return Vector2(-115,-65)
	var outward := -1 if Chapter.PIER.has_point(player) else 1
	return Vector2(119,49*outward)


func _draw_reel(controller: bool) -> void:
	var action := "A" if controller else "E"
	var title := "BITE!" if reel_hits==0 else "REEL IN"
	if reel_pause>0:
		title = "Miss!" if reel_hits==0 else "Got it!"
	_label(Vector2(28,32),title,21,GOLD)
	_label(Vector2(132,31),action+"   Stop in green",17)
	_label(Vector2(348,31),"%d / 3 in a row" % reel_hits,17,GOLD)
	var bar := Rect2(28,47,444,22)
	overlay.draw_rect(bar,Color("#ce4b48"))
	var target := Rect2(28+444*_green_edge(),47,444*(1-2*_green_edge()),22)
	overlay.draw_rect(target,Color("#35be80"))
	overlay.draw_rect(target,IVORY,false,2)
	var cursor := 28+roundf(444*_reel_position())
	overlay.draw_rect(Rect2(cursor-5,40,10,36),INK)
	overlay.draw_rect(Rect2(cursor-2,41,4,34),IVORY)


func _pick() -> void:
	if equipped != Kit.Tool.BARROW:
		_show_notice("Right arrow for the wheelbarrow")
		return
	if berries >= Kit.BARROW_LIMIT:
		_show_notice("Barrow full. Sell berries to Niall.")
		return
	var i := _ripe_bush()
	if i < 0:
		return
	picked[i] = minutes + randf_range(360.0,1440.0)
	pick_at = bushes[i]
	pick_time = 0.5
	berries = mini(Kit.BARROW_LIMIT,berries+(2 if book.close_to("Etta") else 1))
	_show_notice("Berries %d/20   •   %d for jam by the oven or sell at Niall’s" % [berries,sunday.recipe()])


func _chop() -> void:
	if equipped != Kit.Tool.AXE:
		_show_notice("Down arrow for the axe")
		return
	var tree := woods.nearby(player, false)
	if not tree.is_finite() or not _space():
		return
	sound.play("chop", 0.84, 0.92 if woods.notched == tree else 1.07)
	swing_time = 0.25
	walk_direction = player.direction_to(tree)
	if woods.swing(tree, minutes):
		wood += 1
		_show_notice("+1 firewood   •   Water the stump within two days" if book.close_to("Owen") else "5 / 5   •   +1 firewood   •   %d in backpack" % wood)
	else:
		_show_notice("Axe   %d / %d swings" % [woods.hits[tree], Woodland.SWINGS])


func _draw_tool(at: Vector2) -> void:
	if room != Room.OUTSIDE or equipped == Kit.Tool.NONE or _dialogue_open():
		return
	var side := -1 if walk_direction.x < 0 else 1
	var hand := at + Vector2(side * 6,-9)
	if equipped==Kit.Tool.CAN:
		hand+=Vector2(side*3,5)
	if equipped == Kit.Tool.BARROW:
		draw_set_transform(at, 0, Vector2(side,1))
		Kit.icon(self, equipped, Rect2(3,-22,31,30))
		if berries > 0:
			Kit.icon(self, 11, Rect2(15,-19,14,14))
		draw_set_transform(Vector2.ZERO)
	elif equipped == Kit.Tool.ROD:
		if cast_time>=0:
			side = signi(int(_cast_offset().x))
			hand = at + Vector2(side*6,-9)
		var tip := hand + Vector2(14*side,-24)
		draw_line(hand, tip, Color("#7b4929"), 2)
		draw_line(hand, tip, GOLD, 1)
		if catches.awards>0:
			var spool := hand+Vector2(side*5,-3)
			draw_circle(spool,3,INK)
			draw_circle(spool,2,GOLD)
			draw_circle(spool,1,Color("#975334"))
		var bob := tip + Vector2(2 * side, 12)
		if cast_time >= 0:
			var flight := minf(1,cast_time/0.43)
			bob = tip.lerp(at+_cast_offset()*(1.0-0.085*reel_hits),flight)
			bob.y -= sin(flight*PI)*25
			bob.y += sin(time * 5)
			if cast_time >= bite_at:
				draw_arc(bob, 5 + fposmod(time * 15, 9), 0, TAU, 18, IVORY)
				draw_circle(bob-Vector2(0,19),9,INK)
				draw_string(ThemeDB.fallback_font,bob - Vector2(3,14),"!", HORIZONTAL_ALIGNMENT_LEFT, -1, 15,GOLD)
		draw_line(tip,bob, Color("#dce8d7b2"))
		draw_circle(bob,2.5,Color("#ee513c"))
		draw_rect(Rect2(bob - Vector2(2,2),Vector2(4,2)),IVORY)
	else:
		var angle := sin(swing_time * PI / 0.25) * 1.3 if equipped == Kit.Tool.AXE else 0.0
		draw_set_transform(hand, side * angle, Vector2(side,1))
		Kit.icon(self, equipped, Rect2(-3,-14,17,17))
		draw_set_transform(Vector2.ZERO)


func _water_level() -> float:
	if screen not in [Screen.PLAY, Screen.PAUSE]:
		return 0.3
	if stage == Stage.SAILING:
		return 0.8 + minf(0.2, velocity.length() / 750.0)
	# Search the same outline used by the terrain. Curved coves often put
	# the nearest water diagonally above or below the player's feet.
	var distance := 220.0
	for island: Rect2 in (ISLANDS + [Lost.ISLAND] if lost.unlocked() else ISLANDS):
		if not _inland(player, island):
			continue
		distance = minf(distance, minf(player.y - island.position.y, island.end.y - player.y))
		for dy in range(-216, 217, 12):
			if absf(dy) > distance:
				continue
			var edge := _coast(island, player.y + dy)
			var dx := minf(absf(player.x - edge.x),absf(player.x - edge.y))
			distance = minf(distance, Vector2(dx,dy).length())
		return 1.0 - smoothstep(0.0,220.0,distance)
	return 1.0


const NEIGHBOURS := ["","Maeve","Finn","Bríd","Rosie","Una","Etta","Dessie","Niall","Malachy"]
const SMALL_TALK := [
	[],
	["Your grandad took the heel of every loaf. Said it was the only slice with a roof.","I keep a wee chair by the window for anyone who's missed the ferry. Sit a while."],
	["That van's had one careful owner. The other three were cousins of mine.","If Bríd asks, the squeak's gone. I've turned the radio up."],
	["Finn's after asking if I can mend a radio. I can hear the van from here.","Your grandad taught me engines. First lesson was how to make the tea."],
	["See a blue envelope about the place? I've checked both pockets twice.","We used to time the Friday post by the smell of Maeve's bread."],
	["There's a light out on Beacon even on a clear day. Keep an eye on it.","I still look for your grandad's cap when that boat comes in."],
	["Mind the big hollow up by the tent. That's no puddle, it's a footprint.","I packed a second flask in case the big fella's about. Might need a bucket."],
	["Fish are taking their time today. They've the right idea.","Watch the ripples off the pier. There's one there would feed the whole street."],
	["I put the flour on the bottom shelf. Learned that one the hard way.","First loaf your grandad sold me, I ate it on the walk home. I lived upstairs."],
	["You can smell the malt halfway down the coast when the wind's right.","The oldest cask here has a name scratched underneath. Recognise the writing?"]
]


func _chat_target() -> int:
	if stage==Stage.SAILING or driving or riding or cast_time>=0 or _dialogue_open():
		return -1
	var relative := Family.near(self)
	if relative>=0:
		return 31+relative
	if room==Room.CAFE and inside.distance_to(VillageLife.pose(1,minutes)[0])<30:
		return 1
	if room in [Room.PUB,Room.VET,Room.GP]:
		var visitor := Town.contact(self)
		return visitor+10 if visitor>=0 else -1
	if room!=Room.OUTSIDE:
		return -1
	var nearest := -1
	var reach := 31.0
	for person in [2,3,4,5,6,7,8,9,19,20,21,22,23,24]:
		var distance := player.distance_to(_neighbour_pose(person)[0])
		if distance<reach:
			nearest=person
			reach=distance
	return nearest


func _resident_name(person: int) -> String:
	if person>=31:
		return Family.NAMES[person-31]
	return NEIGHBOURS[person] if person<10 else Town.NAMES[person-10]


func _chat(person: int) -> void:
	if person>=31:
		if legacy.step==legacy.Step.HOME and Calendar.due(self,_resident_name(person)):
			Calendar.wish(self,_resident_name(person))
			return
		if person<34 and bakery.griddle.parcel and not (person==33 and Family.drawing_due(self)):
			bakery.griddle.share(self,person-31)
			return
		Family.chat(self,person-31)
		return
	var who := _resident_name(person)
	if Calendar.due(self,who):
		Calendar.wish(self,who)
	elif person>=10:
		Town.speak(self,person-10,true)
	else:
		var seasonal := festival.chat(self,who)
		if orders.lunch(self,person) and _neighbour_pose(5)[0]==Vector2(2350,-58):
			seasonal="She kept that spanner all those years. I thought she'd thrown it away." if person==5 else "Una's made us an egg sandwich each. She's brought one for the lad who sent me for the spanner too."
		if seasonal=="" and who=="Maeve" and post.light_on(minutes):
			seasonal="See the wee light upstairs? Conor says he can pick it out before he sees the lighthouse. I leave it on every Friday now."
		if seasonal=="" and who=="Niall" and bakery.stamp:
			if bakery.stamp_bonus(_day()):
				seasonal="I've a space in the window for you. %s extra coins for the first loaf. The wee ones are doing a grand job with those bags."%("Three" if bakery.griddle.family==7 else "Two")
			elif bakery.stamp==1:
				seasonal="Man came in asking what time the boat sailed. Hadn't the timetable handy, so I wrote it on his loaf."
			else:
				seasonal="Three people have asked if the dog delivers. I told them she's on quality control."
		_talk(who.to_upper(),seasonal if seasonal!="" else SMALL_TALK[person][_day()%2])
	if not conversation.is_empty():
		book.chatting=who


func _resident_pose(pose: Array, person: int) -> void:
	var who := _resident_name(person)
	if not conversation.is_empty() and speaker.get_slice("  /",0)==who.to_upper():
		var feet: Vector2 = pose[0]
		_draw_avatar(feet,feet.direction_to(player if room==Room.OUTSIDE else inside),0,self,person)
	else:
		_draw_avatar(pose[0],pose[1],pose[2],self,person)


func _neighbour_pose(person: int) -> Array:
	if orders.lunch(self,person):
		return VillageLife.follow(orders.LUNCH_ROUTES[person],minutes,42.0,Vector2.RIGHT if person==5 else Vector2.LEFT)
	return VillageLife.pose(person,minutes)


func _draw_resident(person: int) -> void:
	var pose := _neighbour_pose(person)
	# Resolve the walk first. A resident can be far from their usual landmark.
	if room==Room.OUTSIDE and not _visible_area().grow(40).has_point(pose[0]):
		return
	_resident_pose(pose,person)
	if person!=1 and _shower():
		Town.umbrella(self,pose[0],Color(Town.COATS[person]))


func _near_resident(person: int, base: Vector2, radius: float) -> bool:
	# Customers still accept a doorstep drop while they are out.
	return player.distance_to(base) < radius or player.distance_to(_neighbour_pose(person)[0]) < 22


func _scene_actor(at: Vector2, villager: int, offset: Vector2, start: int) -> void:
	var present := (villager == 1 and chapter.scene == "storm") or (villager == 3 and chapter.scene == "garage") or (villager == 4 and chapter.scene in ["willow","bell","post_run"]) or (villager == 5 and chapter.scene == "una")
	if not present:
		_draw_resident(villager)
		return
	if villager in [3,4,5] and chapter.scene not in ["bell","post_run"]:
		var moving: Vector2 = _neighbour_pose(villager)[0]
		if player.distance_to(moving) < 22:
			at = moving
	if chapter.beat < start:
		_draw_avatar(at, Vector2.DOWN, 0, self, villager)
		return
	var duration := offset.length() / 55.0
	var fraction := smoothstep(0.0, duration, chapter.elapsed) if chapter.beat == start else 1.0
	var feet := (at + offset * fraction).round()
	var facing := offset.normalized() if fraction < 1.0 else feet.direction_to(player)
	_draw_avatar(feet, facing, fraction * offset.length() if fraction < 1.0 else 0.0, self, villager)

func _expire_pub_order() -> void:
	festival.sync(self)
	if tracked==sunday.TITLE and not sunday.due(self):
		tracked=""
	if tracked==Town.SESSION and not Town.order_due(self):
		tracked=""


func _day() -> int:
	return floori(minutes / 1440.0)


func _order_target() -> int:
	if orders.school and player.distance_to(Lost.SCHOOL) < 24:
		return 4
	if _near_resident(5, Chapter.UNA, 27):
		return 0
	if _near_resident(3, GARAGE, 33) and mileage < _service_limit():
		return 1
	if _near_resident(4, Chapter.ROSIE, 27):
		return 2
	if player.distance_to(Chapter.BELL) < 26:
		return 3
	return -1


func _order_action() -> String:
	var customer := _order_target()
	var delivering := tracked=="Bread round" and orders.due(2,_day())
	if customer == 2 and not delivering and orders.invitation and not orders.picnic and loaves>=1:
		if berries>=3:
			return "Share 1 loaf and 3 berries for tea"
		if jam>0:
			return "Share 1 loaf and jam for tea"
	if customer == -1 or not orders.due(customer, _day()):
		return ""
	if loaves < 1:
		return "Ask about the order"
	return "Deliver to %s   +%d coins" % [RoundBook.CUSTOMERS[customer], orders.price(customer)]


func _fill_order() -> void:
	var person := _order_target()
	if not orders.due(person,_day()):
		return
	var customer: String = RoundBook.CUSTOMERS[person].to_upper()
	if loaves < 1:
		var request := "Just the one loaf for me, thanks. Anytime today will do rightly."
		if person==4:
			request="One loaf a day for the breakfast club. The families are coming over to patch the school up. Keep the receipts for the council."
			if petition.breakfasts==3:
				request="One loaf a day for the breakfast club. Leave it in the tin by the green door. Mind the lid, the gulls have it nearly figured out."
		_talk(customer,request)
		return
	loaves -= 1
	var payment := orders.deliver(person, _day())
	if riding and person in [0,1]:
		orders.stops|=1<<person
		var tip := orders.ride_tip(person)
		orders.earnings+=tip
		payment+=tip
		sound.play("bell",0.55,1.25)
		if not orders.paint:
			_show_notice(orders.route_label(self))
	coins += payment
	sound.play("till",0.6)
	var line: String = RoundBook.GREETINGS[person][_day() % 2]
	if person==0 and orders.picnic and orders.tin==0:
		orders.tin=1
		line="I left a blue tin down on Eastshore pier. Will ye fetch it? Don't laugh at the drawing inside. She was only eight."
		if tracked=="" and pin==0 and mournes.tracking=="" and book.current(self) in ["","Bread round"]:
			tracked=orders.TIN
	elif person==0 and orders.tin==3:
		line="Lunch at Bríd's again. She's put a wee chair in the garage for me. It's the passenger seat out of a Cortina."
	elif person==1 and orders.tin==3:
		line="Una brings the butter. I supply a perfectly clean screwdriver to spread it with."
	if person==4 and petition.breakfasts<3 and not petition.renewed:
		line=Lost.RECEIPTS[petition.breakfasts]
		petition.breakfasts+=1
		customer="SCHOOL RECEIPT  %d / 3"%petition.breakfasts
	if orders.remaining(_day()) == 0 and not orders.picnic and person<RoundBook.INVITATIONS.size():
		line = RoundBook.INVITATIONS[person]
	_talk(customer + "  /  +%d COINS" % payment, line)


func _loaf_task() -> String:
	return _loaf_plan()[1]


# Keep the map and HUD together when a player runs out of money mid-round.
func _loaf_plan() -> Array:
	if cupboard.stock.get("loaves",0)>0:
		return [COTTAGE_DOOR,"Take bread from the cupboard"]
	if kitchen.batch>0:
		return [COTTAGE_DOOR,kitchen.oven_hint(self)]
	if cupboard.batch(self)>0:
		return [COTTAGE_DOOR,"Bake bread at the cottage"]
	var need_flour: bool = flour_bags==0 and cupboard.stock.get("flour_bags",0)==0
	var need_yeast: bool = yeast==0 and cupboard.stock.get("yeast",0)==0
	if need_flour and wheat>0:
		return [QUERN,"Grind your wheat at the mill"]
	var cost := int(need_flour)*FLOUR_PRICE+int(need_yeast)*YEAST_PRICE
	if coins<cost:
		if fish>0:
			return [SHOP_DOOR,"Sell trout to Niall   •   %d coins"%catches.price()]
		if jam>0 or berries>0:
			return [SHOP_DOOR,"Sell jam to Niall" if jam>0 else "Sell berries to Niall"]
		if _used()>=Kit.CAPACITY:
			return [SHOP_DOOR,"Sell spare stock to Niall"]
		if need_flour and cupboard.stock.get("wheat",0)>0:
			return [COTTAGE_DOOR,"Take wheat from the cupboard"]
		var hint := "Fish at West Pier   •   Niall pays %d"%catches.price()
		if room==Room.OUTSIDE and stage==Stage.EXPLORE and WEST_PIER.has_point(player) and equipped!=Kit.Tool.ROD:
			hint="West Pier   •   Left to equip rod"
		return [Vector2(303,285),hint]
	if not need_flour:
		return [SHOP_DOOR,"Buy yeast from Niall"]
	if not need_yeast:
		return [SHOP_DOOR,"Mill wheat or buy flour"]
	return [SHOP_DOOR,"Buy flour and yeast from Niall"]


func _tea_task() -> String:
	if orders.picnic:
		return "You shared tea at Willow Bank."
	if not orders.invitation:
		return "Finish a full day's deliveries."
	if loaves==0:
		return _loaf_task()
	if berries<3 and jam==0:
		if cupboard.stock.get("jam",0)>0 or kitchen.jam_at>=0:
			return "Collect the jam at home."
		if berries+cupboard.stock.get("berries",0)>=3:
			return "Take berries from the cupboard"
		if not _has_berries(bushes.find(_tea_goal())):
			return "Rest until the woodland berries ripen."
		return "Pick blackberries    •    %d / 3 loads" % berries
	return "Meet Rosie at Willow Bank."


func _tea_goal() -> Vector2:
	if loaves==0:
		return _bread_source()
	if berries>=3 or jam>0:
		return Chapter.ROSIE
	if cupboard.stock.get("jam",0)>0 or kitchen.jam_at>=0 or berries+cupboard.stock.get("berries",0)>=3:
		return COTTAGE_DOOR
	return _berry_goal()


func _berry_goal() -> Vector2:
	# These bushes sit beside the woodland paths, away from buildings.
	var soonest := INF
	var next := COTTAGE_DOOR
	for spot in Town.BERRIES:
		var index := bushes.find(spot)
		if index<0:
			continue
		if _has_berries(index):
			return spot
		if picked[index]<soonest:
			soonest=picked[index]
			next=spot
	return next


func _order_berth() -> Vector2:
	if orders.remaining(_day()) == 0 and (orders.picnic or not orders.invitation):
		return Vector2.INF
	if loaves == 0:
		return WEST_BERTH
	if docked_berth == Lost.BERTH and orders.due(4,_day()):
		return Lost.BERTH
	if docked_berth == Chapter.BERTH and (orders.due(2,_day()) or orders.due(3,_day())):
		return Chapter.BERTH
	if orders.due(0,_day()) or orders.due(1,_day()):
		return EAST_BERTH
	if orders.due(2,_day()) or orders.due(3,_day()):
		return Chapter.BERTH
	return Lost.BERTH if orders.due(4,_day()) else Vector2.INF


func _order_goal(berth := Vector2.INF) -> Vector2:
	match docked_berth if not berth.is_finite() else berth:
		Lost.BERTH:
			return Lost.SCHOOL
		WEST_BERTH:
			return _bread_source()
		EAST_BERTH:
			return Chapter.UNA if orders.due(0,_day()) else GARAGE
		_:
			return Chapter.ROSIE if orders.due(2,_day()) else Chapter.BELL


func _round_log() -> void:
	var day := _day()
	var supply := "Loaves    %d packed    •    %d baking    •    %d stored" % [loaves,kitchen.batch,cupboard.stock.get("loaves",0)]
	PauseBoard.fit(self,Vector2(450,110),supply,352,16,IVORY)
	var invited := orders.invitation and not orders.picnic
	var title := "Rosie's picnic   •   "+_tea_task() if invited else orders.objective(day)
	PauseBoard.fit(self,Vector2(160,155),title,636,27,IVORY)
	_label(Vector2(160,199), "CUSTOMER", 15, GOLD)
	_label(Vector2(338,199), "DROP-OFF", 15, GOLD)
	_label(Vector2(660,199), "TODAY", 15, GOLD)
	for person in orders.count_customers():
		var y := 225 + person*28
		var complete := not orders.due(person, day)
		var status := "Paid" if complete else "%d coins" % orders.price(person)
		if not complete and orders.ride_tip(person):
			status+=" + 2 bike"
		_label(Vector2(160,y), RoundBook.CUSTOMERS[person])
		_label(Vector2(338,y), RoundBook.PLACES[person],17)
		_label(Vector2(660,y),status,17, Color("#9edacc") if complete else IVORY)
	var hint := "One loaf per customer each day. Complete a round for a surprise."
	if orders.invitation and not orders.picnic:
		hint = "Meet Rosie for tea. Bring a loaf and jam or 3 berries."
	elif _post_active():
		hint = "The Friday Post   •   " + post.objective(day)
	elif orders.picnic:
		hint = "Friday post   •   Collect at the red box on Fridays. Deliver to Niall."
	if _mystery():
		_label(Vector2(160,350),"The Lost Island   •   " + _rowan_objective(),17,GOLD)
		var clue: String = Lost.HINTS[lost.step]
		if _waiting():
			clue = "Keep playing or press T / Y by the cottage bed to advance the calendar. This clue stays available once its season arrives."
		_paragraph(Vector2(160,377),clue,640,16)
		_label(Vector2(160,445),"J / X   Close log     •     " + hint,14,GOLD)
		return
	_label(Vector2(160,375),hint,17,GOLD)
	_label(Vector2(160,407),"Total deliveries   %d     •     Earnings   %d coins" % [orders.sold, orders.earnings], 16)
	_label(Vector2(160,446),"J  /  X    Close log",16,GOLD)
	var footer := "Niall   •   "+orders.shopping_label(self)
	if orders.remaining(day)==0:
		footer="Round complete   •   Come for tea any day" if invited else "Round complete   •   New orders tomorrow"
	PauseBoard.fit(self,Vector2(335,446),footer,460,16,IVORY)


func _sleep() -> void:
	sleep_prompt=false
	var morning := _day() * 1440.0 + WAKE_TIME
	if morning <= minutes:
		morning += 1440.0
	kitchen.prepare(self,morning)
	_rest_until(morning)


func _rest_until(morning: float) -> void:
	tired = false
	wake_fade = 1.0
	var skipped := (morning - minutes) / 2.0
	if burn_time > 0 or not _cold():
		health = 100.0
	minutes = morning
	_expire_pub_order()
	if book.close_to("Finn McCool"):
		wood_remaining = mini(4,wood_remaining+2)
	bakery.tick(self)
	burn_time = maxf(0.0, burn_time - skipped)
	_grow_wheat(skipped)
	woods.tick(skipped, minutes, player, van)
	var field_jobs := fields.report(self)
	_show_notice("Good morning   •   " + RoundBook.DAYS[_day() % 7])
	if fields.due(self) and fields.last_pick>=0 and _day()==fields.last_pick+7:
		_show_notice("Eastshore Primary   •   Three more seed packets ready")
		notice_time=7.0
	if field_jobs!="":
		_show_notice("Wheat   •   "+field_jobs+"   •   Check Map for beds")
		notice_time=7.0
	if sunday.deliveries>0 and sunday.due(self):
		_show_notice("Sunday café order   •   One loaf and one jar for Maeve")
		notice_time=7.0
	if Calendar.birthday(_day())!="":
		_show_notice("Today is "+Calendar.birthday(_day())+"'s birthday   •   See Calendar")
		notice_time=7.0
	works.morning(self)
	if bakery.hamper(self) and _day()%112==0:
		_show_notice("New year   •   Niall left a basket outside the cottage gate")
		notice_time=8.0
	if festival.today(self)>=0:
		_show_notice(festival.TITLES[festival.today(self)]+" today at Eastshore Market Square")
		notice_time=9.0

func _toggle_bike() -> void:
	if not bike_owned:
		_show_notice("Basket bike at Niall's   •   24 coins")
		return
	if driving or stage == Stage.SAILING or room != Room.OUTSIDE:
		_show_notice("Use your bike outside on land")
		return
	riding = not riding
	cast_time = -1
	equipped = Kit.Tool.NONE
	sound.play("bell",0.26,2.4)
	_show_notice(("Riding   •   RB to stow" if input_hint.begins_with("Stick") else "Riding   •   R to stow") if riding else "Bike stowed")


func _draw_bicycle(at: Vector2) -> void:
	var direction := -1.0 if walk_direction.x < 0 else 1.0
	var ink := Color("#21242e")
	var rim := Color("#c4cbc0")
	var frame := Color(orders.PAINTS[orders.paint])
	var side := absf(walk_direction.x)>absf(walk_direction.y)
	var spacing := 11.0 if side else 0.0
	var away := not side and walk_direction.y<0
	var crank := Vector2.from_angle(pedal_distance/16)*3.6
	var trousers: Color=TROUSER_COLORS[trouser_color]
	var shoes := Color("#fff6de") if footwear==0 else Color("#784535")
	draw_set_transform(at, 0, Vector2(direction,1))
	draw_rect(Rect2(-spacing-5,3,spacing*2+10,3),Color("#30243b55"))
	if side:
		_cycle_leg(-crank,trousers.darkened(0.35),shoes.darkened(0.3))
	for sign_x in [-1,1]:
		var hub := Vector2(sign_x * spacing, -3)
		if side:
			draw_arc(hub,7,0,TAU,20,ink,2)
			draw_arc(hub,5.7,0,TAU,20,rim,1)
			for i in 3:
				var spoke := Vector2.from_angle(i * PI/3 + pedal_distance / 7.0) * 5
				draw_line(hub-spoke,hub+spoke,Color("#ced0b8a2"))
			draw_circle(hub,1.5,ink)
		else:
			draw_rect(Rect2(-2,-10,4,15),ink)
			draw_rect(Rect2(-1,-10,1,14),rim)
	if side:
		var frame_points := PackedVector2Array([Vector2(-11,-3),Vector2(-4,-12),Vector2(0,-4),Vector2(-11,-3),Vector2(0,-4),Vector2(8,-13),Vector2(11,-3)])
		draw_polyline(frame_points,ink,3)
		draw_polyline(frame_points,frame,1.5)
		draw_line(Vector2(8,-13),Vector2(7,-18),rim,2)
		draw_line(Vector2(4,-18),Vector2(9,-18),ink,2)
		draw_rect(Rect2(-8,-14,8,2),ink)
		draw_circle(Vector2(0,-4),2.5,ink)
		draw_circle(Vector2(0,-4),1.5,rim)
		_cycle_leg(crank,trousers,shoes)
		draw_rect(Rect2(-16,-12,7,2),ink)
		draw_rect(Rect2(-17,-12,2,2),Color("#e84937"))
		if orders.paint:
			draw_circle(Vector2(6,-19),2,ink)
			draw_circle(Vector2(6,-19),1.5,GOLD)
	else:
		draw_rect(Rect2(-2,-10,4,8),frame)
		draw_rect(Rect2(-8,-16,16,2),ink)
		for sign_x in [-1,1]:
			var pedal := Vector2(sign_x*4,roundi(-4+sign_x*crank.y))
			draw_line(Vector2(sign_x*2,-14),pedal,ink,5)
			draw_line(Vector2(sign_x*2,-14),pedal,trousers,3)
			draw_rect(Rect2(pedal-Vector2(2,1),Vector2(4,3)),ink)
			draw_rect(Rect2(pedal-Vector2(1,1),Vector2(3,2)),shoes)
		if away:
			draw_rect(Rect2(-2,-8,4,3),ink)
			draw_rect(Rect2(-1,-8,2,2),Color("#eb322e"))
	draw_set_transform(Vector2.ZERO)
	_draw_avatar(at+Vector2(-direction*2 if side else 0,-9),walk_direction,0,self,0,false,true)
	if away:
		return
	var basket := at + Vector2(direction * spacing - 5,-17 if side else -14)
	draw_rect(Rect2(basket,Vector2(11,7)),Color("#693c28"))
	draw_rect(Rect2(basket+Vector2.ONE,Vector2(9,5)),Color("#d69044"))
	for i in 4:
		draw_line(basket+Vector2(2+i*2,1),basket+Vector2(2+i*2,5),Color("#945a37"))
	if loaves > 0:
		Kit.icon(self,8,Rect2(basket-Vector2(0,7),Vector2(11,11)))
	draw_rect(Rect2(basket-Vector2(1,0),Vector2(13,2)),Color("#ffcc72"))


func _cycle_leg(crank: Vector2,trousers: Color,shoes: Color) -> void:
	var pedal := Vector2(0,-4)+crank
	var hip := Vector2(-4,-13)
	# Two fixed-length segments meet at the forward intersection of the knee arcs.
	var reach := pedal-hip
	var knee := hip+reach*0.5+reach.orthogonal().normalized()*sqrt(maxf(0,49-reach.length_squared()*0.25))
	var leg := PackedVector2Array([hip,knee.round(),pedal.round()])
	draw_polyline(leg,INK,5)
	draw_polyline(leg,trousers,3)
	draw_rect(Rect2(pedal.round()-Vector2(2,2),Vector2(7,4)),INK)
	draw_rect(Rect2(pedal.round()-Vector2(1,1),Vector2(5,2)),shoes)

func _season() -> int:
	return floori((_day() % 112) / 28.0)


func _night() -> float:
	var daylight := cos((minutes - 780.0) * TAU / 1440.0)
	return 1.0 - smoothstep(-0.15,0.12,daylight)


func _shower() -> bool:
	var hour := fposmod(minutes / 60.0,24.0)
	return VillageLife.wet_day(_day()) and hour >= 9 and hour < 15


func _cold() -> bool:
	return _season() == 3 or (_season() == 2 and _night() > 0.6)


func _losing_heat() -> bool:
	return _cold() and burn_time <= 0.0 and room < Room.CAFE


func _wearing_scarf() -> bool:
	return petition.breakfasts==3 and room==Room.OUTSIDE and _cold()


func _warmth(delta: float) -> void:
	if _losing_heat():
		var previous := health
		health = maxf(1,health - delta * (0.14 if _wearing_scarf() else 0.28))
		if previous == 100 or (previous >= 25 and health < 25):
			_show_notice("Cold! Feed the cottage burner.")
	elif room >= Room.CAFE or (room == Room.HOME and burn_time > 0):
		health = minf(100, health + delta * 3.0)


func _atmosphere() -> void:
	var sunlight := cos((minutes - 780.0) * TAU / 1440.0)
	var bounds := Rect2(Vector2.ZERO,VIEW_SIZE)
	var glow := 1.0 - smoothstep(0.0,0.32,absf(sunlight))
	overlay.draw_rect(bounds,Color(1.0,0.52,0.22,glow * 0.14))
	var dusk := clampf(0.17 - sunlight * 0.42, 0, 0.55)
	overlay.draw_rect(bounds, Color(0.05,0.08,0.25,dusk))
	if dusk > 0.01:
		var lamps := [Vector2(-496,206),Vector2(195,163),Vector2(1504,222),Vector2(223,197),Vector2(953,994)]
		if beacon_lit:
			lamps.append(Vector2(779,-726))
		if orders.school and petition.breakfasts>=2:
			for side in [-1,1]:
				lamps.append(Lost.SCHOOL+Vector2(46*side,-57))
		for house: Rect2 in VILLAGE_HOUSES:
			lamps.append(house.get_center())
		for door in Town.DOORS:
			lamps.append(door-Vector2(0,51))
		for origin: Vector2 in lamps:
			var at := (origin - camera.position) * CAMERA_ZOOM + VIEW_SIZE * 0.5
			if bounds.grow(34).has_point(at):
				for i in 7:
					overlay.draw_circle(at,10.0 + i * 6.0,Color(1.0,0.73,0.24,dusk * 0.11))
	if chapter.scene == "storm":
		return
	if _shower():
		overlay.draw_rect(bounds,Color("#21305433"))
		for i in 86:
			var at := Vector2(fposmod(i*173-time*65,VIEW_SIZE.x),fposmod(i*47+time*200,VIEW_SIZE.y+10)-10)
			overlay.draw_line(at,at+Vector2(-3,9),Color("#c1def16b"))
	elif _season() == 3:
		for i in 122:
			var at := Vector2(fposmod(i*173 + 10*sin(i + time*0.9) + time*7,VIEW_SIZE.x),fposmod(i*47+time*(13+i%30),VIEW_SIZE.y+3)-3)
			overlay.draw_rect(Rect2(at.round(), Vector2.ONE*(2+i%2)),Color("#f8fcffbb"))


func _update_wake(delta: float) -> void:
	for i in range(wake.size()-1,-1,-1):
		wake[i].z += delta
		if wake[i].z > 1.15:
			wake.remove_at(i)
	wake_distance += velocity.length()*delta
	if wake_distance < 4.0:
		return
	wake_distance = fmod(wake_distance,4)
	var stern := ferry - heading * 18
	for side: int in [-1,1]:
		var start := stern + heading.orthogonal() * side * (7.0 + sin(time*19))
		wake.append(Vector4(start.x,start.y,0,(heading.orthogonal()*side).angle()))


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and is_inside_tree() and is_physics_processing():
		if screen in [Screen.PLAY,Screen.PAUSE] and active_slot>=0:
			_prompt_quit()
			return
		_close_game()


func _prompt_quit() -> void:
	if quit_row<0:
		quit_row=0
		quit_warning=""
		sound.hold(true)
		overlay.queue_redraw()


func _choose_quit() -> void:
	quit_warning=""
	if quit_row==0:
		quit_row=-1
		sound.hold(not interruption.is_empty())
		_redraw()
		return
	if quit_row==1:
		if _replaying():
			quit_warning="Leave the replay before saving."
		elif saves.write_slot(active_slot,_game_state())!=OK:
			quit_warning="Save failed. Return to the game and try again."
		if quit_warning!="":
			overlay.queue_redraw()
			return
	_close_game()


func _close_game() -> void:
	# Let the audio thread release its active streams before closing the driver.
	set_physics_process(false)
	set_process_input(false)
	sound.stop_all()
	await get_tree().create_timer(0.16).timeout
	get_tree().quit()


func _draw_intro() -> void:
	if dialogue_line < memory.LINE_COUNT:
		memory.draw(self)
		return
	var beat: int = dialogue_line-memory.LINE_COUNT
	if beat>=3:
		Family.arrival(self,beat-3)
		return
	overlay.draw_texture_rect(WHEELHOUSE,Rect2(0,0,960,540),false)
	for i in 12:
		var y := 210 + fposmod(9*i,29)
		var x := 447 + roundf(11 * sin(1.7*i))
		var opacity := maxf(0,sin(time*1.6+i))
		overlay.draw_rect(Rect2(x,y,5,1),Color(1.0,1.0,0.82,opacity))
	if beat == 2:
		_draw_story("MAEVE  /  A NOTE IN THE WHEELHOUSE", INTRO_LINES[2] % player_name)
	else:
		_draw_story("WEST PIER  /  SPRING 1992", INTRO_LINES[beat])


func _post_active() -> bool:
	return orders.picnic and not post.objective(_day()).is_empty()

func _mystery() -> bool:
	return post.step == Post.Step.REGULAR and lost.step < Lost.Step.HOME


func _waiting() -> bool:
	return _mystery() and _day() < lost.ready_day()


func _rowan_objective() -> String:
	if _waiting():
		return "The Lost Island   •   " + SEASONS[Lost.SEASON[lost.step]]
	if lost.step == Lost.Step.BELL and loaves == 0:
		return _loaf_task()
	return Lost.GOALS[lost.step]


func _rowan_route() -> Array:
	if _waiting():
		return [WEST_BERTH, COTTAGE_DOOR]
	match lost.step:
		Lost.Step.LOG:
			return [WEST_BERTH, Lost.LOG]
		Lost.Step.FISH:
			return [BEACON_BERTH, BEACON_BOARDING]
		Lost.Step.ROSIE:
			return [Chapter.BERTH, Chapter.ROSIE]
		Lost.Step.SCHOOL:
			return [Lost.BERTH, Lost.SCHOOL]
		Lost.Step.STONE:
			return [Lost.BERTH, Lost.STONE]
		_:
			if loaves == 0:
				return [WEST_BERTH, _bread_source()]
			return [Lost.BERTH, Lost.BELL]


func _rowan_action() -> String:
	if not _mystery() or _waiting():
		return ""
	match lost.step:
		Lost.Step.LOG:
			if player.distance_to(Lost.LOG) < 17:
				return "Lift the loose plank"
		Lost.Step.ROSIE:
			if _near_resident(4, Chapter.ROSIE, 27):
				return "Show Rosie the brass tag"
		Lost.Step.SCHOOL:
			if player.distance_to(Lost.SCHOOL) < 25:
				return "Read the school register"
		Lost.Step.STONE:
			if player.distance_to(Lost.STONE) < 23:
				return "Clear moss from the stone"
		Lost.Step.BELL:
			if player.distance_to(Lost.BELL) < 23 and loaves > 0:
				return "Offer a loaf and ring once"
	return ""


func _rowan_catch() -> bool:
	return _mystery() and not _waiting() and lost.step == Lost.Step.FISH and BEACON_PIER.has_point(player)


func _season_input() -> bool:
	if sleep_prompt:
		if Input.is_action_just_pressed("pause_game") or Input.is_action_just_pressed("bag"):
			sleep_prompt=false
			kitchen.tonight=false
		elif Input.is_action_just_pressed("move_left") or Input.is_action_just_pressed("move_right"):
			kitchen.tonight=not kitchen.tonight and kitchen.night_batch(self)>0
		elif Input.is_action_just_pressed("interact"):
			sleep_prompt=false
			_sleep()
		_redraw()
		return true
	if season_prompt:
		if Input.is_action_just_pressed("pause_game") or Input.is_action_just_pressed("bag"):
			season_prompt = false
		elif Input.is_action_just_pressed("journal") and _festival_stop()>=0:
			season_prompt=false
			_rest_until(_festival_stop()*1440.0+WAKE_TIME)
		elif Input.is_action_just_pressed("chart"):
			var birthday := _birthday_stop()
			if birthday>=0:
				season_prompt=false
				_rest_until(birthday*1440.0+WAKE_TIME)
		elif _waiting() and Input.is_action_just_pressed("interact"):
			season_prompt = false
			_rest_until(lost.ready_day()*1440.0 + WAKE_TIME)
		_redraw()
		return true
	if room == Room.HOME and wake_fade<=0 and (_waiting() or orders.school) and _room_action() == SLEEP_ACTION and Input.is_action_just_pressed("wait_season"):
		season_prompt = true
		_redraw()
		return true
	return false


func _sleep_note(day: int) -> String:
	var today := Calendar.birthday(_day())
	if day>_day() and today in Family.NAMES and Calendar.due(self,today):
		return "Still time to make a birthday card for "+today+" today."
	var event := festival.today(self)
	if day>_day() and event>=0:
		if festival.step<5:
			return "Last chance today   •   "+festival.TITLES[event]
		if not festival.played:
			return "Last chance today   •   "+festival.BELLS
		if Family.supper_ready(self):
			return "Christmas dinner is waiting. Talk to Laura before bed."
	var next_event := festival.DATES.find(day%112)
	if next_event>=0 and cafe_open and not legacy.pending():
		if next_event==festival.SPRING:
			return "Spring Tasting   •   Bring one loaf, jam and berries"
		return festival.TITLES[next_event]+"   •   Eastshore Market Square"
	var friend := Calendar.birthday(day)
	if friend in Family.NAMES:
		return friend+"'s birthday   •   Make a birthday card at home"
	if friend!="":
		return friend+"'s birthday   •   Say hello for an extra heart"
	if works.pending>=0:
		return "Kelly's crew will finish work on "+works.PROJECTS[works.pending]+"."
	if _cold() and burn_time<=0:
		return "Light the stove before sleeping to recover health."
	return "Your wheat will keep growing while you sleep." if Crop.SPROUTING in fields.crops or Crop.RIPENING in fields.crops else "Rest up for the morning crossing."


func _draw_sleep_prompt() -> void:
	var day := _day()+(1 if fposmod(minutes,1440)>=WAKE_TIME else 0)
	var season := floori((day%112)/28.0)
	var weather := "Showers 09:00–15:00" if VillageLife.wet_day(day) else ("Cold all day" if season==3 else "Dry")
	overlay.draw_rect(Rect2(0,0,960,540),Color("#08182680"))
	var height:=318 if kitchen.rota else 270
	overlay.draw_rect(Rect2(110,135,740,height),INK)
	overlay.draw_rect(Rect2(110,135,740,height),GOLD,false,2)
	_label(Vector2(148,185),"Sleep until 07:00?",27,GOLD)
	_label(Vector2(148,229),"%s   •   %s   Day %d   Year %d"%[RoundBook.DAYS[day%7],SEASONS[season],day%112+1,1+floori(day/112.0)],21,IVORY)
	_label(Vector2(148,263),"Forecast   /   "+weather,18,IVORY)
	_paragraph(Vector2(148,310),_sleep_note(day),660,19)
	_label(Vector2(148,369),"E / A   Sleep        Esc / B   Stay up",18,GOLD)
	kitchen.bedtime(self)


func _festival_stop() -> int:
	if not (_waiting() or orders.school) or legacy.pending() or not cafe_open:
		return -1
	var limit := _day()+113 if orders.school else lost.ready_day()
	for day in range(_day()+1,limit):
		if day%112 in festival.DATES:
			return day
	return -1


func _birthday_stop() -> int:
	# Offer a family morning only if it comes before the next advertised stop.
	var limit := _festival_stop()
	if limit<0:
		if not _waiting():
			return -1
		limit=lost.ready_day()
	for day in range(_day()+1,limit):
		if Calendar.birthday(day) in Family.NAMES:
			return day
	return -1


func _draw_season_prompt() -> void:
	var stop := _festival_stop()
	var birthday := _birthday_stop()
	var pad := input_hint.begins_with("Stick")
	var target: String=SEASONS[Lost.SEASON[lost.step]] if _waiting() else "the next festival"
	var wake := lost.ready_day() if _waiting() else stop
	var days := wake-_day()
	overlay.draw_rect(Rect2(0,0,960,540),Color("#08182690"))
	overlay.draw_rect(Rect2(110,101,740,338),INK)
	overlay.draw_rect(Rect2(110,101,740,338),GOLD,false,2)
	_label(Vector2(148,151),"Rest until "+target+"?",27,GOLD)
	_paragraph(Vector2(148,194),"Wake at 07:00 on day %d of year %d, %d day%s from now. Daily orders and Friday collections in between will pass." % [wake%112+1,1+floori(wake/112.0),days,"" if days==1 else "s"],660,19)
	var today := festival.today(self)
	var person := Calendar.birthday(_day())
	if (person in Family.NAMES and Calendar.due(self,person)) or Family.supper_ready(self) or (today>=0 and (festival.step<5 or not festival.played and today in [0,1])):
		_label(Vector2(148,264),_sleep_note(_day()+1),18,GOLD)
	elif stop>=0 and stop%112==festival.DATES[festival.SPRING] and not _waiting():
		_label(Vector2(148,264),"Pack one loaf, jam and berries for the judges in Market Square.",18,GOLD)
	elif orders.school:
		_label(Vector2(148,264),"Find Erin in Eastshore Market Square.",18,GOLD)
	elif stop>=0:
		_label(Vector2(148,264),"Resting until "+target+" skips this year's festival.",18,GOLD)
	else:
		_label(Vector2(148,264),"No festival dates in between.",18,PauseBoard.MINT)
	if stop>=0:
		var event: String=festival.TITLES[festival.DATES.find(stop%112)]
		_label(Vector2(148,296 if birthday>=0 else 314),("X" if pad else "J")+"   Wake for "+event+"   •   Day %d at 07:00"%(stop%112+1),19,PauseBoard.MINT)
	if birthday>=0:
		var option := ("View" if pad else "M")+"   Wake for "+Calendar.birthday(birthday)+"'s birthday   •   Day %d at 07:00"%(birthday%112+1)
		_label(Vector2(148,326 if stop>=0 else 314),option,19,PauseBoard.MINT)
	overlay.draw_line(Vector2(148,346),Vector2(812,346),GOLD,1)
	if _waiting():
		_label(Vector2(148,393),("A" if pad else "E")+"   Rest until "+target,19,IVORY)
	_label(Vector2(616,393),"B   Stay up" if pad else "Esc / B   Stay up",19,IVORY)
