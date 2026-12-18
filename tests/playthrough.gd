extends SceneTree

# Run in a debug build with --headless --script res://tests/playthrough.gd.
# A watchdog exits with failure if a GDScript assertion interrupts a test.
var g
var failures := 0


func _initialize() -> void:
	call_deferred("test")


func test() -> void:
	create_timer(90).timeout.connect(func(): quit(1))
	g = load("res://ferry_run.tscn").instantiate()
	root.add_child(g)
	var folder = OS.get_environment("LOUGHSIDE_TEST_SAVE_PATH")
	if folder.is_empty():
		folder = "user://playtest"
	g.saves.directory = folder.path_join(str(Time.get_ticks_usec()))
	g._refresh_slots()
	await menus()
	await cottage_cupboard()
	await full_backpack()
	g._apply_game_state(g.new_game_state)
	await fieldwork()
	await casual_chat()
	g.set_physics_process(false)
	g._apply_game_state(g.new_game_state)
	story()
	g._apply_game_state(g.new_game_state)
	shopping_round()
	loaf_recovery()
	g._apply_game_state(g.new_game_state)
	round_trip()
	blue_tin()
	family_stamp()
	doorpost()
	friday_post()
	lost_island()
	await morning_ferry()
	await festivals()
	spring_fair()
	regatta()
	catch_book()
	preserves()
	sunday_table()
	leahs_tape()
	side_stories()
	home_album()
	bakery_progression()
	routines()
	outings()
	eastshore()
	prize_ewe()
	pub_session()
	await school_bell()
	restoration()
	west_fields()
	penny_ferry()
	seed_letters()
	fog_line()
	friendships()
	hugh_timber()
	await birthdays()
	climate()
	bedtime()
	await festival_rest()
	if failures > 0:
		quit(1)
		return
	g.queue_free()
	await create_timer(.25).timeout
	print("PASS complete")
	quit()


func restoration() -> void:
	g._apply_game_state(g.new_game_state)
	g.screen=g.Screen.PLAY
	g.stage=g.Stage.EXPLORE
	g.cafe_open=true
	g.legacy.step=g.legacy.Step.HOME
	g.player=g.Civic.MERCHANT
	g._interact()
	var w=g.works
	verify(w.opened)
	g.tracked=w.TITLE
	g.book.open_page(g,"Map")
	g.book.page=""
	g.screen=g.Screen.PLAY
	verify(g.book.current(g)==w.TITLE and g._chart_focus()==g.Civic.MERCHANT)
	verify(g._objective_berth()==g.EAST_BERTH and w.quest(g) in g.book.quests(g))
	w.opened=false
	verify(not w.book(g,0) and g.coins==8)
	g.coins=1000
	verify(not g._can_walk(w.BRIDGE))
	for job in [0,0,0,1,1,2]:
		var before=g.coins
		var cost=w.cost(g,job)
		var n=w.tier(g,job)
		g.wood=w.logs(g,job)
		verify(w.book(g,job))
		verify(g.wood==0 and g.coins==before-cost)
		verify(not w.book(g,job))
		reload_game()
		verify(w.pending==job and w.tier(g,job)==n)
		verify(g.tracked==w.TITLE and g._chart_focus()==g.COTTAGE_DOOR and g._objective_berth()==g.WEST_BERTH)
		g._sleep()
		verify(w.pending==-1 and w.tier(g,job)==n+1)
		verify(g.coins==before-cost)
	verify(g._can_walk(w.BRIDGE) and not g._can_walk(w.BRIDGE+Vector2(0,40)))
	g.player=w.BRIDGE+Vector2(66,0)
	walk(w.BRIDGE-Vector2(61,0))
	verify(g._chart_focus()==w.CACHE and not w.complete())
	walk(w.CACHE)
	var before=g.coins
	g._interact()
	verify(w.collected and g.coins==before+15 and g.wood==4)
	g._interact()
	reload_game()
	verify(w.collected and w.prompt(g)=="" and g.tracked=="" and w.quest(g)[2])
	verify(not w.book(g,0) and not w.book(g,1) and not w.book(g,2))
	print("PASS builder job queue, three home stages, ferry refit, bridge shortcut and one-time cache")


func school_bell() -> void:
	g._apply_game_state(g.new_game_state)
	g.screen=g.Screen.PLAY
	g.stage=g.Stage.EXPLORE
	g.cafe_open=true
	g.legacy.step=g.legacy.Step.HOME
	g.ferry=g.EAST_BERTH
	g.docked_berth=g.EAST_BERTH
	var school=g.Civic
	for i in 6:
		verify(not school.pupil(i,1440+500).is_finite())
		verify(not school.pupil(i,2880+500).is_finite())
		for t in range(49):
			var at = school.pupil(i,480+i*2+t)
			verify(g._can_walk(at))
			verify(at==school.pupil(i,948+i*2-t))
		verify(school.pupil(i,528+i*2)==school.SCHOOL)
	g.minutes=600
	g.player=Vector2(1954,280)
	walk(Vector2(2640,280))
	walk(school.SCHOOL)
	g._interact()
	verify(g.room==g.Room.SCHOOL)
	reload_game()
	walk(Vector2(240,100))
	walk(Vector2(157,100))
	g._interact()
	verify(g.speaker=="CONOR")
	g._interact()
	walk(Vector2(240,100))
	walk(g.EXIT)
	g._interact()
	verify(g.player==school.SCHOOL and g.room==g.Room.OUTSIDE)
	var before=g.coins
	for step in 5:
		if step==1:
			g.player=school.SCHOOL
			g._interact()
			for i in 6:
				g.inside=school.DESKS[i]+Vector2(0,19)
				verify("about the bell" in g._room_action())
				g._interact()
				verify(g.conversation==g.Bell.WITNESSES[i])
				g._interact()
				verify(g.Bell.lead_count(g)==1+floori(i/2.0))
			g.inside=g.EXIT
			g._interact()
			reload_game()
			verify(g.bell_leads==7)
		if step==2:
			g.minutes=82*1440+600
			g.festival.sync(g)
			verify(g.festival.today(g)==0)
		g.player=g.Bell.target(step)
		verify(g._can_walk(g.player))
		g._interact()
		if step==4:
			verify(g.statement.opened)
			g.set_physics_process(true)
			var snapshot=g.minutes
			await key(KEY_E)
			verify(g.statement.hint!="" and g.coins==before and g.minutes==snapshot)
			await pad(JOY_BUTTON_B)
			verify(not g.statement.opened and g.bell_case==4)
			await pad(JOY_BUTTON_A)
			verify(g.statement.opened and g.statement.hint=="")
			await pad(JOY_BUTTON_DPAD_DOWN)
			await pad(JOY_BUTTON_A)
			verify(g.statement.question==1)
			await key(KEY_W)
			await key(KEY_E)
			verify(g.statement.question==2)
			await key(KEY_E)
			g.set_physics_process(false)
			verify(not g.statement.opened and g.chapter.scene=="bell_award")
		reload_game()
		if step in [1,2]:
			verify(not g.conversation.is_empty())
			g._interact()
		else:
			finish_scene({0:"bell_theft",3:"bell_found",4:"bell_award"}[step])
		verify(g.bell_case==step+1)
		if step<4:
			verify(g._chapter_goal(true)==g.Bell.target(step+1))
	verify(g.coins==before+25 and g.tracked=="")
	g._interact()
	g._interact()
	verify(g.coins==before+25)
	g.player=g.Bell.target(1)
	verify(g.Bell.action(g)=="")
	g.minutes=84*1440+541
	g.festival.sync(g)
	verify(g.Bell.action(g)==g.Bell.RING)
	g._interact()
	verify(g.chapter.scene=="roll_call")
	g._interact()
	reload_game()
	verify(g.chapter.scene=="roll_call" and g.chapter.beat==1)
	finish_scene("roll_call")
	verify(g.bell_echo and g.coins==before+25)
	g._interact()
	g._advance_scene(true)
	verify(g.bell_echo and g.coins==before+25)
	g.mournes.etta(g)
	verify(g.mournes.giant==1 and "PRESENT" in g.conversation)
	g._interact()
	g.player=g.mournes.PRINT+Vector2(42,4)
	g._interact()
	verify(g.mournes.giant==2)
	g._interact()
	g.player=g.mournes.CAIRN
	g._interact()
	g._advance_scene(true)
	g.mournes.asked_lace=true
	reload_game()
	verify(g.chapter.scene=="eleven_yards" and g.mournes.asked_lace and g.chapter.beat==2)
	g._interact()
	g._advance_scene(true)
	g.player=g.mournes.TENT
	g._interact()
	verify("grandad" in g.conversation and g.coins==before+37)
	g._interact()
	reload_game()
	verify(g.mournes.giant==4 and g.mournes.asked_lace)
	g.player=g.Bell.target(1)
	g.minutes=84*1440+901
	verify(g.Bell.action(g)=="")
	print("PASS six weekday school runs, classroom, clue saves, statement retries and deductions, recovered bell and police medal")


func pub_session() -> void:
	g._apply_game_state(g.new_game_state)
	g.screen=g.Screen.PLAY
	g.stage=g.Stage.EXPLORE
	g.cafe_open=true
	g.legacy.step=g.legacy.Step.HOME
	g.room=g.Room.PUB
	g.inside=Vector2(240,144)
	g.loaves=1
	var before=g.coins
	for day in [0,1]:
		g.minutes=1440*day+600
		g._interact()
		g._interact()
		verify(g.Town.order_due(g)==(day==1))
	verify(g.loaves==1 and not g.Town.ready(g))
	g.tracked=g.Town.SESSION
	verify(g._objective_berth()==g.WEST_BERTH and g._chapter_goal(true)==g.COTTAGE_DOOR)
	g.loaves=4
	verify(g._objective_berth()==g.EAST_BERTH)
	verify(g._room_action().contains("16") and g._chapter_goal(true)==g.Town.DOORS[0])
	g._interact()
	reload_game()
	verify(g.loaves==2 and g.pub_day==1 and g.coins==before+16 and g.tracked=="")
	g._physics_process(0.1)
	verify(g.sound.reel.playing)
	finish_scene("pub_reel")
	for day in [1,2,7]:
		g.minutes=1440*day+600
		g._interact()
		g._interact()
		verify(g.Town.ready(g)==(day==7))
	g._interact()
	g._interact()
	reload_game()
	verify(g.loaves==0 and g.coins==before+32 and g.pub_day==7 and not g.Town.order_due(g))
	g.minutes=14*1440+600
	g.tracked=g.Town.SESSION
	verify(g.Town.order_due(g))
	g._sleep()
	verify(g.tracked=="" and not g.Town.order_due(g))
	g.minutes=21*1440+1439.9
	g.tracked=g.Town.SESSION
	g._physics_process(0.1)
	verify(g.tracked=="" and not g.Town.order_due(g))
	print("PASS Copper Hare reel, friendship unlock, standing Friday order and save isolation")


func casual_chat() -> void:
	g._apply_game_state(g.new_game_state)
	g.screen=g.Screen.PLAY
	g.stage=g.Stage.WALK_TO_PIER
	g.minutes=485
	g.player=g.Town.position(13,g.minutes)
	g.set_physics_process(true)
	await key(KEY_C)
	verify(g.speaker=="BERT" and g.book.hearts.get("Bert")==1)
	var paused_at: float = g.minutes
	await physics_frame
	verify(g.minutes==paused_at)
	await key(KEY_E)
	await pad(JOY_BUTTON_Y)
	verify(g.speaker=="BERT" and g.book.hearts.get("Bert")==1)
	await pad(JOY_BUTTON_A)
	g.stage=g.Stage.EXPLORE
	g.room=g.Room.PUB
	g.inside=g.Town.indoor(0,g.minutes)[0]
	g.book.hearts["Seamus"]=2
	g.book.last["Seamus"]=g._day()
	g.loaves=2
	await pad(JOY_BUTTON_Y)
	verify(g.speaker=="SEAMUS" and g.loaves==2 and g.pub_day<0)
	await pad(JOY_BUTTON_A)
	verify(g._room_action()=="Sell two loaves for 16 coins")
	g.room=g.Room.SCHOOL
	verify(g._chat_target()==-1)
	g.room=g.Room.OUTSIDE
	g.minutes=2*1440+485
	g.player=g.Town.position(13,g.minutes)
	await pad(JOY_BUTTON_Y)
	verify(g.book.hearts["Bert"]==3 and g.book.wishes.get("Bert")==2)
	await key(KEY_E)
	await key(KEY_C)
	verify(g.book.hearts["Bert"]==3)
	g.jam=2
	await key(KEY_J)
	verify(g.jam==1 and g.book.hearts["Bert"]==4 and not g.journal_open)
	await key(KEY_E)
	reload_game()
	await pad(JOY_BUTTON_Y)
	await pad(JOY_BUTTON_X)
	verify(g.jam==1 and g.book.hearts["Bert"]==4)
	await pad(JOY_BUTTON_A)
	g.minutes+=7*1440
	g.player=g.Town.position(13,g.minutes)
	await pad(JOY_BUTTON_Y)
	await pad(JOY_BUTTON_X)
	verify(g.jam==0 and g.book.hearts["Bert"]==6)
	await pad(JOY_BUTTON_A)
	verify(g.book.chatting=="")
	print("PASS moving neighbour, chat pauses time, controller chat without trading")


func routines() -> void:
	g._apply_game_state(g.new_game_state)
	g.screen=g.Screen.PLAY
	g.stage=g.Stage.WALK_TO_PIER
	for person in g.VillageLife.ROUTES:
		var previous: Vector2 = g.VillageLife.pose(person,480)[0]
		var facing: Vector2 = g.VillageLife.pose(person,480)[1]
		var moved := false
		var rested := false
		for tick in 640:
			var pose=g.VillageLife.pose(person,480+tick/8.0)
			var feet: Vector2 = pose[0]
			if person==1:
				verify(feet.y>=119 and feet.y<=180)
			elif not g._can_walk(feet):
				print("Blocked waypoint ",person," at ",feet)
				verify(false)
				break
			if feet!=previous:
				moved=true
				verify(feet.distance_to(previous)<8.1)
				if pose[1]==facing and pose[2]>0:
					verify(previous.direction_to(feet).dot(facing)>0.85)
			elif pose[2]==0:
				rested=true
			previous=feet
			facing=pose[1]
		verify(moved and rested)
	verify(g.VillageLife.pose(23,481)[0]!=g.VillageLife.pose(23,721)[0])
	verify(g._can_walk(g.coast_trip.BOARD))
	for i in 9:
		var a=g.Town.indoor(i,480)[0]
		verify(g.Town.indoor(i,480+g.Town.SHIFTS[i][0].z+1)[0]!=a)
	g.minutes=485
	g.player=g.Town.position(13,g.minutes)
	g._interact()
	verify(g.speaker=="BERT")
	g._interact()
	g.player=Vector2(-510,284)
	g._interact()
	verify(g.speaker=="THE COTTAGE" and g.conversation.contains("I wonder how we get inside") and g.room==g.Room.OUTSIDE)
	g._interact()
	print("PASS morning routes, facing, stops, first dock greeting and locked cottage from lane")


func outings() -> void:
	g._apply_game_state(g.new_game_state)
	g.legacy.step=g.legacy.Step.HOME
	g.minutes=13*60
	verify(g.Family.outside(g))
	for i in 4:
		verify(g._can_walk(g.Family.position(g,i)))
	g.minutes=18*60
	verify(not g.Family.outside(g))
	g.minutes=84*1440+13*60
	verify(not g.Family.outside(g))
	g._apply_game_state(g.new_game_state)
	g.screen=g.Screen.PLAY
	g.stage=g.Stage.EXPLORE
	g.cafe_open=true
	g.legacy.step=g.legacy.Step.HOME
	for day in [1,2]:
		var start := 600 if day==1 else 540
		var end := 840 if day==1 else 900
		for i in range(9,15):
			var route=g.VillageLife.WEEKEND_ROUTES[i+10] if day==1 else g.VillageLife.RAIN_ROUTES[i+10]
			var visited := false
			for stop in route:
				if stop.z>0:
					for door in g.Town.DOORS:
						verify(door.distance_to(Vector2(stop.x,stop.y))>23)
			var previous=g.Town.position(i,day*1440+start-0.25)
			for tick in range(-1,361):
				g.minutes=day*1440+start+tick*0.25
				var feet=g.Town.position(i,g.minutes)
				if previous.distance_to(feet)>15 or not g._can_walk(feet):
					print("Blocked outing ",day," ",i," ",previous," to ",feet)
					verify(false)
					break
				visited=visited or feet==Vector2(route[route.size()/2].x,route[route.size()/2].y)
				previous=feet
			verify(visited)
			verify(g.Town.position(i,day*1440+end-0.01).distance_to(g.Town.position(i,day*1440+end))<=1)
	g.minutes=2*1440+625
	g.player=g.Town.position(13,g.minutes)
	reload_game()
	verify(g._shower() and g.player==g.Town.position(13,g.minutes))
	g._interact()
	verify(g.speaker=="BERT" and g.conversation==g.Town.WET_LINES[4])
	g._interact()
	verify(not g.VillageLife.wet_day(86))
	print("PASS weekend and rainy day visits, connected routes, rain conversation and reload")


func prize_ewe() -> void:
	g._apply_game_state(g.new_game_state)
	g.screen=g.Screen.PLAY
	g.stage=g.Stage.EXPLORE
	g.cafe_open=true
	g.legacy.step=g.legacy.Step.HOME
	g.docked_berth=g.EAST_BERTH
	g.ferry=g.EAST_BERTH
	g.minutes=510
	g.player=g.Town.DOORS[1]
	g.Town.speak(g,4,true)
	verify(g.ewe_step==1)
	g._interact()
	g.tracked=g.Town.EWE
	reload_game()
	for minute in range(480,1201,4):
		g.minutes=minute
		g.player=g.Town.ewe_pose(g)[0]
		verify(g._can_walk(g.player) and g._goal_position()==g.player)
	g._interact()
	verify(g.ewe_step==2)
	g._interact()
	reload_game()
	verify(g._goal_position()==g.Town.DOORS[1])
	var purse: int=g.coins
	g.Town.speak(g,5)
	verify(g.ewe_step==3 and g.tracked=="" and g.coins==purse+8)
	g._interact()
	reload_game()
	g.Town.speak(g,5)
	verify(g.Town.ewe_entry(g)[2] and g.coins==purse+8)
	g._interact()
	print("PASS Bridie's route, saved clue and one-time prize")


