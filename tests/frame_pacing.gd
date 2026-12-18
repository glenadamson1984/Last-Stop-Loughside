extends SceneTree

# Use a rendered window with --disable-vsync and no --fixed-fps.
# Run alone for comparable timings. Keep cold shader compilation out of the sample.
func _initialize() -> void:
	call_deferred("run")


func run() -> void:
	if DisplayServer.get_name()=="headless":
		push_error("Frame pacing requires a rendered window")
		quit(1)
		return
	var g=load("res://ferry_run.tscn").instantiate()
	g.saves.directory="user://playtest/frames_"+str(Time.get_ticks_usec())
	root.add_child(g)
	# Off-screen benchmark windows may lose focus when the desktop opens them.
	root.focus_exited.disconnect(g._focus_lost)
	g.screen=g.Screen.PLAY
	g.stage=g.Stage.EXPLORE
	g.legacy.step=g.legacy.Step.HOME
	g.cafe_open=true
	print("Rendered window ",root.size," on ",RenderingServer.get_video_adapter_name())
	for route in [["Cottage",Vector2(-510,284),0],["Eastshore",Vector2(1980,821),0],["Christmas",Vector2(1980,821),108],["After logging",Vector2(1980,821),120]]:
		g.minutes=route[2]*1440+600
		if route[0]=="After logging":
			g.minutes+=180
			g.festival.cinema=3
			g.bakery.level=5
			for tree in g.Woodland.HOME+g.Woodland.WILLOWS:
				g.woods.felled[tree]=g.minutes+g.Woodland.REGROW_MINUTES
		var start_time: float=g.minutes
		g.ferry=g.WEST_BERTH if route[1].x<0 else g.EAST_BERTH
		g.docked_berth=g.ferry
		g.player=route[1]
		g._update_camera(0,true)
		var samples: Array[float]=[]
		var previous := 0
		var slow := 0
		for i in range(-60,360):
			g.player=route[1]+Vector2(maxi(i,0),0)
			g._update_camera(0,true)
			g._redraw()
			await RenderingServer.frame_post_draw
			var now := Time.get_ticks_usec()
			if i>=0:
				var ms := (now-previous)/1000.0
				samples.append(ms)
				if ms>1000.0/60:
					slow+=1
			previous=now
		if g.minutes<=start_time or g.interruption!="":
			push_error("Simulation paused during "+str(route[0]))
			quit(1)
			return
		samples.sort()
		print("%s median %.2f ms, p95 %.2f ms, p99 %.2f ms, over 16.67 ms %d/360"%[route[0],samples[179],samples[341],samples[356],slow])
	g.sound.stop_all()
	g.queue_free()
	await process_frame
	quit()
