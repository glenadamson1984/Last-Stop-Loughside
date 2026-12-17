extends SceneTree

# Input-only smoke test. Use --headless --fixed-fps 60 --script res://tests/first_day.gd.
# A separate directory is assigned before the scene enters the tree.
var g
var failed := false
var frames := 0
# Add -- --deck to drive the whole journey with joypad events.
var deck := "--deck" in OS.get_cmdline_user_args()
const BUTTONS := {
	KEY_T:JOY_BUTTON_Y, KEY_LEFT:JOY_BUTTON_DPAD_LEFT,
	KEY_E:JOY_BUTTON_A, KEY_B:JOY_BUTTON_B, KEY_J:JOY_BUTTON_X,
	KEY_DELETE:JOY_BUTTON_X, KEY_ESCAPE:JOY_BUTTON_START,
	KEY_UP:JOY_BUTTON_DPAD_UP, KEY_DOWN:JOY_BUTTON_DPAD_DOWN,
	KEY_RIGHT:JOY_BUTTON_DPAD_RIGHT, KEY_M:JOY_BUTTON_BACK, KEY_R:JOY_BUTTON_RIGHT_SHOULDER
}


func _initialize() -> void:
	call_deferred("run")


func check(ok: bool, label: String) -> void:
	if ok:
		print("PASS ",label," at ",frames," ticks")
	elif not failed:
		failed=true
		push_error("BLOCKED "+label+" screen="+str(g.screen)+" stage="+str(g.stage)+" room="+str(g.room)+" position="+str(g.player)+" ferry="+str(g.ferry)+" interior="+str(g.inside)+" dialogue="+g.conversation)
		quit(1)


func frame() -> void:
	await physics_frame
	frames+=1


func tap(key := KEY_E) -> void:
	var event
	if deck:
		event=InputEventJoypadButton.new()
		event.button_index=BUTTONS[key]
	else:
		event=InputEventKey.new()
		event.keycode=key
		event.physical_keycode=key
	event.pressed=true
	Input.parse_input_event(event)
	await frame()
	await frame()
	event=event.duplicate()
	event.pressed=false
	Input.parse_input_event(event)
	await frame()


func brake(held: bool) -> void:
	if deck:
		var button := InputEventJoypadButton.new()
		button.button_index=JOY_BUTTON_LEFT_SHOULDER
		button.pressed=held
		Input.parse_input_event(button)
	elif held:
		Input.action_press("brake")
	else:
		Input.action_release("brake")


func steer(direction: Vector2) -> void:
	if deck:
		for axis in [JOY_AXIS_LEFT_X,JOY_AXIS_LEFT_Y]:
			var motion := InputEventJoypadMotion.new()
			motion.axis=axis
			motion.axis_value=direction[axis]
			Input.parse_input_event(motion)
		return
	for key in ["walk_left","walk_right","walk_up","walk_down"]:
		Input.action_release(key)
	if direction.x:
		Input.action_press("walk_left" if direction.x<0 else "walk_right",absf(direction.x))
	if direction.y:
		Input.action_press("walk_up" if direction.y<0 else "walk_down",absf(direction.y))


func travel(target: Vector2, sailing := false) -> void:
	for tick in 780:
		var at: Vector2 = g.ferry if sailing else (g.player if g.room==g.Room.OUTSIDE else g.inside)
		if at.distance_to(target)<(37 if sailing else 2.5):
			steer(Vector2.ZERO)
			if sailing:
				brake(true)
				for n in 34:
					await frame()
				brake(false)
			return
		steer(at.direction_to(target))
		await frame()
	steer(Vector2.ZERO)
	check(false,"Travel to "+str(target))


func shot(label: String) -> void:
	if DisplayServer.get_name()=="headless" or not OS.has_environment("LOUGHSIDE_TEST_SAVE_PATH"):
		return
	RenderingServer.render_loop_enabled=true
	await process_frame
	await RenderingServer.frame_post_draw
	var folder := OS.get_environment("LOUGHSIDE_TEST_SAVE_PATH")
	if folder.is_empty():
		return
	DirAccess.make_dir_recursive_absolute(folder)
	var path=folder.path_join(label+".png")
	check(root.get_texture().get_image().save_png(path)==OK,"Screenshot "+label)
	RenderingServer.render_loop_enabled=false