func eastshore() -> void:
	g._apply_game_state(g.new_game_state)
	g.screen = g.Screen.PLAY
	g.stage = g.Stage.EXPLORE
	g.cafe_open = true
	g.legacy.step = g.legacy.Step.HOME
	g.docked_berth = g.EAST_BERTH
	g.ferry = g.EAST_BERTH
	g.player = g.CAFE_DOOR
	verify(g.book.PEOPLE.size()==25 and g.COTTAGE_DOOR.distance_to(g.SHOP_DOOR)>600)
	walk(Vector2(1500,284))
	walk(Vector2(1954,284))
	walk(Vector2(1954,822))
	for i in 3:
		var door = g.Town.DOORS[i]
		walk(Vector2(door.x,822))
		walk(door)
		verify(not g._can_walk(door-Vector2(0,38)))
		g._interact()
		verify(g.room==g.Room.PUB+i)
		reload_game()
		verify(g.room==g.Room.PUB+i)
		if i==2:
			g.health=35
		for target in [Vector2(240,144),Vector2(88,148),Vector2(394,148)]:
			walk(target)
			g._interact()
			verify(g.conversation!="")
			g._interact()
		walk(g.EXIT)
		g._interact()
		verify(g.room==g.Room.OUTSIDE and g.player==door)
		walk(Vector2(door.x,822))
	verify(g.health==100)
	for i in range(9,15):
		for minute in [480,495,510,525]:
			g.player = g.Town.position(i,minute)
			verify(g._can_walk(g.player))
		g.player=g.Town.position(i,g.minutes)
		g._interact()
		verify(g.speaker==g.Town.NAMES[i].to_upper() and g.conversation!="")
		g._interact()
	reload_game()
	for who in g.Town.NAMES:
		verify(g.book.hearts.get(who,0)==1)
	g.docked_berth=g.WEST_BERTH
	g.player=g.COTTAGE_DOOR
	walk(Vector2(-510,285))
	walk(Vector2(-648,285))
	walk(Vector2(-648,-129))
	walk(Vector2(-357,-129))
	walk(Vector2(-357,285))
	walk(Vector2(190,285))
	walk(g.SHOP_DOOR)
	var old = g._game_state()
	old.player = g.COTTAGE.get_center()
	old.van_owned = true
	old.van = g.Town.DOORS[0]-Vector2(0,30)
	g._apply_game_state(old)
	verify(g._can_walk(g.player) and g._can_walk(g.van))
	print("PASS 25 friends, town venues, GP visit, forest trail and moved buildings")


func hugh_timber() -> void:
	g._apply_game_state(g.new_game_state)
	g.screen=g.Screen.PLAY
	g.stage=g.Stage.EXPLORE
	g.legacy.step=g.legacy.Step.HOME
	g.book.hearts["Hugh"]=4
	g.coins=40
	g.wood=4
	verify(g.works.logs(g,2)==5 and not g.works.book(g,2))
	g._chat(g.book.PEOPLE.find("Hugh"))
	verify(g.book.close_to("Hugh") and g.coins==45)
	g._interact()
	reload_game()
	verify(g.works.logs(g,3)==0 and g.works.logs(g,0)==1 and g.works.logs(g,1)==1)
	verify(g.works.logs(g,2)==4 and g.works.book(g,2))
	verify(g.wood==0 and g.coins==0)
	g.works.morning(g)
	verify(g.works.logs(g,2)==0 and not g.works.book(g,2))
	g.bakery.level=5
	verify(g.works.logs(g,3)==0)
	g.coins=24
	g.cupboard.stock["wood"]=3
	verify(g.works.needed(g,1)=="1 coin" and not g.works.book(g,1))
	verify(g.cupboard.stock.wood==3)
	g.coins=25
	verify(g.works.book(g,1) and g.cupboard.stock.wood==2 and g.coins==0)
	g.works.morning(g)
	g.wood=1
	g.coins=70
	verify(g.works.book(g,1) and g.cupboard.stock.wood==0 and g.wood==0)
	reload_game()
	verify(g.works.pending==1 and g.works.timber(g)==0 and not g.works.book(g,1))
	print("PASS Hugh's salvaged timber, exact payment and completed jobs")


func birthdays() -> void:
	g._apply_game_state(g.new_game_state)
	g.screen=g.Screen.PLAY
	g.stage=g.Stage.EXPLORE
	g.cafe_open=true
	g.legacy.step=g.legacy.Step.HOME
	var seen := []
	for day in g.Calendar.DAYS:
		var who=g.Calendar.birthday(day)
		verify(who in g.book.PEOPLE and who not in seen and day not in g.festival.DATES)
		seen.append(who)
		g.minutes=day*1440+600
		g.book.row=day
		verify(g.Calendar.due(g,who))
		g.Calendar.wish(g,who)
		verify(g.book.hearts[who]==2 and not g.Calendar.due(g,who))
		g._interact()
	verify(seen.size()==24)
	reload_game()
	g.minutes=2*1440+485
	verify(not g.Calendar.due(g,"Bert"))
	g.minutes+=112*1440
	g.book.hearts["Bert"]=3
	var balance=g.coins
	g._chat(23)
	verify(g.book.hearts["Bert"]==5 and g.coins==balance+5)
	g._interact()
	g._chat(23)
	verify(g.book.hearts["Bert"]==5 and g.coins==balance+5)
	g._interact()
	print("PASS birthday dialogue, annual rollover and five-heart bonus")
	verify(g.library.unlocked(g))
	g.library.step=1
	g.tracked=g.library.TITLE
	g.room=g.Room.SCHOOL
	g.inside=g.library.DESK
	g._interact()
	g._interact()
	g.library.stamped=2
	reload_game()
	verify(g.chapter.scene=="library_card" and g.library.stamped==2)
	var pocket: int=g.coins
	g._advance_scene(true)
	g.library.finish(g)
	verify(g.coins==pocket+10 and g.library.step==2)
	var before_pages=g.book.hearts.duplicate()
	for page in 4:
		verify(g.library.next_day(g._day())==g._day())
		g._interact()
		g._interact()
		reload_game()
		verify(g.library.pages==page+1 and g.library.selected==page)
		if page<3:
			verify(g.library.next_day(g._day())==g._day()+7)
		g.minutes+=6*1440
		g._interact()
		g._interact()
		verify(g.library.pages==page+1)
		g.minutes+=1440
	verify(g.book.hearts==before_pages and not g.tracked and g.library.entry(g)[2])
	verify(g.library.next_day(g._day())==-1)
	g.screen=g.Screen.PAUSE
	g.book.open_page(g,"Quests")
	g.book.row=g.book.quests(g).map(func(entry): return entry[0]).find(g.library.TITLE)
	verify(g.book.row>=0)
	g.set_physics_process(true)
	await pad(JOY_BUTTON_X)
	verify(g.book.reading==3)
	await key(KEY_RIGHT)
	verify(g.book.reading==0)
	await pad(JOY_BUTTON_DPAD_LEFT)
	verify(g.book.reading==3)
	await key(KEY_B)
	verify(g.book.reading==-1 and g.book.page=="Quests" and g.library.pages==4)
	g.set_physics_process(false)
	g.book.page=""
	g.screen=g.Screen.PLAY
	g.room=g.Room.OUTSIDE
	print("PASS four weekly library pages, no duplicate tenner or remote friendship")
	for i in 4:
		var date: int=g.book.party.DATES[i]
		var relative: String=g.Family.NAMES[i]
		verify(not date in g.Calendar.DAYS and not date in g.festival.DATES)
		g.minutes=date*1440+510
		g.book.row=date
		verify(g.Calendar.due(g,relative) and g.Calendar.visit(g)>=0)
		g._enter(g.Room.HOME)
		g._chat(31+i)
		verify(g.chapter.scene=="birthday_card")
		g._advance_scene(true)
		g._advance_scene(true)
		verify(g.chapter.beat==1 and not g.book.party.cards.has(relative))
		g.book.party.choice=1
		reload_game()
		finish_scene("birthday_card")
		verify(not g.Calendar.due(g,relative) and g.book.party.cards[relative]==2*i+1)
		g.minutes+=112*1440
		g._chat(31+i)
		verify(g.book.party.choice==0)
		finish_scene("birthday_card")
		verify(g.book.party.cards[relative]==2*i and not g.book.hearts.has(relative))
	g.room=g.Room.OUTSIDE
	g.ferry=g.WEST_BERTH
	g.docked_berth=g.WEST_BERTH
	g.player=g._boarding_point()
	verify(g.seals.offer(g))
	g.seals.depart(g)
	finish_scene("small_skipper")
	g._interact()
	verify(not g.seals.aboard and g.seals.offer(g))
	g.seals.depart(g)
	finish_scene("small_skipper")
	g.ferry=g.seals.WATCH
	g.velocity=Vector2(60,0)
	g._interact()
	verify(not g.chapter.playing() and g.seals.aboard)
	g.velocity=Vector2.ZERO
	g._interact()
	g._advance_scene(true)
	reload_game()
	verify(g.seals.aboard and not g.seals.found and g.seals.near(g))
	g.seals.found=true
	reload_game()
	verify(g._goal_position()==g.WEST_BERTH)
	g.ferry=g.WEST_BERTH
	g._interact()
	finish_scene("seal_log")
	verify(g.seals.voyages==1 and not g.seals.offer(g))
	g.minutes+=7*1440
	verify(g.seals.offer(g))
	print("PASS Joshua at the wheel, slow approach, interrupted outing and weekly reset")
	g._apply_game_state(g.new_game_state)
	verify(g.book.party.cards.is_empty())
	print("PASS family cards, cottage marker, saved choice and next birthday")


func fog_line() -> void:
	g._apply_game_state(g.new_game_state)
	g.screen=g.Screen.PLAY
	g.stage=g.Stage.EXPLORE
	g.cafe_open=true
	g.legacy.step=g.legacy.Step.HOME
	g.chapter.step=g.Chapter.Step.REOPENED
	var route=g.fog
	verify(not route.available(g))
	g.works.ferry=1
	g.Family.chat(g,0)
	verify(g.conversation==g.Family.LAMPS[0])
	g._interact()
	verify(route.entry() in g.book.quests(g))
	g.player=g._boarding_point()
	g._interact()
	verify(g.stage==g.Stage.SAILING)
	verify(route.offer(g))
	g.pin=1
	verify(not route.offer(g))
	g.pin=0
	g.tracked="Another quest"
	verify(not route.offer(g))
	g.tracked=route.TITLE
	var before=g.coins
	for i in 3:
		verify(g._goal_position()==route.MARKS[i])
		via(route.MARKS[i])
		g.velocity=Vector2(80,0)
		g._interact()
		verify(route.lit==i)
		g.velocity=Vector2.ZERO
		g._interact()
		if i==2:
			verify(g.chapter.scene==route.SCENE and g.coins==before)
			g._interact()
			reload_game()
			verify(g.chapter.beat==1)
			finish_scene(route.SCENE)
		else:
			verify(route.lit==i+1 and g.conversation==route.LOG[i])
			g._interact()
		reload_game()
		verify(route.lit==i+1 and g.stage==g.Stage.SAILING)
	g._interact()
	verify(g.coins==before+15 and g.tracked=="" and route.entry()[2])
	g.minutes=1200
	g.room=g.Room.HOME
	g.Family.chat(g,2)
	verify(g.conversation==g.Family.LIGHTS[2])
	g._interact()
	print("PASS ferry refit, three buoy routes, brake checks and pennant")


func seed_letters() -> void:
	g._apply_game_state(g.new_game_state)
	g.screen=g.Screen.PLAY
	g.stage=g.Stage.EXPLORE
	g.cafe_open=true
	g.legacy.step=g.legacy.Step.HOME
	g.chapter.step=g.Chapter.Step.REOPENED
	g.minutes=600
	var story=g.letters
	verify(not story.available(g))
	g.book.hearts["Aoife"]=2
	for n in 5:
		verify(story.entry() in g.book.quests(g))
		g.player=story.goal(g)
		verify(g._can_walk(g.player))
		if n>0:
			verify(g._chapter_goal(true)==g.player and g._objective_berth()==story.berth(g))
		g._interact()
		if n==3:
			g._interact()
			reload_game()
			verify(g.chapter.beat==1 and story.step==3)
			finish_scene("may_letter")
		verify(story.step==n+1)
		if n!=3:
			g._interact()
		reload_game()
	verify(g.tracked=="" and story.entry()[2])
	g.player=story.HOME
	g.wood=20
	g._interact()
	verify(g.seeds==0 and story.taken[0]==-1)
	g.wood=0
	for site in [story.HOME,story.WILLOW]:
		g.player=site
		g._interact()
		reload_game()
		g._interact()
		g._interact()
	verify(g.chapter.scene=="may_letter")
	g._advance_scene(true)
	verify(g.seeds==2 and story.step==5)
	g.minutes+=7*1440
	g._interact()
	verify(g.seeds==3)
	g._chat(20)
	verify("pansies" in g.conversation or "crayons" in g.conversation)
	g._interact()
	g._chat(19)
	verify("sparrows" in g.conversation or "gas bills" in g.conversation)
	g._interact()
	g._apply_game_state(g.new_game_state)
	verify(story.step==0 and story.taken==[-1,-1])
	print("PASS Aoife and Ciaran, two gardens, weekly seeds, capacity and reload")


func penny_ferry() -> void:
	g._apply_game_state(g.new_game_state)
	g.screen=g.Screen.PLAY
	g.stage=g.Stage.EXPLORE
	g.cafe_open=true
	g.legacy.step=g.legacy.Step.HOME
	g.chapter.step=g.Chapter.Step.REOPENED
	var p=g.penny
	verify(not p.available(g))
	g.book.hearts["Owen"]=3
	g.minutes=600
	g.player=p.goal(g)
	g._interact()
	verify(p.step==1 and g.tracked==p.TITLE and p.entry() in g.book.quests(g))
	g._interact()
	g._interact()
	verify(p.step==1 and g.wood==0)
	g._interact()
	g.wood=1
	g._interact()
	g._interact()
	reload_game()
	verify(p.step==2 and g.wood==0 and g._chapter_goal(true)==p.LAUNCH)
	g.player=p.LAUNCH
	verify(g._can_walk(g.player))
	g._interact()
	finish_scene("penny_burn")
	verify(g._chapter_goal(true)==g.Civic.SCHOOL)
	g.player=g.Civic.SCHOOL
	g._interact()
	g.inside=p.DESK
	g.minutes=1440+600
	g._interact()
	verify(p.step==3 and g.speaker=="EASTSHORE PRIMARY")
	g._interact()
	g.minutes=3*1440+600
	g._interact()
	finish_scene("penny_school")
	verify(p.step==4 and g.tracked=="")
	g._interact()
	verify(g.conversation==p.REPORT[0])
	print("PASS Owen, model launch, school hours and the sailing board")


func west_fields() -> void:
	g._apply_game_state(g.new_game_state)
	g.screen=g.Screen.PLAY
	g.stage=g.Stage.EXPLORE
	g.cafe_open=true
	g.legacy.step=g.legacy.Step.HOME
	g.chapter.step=g.Chapter.Step.REOPENED
	g.minutes=2*1440+539
	var w=g.fields
	g.player=w.SIGN
	verify(g._can_walk(g.player))
	g._interact()
	verify(g.speaker=="WEST FIELDS")
	g._interact()
	g.works.bridge=1
	g.wood=17
	g.tracked=w.TITLE
	verify(w.quest() in g.book.quests(g) and g.book.current(g)==w.TITLE and g._chart_focus()==w.SIGN)
	g._interact()
	verify(not w.claimed)
	g.wood=0
	g._interact()
	verify(w.claimed and g.seeds==4)
	g._interact()
	reload_game()
	g._interact()
	verify(g.seeds==4 and g.speaker=="WEST FIELDS")
	g._interact()
	for p in w.WEST:
		g.player=p
		verify(g._can_walk(p))
		g._interact()
	verify(g.seeds==0 and w.crops.count(g.Crop.NEEDS_WATER)==4)
	g.minutes+=2
	g._grow_wheat(1)
	verify(w.crops.count(g.Crop.SPROUTING)==4)
	g.minutes+=24
	g._grow_wheat(12)
	verify(w.crops.count(g.Crop.NEEDS_SECOND_WATER)==4)
	g.equipped=g.Kit.Tool.CAN
	g._interact()
	g.minutes+=4
	g._grow_wheat(2)
	reload_game()
	verify(w.crops[4]==g.Crop.RIPENING and w.remaining[4]>0)
	g.minutes+=22
	g._grow_wheat(11)
	verify(w.crops[4]==g.Crop.RIPE and w.crops.count(g.Crop.NEEDS_SECOND_WATER)==3)
	verify(w.report(g,"West fields")=="Water 3  •  Harvest 1")
	verify(w.report(g,"Mill & wheat")=="Ready to sow")
	g.wood=20
	g._interact()
	verify(w.crops[4]==g.Crop.RIPE and g.wheat==0)
	g.wood=0
	g._interact()
	verify(w.crops[4]==g.Crop.EMPTY and g.wheat==1)
	g.player=w.SIGN
	verify(w.prompt(g)==w.INSPECT)
	g.book.hearts["Kate"]=2
	verify(w.prompt(g)==w.LESSON)
	g._interact()
	reload_game()
	finish_scene(w.SCENE)
	verify(w.learnt and w.prompt(g)==w.SAVE_SEED)
	g.wood=18
	g._interact()
	verify(g.seeds==0 and g.wheat==1)
	g.wood=17
	g._interact()
	verify(g.seeds==3 and g.wheat==0 and w.prompt(g)==w.INSPECT)
	print("PASS bridge fields, seed gift, showers, independent crops, harvest and seed saving")
	g.player=w.PUMP
	verify(w.wheel_action(g)==w.REPAIR and w.connected()==0 and g._chart_focus()==w.PUMP)
	g._interact()
	verify(g.chapter.scene=="mill_burn")
	w.elbows[0]=0
	g._advance_scene(true)
	reload_game()
	verify(not w.working and w.connected()==1)
	w.crops=[g.Crop.NEEDS_WATER,g.Crop.NEEDS_WATER,g.Crop.NEEDS_SECOND_WATER,g.Crop.RIPE,g.Crop.EMPTY]
	g._interact()
	verify(w.selected==1)
	w.elbows=w.FLOW.duplicate()
	finish_scene("mill_burn")
	verify(w.working and w.wheel_action(g)==w.OPEN and w.quest()[2] and g.tracked=="")
	verify(w.crops==[g.Crop.NEEDS_WATER,g.Crop.SPROUTING,g.Crop.RIPENING,g.Crop.RIPE,g.Crop.EMPTY])
	var timers: Array=w.remaining.duplicate()
	g._interact()
	verify(w.remaining==timers)
	g.tracked=w.FRIEND
	g.player=w.SCHOOL_BOX
	g.minutes=5*1440+600
	verify(g._chart_focus()==w.SCHOOL_BOX and g._objective_berth()==g.EAST_BERTH and w.entry(g) in g.book.quests(g))
	verify(g._can_walk(g.player) and w.club_action(g)==w.SOW)
	g.equipped=g.Kit.Tool.AXE
	g._interact()
	g._interact()
	g._interact()
	verify(w.planted and w.watered==-1 and g.seeds==3)
	g.equipped=g.Kit.Tool.CAN
	g._interact()
	reload_game()
	verify(w.watered==5 and w.club_action(g)==w.CHECK and "2 sleeps" in w.club_goal(g))
	g.minutes+=1440
	verify(w.club_action(g)==w.CHECK)
	g.minutes+=1440
	verify(w.club_action(g)==w.VISIT)
	g.minutes+=1440
	verify(w.club_action(g)==w.CHECK)
	g.minutes=10*1440+540
	g._interact()
	reload_game()
	finish_scene("seed_club")
	verify(w.club and g.tracked=="" and w.due(g) and not w.prize)
	g._interact()
	verify(w.last_pick==-1 and w.visits==0 and g.seeds==3)
	g.wood=0
	g._interact()
	verify(w.visits==1 and g.seeds==6 and w.last_pick==10)
	g._interact()
	reload_game()
	g.minutes+=6*1440
	verify(w.club_action(g)==w.CHECK)
	g.minutes+=1440
	verify(w.club_action(g)==w.SHARE)
	g._interact()
	verify(g.speaker.begins_with("CONOR") and g.seeds==9 and w.visits==2)
	g._interact()
	print("PASS school box, watering, class days, bag space and seven-day seed library")
	w.restore({"claimed":true})
	verify(w.connected()==0 and not w.working)
	g.works.bridge=0
	verify(w.wheel_action(g)=="")
	print("PASS wheel repair persistence, mixed thirsty beds, mill plot isolation and old field saves")


func friendships() -> void:
	g._apply_game_state(g.new_game_state)
	g.screen = g.Screen.PLAY
	g.stage = g.Stage.EXPLORE
	g.cafe_open = true
	for who in g.book.PEOPLE:
		for day in 12:
			g.book.greet(who,day)
			g.book.greet(who,day)
			verify(g.book.hearts[who]==mini(10,day+1))
	reload_game()
	verify(g._sale_price()==8 and g._service_limit()==6000)
	g.coast_trip.step=4
	verify(g.coast_trip.price(g)==14)
	g.wood_remaining=0
	g._sleep()
	verify(g.wood_remaining==2)
	g.player = Vector2(0,337)
	g.equipped=g.Kit.Tool.BARROW
	g._pick()
	verify(g.berries==2)
	g.minutes += 1441
	g.berries=19
	g._pick()
	verify(g.berries==20)
	g.cast_time=0
	g.bite_at=2
	g._advance_fishing(11.5,Vector2.ZERO)
	verify(g.cast_time>4)
	g._advance_fishing(1,Vector2.ZERO)
	verify(g.cast_time<0)
	g.equipped=g.Kit.Tool.CAN
	g.crop=g.Crop.NEEDS_WATER
	g._tend_wheat()
	verify(g.growth_time==7.5)
	g._enter(g.Room.HOME)
	g.inside=Vector2(200,125)
	g.wood=1
	g._interact()
	verify(g.burn_time==120)
	g.room=g.Room.OUTSIDE
	g.player=g.GARAGE
	g.van_owned=true
	g.mileage=6100
	var before=g.coins
	g._interact()
	verify(g.mileage==0 and g.coins==before-1)
	g._interact()
	g.chapter.step=g.Chapter.Step.REOPENED
	g.orders.picnic=true
	g.post.step=g.Post.Step.REGULAR
	g.post.collected=true
	g.player=g.SHOP_DOOR
	g._interact()
	verify(g.coins==before+9)
	print("PASS neighbour bonuses and 25 heart limits")


func bakery_progression() -> void:
	g._apply_game_state(g.new_game_state)
	g.screen = g.Screen.PLAY
	g.stage = g.Stage.EXPLORE
	g.cafe_open = true
	var b = g.bakery
	g.coins = 0
	b.purchase(g)
	verify(not b.confirm and b.level==1)
	g.coins = 2000
	g.pin = g._destinations().map(func(site): return site[0]).find("Giant's Steps")
	for level in range(1,6):
		verify(g._destinations()[g.pin][0]=="Giant's Steps")
		verify(b.level == level)
		g.flour_bags = 6
		g.yeast = 5
		g.loaves = 0
		g._bake()
		verify(g.loaves==0 and g.kitchen.batch==level)
		verify(is_equal_approx(g.kitchen.bread_at-g.minutes,2.0*[12,10,8,6,4][level-1]))
		g.kitchen.restore(g.kitchen.save())
		verify(g.kitchen.bake_seconds==b.batch_seconds())
		g.minutes=g.kitchen.bread_at
		g._bake()
		verify(g.loaves == level and g.yeast == 5-level and g.flour_bags == 6-level)
		while b.staff < b.LIMIT[level-1]:
			b.row = 1
			var before = g.coins
			var hired = b.staff
			b.purchase(g)
			verify(b.confirm and g.coins==before)
			b.purchase(g)
			verify(b.staff==hired+1 and g.coins == before-b.HIRE[hired])
			if b.staff==hired:
				return
			b.row = 2
			before = g.coins
			var income = b.ORDER[b.staff]*b.PRICE
			var net = income-b.costs()
			b.purchase(g)
			b.purchase(g)
			verify(g.coins == before-b.costs() and b.quantity == b.ORDER[b.staff])
			verify(net>0 and b.margin(b.current)==net)
			if b.staff==1:
				var previous = b.save()
				previous.erase("current")
				previous.erase("history")
				b.restore(previous)
				verify(b.margin(b.current)==net and b.history.is_empty())
			reload_game()
			g.minutes = b.dispatch
			if b.staff < 3:
				verify(b.awaiting_drop(g.minutes))
				g.player = g.SHOP_DOOR
				g._interact()
			else:
				verify(b.vans == (2 if b.staff==5 else 1))
				for i in b.vans:
					verify(b.van_position(i,b.dispatch)==b.van_position(i,b.finish))
					verify(b.van_position(i,b.dispatch+20)==(Vector2(225,284) if i==0 else Vector2(-912,284)))
					verify(b.van_position(i,b.dispatch+8)==b.van_position(i,b.finish-8))
				b.tick(g)
				verify(g.coins == before-b.costs())
				reload_game()
				g.minutes = b.finish
				b.tick(g)
			reload_game()
			b.tick(g)
			verify(b.quantity == 0 and g.coins == before+net)
			verify(b.current.is_empty() and b.history.size()==b.staff)
			verify(b.margin(b.history[0])==net and b.history[0].sales==income)
			b.row = 2
			b.purchase(g)
			verify(not b.confirm)
			print("SHIFT ",b.staff," staff, ",b.seconds()," seconds, profit ",net)
			g._sleep()
		if level<5:
			b.row = 0
			g.wood = g.works.logs(g,3)
			b.purchase(g)
			b.purchase(g)
			reload_game()
			verify(g.works.pending==3 and g.wood==0 and b.level==level)
			g._sleep()
	verify(b.level==5 and b.staff==5 and b.delivered==55 and b.profit==175)
	b.row = 2
	b.purchase(g)
	b.purchase(g)
	g.minutes = b.finish
	b.tick(g)
	reload_game()
	verify(b.history.size()==5 and b.history[0].vehicles==2 and b.history[4].loaves==7)
	verify(b.delivered==75 and b.profit==240)
	print("PASS wholesale accounts, old save migration and five-shift history")
	b.terms=true
	b.row=3
	g.flour_bags=3
	g.coins=15
	g.minutes+=1440
	b.purchase(g)
	b.purchase(g)
	verify(b.quantity==20 and g.coins==0 and g.flour_bags==0)
	reload_game()
	verify(b.terms and b.outstanding(b.current)==71)
	g.minutes=b.finish
	b.tick(g)
	b.tick(g)
	verify(g.coins==89 and b.profit==314 and b.history[0].sales==160)
	verify(b.outstanding({"ingredients":80})==0)
	g.minutes+=1440
	b.terms=false
	b.row=2
	g.coins=95
	b.purchase(g)
	b.purchase(g)
	verify(g.coins==0 and b.quantity==20)
	b.terms=true
	reload_game()
	g.minutes=b.finish
	b.tick(g)
	verify(g.coins==160 and b.profit==379)
	print("PASS Niall settles supplies after a reload without deducting flour twice")
	verify(g._can_walk(b.DOOR) and not g._can_walk(b.WALL.get_center()))
	g.player = b.DOOR
	var float_before: int=g.coins
	g._interact()
	verify(g.chapter.scene=="shop_sign")
	g._advance_scene(true)
	g._advance_scene(true)
	verify(g.chapter.beat==1 and not b.sign_id)
	g._advance_scene()
	g._advance_scene(true)
	reload_game()
	verify(b.sign_id==1 and g.coins==float_before+15)
	g._interact()
	verify(g.book.page=="Bakery")
	g._apply_game_state(g.new_game_state)
	verify(b.level==1 and b.staff==0 and b.profit==0 and b.history.is_empty() and not b.sign_id)
	g.cafe_open=true
	g.coins=100
	g.stage=g.Stage.EXPLORE
	b.level=4
	b.staff=3
	b.row=2
	b.purchase(g)
	b.purchase(g)
	var due: float=b.finish
	verify(b.shift_goal(g)==b.BENCH)
	g.player=b.BENCH
	g._interact()
	verify(g.chapter.scene=="fold_dough")
	g._advance_scene(true)
	verify(b.helped==-1 and b.finish==due)
	b.help_moira(g)
	reload_game()
	b.help_moira(g)
	verify(b.lessons==1 and b.finish==due-20 and b.finish-b.dispatch==40 and not b.shift_goal(g).is_finite())
	g.minutes=b.finish
	b.tick(g)
	verify(b.delivered==10 and b.quantity==0)
	var pan = b.griddle
	b.stamp=2
	g.health=49
	g.minutes=1020
	verify(not pan.open(g))
	for i in [2,2,1,0]:
		g.minutes=(g._day()+1)*1440+420
		g.player=pan.AT
		g.room=g.Room.OUTSIDE
		verify(g._chapter_action()==pan.COOK and b.stamp_bonus(g._day())==2)
		g._interact()
		g._advance_scene(true)
		verify(not pan.parcel and pan.available(g))
		g._interact()
		g._advance_scene()
		g._advance_scene()
		verify(g.chapter.beat==1)
		pan.turned=4
		finish_scene("farls")
		verify(pan.parcel and not pan.available(g))
		if not pan.family:
			verify(g.health==69 and g.tracked==pan.TITLE)
		g._enter(g.Room.HOME)
		g._chat(31+i)
		g._interact()
		reload_game()
		verify(not pan.parcel and not pan.available(g))
	verify(pan.family==7 and g.health==100 and b.stamp_bonus(g._day())==3)
	b.stamp_day=g._day()
	verify(b.stamp_bonus(g._day())==0)
	print("PASS Colm hours, saved lunches, repeat recipients and window bonus")
	g._apply_game_state(g.new_game_state)
	verify(pan.family==0 and not pan.parcel)
	print("PASS five bakery levels, hiring, manual crates, both vans and settlement")
	g.screen=g.Screen.PLAY
	g.stage=g.Stage.EXPLORE
	g.legacy.step=g.legacy.Step.HOME
	g.chapter.step=g.Chapter.Step.REOPENED
	g.cafe_open=true
	b.level=3
	b.staff=1
	b.row=3
	g.coins=6
	g.flour_bags=2
	g.cupboard.stock.flour_bags=3
	b.purchase(g)
	verify(not b.confirm and g.flour_bags==2 and g.cupboard.stock.flour_bags==3)
	g.coins=7
	b.purchase(g)
	b.purchase(g)
	verify(g.coins==0 and b.current.own==4 and g.flour_bags==0 and g.cupboard.stock.flour_bags==1)
	reload_game()
	g.minutes=b.finish
	b.settle(g)
	b.settle(g)
	verify(g.coins==32 and b.contributed==4 and b.dozen_entry() in g.book.quests(g))
	b.dozen_meet(g)
	g._interact()
	reload_game()
	g.player=b.BASKET
	verify(b.tale==1 and g._chapter_action()==b.LIFT)
	g._interact()
	finish_scene("bakers_dozen")
	g.wood=g.Kit.CAPACITY
	g._interact()
	verify(b.spare()==1 and g.loaves==0)
	g.wood=0
	g._interact()
	reload_game()
	verify(b.spare()==0 and g.loaves==1)
	b.contributed=11
	b.quantity=4
	b.current=b.receipt(g._day(),4,0,1)
	b.finish=g.minutes
	b.settle(g)
	reload_game()
	verify(b.spare()==1 and b.contributed==12)
	g._apply_game_state(g.new_game_state)
	print("PASS mixed flour, order reload, Bert's basket, full backpack and repeat share")


func home_album() -> void:
	g._apply_game_state(g.new_game_state)
	g.screen=g.Screen.PLAY
	g.stage=g.Stage.EXPLORE
	g.legacy.step=g.legacy.Step.HOME
	var m=g.mournes
	g._enter(g.Room.HOME)
	g.inside=m.BEDSIDE
	verify(g._room_action()!=m.VIEW_PRINT)
	var coins: int=g.coins
	m.restore({"giant":4,"frame":4})
	verify(not m.zoomed and g._room_action()==m.VIEW_PRINT)
	m.zoomed=true
	reload_game()
	g._interact()
	verify(g.speaker==m.ALBUM and m.zoomed and g.coins==coins)
	g._interact()
	g.inside=Vector2(74,170)
	verify(g._room_action()==g.SLEEP_ACTION)
	g.inside=g.kitchen.BIN
	verify(g._room_action()=="Open storage bin")
	g._apply_game_state(g.new_game_state)
	verify(not m.zoomed and m.frame==0)
	print("PASS cottage album, old photo saves, lens persistence, sleep and storage")


func side_stories() -> void:
	g._apply_game_state(g.new_game_state)
	g.screen = g.Screen.PLAY
	g.stage = g.Stage.EXPLORE
	g.cafe_open = true
	g.chapter.step = g.Chapter.Step.BROKEN
	g.docked_berth = g.EAST_BERTH
	g.ferry = g.docked_berth
	g.player = Vector2(1954,279)
	var start = g.coins
	var m = g.mournes
	walk(Vector2(1954,-330))
	for p in [m.TENT,m.PRINT,m.CAIRN,m.TENT]:
		walk(p)
		g._interact()
		if p==m.CAIRN:
			g._advance_scene(true)
			reload_game()
			verify(g.chapter.beat==2 and not m.asked_lace and m.giant==2)
			finish_scene("eleven_yards")
			verify(m.giant==3 and m.destination(m.GIANT)==m.TENT)
			continue
		verify(g.conversation != "")
		g._interact()
		reload_game()
	verify(m.giant == 4 and g.coins == start+12 and m.tracking == "")
	verify(g.book.hearts.get("Etta") == 1)
	g._interact()
	g._interact()
	verify(g.coins == start+12)
	g.minutes += 1440
	g._interact()
	g._interact()
	verify(g.book.hearts.get("Etta") == 2)
	g.minutes += 1440
	g._interact()
	g._interact()
	verify(m.frame==1 and m.tracking==m.FILM and g.book.current(g)==m.FILM)
	walk(m.CAIRN)
	g._interact()
	verify(g.speaker==m.VIEWFINDER)
	reload_game()
	g._interact()
	verify(m.frame==2 and m.destination(m.FILM)==m.TENT)
	g._interact()
	walk(m.TENT)
	g._interact()
	g._interact()
	verify(m.frame==3 and m.ready_day==g._day()+1)
	reload_game()
	g._interact()
	g._interact()
	verify(g.coins==start+12 and m.frame==3)
	g.minutes+=1440
	g._interact()
	verify(g.speaker==m.PRINT_TITLE and g.coins==start+27 and m.frame==4)
	g._interact()
	reload_game()
	g._interact()
	g._interact()
	verify(g.coins==start+27 and m.tracking=="")
	start+=15
	print("PASS Etta camera, saved viewfinder, overnight film and one-time prize")
	for p in [m.PIER,m.GULL,m.PIER]:
		g.player = p
		verify(g._can_walk(p))
		g._interact()
		g._interact()
		reload_game()
	verify(m.lunch == 3 and g.coins == start+18)
	verify(g.book.hearts.get("Dessie") == 1)
	g.player = g.BEACON_BOARDING
	g.docked_berth = g.BEACON_BERTH
	g.ferry = g.docked_berth
	walk(Vector2(779,-476))
	walk(g.coast_trip.PHONE)
	g._interact()
	g._interact()
	verify(g.coast_trip.step==1)
	walk(Vector2(577,-475))
	walk(Vector2(577,-962))
	walk(g.coast_trip.STEPS)
	g._interact()
	g._interact()
	reload_game()
	walk(g.coast_trip.DISTILLERY)
	g._interact()
	g._interact()
	verify(g._objective_berth()==g.WEST_BERTH)
	g.loaves=2
	g._interact()
	g._interact()
	g._interact()
	g._interact()
	verify(g.coast_trip.step==4 and g.loaves==1 and g.coins==start+36)
	reload_game()
	g.minutes+=1440
	g._interact()
	g._interact()
	verify(g.loaves==0 and g.coins==start+48)
	print("PASS payphone, Giant's Steps, night shift and daily delivery")
	g.tracked=g.coast_trip.CALL
	verify(g._chapter_goal(true)==g.coast_trip.PHONE and g._objective_berth()==g.BEACON_BERTH)
	g.player=g.coast_trip.PHONE
	g._interact()
	g._advance_scene(true)
	reload_game()
	verify(g.coast_trip.connected and g.tracked=="")
	g.player=g.coast_trip.DISTILLERY
	g.minutes+=1440
	g.loaves=2
	var old_flour: int=g.flour_bags
	for action in 4:
		g._interact()
	verify(g.loaves==1 and g.flour_bags==old_flour+1)
	print("PASS The Late Tide saves, clears its pin and returns flour just once a day")
	g._apply_game_state(g.new_game_state)
	verify(g.book.hearts.is_empty() and m.giant == 0)
	print("PASS Mourne trail, lunch tin, rewards and daily friendships")


func lost_island() -> void:
	g._apply_game_state(g.new_game_state)
	g.screen = g.Screen.PLAY
	g.stage = g.Stage.EXPLORE
	g.cafe_open = true
	g.chapter.step = g.Chapter.Step.REOPENED
	g.orders.picnic = true
	g.post.step = g.Post.Step.REGULAR
	g.player = g.Lost.LOG
	g._interact()
	finish_scene("rowan_log")
	verify(g._waiting())
	g._rest_until(28*1440+420)
	walk(g._boarding_point())
	g._interact()
	cross(g.BEACON_BERTH)
	g.equipped = g.Kit.Tool.ROD
	g._interact()
	g._advance_fishing(g.bite_at,Vector2.ZERO)
	for i in 3:
		g._advance_fishing(0.35 if i else 0,Vector2.ZERO)
		g._advance_fishing(0.8,Vector2.ZERO)
		g._interact()
	finish_scene("rowan_catch")
	verify(g.catches.totals[2]==0)
	g.equipped = g.Kit.Tool.NONE
	g._rest_until(56*1440+420)
	g._interact()
	cross(g.Chapter.BERTH)
	walk(Vector2(829,1052))
	walk(g.Chapter.ROSIE+Vector2(-12,2))
	g._interact()
	finish_scene("rowan_rosie")
	verify(g.lost.unlocked())
	walk(Vector2(829,1052))
	walk(g._boarding_point())
	g._interact()
	channel_cross(g.Lost.BERTH)
	walk(g.Lost.SCHOOL)
	g._interact()
	finish_scene("rowan_school")
	walk(Vector2(-180,-884))
	walk(g.Lost.STONE)
	g._interact()
	finish_scene("rowan_stone")
	walk(Vector2(-180,-884))
	walk(g._boarding_point())
	g._interact()
	channel_cross(g.WEST_BERTH)
	g._rest_until(84*1440+420)
	g.loaves = 2
	g._interact()
	channel_cross(g.Lost.BERTH)
	walk(Vector2(-180,-790))
	walk(g.Lost.BELL)
	g._interact()
	verify(g.loaves == 1 and g.chapter.scene == "rowan_promise")
	reload_game()
	g._advance_scene(true)
	reload_game()
	verify(g.orders.school and g.lost.step == g.Lost.Step.HOME)
	walk(Vector2(-180,-790))
	walk(g.Lost.SCHOOL)
	var balance = g.coins
	g._interact()
	verify(g.coins == balance+14 and g.loaves == 0)
	verify(g.petition.breakfasts==1 and not g.petition.started)
	g._interact()
	reload_game()
	g.loaves=1
	g._interact()
	verify(g.loaves==1 and g.petition.breakfasts==1 and g.coins==balance+14)
	print("PASS Lost Island and school delivery")