func follow_scene(scene: String) -> void:
	check(g.chapter.scene==scene,"Begin "+scene)
	for beat in g.Chapter.SCENES[scene].size():
		if beat==1:
			await shot(scene)
		await tap()
	check(not g.chapter.playing(),"Finish "+scene)


func sail_to(destination: Vector2) -> void:
	await travel(g._boarding_point())
	await tap()
	check(g.stage==g.Stage.SAILING,"Board for "+str(destination))
	if destination==g.Lost.BERTH or g.docked_berth==g.Lost.BERTH:
		for bend in 4:
			var waypoint: Vector2=g.lost.course(g,g._goal_position())
			if waypoint==destination:
				break
			check(waypoint in [g.Lost.TURN,g.Lost.INLET,g.Lost.CLEAR_PIER],"Follow Rosie's directions")
			await travel(waypoint,true)
			await shot("bend_%s_%d"%["out" if destination==g.Lost.BERTH else "back",bend])
		check(g.lost.course(g,g._goal_position())==destination,"Reach open water at the final bend")
	await travel(destination,true)
	await tap()
	check(g.docked_berth==destination and g.stage==g.Stage.EXPLORE,"Land at "+str(destination))


func run() -> void:
	g=load("res://ferry_run.tscn").instantiate()
	var base := OS.get_environment("LOUGHSIDE_TEST_SAVE_PATH")
	if base.is_empty():
		base="user://playtest"
	g.saves.directory=base.path_join("journey_"+str(Time.get_ticks_usec()))
	root.add_child(g)
	RenderingServer.render_loop_enabled=false
	await frame()
	if deck and DisplayServer.get_name()!="headless":
		print("Deck window ",root.size)
		check(root.size==Vector2i(1280,800),"Deck display size")
	await tap()
	await tap()
	if deck:
		await tap()
		check(g.name_pad.opened,"On-screen keyboard")
		await shot("deck_name")
		await tap()
		await tap(KEY_RIGHT)
		await tap()
		await tap(KEY_R)
		check(not g.name_pad.opened and g.name_field.text=="Ab","Enter name without hardware keyboard")
	await tap(KEY_UP)
	await tap()
	check(g.stage==g.Stage.INTRO and g.screen==g.Screen.PLAY,"New save")
	for n in g.INTRO_LINES.size()+g.memory.LINE_COUNT:
		if n==g.memory.LINE_COUNT+3:
			await shot("family")
		await tap()
	check(g.stage==g.Stage.WALK_TO_PIER,"Opening conversation")
	await shot("arrival")
	if deck:
		check(g.input_hint.begins_with("Stick"),"Controller prompts active")
		if DisplayServer.get_name()!="headless":
			check(root.get_texture().get_image().get_size()==Vector2i(1280,720),"Letterboxed 16:9 canvas")
		await tap(KEY_ESCAPE)
		for page in ["Map","Quests","Friends","Bakery","Calendar"]:
			await tap(KEY_R)
			check(g.book.page==page,"RB opens "+page)
			await shot("deck_"+page)
		await tap(KEY_R)
		await tap(KEY_ESCAPE)
		check(g.screen==g.Screen.PLAY,"Resume after visiting all tabs")
		await tap(KEY_M)
		check(g.map_open or g.book.page=="Map","View opens map")
		await tap(KEY_B)
		check(not g.map_open and g.screen==g.Screen.PLAY,"B closes map")
	await travel(Vector2(120,284))
	await travel(Vector2(281,281))
	await tap()
	check(g.stage==g.Stage.READY_TO_BOARD,"Collect the flour")
	await travel(Vector2(316,289))
	await tap()
	check(g.stage==g.Stage.SAILING,"Board ferry")
	await travel(Vector2(1304,264),true)
	await shot("landing")
	await tap()
	check(g.stage==g.Stage.WALK_TO_CAFE,"Land on Eastshore")
	await travel(Vector2(1410,221))
	await travel(Vector2(1410,266))
	await travel(Vector2(1500,266))
	await tap()
	await travel(Vector2(240,124))
	await tap()
	for n in g.CAFE_LINES.size():
		await tap()
	check(g.cafe_open and g.legacy.step==g.legacy.Step.LETTER,"Maeve gives the letter")
	await shot("letter")
	await tap(KEY_B)
	check(g.bag_open and g.legacy.step==g.legacy.Step.LETTER,"B opens backpack with envelope still sealed")
	await shot("pocket")
	await tap(KEY_J)
	check(g.catches.opened and g.catches.needed()==0,"Open the empty catch book")
	await tap(KEY_B)
	check(not g.catches.opened and g.bag_open and g.legacy.step==g.legacy.Step.LETTER,"Return to the unopened envelope")
	await tap()
	await shot("key")
	await tap()
	check(g.legacy.step==g.legacy.Step.KEY and not g.bag_open,"Get the key")
	await travel(Vector2(240,174))
	await tap()
	await travel(Vector2(1410,266))
	await travel(Vector2(1410,221))
	await travel(Vector2(1322,221))
	await tap()
	await travel(Vector2(324,327),true)
	await tap()
	check(g.stage==g.Stage.EXPLORE and g.docked_berth==g.WEST_BERTH,"Return to West Pier")
	await travel(Vector2(190,284))
	await travel(Vector2(190,208))
	await tap()
	for n in g.SHOP_LINES.size():
		await tap()
	await tap()
	await tap(KEY_DOWN)
	await tap()
	await tap(KEY_B)
	check(g.coins==4 and g.flour_bags==1 and g.yeast==1,"Buy flour and yeast")
	await travel(Vector2(190,284))
	await travel(Vector2(-510,284))
	await shot("gate")
	await travel(Vector2(-510,252))
	await tap()
	check(g.room==g.Room.HOME and g.Family.present(g),"Unlock the cottage and join the family")
	await shot("homecoming")
	await travel(Vector2(356,114))
	await tap()
	await shot("grandad")
	await tap()
	await travel(Vector2(450,132))
	await tap()
	check(g.loaves==0 and g.kitchen.batch==1,"Start baking")
	await travel(g.kitchen.BIN)
	await tap()
	check(g.cupboard.opened,"Find cottage storage while bread bakes")
	await tap(KEY_B)
	await travel(Vector2(450,132))
	for i in 800:
		if g.minutes>=g.kitchen.bread_at:
			break
		await frame()
	await tap()
	check(g.loaves==1 and g.legacy.step==g.legacy.Step.HOME,"Collect first loaf")
	await travel(Vector2(240,174))
	await tap()
	await travel(Vector2(-510,284))
	await travel(Vector2(190,284))
	await travel(Vector2(190,208))
	await tap()
	for n in 3:
		await tap(KEY_DOWN)
	await tap()
	await shot("sale")
	await tap(KEY_B)
	check(g.coins==11 and g.loaves==0,"First sale with three coins profit")
	await tap(KEY_ESCAPE)
	await tap(KEY_DOWN)
	await tap(KEY_DOWN)
	await tap()
	check(g.screen==g.Screen.SLOTS,"Save and return to slots")
	await shot("slots")
	await tap(KEY_DELETE)
	await shot("confirm")
	await tap(KEY_ESCAPE)
	await tap()
	check(g.screen==g.Screen.PLAY and g.coins==11 and g.active_slot==0,"Cancel delete and resume")
	await tap()
	await tap(KEY_DOWN)
	await tap(KEY_DOWN)
	await tap()
	await tap(KEY_B)
	check(g.coins==9 and g.seeds==1,"Buy seed after first sale")
	await travel(Vector2(190,284))
	await travel(Vector2(78,284))
	await travel(g.WHEAT_PLOT)
	await tap()
	check(g.crop==g.Crop.NEEDS_WATER,"Plant the first wheat")
	await tap(KEY_UP)
	await tap()
	check(g.crop==g.Crop.SPROUTING,"Water the new seed")
	await travel(Vector2(78,284))
	await travel(Vector2(-510,284))
	await travel(g.COTTAGE_DOOR)
	await tap()
	await travel(Vector2(74,170))
	await tap()
	check(g.sleep_prompt and g._day()==0,"Preview Saturday before sleeping")
	await shot("bedside")
	await tap(KEY_ESCAPE)
	check(not g.sleep_prompt and g._day()==0,"Cancel sleep without advancing")
	await tap()
	await tap()
	await tap()
	check(not g.sleep_prompt,"Ignore double tap while waking")
	for i in 65:
		await frame()
	check(g._day()==1 and g.crop==g.Crop.NEEDS_SECOND_WATER,"Sleep and wake to thirsty shoots")
	await shot("morning")
	await travel(Vector2(240,174))
	await tap()
	await travel(Vector2(-510,284))
	await travel(Vector2(78,284))
	await travel(g.WHEAT_PLOT)
	await shot("shoots")
	await tap()
	check(g.crop==g.Crop.RIPENING,"Water again on Saturday")
	for i in 650:
		if g.crop==g.Crop.RIPE:
			break
		await frame()
	await shot("ripe")
	await tap()
	check(g.wheat==1,"Harvest the wheat")
	await travel(g.QUERN)
	await tap()
	check(g.wheat==0 and g.flour_bags==1,"Mill homegrown flour")
	await travel(Vector2(190,284))
	await travel(Vector2(316,289))
	await tap()
	check(g.stage==g.Stage.SAILING,"Board again with homegrown flour")
	await travel(Vector2(1304,264),true)
	await tap()
	await travel(Vector2(1410,221))
	await travel(Vector2(1410,266))
	await travel(g.CAFE_DOOR)
	await tap()
	check(g.chapter.scene=="storm" and g.loaves==0,"Storm begins without a loaf on Saturday morning")
	await shot("storm_start")
	for beat in g.Chapter.SCENES["storm"].size():
		if beat==5:
			await shot("finn")
		await tap()
	check(g.chapter.step==g.Chapter.Step.BROKEN and not g.chapter.playing(),"Finn breaks the chimney")
	await shot("ruins")
	await tap(KEY_ESCAPE)
	await tap(KEY_DOWN)
	await tap(KEY_DOWN)
	await tap()
	await tap()
	check(g.screen==g.Screen.PLAY and g.chapter.step==g.Chapter.Step.BROKEN and g.flour_bags==1,"Reload after storm with flour and damage intact")
	await travel(Vector2(1950,273))
	await travel(Vector2(1950,-58))
	await travel(Vector2(2390,-52))
	await travel(g.GARAGE)
	await tap()
	check(g.chapter.scene=="garage","Reach Bríd after reloading the storm")
	await shot("workshop")
	for beat in g.Chapter.SCENES["garage"].size():
		await tap()
	check(g.chapter.step==g.Chapter.Step.OVEN and g.flour_bags==2 and g.yeast==1,"Keep homegrown flour alongside Bríd's supplies")
	await travel(Vector2(1950,-58))
	await travel(Vector2(1950,273))
	await travel(Vector2(1410,266))
	await travel(Vector2(1410,221))
	await travel(Vector2(1322,221))
	await tap()
	await travel(Vector2(324,327),true)
	await tap()
	await travel(Vector2(190,284))
	await travel(Vector2(-510,284))
	await travel(g.COTTAGE_DOOR)
	await tap()
	await travel(Vector2(450,132))
	await tap()
	check(g.kitchen.batch==1 and "Baking" in g.chapter.objective(g),"Start Una's order with Bríd's yeast")
	for i in 800:
		if g.minutes>=g.kitchen.bread_at:
			break
		await frame()
	check("Collect" in g.chapter.objective(g),"Prompt for finished bread")
	await shot("una_loaf")
	await tap()
	check(g.loaves==1 and g.flour_bags==1 and g._objective_berth()==g.EAST_BERTH,"Keep spare flour and route to Eastshore")
	await travel(Vector2(240,174))
	await tap()
	await travel(Vector2(-510,284))
	await travel(Vector2(190,284))
	await travel(Vector2(316,289))
	await tap()
	await travel(Vector2(1304,264),true)
	await tap()
	await travel(Vector2(1410,221))
	await travel(Vector2(1410,266))
	await travel(Vector2(1804,275))
	await travel(g.Chapter.UNA+Vector2(0,14))
	await tap()
	check(g.chapter.scene=="una","Deliver to Una's door")
	for beat in g.Chapter.SCENES["una"].size():
		await tap()
	check(g.chapter.step==g.Chapter.Step.SIGNAL and g.loaves==0 and g.coins==19,"Earn ten coins and reveal Beacon Island")
	await travel(Vector2(1804,275))
	await travel(Vector2(1410,266))
	await travel(Vector2(1410,221))
	await sail_to(g.BEACON_BERTH)
	await travel(g.BEACON_DOOR)
	await shot("plate")
	await tap()
	await follow_scene("signal")
	check(g.beacon_lit and g._objective_berth()==g.Chapter.BERTH,"Light the beacon and reveal Willow Bank")
	await sail_to(g.Chapter.BERTH)
	await travel(Vector2(829,1052))
	await travel(g.Chapter.ROSIE+Vector2(-12,2))
	await tap()
	await follow_scene("willow")
	await travel(g.Chapter.POSTBOX)
	await tap()
	await follow_scene("post")
	await travel(Vector2(829,1124))
	await travel(Vector2(829,994))
	await travel(g.Chapter.BELL)
	await shot("shelter")
	await tap()
	await follow_scene("bell")
	await travel(Vector2(829,994))
	await sail_to(g.EAST_BERTH)
	await travel(Vector2(1410,221))
	await travel(Vector2(1410,266))
	await travel(g.CAFE_DOOR)
	await tap()
	await travel(Vector2(200,124))
	await tap()
	await follow_scene("return")
	check(g.chapter.step==g.Chapter.Step.REOPENED and g.coins==31,"Restore Maeve's café and open daily deliveries")
	await shot("reopened")
	await tap(KEY_J)
	check(g.journal_open and g.orders.remaining(g._day())==3 and g._loaf_task()=="Buy yeast from Niall","Plan three deliveries with homegrown flour")
	await shot("round")
	await tap(KEY_J)
	check(not g.journal_open and g._objective_berth()==g.WEST_BERTH,"Follow the shopping route back to Home Island")
	await travel(Vector2(240,174))
	await tap()
	await travel(Vector2(1410,266))
	await travel(Vector2(1410,221))
	await sail_to(g.WEST_BERTH)
	await travel(Vector2(190,284))
	await travel(g.SHOP_DOOR)
	await tap()
	await tap(KEY_UP)
	check(g.shop_selection==-1 and g.orders.shopping(g)==Vector2i(2,3),"Account for homegrown flour at Niall's")
	await shot("roundshop")
	await tap()
	check(g.coins==22 and g.flour_bags==3 and g.yeast==3,"Buy the exact shortfall for three loaves")
	await tap()
	check(g.coins==22,"Avoid double charging a supplied round")
	await tap(KEY_B)
	await travel(Vector2(190,284))
	await travel(Vector2(-510,284))
	await travel(g.COTTAGE_DOOR)
	await tap()
	await travel(Vector2(450,132))
	for loaf in 3:
		await tap()
		check(g.kitchen.batch==1,"Start round loaf %d" % (loaf+1))
		for tick in 800:
			if g.minutes>=g.kitchen.bread_at:
				break
			await frame()
		await tap()
		check(g.loaves==loaf+1,"Collect round loaf %d" % (loaf+1))
	await travel(Vector2(240,174))
	await tap()
	await travel(Vector2(-510,284))
	await travel(Vector2(190,284))
	await sail_to(g.EAST_BERTH)
	await travel(Vector2(1410,221))
	await travel(Vector2(1410,266))
	await travel(Vector2(1804,275))
	await travel(g.Chapter.UNA+Vector2(0,14))
	await tap()
	check(g.orders.sold==1 and g.coins==31,"Una pays for her first regular loaf")
	await tap()
	await travel(Vector2(1804,275))
	await travel(Vector2(1950,273))
	await travel(Vector2(1950,-58))
	await travel(Vector2(2390,-52))
	await travel(g.GARAGE)
	await tap()
	check(g.orders.sold==2 and g.coins==40,"Deliver to Bríd before leaving Eastshore")
	await tap()
	await travel(Vector2(1950,-58))
	await travel(Vector2(1950,273))
	await travel(Vector2(1410,266))
	await travel(Vector2(1410,221))
	await sail_to(g.Chapter.BERTH)
	await travel(Vector2(829,1052))
	await travel(g.Chapter.ROSIE+Vector2(-12,2))
	await tap()
	check(g.orders.invitation and g.coins==51 and g.loaves==0,"Complete first round and earn a picnic invitation")
	check(g.conversation==g.RoundBook.INVITATIONS[2],"Rosie invites you in her own words")
	await shot("invitation")
	await tap()
	await tap()
	check("Tomorrow" in g.conversation,"Rosie reassures you the picnic can wait")
	await tap()
	await tap(KEY_J)
	check(g.journal_open and g.orders.remaining(g._day())==0,"Check paid orders and picnic supplies")
	await shot("paid")
	await tap(KEY_J)
	await travel(Vector2(829,1052))
	await sail_to(g.WEST_BERTH)
	await travel(Vector2(190,284))
	await travel(g.SHOP_DOOR)
	await tap()
	await tap()
	await tap(KEY_DOWN)
	await tap()
	await tap(KEY_B)
	check(g.coins==47 and g.flour_bags==1 and g.yeast==1,"Buy picnic ingredients separately from paid orders")
	await travel(Vector2(190,284))
	await travel(Vector2(-510,284))
	await travel(g.COTTAGE_DOOR)
	await tap()
	await travel(Vector2(450,132))
	await tap()
	for tick in 800:
		if g.minutes>=g.kitchen.bread_at:
			break
		await frame()
	await tap()
	check(g.loaves==1,"Bake an extra loaf for Rosie")
	await travel(Vector2(240,174))
	await tap()
	await travel(Vector2(-510,284))
	await travel(Vector2(-648,284))
	await tap(KEY_RIGHT)
	for point in [Vector2(-660,64),Vector2(-660,-88),Vector2(-562,-113)]:
		if point.x>-650:
			await travel(Vector2(-648,-128))
			await travel(Vector2(-562,-128))
		else:
			await travel(Vector2(-648,point.y))
		await travel(point)
		var previous: int=g.berries
		await tap()
		check(g.berries==previous+1,"Pick berries on the Hazel Wood loop at "+str(point))
		await travel(Vector2(-648,point.y) if point.x<-650 else Vector2(-562,-128))
	await shot("brambles")
	await travel(Vector2(-648,-128))
	await travel(Vector2(-648,284))
	await travel(Vector2(190,284))
	await sail_to(g.Chapter.BERTH)
	await travel(Vector2(829,1052))
	await travel(g.Chapter.ROSIE+Vector2(-12,2))
	await tap()
	await follow_scene("tea")
	check(g.orders.picnic and g.orders.due(3,g._day()) and g.loaves==0 and g.berries==0,"Share tea and unlock Finn's order")
	await tap(KEY_J)
	await shot("fourthorder")
	await tap(KEY_J)
	await travel(g.Chapter.POSTBOX)
	await tap()
	await follow_scene("mailbag")
	await travel(Vector2(829,1124))
	await travel(Vector2(829,994))
	await sail_to(g.WEST_BERTH)
	await travel(Vector2(190,284))
	await travel(g.SHOP_DOOR)
	await tap()
	await follow_scene("postmark")
	await tap()
	await tap(KEY_UP)
	await tap()
	await tap(KEY_B)
	check(g.coins==43 and g.flour_bags==1 and g.yeast==1,"Supply Finn's order after handing over the mail")
	await travel(Vector2(190,284))
	await travel(Vector2(-510,284))
	await travel(g.COTTAGE_DOOR)
	await tap()
	await travel(Vector2(450,132))
	await tap()
	for tick in 800:
		if g.minutes>=g.kitchen.bread_at:
			break
		await frame()
	await tap()
	check(g.loaves==1,"Pack a loaf alongside the blue letter")
	await travel(Vector2(240,174))
	await tap()
	await travel(Vector2(-510,284))
	await travel(Vector2(190,284))
	await sail_to(g.EAST_BERTH)
	await travel(Vector2(1410,221))
	await travel(Vector2(1410,266))
	await travel(g.CAFE_DOOR)
	await tap()
	await travel(Vector2(200,124))
	await tap()
	await follow_scene("blue_letter")
	await travel(Vector2(240,174))
	await tap()
	await travel(Vector2(1410,266))
	await travel(Vector2(1410,221))
	await sail_to(g.Chapter.BERTH)
	await travel(Vector2(829,994))
	await travel(g.Chapter.BELL)
	await tap()
	await follow_scene("post_run")
	check(g._mystery() and g.coins==51 and g.loaves==1,"Restore the Friday post before delivering to Finn")
	await tap()
	check(g.orders.sold==4 and g.loaves==0 and g.coins==63,"Deliver the fourth loaf at the shelter bell")
	await tap()
	await tap(KEY_J)
	await shot("mystery")
	await tap(KEY_J)
	await travel(Vector2(829,994))
	await sail_to(g.WEST_BERTH)
	await travel(g.Lost.LOG)
	await tap()
	await follow_scene("rowan_log")
	check(g._waiting() and g._festival_stop()==8,"Discover the spring festival before the summer clue")
	await travel(Vector2(190,284))
	await travel(Vector2(-510,284))
	await travel(g.COTTAGE_DOOR)
	await tap()
	await travel(Vector2(74,170))
	await tap(KEY_T)
	check(g.season_prompt,"Preview the season jump")
	await shot("season")
	await tap(KEY_B)
	check(not g.season_prompt and g._day()==1,"Cancel without losing the spring festival")
	await tap(KEY_T)
	await tap(KEY_J)
	for tick in 65:
		await frame()
	check(g._day()==8 and g.festival.today(g)==2 and not g.journal_open,"Wake on Spring Tasting day without opening the log")
	await tap(KEY_T)
	await shot("lastchance")
	await tap()
	for tick in 65:
		await frame()
	check(g._day()==28 and not g._waiting(),"Reach summer after the festival reminder")
	await travel(Vector2(240,174))
	await tap()
	await travel(Vector2(-510,284))
	await travel(Vector2(190,284))
	await sail_to(g.BEACON_BERTH)
	await tap(KEY_LEFT)
	await tap()
	check(g.cast_time>=0 and g._rowan_catch(),"Cast for the schoolbag at Beacon pier")
	for hit in 3:
		for tick in 360:
			if g.reel_pause<=0 and g.cast_time>=g.bite_at and g._reel_position()>=0.47:
				break
			await frame()
		if hit==2:
			await shot("schoolbag")
		await tap()
	await follow_scene("rowan_catch")
	check(g.lost.step==g.Lost.Step.ROSIE and g.fish==0,"Recover the brass tag instead of a trout")
	await tap(KEY_LEFT)
	await sail_to(g.WEST_BERTH)
	await travel(Vector2(190,284))
	await travel(Vector2(-510,284))
	await travel(g.COTTAGE_DOOR)
	await tap()
	await travel(Vector2(74,170))
	await tap(KEY_T)
	await tap()
	for tick in 65:
		await frame()
	check(g._day()==56,"Reach autumn with the brass tag")
	await travel(Vector2(240,174))
	await tap()
	await travel(Vector2(-510,284))
	await travel(Vector2(190,284))
	await sail_to(g.Chapter.BERTH)
	await travel(Vector2(829,1052))
	await travel(g.Chapter.ROSIE+Vector2(-12,2))
	await tap()
	await follow_scene("rowan_rosie")
	check(g.lost.unlocked() and g._objective_berth()==g.Lost.BERTH,"Rosie marks the missing island")
	await travel(Vector2(829,1052))
	await sail_to(g.Lost.BERTH)
	await shot("rowanarrival")
	await travel(g.Lost.SCHOOL)
	await tap()
	await follow_scene("rowan_school")
	await travel(Vector2(-180,-884))
	await travel(g.Lost.STONE)
	await tap()
	await follow_scene("rowan_stone")
	check(g._waiting() and g._festival_stop()==82,"Find the winter promise before Turnip Night")
	await travel(Vector2(-180,-884))
	await sail_to(g.WEST_BERTH)
	RenderingServer.render_loop_enabled=true
	g.set_physics_process(false)
	g.sound.stop_all()
	# Fixed FPS can run ahead of the audio thread. Give it real time to drain.
	var deadline := Time.get_ticks_msec()+400
	while Time.get_ticks_msec()<deadline:
		OS.delay_msec(8)
		await process_frame
	g.queue_free()
	await create_timer(0.25).timeout
	quit(1 if failed else 0)