func leahs_tape() -> void:
	g._apply_game_state(g.new_game_state)
	g.screen=g.Screen.PLAY
	g.stage=g.Stage.EXPLORE
	g.cafe_open=true
	g.legacy.step=g.legacy.Step.HOME
	g.chapter.step=g.Chapter.Step.REOPENED
	var t=g.tape
	for day in 3:
		g.minutes=day*1440+495
		g.player=g.Town.position(14,g.minutes)
		verify(t.prompt(g)=="")
		g._chat(24)
		g._interact()
		verify(g.book.hearts.get("Leah")==day+1)
	verify(t.available(g) and t.entry() in g.book.quests(g))
	g._interact()
	finish_scene("tape_found")
	verify(t.step==1 and g.tracked==t.TITLE and g._objective_berth()==g.WEST_BERTH)
	g.book.hearts["Bert"]=4
	var before=g.coins
	for person in [13,11]:
		g.player=g._chapter_goal(true)
		verify(g.player==g.Town.position(person,g.minutes) and g._can_walk(g.player))
		g._interact()
		verify(g.speaker==g.Town.NAMES[person].to_upper())
		g._interact()
		reload_game()
	verify(g.coins==before+5 and g.book.hearts.get("Bert")==5)
	verify(t.step==3 and g._objective_berth()==g.EAST_BERTH)
	g.player=t.target(g)
	g._interact()
	finish_scene("tape_copied")
	verify(t.step==4 and g._chapter_goal(true)==g.COTTAGE_DOOR)
	g._enter(g.Room.HOME)
	g.inside=t.RECORDER
	verify(g._room_action()==t.PLAY)
	g._interact()
	g._interact()
	reload_game()
	verify(g.chapter.beat==1)
	finish_scene("tape_play")
	verify(t.step==5 and g.tracked=="" and t.entry()[2])
	g._interact()
	verify(g.chapter.scene=="tape_play")
	g._advance_scene(true)
	verify(g.coins==before+5 and t.step==5)
	print("PASS three-day Leah friendship, Bert and Owen clues, cassette save and replay")


func sunday_table() -> void:
	g._apply_game_state(g.new_game_state)
	g.screen=g.Screen.PLAY
	g.stage=g.Stage.EXPLORE
	g.cafe_open=true
	g.legacy.step=g.legacy.Step.HOME
	g.chapter.step=g.Chapter.Step.REOPENED
	var s=g.sunday
	var money=g.coins
	verify(not s.available(g))
	g.book.hearts["Maeve"]=2
	verify(s.due(g) and s.entry(g) in g.book.quests(g))
	g.tracked=s.TITLE
	g.loaves=1
	verify(g._objective_berth()==g.WEST_BERTH and g._chapter_goal(true) in g.bushes)
	g.berries=3
	verify(g._chapter_goal(true)==g.COTTAGE_DOOR)
	g.loaves=4
	g.jam=4
	g._enter(g.Room.CAFE)
	g.inside=Vector2(240,128)
	g.chapter.step=g.Chapter.Step.FLUE
	verify(g._room_action()=="Bring Maeve the flue")
	g.chapter.step=g.Chapter.Step.REOPENED
	for day in [0,2,9]:
		g.minutes=day*1440+510
		g.tracked=s.TITLE
		verify(g._objective_berth()==g.EAST_BERTH and g._chapter_goal(true)==g.CAFE_DOOR)
		verify(g._room_action()==s.SELL)
		g._interact()
		if day==2:
			verify(g.speaker.contains("MAEVE"))
			g._interact()
		else:
			reload_game()
			finish_scene("spare_chair" if day==0 else "kitchen_secret")
		verify(not s.due(g) and g.tracked=="" and g._room_action()!=s.SELL)
		s.sell(g)
		verify(g.coins==money+20*s.deliveries)
		g.minutes+=1440
		verify(not s.due(g))
	verify(g.loaves==1 and g.jam==1 and s.deliveries==3 and s.recipe()==2)
	g._enter(g.Room.HOME)
	g.inside=g.kitchen.POT
	g._interact()
	verify(g.berries==1 and g.kitchen.jam_at>0)
	g.room=g.Room.OUTSIDE
	g.orders.invitation=true
	g.tracked="Tea on Willow Bank"
	g.player=g.Chapter.ROSIE
	verify(g._tea_goal()==g.player and g._objective_berth()==g.Chapter.BERTH)
	g._interact()
	verify(g.chapter.scene=="tea" and g.loaves==0 and g.jam==0 and g.berries==1)
	verify(not g.orders.fresh_berries and "jam" in g.orders.picnic_line(0,g.chapter.current()[1]))
	g._advance_scene(true)
	g._apply_game_state(g.new_game_state)
	verify(s.deliveries==0 and s.recipe()==3)
	print("PASS Maeve café orders, Sunday limits, jam recipe, story priority and Willow picnic")


func preserves() -> void:
	g._apply_game_state(g.new_game_state)
	g.screen=g.Screen.PLAY
	g.stage=g.Stage.EXPLORE
	g.cafe_open=true
	g.legacy.step=g.legacy.Step.HOME
	g._enter(g.Room.HOME)
	var c=g.cupboard
	var k=g.kitchen
	g.berries=6
	g.inside=k.BIN
	verify(not g.storage_seen and g._room_action()=="Open storage bin")
	g._interact()
	verify(c.opened and g.storage_seen and c.GOODS[c.row]=="berries")
	c.transfer(g,true)
	verify(c.stock.berries==6 and g.berries==0)
	c.opened=false
	reload_game()
	g.inside=c.DOOR
	g._interact()
	verify(g.storage_seen and c.opened and c.taking)
	g.berries=19
	c.transfer(g,true)
	verify(g.berries==20 and c.stock.berries==5)
	g.berries=1
	c.opened=false
	g.inside=k.POT
	g._interact()
	var end=k.jam_at
	g._interact()
	verify(g.jam==0 and k.jam_at==end and g.berries==0 and c.stock.berries==3)
	g.flour_bags=1
	g.yeast=1
	g.inside=Vector2(450,132)
	g._interact()
	g._interact()
	verify(k.batch==1 and g.loaves==0 and k.bread_at<end)
	reload_game()
	g._sleep()
	g.inside=k.POT
	g.fish=20
	g._interact()
	verify(g.jam==0 and k.jam_at==end)
	g.fish=0
	g._interact()
	verify(g.jam==1 and g._used()==1 and k.jam_at<0)
	g.inside=Vector2(450,132)
	g._interact()
	verify(g.loaves==1 and k.batch==0)
	g.inside=c.DOOR
	g._interact()
	c.row=c.GOODS.find("jam")
	c.transfer(g,true)
	verify(g.jam==0 and c.stock.jam==1)
	c.taking=true
	c.transfer(g,true)
	c.opened=false
	var coins=g.coins
	g.shop_selection=9
	g._trade()
	verify(g.coins==coins+k.JAM_PRICE and g.jam==0)
	g._apply_game_state(g.new_game_state)
	verify(c.used()==0 and k.batch==0 and k.jam_at<0 and not g.storage_seen)
	print("PASS berry storage, barrow limits, timed cooking, sleeping, jam storage and sale")


func catch_book() -> void:
	g._apply_game_state(g.new_game_state)
	g.screen=g.Screen.PLAY
	g.stage=g.Stage.EXPLORE
	g.cafe_open=true
	g.legacy.step=g.legacy.Step.HOME
	g.chapter.step=g.Chapter.Step.REOPENED
	g.mournes.lunch=3
	var c=g.catches
	var total=g.coins
	for i in 5:
		if i==3:
			verify(not c.available(g))
			g.lost.step=g.Lost.Step.HOME
		verify(c.available(g) and c.entry() in g.book.quests(g))
		g.tracked=c.TITLE
		g.equipped=g.Kit.Tool.ROD
		g.player=g._chapter_goal(true)
		verify(c.piers(g)[i].has_point(g.player) and g._can_walk(g.player))
		verify(g._can_sail(g.player+g._cast_offset()))
		verify(g._objective_berth()==g._available_berths()[i])
		g._interact()
		verify(g.cast_time==0.0)
		g._advance_fishing(g.bite_at,Vector2.ZERO)
		for j in 3:
			if j>0:
				g._advance_fishing(0.35,Vector2.ZERO)
			g._advance_fishing(0.8,Vector2.ZERO)
			g._interact()
		verify(c.totals[i]==1 and c.lengths[i]>=16 and g.fish==1)
		g.shop_selection=4
		g._trade()
		reload_game()
		verify(c.totals[i]==1 and g.fish==0)
		if i in [2,4]:
			g.player=g._chapter_goal(true)
			verify(c.ready(g) and g._chapter_action()==c.HAND_IN)
			g._interact()
			verify(g.speaker=="DESSIE" and g._green_edge()<g.GREEN_EDGE)
			g._interact()
			reload_game()
			verify(not c.ready(g) and g.tracked=="")
	g.fish=1
	g._trade()
	verify(c.price()==7 and g.coins==total+32)
	g._apply_game_state(g.new_game_state)
	verify(c.totals==[0,0,0,0,0] and g._green_edge()==g.GREEN_EDGE)
	print("PASS five fishing records, brass reel, improved price and slot isolation")


func regatta() -> void:
	g._apply_game_state(g.new_game_state)
	g.screen=g.Screen.PLAY
	g.stage=g.Stage.EXPLORE
	g.cafe_open=true
	g.legacy.step=g.legacy.Step.HOME
	g.chapter.step=g.Chapter.Step.REOPENED
	g.docked_berth=g.EAST_BERTH
	g.ferry=g.EAST_BERTH
	var f=g.festival
	var before=g.coins
	g._rest_until(36*1440+600)
	g.player=f.SQUARE
	verify(f.today(g)==f.SUMMER)
	g._interact()
	finish_scene("regatta_start")
	verify(g._chapter_goal()==g._boarding_point())
	g.player=g._boarding_point()
	g._interact()
	via(f.GATES[2])
	verify(f.step==1)
	for i in 3:
		verify(g._goal_position()==f.GATES[i])
		g.minutes+=10
		via(f.GATES[i])
		reload_game()
		verify(f.step==i+2)
	verify(f.result==10 and f.best==10 and g._goal_position()==g.EAST_BERTH)
	cross(g.EAST_BERTH)
	g.player=f.SQUARE
	g._interact()
	finish_scene("regatta_end")
	verify(g.coins==before+20 and f.keepsakes==8 and f.step==5)
	verify(not f.gold_flag and not f.beat_rocket(8.99) and f.beat_rocket(8.9))
	verify(f.choir_entry(g) not in g.book.quests(g))
	g._rest_until(148*1440+600)
	verify(f.today(g)==f.SUMMER and f.step==0 and f.best==10 and f.result<0)
	f.step=4
	f.result=8.2
	f.best=8.2
	f.complete(g,"regatta_end")
	reload_game()
	f.complete(g,"regatta_end")
	verify(f.gold_flag and g.coins==before+40)
	g._rest_until(260*1440+600)
	verify(f.gold_flag and f.best==8.2 and f.result<0 and f.step==0)
	print("PASS regatta, out of order flags, resume, award and record")

func spring_fair() -> void:
	g._apply_game_state(g.new_game_state)
	g.screen=g.Screen.PLAY
	g.stage=g.Stage.EXPLORE
	g.cafe_open=true
	g.legacy.step=g.legacy.Step.HOME
	g.chapter.step=g.Chapter.Step.REOPENED
	g.docked_berth=g.EAST_BERTH
	g.ferry=g.EAST_BERTH
	var f=g.festival
	var before=g.coins
	g._rest_until(8*1440+600)
	g.player=f.SQUARE
	verify(f.today(g)==f.SPRING)
	g._interact()
	finish_scene("tasting_start")
	for i in 3:
		g.player=g._chapter_goal(true)
		verify(g._can_walk(g.player))
		g._interact()
		verify(f.step==i+1 and g.conversation==f.GUIDE[i])
		g._interact()
		g.set(f.FOOD[i],1)
		g._interact()
		verify(f.step==i+2 and g.get(f.FOOD[i])==0)
		g._interact()
		reload_game()
	g.player=f.SQUARE
	g._interact()
	finish_scene("tasting_end")
	verify(g.coins==before+30 and f.keepsakes==4 and f.step==5)
	verify(f.choir_entry(g) not in g.book.quests(g) and f.prompt(g)=="")
	verify("eleven" in f.chat(g,"Niall"))
	g._rest_until(10*1440+600)
	reload_game()
	for pupil in 6:
		g.Bell.interview(g,pupil)
		verify(g.conversation==f.SCHOOL_REVIEWS[pupil])
		g._interact()
	g._rest_until(16*1440+600)
	verify(f.school_review(g,5)=="")
	g.bakery.stamp=1
	g.bakery.stamp_day=g._day()
	verify(not g.bakery.hamper(g))
	g._rest_until(120*1440+600)
	verify(f.today(g)==f.SPRING and f.step==0 and f.keepsakes==4)
	verify(g.bakery.hamper(g) and "gate" in f.entry(g)[3])
	g.player=g.bakery.HAMPER
	g.wood=g.Kit.CAPACITY-1
	g._interact()
	verify(g.bakery.hamper(g) and g.flour_bags==0 and g.yeast==0)
	g.wood-=1
	g._interact()
	verify(g.flour_bags==1 and g.yeast==1)
	g._interact()
	reload_game()
	verify(not g.bakery.hamper(g) and g._chapter_action()!=g.bakery.OPEN_HAMPER)
	g._rest_until(224*1440+600)
	verify(g.bakery.hamper(g))
	print("PASS annual spring tasting, three judges, ribbon and missing ingredients")


func festivals() -> void:
	g._apply_game_state(g.new_game_state)
	g.screen=g.Screen.PLAY
	g.stage=g.Stage.EXPLORE
	g.cafe_open=true
	g.legacy.step=g.legacy.Step.HOME
	g.chapter.step=g.Chapter.Step.REOPENED
	g.docked_berth=g.EAST_BERTH
	g.ferry=g.EAST_BERTH
	var f=g.festival
	var before=g.coins
	g.book.hearts["Dr Dev"]=4
	for kind in 2:
		g._rest_until(f.DATES[kind]*1440.0+510)
		g.player=f.SQUARE
		verify(f.today(g)==kind and g._can_walk(g.player))
		verify(g.book.current(g)==f.TITLES[kind] and f.prompt(g)=="Meet Erin")
		verify(not g._can_walk(f.SQUARE+f.STAND))
		verify(g._can_walk(f.SQUARE+f.STAND+Vector2(0,22)))
		g.pin=1
		verify(g.book.current(g)=="")
		g.pin=0
		for offset in f.CHOIR:
			var spot: Vector2=f.SQUARE+offset
			verify(g._can_walk(spot) and not g._can_walk(spot+f.STAND))
			for person in [19,20,24]:
				for minute in range(450,1230,5):
					var feet: Vector2=g.VillageLife.pose(person,g._day()*1440+minute)[0]
					verify(not f.occupied(g,feet))
		g._chat(33)
		verify(g.conversation==g.Family.HOLIDAY[kind][2])
		g._interact()
		g._chat(8)
		verify(g.conversation==f.CHAT["Niall"][kind] and g.book.chatting=="Niall")
		g._interact()
		verify(f.TITLES[kind] in g._sleep_note(g._day()+1))
		verify(not g.Civic.in_class(g.minutes+90))
		verify(g.book.quests(g)[1][0]==f.TITLES[kind])
		g._interact()
		reload_game()
		finish_scene(f.OPEN[kind])
		verify(g.book.current(g)==f.TITLES[kind])
		if kind==0:
			g.player=f.LAMPS[0]
			g._interact()
			verify(f.step==1 and g.speaker=="ERIN")
			g._interact()
		for i in 3:
			g.player=g._chapter_goal(true)
			verify(g.player==f.target(g) and g._can_walk(g.player))
			g._interact()
			if kind==1:
				verify(g.room==g.Room.PUB+2-i)
				g.inside=g.Town.indoor(f.RECIPIENTS[i],g.minutes)[0]
				verify(g._room_action()==f.LABELS[i])
				g._interact()
			verify(f.step==i+2 and g.conversation!="")
			g._interact()
			if kind==1:
				g.inside=g.EXIT
				g._interact()
				verify(g.room==g.Room.OUTSIDE)
			reload_game()
		g.player=f.SQUARE
		g._interact()
		finish_scene(f.END[kind])
		verify(f.step==5 and g.tracked=="" and f.prompt(g)=="")
		verify(g.coins==before+12*(kind+1)+5*kind)
		verify(f.voices==0 and not f.played)
		verify(g.book.current(g)==f.BELLS)
		g._chat(24)
		verify("Conor" in g.conversation)
		g._interact()
		verify(g.book.quests(g)[2]==f.choir_entry(g))
		verify(f.BELLS in g._sleep_note(g._day()+1))
		g.tracked=f.BELLS
		verify(g.book.current(g)==f.BELLS and g._chapter_goal(true)==f.SQUARE+f.CHOIR[0])
		for index in [2,0,2,4,3,1]:
			g.player=f.SQUARE+f.CHOIR[index]
			verify(g._can_walk(g.player))
			g._interact()
			verify(g.speaker==g.Civic.NAMES[index+1].to_upper())
			g._interact()
			reload_game()
		verify(f.voices==31 and g._chapter_goal(true)==f.SQUARE and "Erin" in f.objective(g))
		g.player=f.SQUARE
		g._interact()
		finish_scene(f.ENCORE[kind])
		reload_game()
		verify(f.has_song(kind))
		g._chat(33)
		verify(g.conversation==g.Family.AFTER_BELLS[kind][2])
		g._interact()
		g._chat(24)
		verify(g.conversation==f.CHAT["Leah"][kind+2])
		g._interact()
		g._chat(4)
		verify(g.conversation==f.CHAT["Rosie"][kind+2])
		g._interact()
		verify(f.played and f.prompt(g)=="Talk to Erin" and g.tracked=="" and g.book.quests(g)[2][2])
		var after_purse: int=g.coins
		for pupil in 6:
			g.player=f.SQUARE if pupil==0 else f.SQUARE+f.CHOIR[pupil-1]
			g._interact()
			verify(g.speaker==g.Civic.NAMES[pupil].to_upper() and g.conversation==f.AFTER_CONCERT[kind][pupil])
			g._interact()
		g.player=f.SQUARE
		g.petition.renewed=true
		g._interact()
		verify("grandad" in g.conversation and g.coins==after_purse and f.voices==31)
		g._interact()
		g.petition.renewed=false
		verify("Last chance" not in g._sleep_note(g._day()+1))
	verify(g.book.hearts["Dr Dev"]==5)
	verify(f.keepsakes==3 and g.book.hearts.get("Grace")==1)
	g._enter(g.Room.HOME)
	g.health=35
	verify("Laura" in g._sleep_note(g._day()+1))
	g._chat(31)
	verify(g.chapter.scene=="mug_song")
	g._advance_scene()
	g.set_physics_process(true)
	await pad(JOY_BUTTON_DPAD_LEFT)
	g.set_physics_process(false)
	reload_game()
	verify(g.chapter.beat==2 and not f.supper)
	g._advance_scene(true)
	reload_game()
	verify(f.supper and g.health==100)
	g._chat(31)
	verify(not g.chapter.playing() and g.conversation==g.Family.AFTER_BELLS[1][0])
	g._interact()
	g.room=g.Room.OUTSIDE
	g._rest_until((112+82)*1440.0+500)
	verify(not f.supper)
	verify(f.step==0 and f.today(g)==0)
	verify(f.songs==3 and not f.played)
	verify(f.chat(g,"Rosie")==f.CHAT["Rosie"][0])
	g.player=f.SQUARE
	g._interact()
	g._advance_scene(true)
	verify(f.step==1)
	g.player=f.LAMPS[1]
	g._interact()
	verify(f.step==1 and "ghost" in g.conversation)
	g._interact()
	for route in [[2,1,0],[0,2,1]]:
		if route[0]==0:
			g._rest_until((224+82)*1440.0+500)
			g.player=f.SQUARE
			g._interact()
			g._advance_scene(true)
		for site in route:
			reload_game()
			verify(f.target(g)==f.LAMPS[site] and f.riddle(g)==f.entry(g)[3])
			g.player=f.target(g)
			g._interact()
			verify(g.speaker=="THE LANTERN")
			g._interact()
		verify(f.step==4 and f.target(g)==f.SQUARE)
	g._rest_until((224+83)*1440.0+500)
	verify(g.tracked=="" and f.today(g)==-1 and f.keepsakes==3)
	print("PASS seasonal clues, gifts, cutscenes, keepsakes, reload and annual reset")
	verify(not g.book.quests(g).any(func(q):return q[0]==f.CINEMA))
	f.keepsakes=15
	verify(g.book.quests(g).any(func(q):return q[0]==f.CINEMA and not q[2]))
	g._chat(34)
	g._interact()
	reload_game()
	verify(g.tracked==f.CINEMA and g._objective_berth()==g.WEST_BERTH and g._chapter_goal(true)==f.REEL)
	g.ferry=g.WEST_BERTH
	g.docked_berth=g.WEST_BERTH
	g.player=f.REEL+Vector2(0,13)
	g._interact()
	g._interact()
	reload_game()
	verify(f.cinema==2 and f.cinema_goal(g)==g.COTTAGE_DOOR)
	g._chat(33)
	finish_scene("garden_film")
	reload_game()
	verify(f.cinema==3 and g.tracked=="" and g.book.quests(g).any(func(q):return q[0]==f.CINEMA and q[2]))
	var guest: int=f.guest(g)
	verify(guest>=0)
	var name_on_ticket: String=f.GUESTS[guest]
	g.book.hearts[name_on_ticket]=9
	g._interact()
	g._advance_scene(true)
	verify(f.guest(g)==guest and g.book.hearts[name_on_ticket]==9)
	g._interact()
	finish_scene("garden_film")
	reload_game()
	verify(f.guest(g)==-1 and g.book.hearts[name_on_ticket]==10)
	g._rest_until(g.minutes+7*1440)
	verify(f.guest(g)==(guest+1)%4)
	g._rest_until(g.minutes+21*1440)
	verify(f.guest(g)==guest)
	f.finish_film(g,true)
	verify(g.book.hearts[name_on_ticket]==10)
	f.restore({"keepsakes":15})
	verify(f.cinema==0 and f.guest(g)==-1)
	print("PASS hidden film, calendar unlock, tracking, skipping, replay and rotating guests")
	g._apply_game_state(g.new_game_state)
	g.screen=g.Screen.PLAY
	g.stage=g.Stage.EXPLORE
	g.cafe_open=true
	g.legacy.step=g.legacy.Step.HOME
	g.chapter.step=g.Chapter.Step.REOPENED
	g.docked_berth=g.EAST_BERTH
	g.ferry=g.EAST_BERTH
	for edition in [1,2,0]:
		g._rest_until((108+112*(edition if edition else 3))*1440.0+510)
		g.player=f.SQUARE
		g._interact()
		finish_scene("parcel_start")
		for index in f.Winter.TEAMS[edition]:
			var expected: Vector2=g.Town.DOORS[index/3]
			verify(f.target(g)==expected and g.Town.NAMES[index] in f.objective(g))
			g.player=expected
			g._interact()
			verify(g.room==g.Room.PUB+index/3 and not f.delivery(g,(index+1)%9))
			g.inside=g.Town.indoor(index,g.minutes)[0]
			verify(g._room_action()==f.objective(g))
			g._interact()
			verify(g.speaker==g.Town.NAMES[index].to_upper())
			g._interact()
			g.inside=g.EXIT
			g._interact()
			reload_game()
		g.player=f.SQUARE
		g._interact()
		finish_scene("parcel_end")
		verify(f.last_winter==edition and f.globe==(1 if edition==1 else 2))
		g.van_owned=true
		g.player=f.SQUARE+f.CHOIR[0]
		g.van=g.player+Vector2(0,2)
		verify(g._at_van() and g._chapter_action().begins_with("Talk to"))
		g._interact()
		verify(not g.driving and f.voices==1)
		g._interact()
		verify(g._chapter_action()=="" and g._at_van())
		g.van_owned=false
		var balance: int=g.coins
		f.complete(g,"parcel_end")
		verify(g.coins==balance)
	print("PASS rotating winter parcels, glowing globe, annual carry-over and single payout")


func morning_ferry() -> void:
	g._apply_game_state(g.new_game_state)
	g.screen=g.Screen.PLAY
	g.stage=g.Stage.EXPLORE
	g.cafe_open=true
	g.legacy.step=g.legacy.Step.HOME
	g.chapter.step=g.Chapter.Step.REOPENED
	g.orders.picnic=true
	g.post.step=g.Post.Step.REGULAR
	var q=g.petition
	g.player=g.coast_trip.BOARD
	verify(q.prompt(g)=="")
	g.lost.step=g.Lost.Step.HOME
	reload_game()
	verify(g.book.current(g)==q.TITLE and g._chapter_goal(true)==g.player)
	g._interact()
	reload_game()
	finish_scene("council_notice")
	verify(q.started and g._chapter_goal(true)==g.Civic.SCHOOL)
	g.minutes=1440+600
	verify(q.objective(g).contains("Mon") and not g.Civic.in_class(g.minutes))
	verify("Monday, day 4" in g.Civic.next_class(g))
	g.minutes=82*1440+600
	verify("Thursday, day 84" in g.Civic.next_class(g))
	g.minutes=84*1440+510
	verify("today" in g.Civic.next_class(g))
	g.minutes=3*1440+600
	g.player=g.Civic.SCHOOL
	g._interact()
	for i in 6:
		g.inside=g.Civic.DESKS[i]+Vector2(0,18)
		verify(q.unsigned(i) and g._room_action().contains("sign"))
		g._interact()
		if i==4:
			verify(g.speaker.begins_with("BEN") and "red pencil" in g.conversation)
		g._interact()
		verify(not q.unsigned(i))
		verify(q.signed_count()==i+1)
		g._interact()
		verify(g.conversation==q.FOLLOW_UP[i])
		g._interact()
		reload_game()
	g.inside=g.EXIT
	g._interact()
	g.coins=25
	verify(g._chapter_goal(true)==g.WOODPILE)
	g.wood=2
	verify(g._chapter_goal(true)==g.Civic.MERCHANT)
	g.wood=0
	g.works.ferry=1
	g.coins=59
	g.orders.school=true
	verify(q.breakfast_first(g) and g._chapter_goal(true)==g.SHOP_DOOR)
	g.loaves=1
	verify(g._chapter_goal(true)==g.Lost.SCHOOL)
	g.coins=70
	verify(not q.breakfast_first(g) and g._chapter_goal(true)==g.WOODPILE)
	g.wood_remaining=0
	verify(g._chapter_goal(true)==Vector2(206,434))
	for tree in g.Woodland.HOME:
		g.woods.felled[tree]=g.minutes+g.Woodland.REGROW_MINUTES
	for i in 6:
		var source: Vector2=q.timber_source(g)
		verify(source.is_finite() and source.x<0 and g._can_walk(source-Vector2(0,18)))
		g.woods.felled[source]=g.minutes+g.Woodland.REGROW_MINUTES
	g.woods.felled.clear()
	q.breakfasts=3
	g.coins=56
	verify(q.route(g)[1]==g.Lost.SCHOOL and "4/3" not in q.objective(g))
	verify("14 more coins" in q.entry(g)[3])
	g.coins=70
	q.breakfasts=0
	g.cupboard.stock["wood"]=4
	verify(g._chapter_goal(true)==g.Civic.MERCHANT)
	g.works.ferry=2
	g.loaves=3
	var balance=g.coins
	for day in 3:
		g.minutes=600+(day+3)*1440
		verify(g._chapter_goal(true)==g.Lost.SCHOOL)
		g.player=g.Lost.SCHOOL
		g._interact()
		g._interact()
		reload_game()
		verify(q.breakfasts==day+1 and g.coins==balance+14*(day+1))
		if day<2:
			verify(g._chapter_goal(true)==g.COTTAGE_DOOR)
	verify(q.ready(g) and g._chapter_goal(true)==g.coast_trip.BOARD)
	var spring=g.minutes
	verify(not g._wearing_scarf())
	g.minutes=84*1440+600
	g.health=100
	g.burn_time=0
	reload_game()
	verify(g._wearing_scarf())
	g._warmth(10)
	verify(is_equal_approx(g.health,98.6))
	g.room=g.Room.HOME
	verify(not g._wearing_scarf())
	g._warmth(10)
	verify(is_equal_approx(g.health,95.8))
	g.room=g.Room.OUTSIDE
	g.minutes=spring
	print("PASS school receipts fund the engine and a knitted scarf slows outdoor cold")
	g.player=g.coast_trip.BOARD
	g._interact()
	g._advance_scene()
	reload_game()
	finish_scene("council_return")
	verify(q.renewed and g.tracked=="" and q.prompt(g)=="" and q.entry(g)[2])
	verify("Sophie" in q.entry(g)[3])
	verify(g.orders.school and g.book.current(g)=="Bread round")
	var summary=q.ending.duplicate()
	verify(summary.day==g._day() and summary.repairs>=2)
	g._refresh_slots()
	verify("Story complete" in g.slot_labels[1] and "See Sophie" in g.slot_labels[1])
	var funds=g.coins
	var pos=g.player
	g.screen=g.Screen.PAUSE
	g.book.open_page(g,"Quests")
	g.set_physics_process(true)
	var prior_track=g.tracked
	var original_line=g.dialogue_line
	var original_clock=g.minutes
	g.book.row=0
	await key(KEY_E)
	verify(g.memory.replay_line==0)
	await pad(JOY_BUTTON_A)
	verify(g.memory.replay_line==1)
	await key(KEY_ESCAPE)
	verify(g.memory.replay_line==-1 and g.book.page=="Quests")
	await pad(JOY_BUTTON_A)
	for i in g.memory.LINE_COUNT:
		verify(g.memory.replay_line==i)
		await key(KEY_E)
	verify(not g._replaying() and g.book.row==0 and g.dialogue_line==original_line and g.minutes==original_clock)
	await pad(JOY_BUTTON_Y)
	verify(g.book.quests(g)[g.book.row][0]==q.TITLE and g.tracked==prior_track)
	await key(KEY_UP)
	await key(KEY_F)
	verify(g.book.quests(g)[g.book.row][0]==q.TITLE and g.tracked==prior_track)
	await key(KEY_E)
	verify(q.replay and g.chapter.scene=="council_return")
	await pad(JOY_BUTTON_B)
	verify(not q.replay and not g.chapter.playing())
	await pad(JOY_BUTTON_A)
	for i in 6:
		await key(KEY_E)
	verify(g.chapter.current()[2]=="homecoming")
	await pad(JOY_BUTTON_A)
	verify(not q.replay and g.book.page=="Quests" and g.screen==g.Screen.PAUSE)
	g.set_physics_process(false)
	verify(g.coins==funds and g.player==pos and q.ending==summary)
	g.book.page=""
	g.screen=g.Screen.PLAY
	g._rest_until((g._day()+1)*1440+480)
	reload_game()
	verify(q.renewed and q.ending==summary and g.orders.due(4,g._day()))
	for pupil in 6:
		g.Bell.interview(g,pupil)
		verify(g.conversation==q.AFTER_VOTE[pupil])
		g._interact()
	verify(g.coast_trip.action(g)=="Check the ferry timetable")
	var older=q.save()
	older.erase("framed")
	q.restore(older)
	verify(q.renewed and not q.framed)
	g._enter(g.Room.HOME)
	g.inside=g.Family.INSIDE[2]+Vector2(0,14)
	# The optional film tin must wait for the council drawing.
	g.festival.keepsakes=15
	g.festival.cinema=2
	g._chat(33)
	verify(g.chapter.scene=="seventh_passenger")
	g._advance_scene()
	reload_game()
	verify(g.chapter.beat==1 and not q.framed)
	finish_scene("seventh_passenger")
	reload_game()
	verify(q.framed and q.ending==summary)
	verify(q.framed_day==g._day())
	verify("Cookie" in q.school_reply(g,4))
	var saved_minutes: float=g.minutes
	g.minutes=(summary.day+7)*1440
	verify(q.school_reply(g,4)=="")
	g.minutes=saved_minutes
	verify("storage bin" in q.entry(g)[3] and not "Sophie" in q.entry(g)[3])
	g.inside=g.kitchen.BIN+Vector2(0,14)
	verify(g.Family.by_picture(g) and g._room_action()=="Open storage bin")
	g.set_physics_process(true)
	await pad(JOY_BUTTON_Y)
	verify(g.chapter.scene=="seventh_passenger")
	await key(KEY_X)
	g.set_physics_process(false)
	verify(not g.chapter.playing() and q.framed and g.coins==funds)
	g.inside=g.Family.INSIDE[2]+Vector2(0,14)
	g._chat(33)
	verify(g.chapter.scene=="garden_film" and not g.Family.drawing_due(g))
	g._advance_scene(true)
	g._apply_game_state(g.new_game_state)
	g.legacy.step=g.legacy.Step.HOME
	g._enter(g.Room.HOME)
	g.minutes=1440*8+480
	q.restore({"renewed":true,"framed":true,"ending":{"day":8}})
	verify(q.framed_day==8)
	for i in 4:
		g.Family.chat(g,i)
		verify(g.conversation==g.Family.PICTURE[i])
	g.minutes+=1440
	for i in 4:
		g.Family.chat(g,i)
		verify(g.conversation==g.Family.CAPTAIN[i])
	g.minutes+=6*1440
	g.Family.chat(g,3)
	verify(g.conversation!=g.Family.CAPTAIN[3])
	print("PASS council notice, credits, replay, renewal and next-day free play")


func friday_post() -> void:
	g._apply_game_state(g.new_game_state)
	g.screen = g.Screen.PLAY
	g.stage = g.Stage.EXPLORE
	g.cafe_open = true
	g.chapter.step = g.Chapter.Step.REOPENED
	g.orders.picnic = true
	for person in [2,3,4,5]:
		var origin = g.VillageLife.pose(person,480)[0]
		verify(g.VillageLife.pose(person,500)[0] != origin)
		for minute in range(480,600):
			var point = g.VillageLife.pose(person,minute)[0]
			if not g._can_walk(point):
				print("Blocked route ",person,point)
				verify(false)
				break
	g.minutes = 510
	g.player = g.VillageLife.pose(5,g.minutes)[0]
	g.loaves = 1
	g._interact()
	verify(g.orders.sold == 1)
	g._interact()
	g.player = g.Chapter.POSTBOX
	g.docked_berth = g.Chapter.BERTH
	g.ferry = g.docked_berth
	var starting_coins = g.coins
	g._interact()
	finish_scene("mailbag")
	verify(g.orders.tin==1 and g.tracked!=g.orders.TIN)
	verify(g._objective_berth() == g.WEST_BERTH)
	g.player = g.SHOP_DOOR
	g._interact()
	finish_scene("postmark")
	verify(not g.post.light_on(1020))
	g._enter(g.Room.CAFE)
	g.inside = Vector2(200,125)
	g._interact()
	g._interact()
	reload_game()
	verify(g.chapter.beat==1 and "Love, Conor" in g.chapter.current()[1])
	finish_scene("blue_letter")
	verify(g.post.light_on(1020) and not g.post.light_on(1019) and not g.post.light_on(2460))
	g.inside = g.EXIT
	g._interact()
	g.player = g.Chapter.BELL
	g._interact()
	finish_scene("post_run")
	g.minutes=1130
	g._chat(1)
	verify("Conor" in g.conversation)
	g._interact()
	g.book.row=7
	verify(g.Calendar.mail(g,7)=="Friday post")
	verify(g._destinations()[g.Calendar.visit(g)][0]=="Red postbox")
	var first_receipt=g.post.receipt(8)
	verify(g.coins == starting_coins + 8 and not g.post.available(0))
	g.minutes = 7 * 1440 + 500
	g.player = g.Chapter.POSTBOX
	g._interact()
	reload_game()
	verify(g.post.collected and g._objective_berth() == g.WEST_BERTH)
	g.book.row=7
	verify(g.Calendar.mail(g,7)=="Mailbag aboard")
	verify(g._destinations()[g.Calendar.visit(g)][0]=="Niall's shop")
	g.minutes+=1440
	verify(g.Calendar.mail(g,8)=="Mailbag aboard")
	g.player = g.SHOP_DOOR
	g._interact()
	verify(g.coins == starting_coins + 16 and not g.post.available(7))
	verify(g.post.hand_in() == 0 and g.post.available(14))
	verify(g.Calendar.mail(g,7)=="Post delivered" and g.Calendar.mail(g,8)=="")
	verify(first_receipt!=g.post.receipt(8))
	print("PASS moving customers, postal route and weekly pay")


func festival_rest() -> void:
	g._apply_game_state(g.new_game_state)
	g.screen=g.Screen.PLAY
	g.stage=g.Stage.EXPLORE
	g.cafe_open=true
	g.legacy.step=g.legacy.Step.HOME
	g.chapter.step=g.Chapter.Step.REOPENED
	g.post.step=g.Post.Step.REGULAR
	g.lost.step=g.Lost.Step.BELL
	g._enter(g.Room.HOME)
	g.inside=Vector2(74,170)
	g.minutes=57*1440+500
	g.wake_fade=0
	g.set_physics_process(true)
	await pad(JOY_BUTTON_Y)
	verify(g.season_prompt and g._festival_stop()==82)
	verify(g._birthday_stop()==64)
	await key(KEY_M)
	verify(g._day()==64 and not g.map_open and not g.season_prompt and g._sleep_note(65).contains("Laura"))
	g.wake_fade=0
	await pad(JOY_BUTTON_Y)
	await pad(JOY_BUTTON_X)
	verify(g._day()==82 and g.festival.today(g)==0 and not g.journal_open and g._festival_stop()==-1)
	g.lost.step=g.Lost.Step.HOME
	g.orders.school=true
	g.minutes=84*1440+500
	g.wake_fade=0
	await key(KEY_T)
	verify(g.season_prompt and g._festival_stop()==108)
	await key(KEY_E)
	verify(g.season_prompt and g._day()==84)
	await key(KEY_J)
	verify(g._day()==108 and g.festival.today(g)==1 and g._festival_stop()==120)
	g.wake_fade=0
	await pad(JOY_BUTTON_Y)
	verify(g._birthday_stop()==109)
	await pad(JOY_BUTTON_BACK)
	verify(g._day()==109 and g.Calendar.due(g,"Joshua") and not g.map_open)
	g.book.wishes["Joshua"]=109
	verify(not g._sleep_note(110).contains("Joshua"))
	g.wake_fade=0
	await pad(JOY_BUTTON_Y)
	await pad(JOY_BUTTON_X)
	verify(g._day()==120 and g.festival.today(g)==2 and g._festival_stop()==148)
	g.set_physics_process(false)
	print("PASS Turnip Night stop, Christmas and next year's spring festival")


func bedtime() -> void:
	g._apply_game_state(g.new_game_state)
	g.screen = g.Screen.PLAY
	g.stage = g.Stage.EXPLORE
	g.minutes = 21 * 60 + 59
	g._physics_process(0.25)
	verify(not g.tired)
	g._physics_process(0.25)
	verify(g.tired and g.notice.contains("tired"))
	g._walk(Vector2.RIGHT, 0.1)
	verify(g.player.x - g.START.x < 13.5)
	g.minutes = 1440 + 90
	reload_game()
	verify(g.tired)
	g._enter(g.Room.HOME)
	walk(Vector2(70, 170))
	verify(g._room_action() == g.SLEEP_ACTION)
	g._interact()
	verify(g.sleep_prompt)
	g._sleep()
	verify(not g.tired and g.minutes == 1440 + 420)
	reload_game()
	verify(not g.tired)
	g.minutes = 1440 + 1320
	g._physics_process(0.1)
	verify(g.tired)
	g._interact()
	verify(g.sleep_prompt)
	g._sleep()
	verify(not g.tired and g.minutes == 2 * 1440 + 420)
	print("PASS bedtime, morning and overnight saves")
	g.kitchen.rota=true
	g.bakery.level=3
	g.flour_bags=1
	g.yeast=2
	g.cupboard.stock.flour_bags=2
	g.cupboard.stock.yeast=1
	g._sleep()
	verify(g.kitchen.batch==0 and g.flour_bags==1)
	g.minutes=4*1440+419
	verify(g.kitchen.night_batch(g)==0)
	g.minutes+=1
	g.kitchen.tonight=true
	g._sleep()
	reload_game()
	verify(g.kitchen.rota and not g.kitchen.tonight and g.kitchen.batch==3 and g.kitchen.bread_rang)
	verify(g.kitchen.last_bake==g._day() and g.cupboard.batch(g)==0 and g.kitchen.night_batch(g)==0)
	g.kitchen.oven(g)
	verify(g.loaves==3 and not g.kitchen.batch)
	print("PASS overnight baking is opt-in, draws mixed stock and survives reload")


func climate() -> void:
	g._apply_game_state(g.new_game_state)
	g.stage=g.Stage.SAILING
	g.ferry=g.EAST_BERTH-Vector2(39,0)
	g.velocity=Vector2.ZERO
	verify("closer" in g._sailing_tip(false))
	g.velocity=Vector2(151,0)
	verify("Shift" in g._sailing_tip(false) and "Brake now" in g._sailing_tip(false))
	verify("LB" in g._sailing_tip(true))
	g.ferry=g.EAST_BERTH-Vector2(70,0)
	verify("Brake now" in g._sailing_tip(false))
	g.works.ferry=1
	verify("Brake now" not in g._sailing_tip(false))
	g.ferry=g.EAST_BERTH
	g.velocity=Vector2.ZERO
	verify("Dock ferry" in g._sailing_tip(false))
	g._apply_game_state(g.new_game_state)
	g.screen = g.Screen.PLAY
	g.stage = g.Stage.EXPLORE
	g.minutes = 84 * 1440.0 + 500
	verify(g._season() == 3)
	g._warmth(100)
	verify(g.health < 75)
	g.wood = 1
	g._enter(g.Room.HOME)
	g.inside = Vector2(200, 125)
	g._interact()
	verify(g.burn_time > 0)
	g._warmth(10)
	verify(g.health == 100)
	g.minutes = 112 * 1440.0 + 480
	verify(g._season() == 0)
	g.room = g.Room.OUTSIDE
	g.player = Vector2(-550, 300)
	verify(g._water_level() < .05)
	g.player = Vector2(185, 284)
	verify(g._water_level() > .6 and g._water_level() < .9)
	g.player = Vector2(310, 284)
	verify(g._water_level() == 1)
	verify(g.sound.theme.playing)
	print("PASS climate and shoreline")


func key(code) -> void:
	await process_frame
	var ev = InputEventKey.new()
	ev.keycode = code
	ev.physical_keycode = code
	ev.pressed = true
	Input.parse_input_event(ev)
	await physics_frame
	await physics_frame
	ev = ev.duplicate()
	ev.pressed = false
	Input.parse_input_event(ev)
	await physics_frame


func stick(axis, amount: float) -> void:
	await process_frame
	var ev = InputEventJoypadMotion.new()
	ev.axis = axis
	ev.axis_value = amount
	ev.device = 0
	Input.parse_input_event(ev)
	await physics_frame
	await physics_frame


func pad(button) -> void:
	await process_frame
	var ev = InputEventJoypadButton.new()
	ev.button_index = button
	ev.device = 0
	ev.pressed = true
	Input.parse_input_event(ev)
	await physics_frame
	await physics_frame
	ev = ev.duplicate()
	ev.pressed = false
	Input.parse_input_event(ev)
	await physics_frame


func cottage_cupboard() -> void:
	g._apply_game_state(g.new_game_state)
	g.screen=g.Screen.PLAY
	g.stage=g.Stage.EXPLORE
	g.cafe_open=true
	g.legacy.step=g.legacy.Step.HOME
	g._enter(g.Room.HOME)
	var c=g.cupboard
	g.inside=c.DOOR
	g.wood=20
	await key(KEY_E)
	verify(c.opened and c.row==5 and c.capacity(g)==20)
	var clock=g.minutes
	await key(KEY_E)
	verify(g.wood==19 and c.used()==1)
	await pad(JOY_BUTTON_X)
	verify(g.wood==0 and c.used()==20 and g.minutes==clock)
	g.fish=2
	await key(KEY_DOWN)
	await key(KEY_J)
	verify(g.fish==2 and c.used()==20 and not g.journal_open)
	await pad(JOY_BUTTON_DPAD_UP)
	await pad(JOY_BUTTON_DPAD_LEFT)
	await pad(JOY_BUTTON_X)
	verify(g.wood==18 and g._used()==20 and c.stock.wood==2)
	await pad(JOY_BUTTON_A)
	verify(g.wood==18 and c.stock.wood==2)
	await key(KEY_RIGHT)
	await key(KEY_J)
	await pad(JOY_BUTTON_B)
	verify(not c.opened and not g.bag_open and g.wood==0)
	reload_game()
	verify(c.used()==20 and g.fish==2 and not c.opened)
	g.inside=Vector2(200,128)
	verify(g._room_action()==c.FEED)
	await key(KEY_E)
	verify(c.stock.wood==19 and g.burn_time>0)
	g.works.house=3
	verify(c.capacity(g)==80)
	g.bakery.level=5
	g.inside=Vector2(450,125)
	c.stock.flour_bags=5
	c.stock.yeast=5
	g.fish=20
	verify(g._bread_source()==g.COTTAGE_DOOR and g._room_action()=="Bake with cupboard supplies")
	await key(KEY_E)
	verify(g.loaves==0 and c.stock.yeast==5)
	g.fish=17
	g.yeast=1
	await pad(JOY_BUTTON_A)
	verify(g.loaves==0 and g.kitchen.batch==3)
	reload_game()
	g.minutes=g.kitchen.bread_at
	await pad(JOY_BUTTON_A)
	verify(g.loaves==3 and g._used()==20 and g.yeast==0)
	verify(c.stock.flour_bags==2 and c.stock.yeast==3)
	reload_game()
	verify(c.stock.yeast==3 and g.loaves==3)
	g._apply_game_state(g.new_game_state)
	verify(c.used()==0 and c.capacity(g)==20)
	g.screen=g.Screen.PLAY
	g.stage=g.Stage.EXPLORE
	g._enter(g.Room.HOME)
	g.inside=c.DOOR
	g.berries=4
	await pad(JOY_BUTTON_A)
	verify(c.opened and c.GOODS[c.row]=="berries")
	await pad(JOY_BUTTON_X)
	verify(g.berries==0 and c.stock.berries==4)
	await key(KEY_LEFT)
	await key(KEY_E)
	verify(g.berries==1 and c.stock.berries==3)
	await key(KEY_ESCAPE)
	print("PASS cupboard controller and keyboard, limits, stored fuel, saves and new games")


func full_backpack() -> void:
	g._apply_game_state(g.new_game_state)
	g.screen = g.Screen.PLAY
	g.stage = g.Stage.WALK_TO_CAFE
	g._enter(g.Room.CAFE)
	g.inside = Vector2(214,124)
	g.wood = 19
	verify(not g._space(2) and "Free 1 bag space " in g.notice)
	g.wood = 20
	verify(not g._space(2) and "Free 2 bag spaces" in g.notice)
	await pad(JOY_BUTTON_A)
	await pad(JOY_BUTTON_A)
	await pad(JOY_BUTTON_A)
	verify(g.legacy.step==g.legacy.Step.LETTER and g._used()==20)
	await pad(JOY_BUTTON_B)
	verify(g.bag_open)
	await pad(JOY_BUTTON_A)
	verify(g.legacy.step==g.legacy.Step.KEY and g._used()==20)
	verify(g.legacy.showing_key)
	await pad(JOY_BUTTON_X)
	verify(not g.catches.opened and g.legacy.showing_key)
	await pad(JOY_BUTTON_A)
	verify(not g.bag_open and not g.legacy.showing_key)
	await pad(JOY_BUTTON_B)
	verify(g.bag_open and not g.legacy.showing_key)
	await pad(JOY_BUTTON_B)
	g.room = g.Room.OUTSIDE
	g.player = g.COTTAGE_DOOR
	await pad(JOY_BUTTON_A)
	verify(g.room==g.Room.HOME)
	g.inside = g.legacy.DESK
	await pad(JOY_BUTTON_A)
	verify(g.legacy.reading)
	await pad(JOY_BUTTON_B)
	verify(not g.legacy.reading)
	await pad(JOY_BUTTON_B)
	await pad(JOY_BUTTON_A)
	verify(g.legacy.reading and g._used()==20)
	await pad(JOY_BUTTON_A)
	g.legacy.step = g.legacy.Step.LETTER
	await key(KEY_B)
	var click = InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.position = g.legacy.POCKET.get_center()
	click.pressed = true
	g._input(click)
	await physics_frame
	await physics_frame
	verify(g.legacy.step==g.legacy.Step.KEY)
	click.position=g.legacy.KEY_PANEL.get_center()
	g._input(click)
	await physics_frame
	await physics_frame
	verify(not g.bag_open and not g.legacy.showing_key)
	print("PASS full backpack, controller and mouse key, letter and reread")


func delete_saves() -> void:
	var state=g.new_game_state.duplicate(true)
	state.player_name="Test save"
	state.minutes=222.0*1440+559
	verify(g.saves.write_slot(2,state)==OK)
	g._refresh_slots()
	verify("Winter 111   •   Year 2   •   09:19" in g.slot_labels[2])
	var spring=state.duplicate(true)
	spring.minutes=224.0*1440+480
	verify("Spring 1   •   Year 3   •   08:00" in g._slot_summary(spring))
	g.menu_row=2
	await key(KEY_DELETE)
	verify(g.deletion.slot==2 and not g.deletion.confirm)
	await key(KEY_E)
	verify(g.deletion.slot==-1 and g.saves.has_slot(2))
	await pad(JOY_BUTTON_X)
	await pad(JOY_BUTTON_DPAD_RIGHT)
	await pad(JOY_BUTTON_B)
	verify(g.screen==g.Screen.SLOTS and g.saves.has_slot(2))
	await key(KEY_DELETE)
	state.coins=777
	verify(g.saves.write_slot(2,state)==OK)
	await key(KEY_RIGHT)
	await key(KEY_E)
	verify(g.saves.read_slot(2,g.new_game_state).coins==777)
	await pad(JOY_BUTTON_X)
	await pad(JOY_BUTTON_DPAD_RIGHT)
	await pad(JOY_BUTTON_A)
	verify(not g.saves.has_slot(2) and g.slot_labels[2]=="New game")
	await key(KEY_DELETE)
	verify(g.deletion.slot==-1)
	verify(g.saves.write_slot(2,state)==OK)
	g._refresh_slots()
	var click:=InputEventMouseButton.new()
	click.button_index=MOUSE_BUTTON_LEFT
	click.pressed=true
	click.position=g.deletion.button(2).get_center()
	g._input(click)
	verify(g.deletion.slot==2)
	click.position=g.deletion.REMOVE.get_center()
	g._input(click)
	verify(not g.saves.has_slot(2) and g.saves.read_slot(0,g.new_game_state).player_name=="Orla")
	verify(g.saves.delete_slot(-1,"x")==ERR_INVALID_PARAMETER)
	verify(g.saves.delete_slot(4,"x")==ERR_INVALID_PARAMETER)
	for damaged in [{},{"minutes":-1.0}]:
		verify(g.saves.write_slot(2,damaged)==OK)
		g._refresh_slots()
		verify(g.slot_labels[2]=="Save unavailable")
		var fingerprint=g.saves.fingerprint(2)
		g.menu_row=2
		await key(KEY_E)
		verify(g.screen==g.Screen.SLOTS and g.saves.fingerprint(2)==fingerprint)
		verify(g.saves.delete_slot(2,fingerprint)==OK)
	g._refresh_slots()
	g.menu_row=0
	print("PASS save deletion, cancel, changed file, empty slot, mouse and controller")


func menus() -> void:
	verify(g.screen == g.Screen.TITLE)
	await key(KEY_E)
	verify(g.screen == g.Screen.SLOTS)
	await key(KEY_E)
	verify(g.screen == g.Screen.CHARACTER)
	await pad(JOY_BUTTON_A)
	verify(g.name_pad.opened)
	await pad(JOY_BUTTON_A)
	await pad(JOY_BUTTON_DPAD_RIGHT)
	await pad(JOY_BUTTON_A)
	await pad(JOY_BUTTON_RIGHT_SHOULDER)
	verify(not g.name_pad.opened and g.name_field.text=="Ab")
	g.name_field.text = "Orla"
	await key(KEY_UP)
	await key(KEY_E)
	verify(g.player_name == "Orla" and g.active_slot == 0)
	await key(KEY_X)
	verify(g.stage == g.Stage.WALK_TO_PIER)
	g.sound.settings_path = g.saves.directory.path_join("test_audio.cfg")
	await pad(JOY_BUTTON_START)
	verify(g.screen == g.Screen.PAUSE)
	var start_time = g.minutes
	await pad(JOY_BUTTON_Y)
	verify(g.book.page=="Controls" and g.screen==g.Screen.PAUSE)
	await pad(JOY_BUTTON_B)
	verify(g.book.page=="" and g.menu_row==0)
	await key(KEY_F1)
	verify(g.book.page=="Controls" and g.minutes==start_time)
	await key(KEY_ESCAPE)
	verify(g.screen==g.Screen.PAUSE and g.book.page=="")
	await key(KEY_R)
	verify(g.book.page=="Map")
	await key(KEY_Q)
	verify(g.book.page=="")
	await pad(JOY_BUTTON_LEFT_SHOULDER)
	verify(g.book.page=="Calendar" and g.book.row==0)
	await pad(JOY_BUTTON_DPAD_LEFT)
	verify(g.book.row==111)
	await pad(JOY_BUTTON_DPAD_DOWN)
	verify(g.book.row==6)
	await pad(JOY_BUTTON_A)
	verify(g.book.row==0 and g.minutes==start_time)
	await pad(JOY_BUTTON_LEFT_SHOULDER)
	verify(g.book.page == "Bakery")
	await pad(JOY_BUTTON_LEFT_SHOULDER)
	verify(g.book.page == "Friends")
	await pad(JOY_BUTTON_LEFT_SHOULDER)
	verify(g.book.page == "Quests")
	await pad(JOY_BUTTON_A)
	verify(g.book.page == "Map" and g.zoom_level==1)
	await pad(JOY_BUTTON_DPAD_RIGHT)
	verify(g.zoom_level==2)
	await pad(JOY_BUTTON_DPAD_LEFT)
	verify(g.zoom_level==1 and g.minutes == start_time)
	await stick(JOY_AXIS_RIGHT_X,0.9)
	await stick(JOY_AXIS_RIGHT_X,0.0)
	verify(g.chart.offset.x>0)
	var selected = g._chart_focus()
	await pad(JOY_BUTTON_Y)
	verify((g.chart.offset+selected).is_equal_approx(g.player))
	await key(KEY_F)
	verify(g.chart.offset==Vector2.ZERO and g._chart_focus()==selected and g.preview_quest)
	await pad(JOY_BUTTON_B)
	verify(g.book.page=="Quests")
	await pad(JOY_BUTTON_B)
	await key(KEY_UP)
	verify(g.menu_row==5)
	await pad(JOY_BUTTON_A)
	verify(g.quit_row==0)
	await key(KEY_ESCAPE)
	verify(g.quit_row==-1 and g.screen==g.Screen.PAUSE)
	await key(KEY_UP)
	verify(g.menu_row == 4)
	var volume = g.sound.effects
	await key(KEY_LEFT)
	verify(g.sound.effects == wrapi(volume-1, 0, 6))
	await key(KEY_RIGHT)
	verify(g.sound.effects == volume)
	await key(KEY_UP)
	await key(KEY_UP)
	await key(KEY_E)
	verify(g.screen == g.Screen.SLOTS)
	await delete_saves()
	await key(KEY_DOWN)
	await key(KEY_E)
	await key(KEY_UP)
	await key(KEY_E)
	verify(g.active_slot == 1 and g.player_name == "Glen" and g.stage == g.Stage.INTRO)
	verify(g.saves.read_slot(0, g.new_game_state).player_name == "Orla")
	verify(g.saves.read_slot(0, g.new_game_state).stage == g.Stage.WALK_TO_PIER)
	g.cafe_open = true
	g.stage = g.Stage.EXPLORE
	g.chapter.step = g.Chapter.Step.LETTER
	await key(KEY_M)
	verify(g.map_open)
	for n in g._destinations().size()-13:
		await key(KEY_UP)
	await key(KEY_E)
	verify(not g.map_open and g.pin == 13)
	verify(g._goal_position() == g._boarding_point())
	await pad(JOY_BUTTON_START)
	await pad(JOY_BUTTON_X)
	await pad(JOY_BUTTON_DPAD_UP)
	await pad(JOY_BUTTON_A)
	verify(g.book.page=="Map" and g.tracked==g.coast_trip.TITLE)
	await pad(JOY_BUTTON_B)
	verify(g.pin==13 and g.tracked=="" and g.book.page=="Quests")
	await pad(JOY_BUTTON_B)
	await pad(JOY_BUTTON_B)
	verify(g.screen==g.Screen.PLAY)
	g.player = g._boarding_point()
	g._interact()
	verify(g._goal_position() == g.Chapter.BERTH)
	g._interact()
	verify(g.stage == g.Stage.EXPLORE)
	await key(KEY_M)
	for n in g._destinations().size()-13:
		await key(KEY_DOWN)
	await key(KEY_E)
	verify(g.pin == 0 and not g.map_open)
	await pad(JOY_BUTTON_START)
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	click.position = g.PauseBoard.tab_rect(3).get_center()
	g._input(click)
	verify(g.book.page=="Friends")
	for person in g.book.PEOPLE.size():
		g.book.row = person
		verify(g.book.visit_index(g)>0)
	g.book.row = 0
	await pad(JOY_BUTTON_DPAD_DOWN)
	await pad(JOY_BUTTON_A)
	verify(g.book.page=="Postcards")
	await pad(JOY_BUTTON_BACK)
	verify(g.book.page=="Map" and g.zoom_level==2 and g._chart_focus()==g.VillageLife.pose(5,g.minutes)[0])
	await pad(JOY_BUTTON_B)
	verify(g.book.page=="Postcards" and g.book.row==1 and g.pin==0)
	await key(KEY_M)
	await key(KEY_E)
	verify(g.screen==g.Screen.PLAY and g._destinations()[g.pin][0]=="Una")
	var visit = g._game_state()
	g._apply_game_state(visit)
	g.minutes = 510
	verify(g._destinations()[g.pin][1]==g.VillageLife.pose(5,510)[0])
	g.pin = 0
	await pad(JOY_BUTTON_START)
	g._input(click)
	await pad(JOY_BUTTON_RIGHT_SHOULDER)
	verify(g.book.page=="Bakery")
	await pad(JOY_BUTTON_DPAD_RIGHT)
	verify(g.bakery.accounts)
	g.bakery.level=3
	g.bakery.staff=1
	g.bakery.row=2
	g.coins=100
	g.bakery.purchase(g)
	g.bakery.purchase(g)
	g.minutes=g.bakery.dispatch
	await pad(JOY_BUTTON_A)
	verify(g.screen==g.Screen.PLAY and g._destinations()[g.pin][1]==g.SHOP_DOOR)
	verify(g.bakery.quantity==4 and g.coins==81)
	g._apply_game_state(visit)
	g.pin=0
	await pad(JOY_BUTTON_START)
	g._input(click)
	await pad(JOY_BUTTON_RIGHT_SHOULDER)
	await pad(JOY_BUTTON_DPAD_RIGHT)
	await pad(JOY_BUTTON_B)
	verify(not g.bakery.accounts and g.book.page=="Bakery")
	await pad(JOY_BUTTON_RIGHT_SHOULDER)
	verify(g.book.page=="Calendar")
	click.position=g.Calendar.cell(2).get_center()
	g._input(click)
	verify(g.book.row%28==2)
	click.position=g.Calendar.arrow(true).get_center()
	var next_season=wrapi(g.book.row+28,0,112)
	g._input(click)
	verify(g.book.row==next_season)
	g.book.row=82
	await key(KEY_M)
	verify(g.book.page=="Map" and g._destinations()[g.chart_row][0]=="Market Square")
	await key(KEY_ESCAPE)
	verify(g.book.page=="Calendar" and g.book.row==82)
	await key(KEY_J)
	verify(g.festival.replay==-1)
	g.festival.keepsakes=15
	var prior_coins=g.coins
	var prior_time=g.minutes
	var prior_event=g.festival.save()
	for kind in 4:
		g.book.row=g.festival.DATES[kind]
		await pad(JOY_BUTTON_X)
		verify(g.festival.replay==kind and g.chapter.scene==g.festival.END[kind])
		await key(KEY_E)
		await pad(JOY_BUTTON_B)
		verify(g.festival.replay==-1 and g.book.page=="Calendar" and not g.chapter.playing())
		verify(g.minutes==prior_time and g.coins==prior_coins and g.festival.save()==prior_event)
	g.book.row=108
	await key(KEY_C)
	verify(g.festival.replay==-1)
	g.festival.songs=3
	for kind in 2:
		g.book.row=g.festival.DATES[kind]
		await pad(JOY_BUTTON_Y)
		verify(g.chapter.scene==g.festival.ENCORE[kind])
		g._play_memory(2.5)
		await key(KEY_E)
		await key(KEY_E)
		verify(g.festival.replay==-1 and g.minutes==prior_time and g.coins==prior_coins)
	g.festival.songs=0
	g.festival.keepsakes=0
	await pad(JOY_BUTTON_RIGHT_SHOULDER)
	verify(g.book.page=="")
	await pad(JOY_BUTTON_B)
	g.player = g.Civic.MERCHANT
	g.wood = 2
	g.coins = 18
	await pad(JOY_BUTTON_A)
	verify(g.works.opened)
	await pad(JOY_BUTTON_A)
	verify(g.works.confirm)
	await pad(JOY_BUTTON_B)
	verify(not g.works.confirm and g.coins==18)
	await key(KEY_E)
	await key(KEY_E)
	verify(g.works.pending==0 and g.coins==0)
	await pad(JOY_BUTTON_B)
	verify(not g.works.opened)
	print("PASS title, slot isolation, pause tabs, volume, builders and map")
	g.player = Vector2(303,285)
	await pad(JOY_BUTTON_DPAD_LEFT)
	await pad(JOY_BUTTON_A)
	verify(g.cast_time>=0)
	var hook: float=g.cast_time
	var before_pause: float=g.minutes
	g._controller_changed(1,false)
	verify(g.interruption=="")
	g._controller_changed(0,false)
	verify(g.interruption!="" and g.sound.theme.stream_paused)
	g._physics_process(60.0)
	verify(g.cast_time==hook and g.minutes==before_pause)
	g._controller_changed(0,true)
	verify(g.interruption!="")
	await pad(JOY_BUTTON_A)
	verify(g.interruption=="" and g.cast_time>=hook and not g.sound.theme.stream_paused)
	g._focus_lost()
	await key(KEY_E)
	verify(g.interruption!="")
	g._focus_returned()
	await key(KEY_ESCAPE)
	verify(g.screen==g.Screen.PLAY and g.interruption=="" and g.cast_time>=hook)
	print("PASS controller disconnect, focus loss and explicit resume during a cast")
	g._notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	verify(g.quit_row==0 and g.sound.theme.stream_paused)
	var frozen: float=g.cast_time
	await key(KEY_DOWN)
	g._notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	verify(g.quit_row==1 and g.cast_time==frozen)
	var slot: int=g.active_slot
	g.active_slot=-1
	await pad(JOY_BUTTON_A)
	verify(g.quit_warning!="" and g.quit_row==1)
	g.active_slot=slot
	await pad(JOY_BUTTON_B)
	verify(g.quit_row==-1 and not g.sound.theme.stream_paused and g.reel_hits==0)
	print("PASS window close freezes a cast, handles save failure and cancels safely")
	for i in 3:
		g.reel_pause = 0
		g.cast_time = g.bite_at+0.74
		if i==1:
			await key(KEY_E)
		else:
			await pad(JOY_BUTTON_A)
		verify(g.reel_hits==i+1)
	verify(g.fish==1 and g.cast_time<0)
	print("PASS fishing with controller and keyboard")


func fieldwork() -> void:
	g.screen = g.Screen.PLAY
	g.stage = g.Stage.WALK_TO_PIER
	var start = g.player
	await key(KEY_B)
	verify(g.bag_open)
	var clock = g.minutes
	await key(KEY_J)
	verify(g.catches.opened and not g.journal_open)
	await pad(JOY_BUTTON_B)
	verify(g.bag_open and not g.catches.opened and g.minutes==clock)
	await key(KEY_DOWN)
	verify(g.equipped == 1 and g.minutes == clock)
	await key(KEY_ESCAPE)
	verify(not g.bag_open and g.screen == g.Screen.PLAY)
	await key(KEY_UP)
	verify(g.equipped == 0 and g.player == start)
	await key(KEY_LEFT)
	verify(g.equipped == 2 and g.player == start)
	await key(KEY_RIGHT)
	verify(g.equipped == 3 and g.player == start)
	await key(KEY_D)
	verify(g.player.x > start.x)
	print("PASS controls")
	g.set_physics_process(false)
	g.player = Vector2(0, 337)
	g.berries = 19
	g.equipped = 0
	g._interact()
	verify(g.berries == 19)
	g.equipped = 3
	g._interact()
	verify(g.berries == 20 and g._ripe_bush() == -1)
	g.minutes += 1441
	verify(g._ripe_bush() >= 0)
	g._interact()
	verify(g.berries == 20 and g._ripe_bush() >= 0)
	g.shop_selection = 5
	g._trade()
	verify(g.berries == 19 and g.coins == 10)
	var original_time=g.minutes
	g.minutes=492
	g.player=Vector2(-562,-113)
	verify(g._chat_target()==21 and g.Town.prompt(g)=="Talk to Owen")
	verify(g._local_action()=="Pick blackberries")
	g.minutes=original_time
	print("PASS berries")
	g.player = Vector2(20, 370)
	var tree = Vector2(44, 370)
	for i in 12:
		g._walk(Vector2.RIGHT, 1.0 / 60)
	verify(g.player.x < 36)
	g.equipped = 1
	g._interact()
	verify(g.woods.notched == tree)
	for hit in range(2,5):
		g._interact()
		verify(g.woods.hits[tree] == hit and g.wood == 0 and not g._can_walk(tree))
	reload_game()
	verify(g.woods.hits[tree] == 4)
	g._interact()
	verify(g.wood == 1 and g._can_walk(tree))
	verify(g.saves.write_slot(0, g._game_state()) == OK)
	g._apply_game_state(g.new_game_state)
	verify(not g._can_walk(tree) and g.berries == 0 and g.wood == 0)
	g._apply_game_state(g.saves.read_slot(0, g.new_game_state))
	verify(g.wood == 1 and g._can_walk(tree) and g.equipped == 1 and g.berries == 19)
	var cut_time = g.minutes
	var height = 0.0
	verify(g.woods.growth(tree,g.minutes)==height)
	for days in [2,7,14,21]:
		g.minutes=cut_time+days*1440
		g.woods.tick(1,g.minutes,g.START,g.van)
		reload_game()
		verify(g.woods.growth(tree,g.minutes)>height and g._can_walk(tree))
		height=g.woods.growth(tree,g.minutes)
	g.minutes = cut_time+28*1440
	g.woods.tick(1, g.minutes, tree, g.van)
	verify(g._can_walk(tree))
	g.woods.tick(1, g.minutes, g.START, tree)
	verify(g._can_walk(tree))
	g.woods.tick(1, g.minutes, g.START, g.van)
	verify(not g._can_walk(tree))
	print("PASS tree collision, four sapling stages, full season and saves")
	var before_stump=g._game_state().duplicate(true)
	for hit in 5:
		g._interact()
	g.woods.tick(1,g.minutes,g.player,g.van)
	g.equipped=g.Kit.Tool.CAN
	var deadline=g.woods.felled[tree]
	g.book.hearts["Owen"]=4
	g._interact()
	verify(g.woods.felled[tree]==deadline)
	g.book.hearts["Owen"]=5
	verify(not g.woods.fresh_stump(g.player,g.minutes+2880).is_finite())
	g._interact()
	verify(g.woods.growth(tree,g.minutes)>0 and g.woods.felled[tree]==deadline-7*1440)
	reload_game()
	g._interact()
	verify(g.woods.felled[tree]==deadline-7*1440)
	g.woods.tick(1,deadline-7*1440,g.START,g.van)
	verify(not g._can_walk(tree))
	g._apply_game_state(before_stump)
	print("PASS Owen's stump watering, unlock, deadline and reload")
	g.player = Vector2(303, 285)
	g.equipped = 2
	g._interact()
	verify(g.cast_time == 0.0)
	verify(g._cast_offset().length()>100 and g._can_sail(g.player+g._cast_offset()))
	g._advance_fishing(0.1,Vector2.LEFT)
	verify(g.cast_time<0)
	g._interact()
	g._advance_fishing(g.bite_at+0.8,Vector2.ZERO)
	g._interact()
	g._interact()
	verify(g.reel_hits==1 and g.fish==0)
	g._advance_fishing(0.4,Vector2.ZERO)
	g._interact()
	verify(g.reel_hits==0 and g.fish==0)
	for i in 3:
		g._advance_fishing(0.4,Vector2.ZERO)
		g._advance_fishing(0.8,Vector2.ZERO)
		g._interact()
		if i<2:
			verify(g.fish==0 and g.reel_hits==i+1)
	verify(g.fish == 1 and g.cast_time<0)
	print("PASS long cast, cancelled cast, missed strike and three green hits")
	g.shop_selection = 4
	g._trade()
	verify(g.coins == 15 and g.fish == 0)
	g.seeds = 19
	verify(g._used() == 20)
	g._interact()
	verify(g.cast_time < 0)
	g.shop_selection = 0
	g._trade()
	verify(g.coins == 15 and g.flour_bags == 0)
	g.player = g.WHEAT_PLOT
	g._interact()
	verify(g.crop == g.Crop.NEEDS_WATER)
	g._interact()
	verify(g.crop == g.Crop.NEEDS_WATER)
	g.equipped = 0
	g._interact()
	g._grow_wheat(11)
	g._interact()
	g._grow_wheat(11)
	verify(g.crop == g.Crop.RIPE)
	g.wood += 1
	g._interact()
	verify(g.crop == g.Crop.RIPE and g.wheat == 0)
	g.wood -= 1
	g._interact()
	verify(g.wheat == 1 and g._used() == 20)
	print("PASS fish, crops, sales and capacity")
	var state = g._game_state()
	for k in ["felled", "equipped", "chapter", "fish", "cast_time", "bite_at"]:
		state.erase(k)
	state["stage"] = g.Stage.EXPLORE
	state["cafe_open"] = true
	state["player"] = g.CAFE_DOOR
	state["docked_berth"] = g.EAST_BERTH
	state["ferry"] = g.EAST_BERTH
	verify(g.saves.write_slot(3, state) == OK)
	g._apply_game_state(g.saves.read_slot(3, g.new_game_state))
	g._interact()
	verify(g.chapter.scene == "storm")
	g._advance_scene(true)
	verify(g.chapter.damaged())
	print("PASS older slot and skip")


func story() -> void:
	g.screen = g.Screen.PLAY
	for i in g.INTRO_LINES.size()+g.memory.LINE_COUNT:
		g._interact()
	verify(not g._can_walk(Vector2(-585,266)) and g._can_walk(Vector2(-510,266)))
	walk(Vector2(-510,284))
	walk(g.COTTAGE_DOOR)
	g._interact()
	verify(g.room == g.Room.OUTSIDE and g.conversation != "")
	g._interact()
	walk(Vector2(-510,284))
	walk(g.FLOUR)
	g._interact()
	walk(Vector2(316, 289))
	g._interact()
	cross(g.EAST_BERTH)
	walk(Vector2(1410, 221))
	walk(Vector2(1410, 266))
	walk(g.CAFE_DOOR)
	g._interact()
	verify(g.room == g.Room.CAFE and not g.cafe_open)
	walk(Vector2(200, 124))
	g._interact()
	verify(g.cafe_open)
	g._interact()
	g._interact()
	verify(g.saves.write_slot(1, g._game_state()) == OK)
	g._apply_game_state(g.saves.read_slot(1, g.new_game_state))
	verify(g.room == g.Room.CAFE and g.cafe_open)
	verify(g.legacy.step==g.legacy.Step.LETTER)
	g.bag_open = true
	g.legacy.open(g)
	verify(g.legacy.step==g.legacy.Step.KEY)
	g.legacy.open(g)
	reload_game()
	walk(g.EXIT)
	g._interact()
	verify(g.chapter.scene == "" and g._objective_berth()==g.WEST_BERTH)
	east_pier()
	cross(g.WEST_BERTH)
	walk(Vector2(150,284))
	walk(Vector2(-510,284))
	walk(g.COTTAGE_DOOR)
	g._interact()
	verify(g.room == g.Room.HOME and g.legacy.step==g.legacy.Step.NOTE)
	reload_game()
	verify(g.Family.present(g))
	for i in 4:
		walk(g.Family.INSIDE[i]+Vector2(0,9))
		verify(g._chat_target()==31+i)
		g._chat(31+i)
		verify(g.speaker==g.Family.NAMES[i].to_upper() and g.conversation!="")
		g._interact()
	walk(g.legacy.DESK)
	g._interact()
	verify(g.legacy.reading and g.legacy.step==g.legacy.Step.HOME)
	g.legacy.reading = false
	g.wood = 1
	walk(Vector2(200,125))
	g._interact()
	verify(g.burn_time>0)
	walk(g.EXIT)
	g._interact()
	walk(Vector2(-510,284))
	walk(Vector2(150,284))
	walk(g._boarding_point())
	g._interact()
	cross(g.EAST_BERTH)
	east_cafe()
	g._interact()
	verify(g.chapter.scene == "storm")
	g._advance_scene()
	g._advance_scene()
	reload_game()
	verify(g.chapter.scene == "storm" and g.chapter.beat == 2)
	finish_scene("storm")
	walk(Vector2(1950, 273))
	walk(Vector2(1950, -58))
	walk(Vector2(2390, -52))
	walk(g.GARAGE)
	g._interact()
	finish_scene("garage")
	verify(g.yeast == 1 and g.flour_bags == 1)
	verify("Bake" in g.chapter.objective(g))
	g.yeast=0
	verify("yeast" in g.chapter.objective(g) and g._chapter_goal(true)==g.SHOP_DOOR)
	g.cupboard.stock["loaves"]=1
	verify("storage" in g.chapter.objective(g) and g._chapter_goal(true)==g.COTTAGE_DOOR)
	g.cupboard.stock["loaves"]=0
	g.yeast=1
	walk(Vector2(1950, -58))
	walk(Vector2(1950, 273))
	east_pier()
	cross(g.WEST_BERTH)
	walk(Vector2(150, 284))
	walk(Vector2(-510,284))
	walk(g.COTTAGE_DOOR)
	g._interact()
	walk(Vector2(450, 120))
	g._interact()
	verify(g.kitchen.batch==1 and g.loaves==0)
	g.minutes=g.kitchen.bread_at
	g._interact()
	verify(g.loaves == 1)
	walk(g.EXIT)
	g._interact()
	walk(Vector2(-510,284))
	walk(Vector2(150, 284))
	walk(g._boarding_point())
	g._interact()
	cross(g.EAST_BERTH)
	east_cafe()
	walk(Vector2(1804, 275))
	walk(g.Chapter.UNA+Vector2(0, 14))
	g._interact()
	finish_scene("una")
	verify(g.loaves == 0)
	walk(Vector2(1804, 275))
	east_pier()
	cross(g.BEACON_BERTH)
	walk(g.BEACON_DOOR)
	g._interact()
	finish_scene("signal")
	walk(g._boarding_point())
	g._interact()
	cross(g.Chapter.BERTH)
	walk(Vector2(829, 1052))
	walk(g.Chapter.ROSIE+Vector2(-12, 2))
	g._interact()
	finish_scene("willow")
	walk(g.Chapter.POSTBOX)
	g._interact()
	finish_scene("post")
	walk(Vector2(829, 1124))
	walk(Vector2(829, 994))
	walk(g.Chapter.BELL)
	g._interact()
	finish_scene("bell")
	walk(Vector2(829, 994))
	walk(g._boarding_point())
	g._interact()
	cross(g.EAST_BERTH)
	east_cafe()
	g._interact()
	walk(Vector2(200, 124))
	g._interact()
	finish_scene("return")
	reload_game()
	verify(g.chapter.step == g.Chapter.Step.REOPENED and g.coins == 30)
	print("PASS journey")


func loaf_recovery() -> void:
	g._apply_game_state(g.new_game_state)
	g.screen=g.Screen.PLAY
	g.stage=g.Stage.EXPLORE
	g.cafe_open=true
	g.legacy.step=g.legacy.Step.HOME
	g.chapter.step=g.Chapter.Step.OVEN
	g.coins=0
	g.player=g._chapter_goal(true)
	verify(g.WEST_PIER.has_point(g.player) and "West Pier" in g.chapter.objective(g))
	g.equipped=g.Kit.Tool.ROD
	g._interact()
	verify(g.cast_time>=0)
	g.cast_time=-1
	g.fish=1
	verify(g._bread_source()==g.SHOP_DOOR and "trout" in g._loaf_task())
	g.shop_selection=4
	g._trade()
	verify(g.coins>=g.FLOUR_PRICE+g.YEAST_PRICE)
	g.coins=0
	g.wheat=1
	g.player=g._bread_source()
	verify(g.player==g.QUERN)
	g._interact()
	verify(g.flour_bags==1 and "West Pier" in g._loaf_task())
	g.cupboard.stock["yeast"]=1
	verify(g._bread_source()==g.COTTAGE_DOOR)
	print("PASS broke baker, West Pier fishing, sale, milling and stored yeast")


func shopping_round() -> void:
	g.chapter.step=g.Chapter.Step.REOPENED
	g.shop_selection=-1
	g.coins=11
	g._trade()
	verify(g.coins==11 and g._used()==0 and "1 more" in g.notice)
	g.coins=1
	g.cupboard.stock["flour_bags"]=1
	g.deferred_loaves=2
	verify(g.orders.shopping(g,2)==Vector2i(0,1))
	g._trade()
	verify(g.coins==0 and g.yeast==1 and g.flour_bags==0 and g.deferred_loaves==0)
	verify(g.orders.shopping(g)==Vector2i(2,2))
	g.cupboard.stock.erase("flour_bags")
	g.yeast=0
	g.coins=12
	g.wood=15
	g._trade()
	verify(g.coins==12 and g._used()==15 and "Free 1" in g.notice)
	g.cupboard.stock["flour_bags"]=1
	g._trade()
	verify(g.coins==3 and g._used()==20 and g.flour_bags==2 and g.yeast==3)
	g._trade()
	verify(g.coins==3 and g._used()==20)
	g.flour_bags=0
	g.yeast=0
	g.cupboard.stock["yeast"]=1
	g.kitchen.batch=1
	verify(g.orders.shopping(g)==Vector2i.ONE)
	g.orders.deliver(0,g._day())
	verify(g.orders.shopping(g)==Vector2i.ZERO)
	g.kitchen.batch=0
	g.cupboard.stock["loaves"]=1
	verify(g.orders.shopping(g)==Vector2i.ZERO)
	print("PASS daily shopping, cupboard, oven, space and affordability")


func doorpost() -> void:
	g._apply_game_state(g.new_game_state)
	g.screen=g.Screen.PLAY
	g.stage=g.Stage.EXPLORE
	g.cafe_open=true
	g.legacy.step=g.legacy.Step.HOME
	g._enter(g.Room.HOME)
	verify(not g.Family.measure_ready(g))
	g.works.restore({"house":1})
	g.minutes=108*1440+480
	verify(not g.Family.measure_ready(g))
	for visit in 4:
		var season := (3+visit)%4
		g.minutes=(85+28*visit)*1440+480
		verify(g._season()==season and g.Family.measure_ready(g))
		g.Family.chat(g,0)
		finish_scene("doorpost" if season==3 else "another_mark")
		verify(not g.Family.measure_ready(g) and (g.works.seasons & (1<<season))!=0)
	verify(g.works.seasons==15)
	g.minutes+=28*1440
	verify(not g.Family.measure_ready(g))
	print("PASS family height marks across the year boundary and all four seasons")
	verify(not g.Family.paper_ready(g))
	g.works.restore({"house":2,"seasons":15})
	verify(g.Family.paper_ready(g))
	g.Family.chat(g,2)
	g._advance_scene(true)
	verify(g.chapter.scene=="two_lights" and g.chapter.beat==1 and g.works.light==0)
	g.works.paper=2
	reload_game()
	verify(g.chapter.beat==1 and g.works.paper==2 and g.works.light==0)
	g.works.paper=1
	g._advance_scene()
	g._advance_scene(true)
	reload_game()
	verify(g.works.light==1 and not g.Family.paper_ready(g))
	print("PASS Sophie keeps both lights after skipping dialogue and reloading")
	g.chapter.step=g.Chapter.Step.REOPENED
	g.room=g.Room.OUTSIDE
	g.player=g.BEACON_DOOR
	g.beacon_lit=false
	verify(not g.coast_trip.window.ready(g))
	g.beacon_lit=true
	g.tracked=g.coast_trip.window.TITLE
	verify(g._objective_berth()==g.BEACON_BERTH and g._chapter_goal(true)==g.BEACON_DOOR)
	g._interact()
	g._interact()
	verify(g.chapter.scene=="three_home" and g.chapter.beat==1)
	g.coast_trip.window.place=0
	g.coast_trip.window.flashes=2
	reload_game()
	g._interact()
	verify(g.chapter.beat==1 and g.coast_trip.window.flashes==2 and g.coast_trip.window.pan==0)
	g.coast_trip.window.flashes=3
	finish_scene("three_home")
	verify(g.coast_trip.window.answered and g.tracked=="")
	print("PASS lighthouse requires paper lights, keeps two flashes and unlocks home compass")


func family_stamp() -> void:
	g._apply_game_state(g.new_game_state)
	g.screen=g.Screen.PLAY
	g.stage=g.Stage.EXPLORE
	g.cafe_open=true
	g.legacy.step=g.legacy.Step.HOME
	g._enter(g.Room.HOME)
	g.bakery.restore({"level":2})
	var price: int=g._sale_price()
	g.Family.chat(g,1)
	verify(g.chapter.scene=="bread_stamp")
	g._advance_scene(true)
	g._advance_scene(true)
	verify(g.chapter.beat==1 and g.bakery.stamp==0)
	g._interact()
	g._advance_scene(true)
	reload_game()
	verify(g.bakery.stamp==1 and g._sale_price()==price+2)
	g.shop_selection=3
	g.loaves=2
	g.trade_count=3
	var cash_before: int=g.coins
	g._trade()
	verify(g.loaves==2 and g.coins==cash_before and g.trade_count==3)
	g.loaves=3
	g._trade()
	verify(g.loaves==0 and g.coins==cash_before+3*price+2 and g.trade_count==1)
	g.shop_selection=0
	g.trade_count=3
	var flour_before: int=g.flour_bags
	g.coins=2*g.FLOUR_PRICE
	g._trade()
	verify(g.flour_bags==flour_before and g.coins==2*g.FLOUR_PRICE)
	g.coins=cash_before
	g.trade_count=1
	g.shop_selection=3
	g.bakery.stamp_day=-1
	g.loaves=0
	g._trade()
	verify(g._sale_price()==price+2)
	g.loaves=1
	g._trade()
	reload_game()
	verify(g.loaves==0 and g._sale_price()==price)
	g.Family.chat(g,2)
	verify("waves" in g.conversation)
	g._interact()
	g._chat(8)
	verify("timetable" in g.conversation)
	g._interact()
	g.minutes+=1440
	verify(g._sale_price()==price+2)
	g.Family.chat(g,1)
	verify(not g.chapter.playing())
	print("PASS family bread bags, deliberate choice, window bonus, neighbours and reload")


func blue_tin() -> void:
	g._apply_game_state(g.new_game_state)
	g.screen=g.Screen.PLAY
	g.stage=g.Stage.EXPLORE
	g.cafe_open=true
	g.chapter.step=g.Chapter.Step.REOPENED
	g.legacy.step=g.legacy.Step.HOME
	g.orders.restore({"picnic":true})
	g.post.step=g.Post.Step.REGULAR
	g.lost.step=g.Lost.Step.HOME
	g.petition.renewed=true
	g.minutes=1440+500
	g.ferry=g.EAST_BERTH
	g.docked_berth=g.EAST_BERTH
	g.player=g.Chapter.UNA
	g.loaves=2
	var old_balance=g.coins
	verify(g.orders.tin==0 and g.orders.price(1)==9)
	g._interact()
	g._interact()
	reload_game()
	verify(g.orders.tin==1 and g._chapter_goal(true)==g.orders.PIER)
	verify(g.book.quests(g).any(func(q):return q[0]==g.orders.TIN and not q[2]))
	g.player=g.orders.PIER
	g._interact()
	g._interact()
	reload_game()
	verify(g.orders.tin==2 and g._chapter_goal(true)==g.GARAGE)
	g.player=g.GARAGE
	g._interact()
	g._advance_scene()
	reload_game()
	finish_scene("blue_tin")
	verify(g.orders.tin==3 and g.tracked=="" and g.orders.price(1)==12)
	verify(g._order_action().contains("12 coins"))
	g._interact()
	g._interact()
	verify(g.coins==old_balance+21 and g.loaves==0 and g.orders.earnings==21)
	verify(g._order_action()=="")
	var day=g._day()
	g.minutes=day*1440+750
	verify(not g.orders.lunch(g,5))
	g.minutes+=1440
	reload_game()
	verify(g._neighbour_pose(5)[0]==Vector2(2350,-58) and g._neighbour_pose(3)[0]==Vector2(2390,-58))
	g.player=Vector2(2350,-43)
	verify(g._chat_target()==5 and g._order_target()==0)
	g._chat(5)
	verify("spanner" in g.conversation)
	g._interact()
	for minute in range(720,960):
		g.minutes=(day+1)*1440+minute
		verify(g._can_walk(g._neighbour_pose(5)[0]))
	print("PASS Una and Bríd, saved blue tin, lunch walk and garage order price")


func round_trip() -> void:
	g.screen = g.Screen.PLAY
	g.stage = g.Stage.EXPLORE
	g.cafe_open = true
	g.chapter.step = g.Chapter.Step.REOPENED
	g.legacy.step=g.legacy.Step.HOME
	g.tracked="Tea on Willow Bank"
	g.loaves = 4
	verify(g.book.story_title(g)=="Tea on Willow Bank")
	g.berries = 0
	verify(g.book.benefit(g,"Bread round").begins_with("29 coins"))
	verify(g.book.current(g)=="Tea on Willow Bank" and g._chapter_goal(true)==g.Chapter.UNA)
	for customer in [g.Chapter.UNA, g.GARAGE, g.Chapter.ROSIE]:
		g.player = customer
		g._interact()
		print(g.conversation)
		g._interact()
	verify(g.orders.sold == 3 and g.coins == 37 and g.orders.invitation)
	g._chat(33)
	verify(g.conversation==g.Family.TEA[2])
	g._interact()
	g._interact()
	verify("barrow" in g.conversation)
	g._interact()
	verify(g.book.benefit(g,"Bread round").begins_with("All paid"))
	g.cupboard.stock["berries"]=2
	g.berries=1
	verify(g._tea_goal()==g.COTTAGE_DOOR and "cupboard" in g._tea_task())
	g.cupboard.stock["berries"]=0
	g.berries=0
	g.loaves=0
	g.cupboard.stock["loaves"]=1
	verify(g._tea_goal()==g.COTTAGE_DOOR and "cupboard" in g._tea_task())
	g.cupboard.stock["loaves"]=0
	g.loaves=1
	g.equipped=g.Kit.Tool.BARROW
	for i in 3:
		verify(g._objective_berth()==g.WEST_BERTH)
		g.player=g._chapter_goal(true)
		verify(g._can_walk(g.player) and g._ripe_bush()>=0)
		g._interact()
		verify(g.berries==i+1)
	reload_game()
	verify(g._objective_berth()==g.Chapter.BERTH and g._chapter_goal(true)==g.Chapter.ROSIE)
	g.player=g.Chapter.ROSIE
	var start=g.minutes
	g.minutes+=1440
	g.tracked="Bread round"
	verify(g._order_action().begins_with("Deliver to Rosie"))
	g.tracked="Tea on Willow Bank"
	verify(g._order_action().begins_with("Share"))
	g.minutes=start
	g._interact()
	verify(g.chapter.scene == "tea" and g.loaves == 0 and g.berries == 0)
	verify(g.saves.write_slot(0, g._game_state()) == OK)
	g._apply_game_state(g.saves.read_slot(0, g.new_game_state))
	verify(g.orders.fresh_berries and "brambles" in g.orders.picnic_line(0,g.chapter.current()[1]))
	g._advance_scene(true)
	verify(g.orders.picnic and g.orders.remaining(0) == 1 and g.tracked=="")
	g._chat(33)
	verify(g.conversation==g.Family.GIANT[2])
	g._interact()
	g.loaves = 2
	g.player = g.Chapter.BELL
	g._interact()
	g._interact()
	verify(g.orders.remaining(0) == 0 and g.coins == 49)
	g._interact()
	verify(g.coins == 49 and g.loaves == 1)
	g.player = g.SHOP_DOOR
	g.met_niall = true
	g._interact()
	g.shop_selection = 8
	g._interact()
	g._interact()
	verify(g.bike_owned and g.coins == 25)
	g.shop_selection = 10
	g._interact()
	g._toggle_bike()
	verify(g.riding)
	g._walk(Vector2.DOWN, 0.1)
	verify(g.player.y > 228)
	g._interact()
	verify(not g.riding)
	g._enter(g.Room.HOME)
	g.inside = Vector2(70, 170)
	g._interact()
	verify(g.sleep_prompt)
	g._sleep()
	verify(g._day() == 1 and g.orders.remaining(g._day()) == 4)
	print("PASS round, picnic, save, bike and sleep")
	g.room=g.Room.OUTSIDE
	g.stage=g.Stage.EXPLORE
	g.tracked=g.orders.BELLS
	g.loaves=3
	g.player=g.Chapter.UNA
	g.orders.tin=3
	g._toggle_bike()
	verify(g.riding and g.orders.cycle_entry(g) in g.book.quests(g))
	verify(g._objective_berth()==g.EAST_BERTH and g._chapter_goal(true)==g.Chapter.UNA)
	g._interact()
	g._interact()
	verify(g.orders.stops==1 and g._chapter_goal(true)==g.GARAGE and g.loaves==2)
	reload_game()
	verify(g.riding and g.orders.stops==1 and g._local_action()=="Dismount bike")
	g.minutes+=1440
	g.player=g.GARAGE
	g._interact()
	g._interact()
	verify(g.orders.stops==3 and g.loaves==1 and not g.orders.paint)
	g._interact()
	verify(not g.riding and g._chapter_action()==g.orders.FIT)
	g._interact()
	g._advance_scene(true)
	verify(g.chapter.scene=="two_rings" and g.chapter.beat==1)
	g._advance_scene()
	g._advance_scene(true)
	reload_game()
	verify(g.orders.paint==1 and not g.orders.ride_tip(2) and g.tracked=="")
	var purse: int=g.coins
	var earned: int=g.orders.earnings
	g.player=g.Chapter.UNA
	g._toggle_bike()
	g._interact()
	verify(g.loaves==0 and g.coins==purse+11 and g.orders.earnings==earned+11)
	g._interact()
	g._interact()
	verify(not g.riding and g.coins==purse+11)
	print("PASS multi-day bike deliveries, crossed islands, repaint choice, tips and no repeat payments")
	g.van_owned=true
	g.van=g.SHOWROOM
	g.player=g.van
	g._interact()
	verify(g.driving and g._can_walk(g.player))
	g.mileage=g._service_limit()-1
	g._walk(Vector2.DOWN,0.03)
	verify(g.mileage>=g._service_limit() and "Engine trouble" in g.notice)
	reload_game()
	verify(g.driving and g.van_facing==Vector2.DOWN and g.van==g.player)
	var before_repair: Vector2=g.player
	g._walk(Vector2.DOWN,0.1)
	verify(g.player.distance_to(before_repair)<5)
	g._interact()
	verify(not g.driving and not g._at_van())
	g.player=g.GARAGE
	g.coins=0
	g._interact()
	verify(g.mileage>=g._service_limit())
	g.book.hearts["Bríd"]=5
	g.coins=1
	g._interact()
	verify(g.mileage==0 and g.coins==0)
	g._interact()
	g.player=g.van
	g._interact()
	verify(g.driving)
	print("PASS van start, breakdown, reload, safe parking, repair cost and restart")
	for run in 2:
		for i in 4:
			g.player=g.linen.STOPS[i]
			g.van=g.player
			verify(g._chapter_action()==g.linen.ACTIONS[i])
			g._interact()
			if i<3:
				g._interact()
				reload_game()
				verify(g.linen.stop==i+1 and g.tracked==g.linen.TITLE)
		if run==0:
			g._advance_scene(true)
			verify(g.chapter.beat==1 and g.coins==0)
			finish_scene("stowaway")
		else:
			verify(not g.chapter.playing())
			g._interact()
		reload_game()
		verify(g.linen.rounds==run+1 and g.coins==18*(run+1))
		g.minutes+=2880
		verify(g.linen.prompt(g)=="")
		g.minutes+=1440
		verify(g.linen.due(g))
	print("PASS linen checkpoints, name choice, three-day cooldown and repeat payment")
	g.driving=false
	g.player=g.linen.CAT
	g._interact()
	g._interact()
	reload_game()
	verify(g.linen.scrap and not g.linen.duet)
	g._enter(g.Room.PUB)
	g.inside=g.Town.indoor(1,g.minutes)[0]
	g._interact()
	verify(g.chapter.scene=="missing_bar")
	g._advance_scene(true)
	verify(not g.linen.duet and not g.chapter.playing())
	g._interact()
	g._interact()
	g._interact()
	verify(g.chapter.beat==1)
	g.linen.note=g.linen.BAR.size()
	finish_scene("missing_bar")
	verify(g.linen.duet)
	g.room=g.Room.OUTSIDE
	g.player=g._boarding_point()
	g._interact()
	verify(g.stage==g.Stage.SAILING and g.linen.chime_time==0.0)
	for i in 120:
		if g.linen.chime_time>=0:
			g.linen.tick(g,1.0/60)
	verify(g.linen.chime_time<0)
	reload_game()
	g.linen.sail(g)
	verify(g.linen.chime_time<0)
	g.minutes+=1440
	g.linen.sail(g)
	verify(g.linen.chime_time==0.0)
	print("PASS Niamh duet, skip, next morning and saved daily chimes")


func walk(point: Vector2) -> void:
	for i in 1200:
		var pos = g.player if g.room == g.Room.OUTSIDE else g.inside
		if pos.distance_to(point) < 2:
			return
		g._walk(pos.direction_to(point), 1.0 / 60)
	print("Stuck walking to ", point, " from ", g.player, g.inside)
	quit(1)


func channel_cross(to: Vector2) -> void:
	for i in 4:
		var marker: Vector2=g.lost.course(g,to)
		verify(g._can_sail(marker))
		if marker==to:
			cross(to)
			return
		via(marker)
	verify(false)


func via(to: Vector2) -> void:
	for i in 1300:
		if g.ferry.distance_to(to) < 24:
			break
		g._sail(g.ferry.direction_to(to), 1.0 / 60)
	Input.action_press("brake")
	for i in 40:
		g._sail(Vector2.ZERO, 1.0 / 60)
	Input.action_release("brake")
	verify(g.ferry.distance_to(to) < 40)


func cross(to: Vector2) -> void:
	via(to)
	print("Landing ", g.ferry, " destination ", to)
	verify(g._dock_ready())
	g._interact()
	verify(g.stage != g.Stage.SAILING)


func east_cafe() -> void:
	walk(Vector2(1410, 221))
	walk(Vector2(1410, 266))
	walk(g.CAFE_DOOR)


func east_pier() -> void:
	walk(Vector2(1410, 266))
	walk(Vector2(1410, 221))
	walk(g._boarding_point())
	g._interact()
	verify(g.stage == g.Stage.SAILING)


func finish_scene(key) -> void:
	print("Scene ", g.chapter.scene, " expected ", key)
	verify(g.chapter.scene == key)
	while g.chapter.playing():
		g._interact()
	reload_game()


func reload_game() -> void:
	verify(g.saves.write_slot(1, g._game_state()) == OK)
	g._apply_game_state(g.saves.read_slot(1, g.new_game_state))


func verify(ok: bool) -> void:
	if not ok:
		failures += 1
		push_error("Playtest failed")
		print_stack()
