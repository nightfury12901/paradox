extends Node
## Frame rate with the limiter off, at the heaviest views. Run alone. -- --place=tower for the rooms, --fight for the ambush with everyone in it

func _ready() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	GameManager.start_place = &"square"
	var views: Array = [["start, present", Vector3(1, 0.05, 21), 0.05, 1], ["start, past", Vector3(1, 0.05, 21), 0.05, 0], ["whole square from the bridge", Vector3(1, 0.05, 1), PI, 1], ["during a shift", Vector3(1, 0.05, 21), 0.05, 1]]
	if "--place=tower" in OS.get_cmdline_user_args():
		GameManager.start_place = &"tower"
	if "--place=workshop" in OS.get_cmdline_user_args():
		GameManager.start_place = &"workshop"
		views = [["tower door, present", Vector3(0, 0.05, 9), 0.0, 1], ["tower door, past", Vector3(0, 0.05, 9), 0.0, 0], ["second floor, present", Vector3(-7, 9.05, -5), -1.6, 1], ["during a shift", Vector3(0, 0.05, 9), 0.0, 1]]
	if "--fight" in OS.get_cmdline_user_args():
		views = [["the square, empty", Vector3(1.5, 0.05, 7), PI, 1], ["the ambush, all of them", Vector3(1.5, 0.05, 7), PI, 1]]
	var main: Node = load("res://scenes/main/main.tscn").instantiate()
	add_child(main)
	var cam: CameraRig = main.get_node("CameraRig")
	var player: Player = main.get_node("Player")
	await get_tree().create_timer(5.0).timeout
	print("GPU ", RenderingServer.get_video_adapter_name(), "  ", get_viewport().get_visible_rect().size, " window ", DisplayServer.window_get_size())
	for v: Array in views:
		tm_set(v[3])
		player.global_position = v[1]
		cam.yaw = v[2]
		await get_tree().create_timer(0.6).timeout
		if v[0] == "the ambush, all of them":
			player.spells.mercy = 99.0
			TimelineManager.set_fact(&"clock_restored")
			await get_tree().create_timer(0.3).timeout
			var a: Ambush = main.place.get_node("Ambush/Director")
			a._begin()
			await get_tree().create_timer(3.5).timeout
			a._open_drains()
			a._open_drains()
			await get_tree().create_timer(3.0).timeout
		if v[0] == "during a shift": TimelineManager.shift_to(TimelineManager.Era.PAST, player.global_position)
		var worst := 0.0
		var n := 0
		var t0 := Time.get_ticks_usec()
		var last := t0
		while Time.get_ticks_usec() - t0 < 2200000:
			await get_tree().process_frame
			var now := Time.get_ticks_usec()
			worst = maxf(worst, now - last)
			last = now
			n += 1
		print("%-30s %4d fps, slowest frame %.1f ms, %d draw calls, %dk triangles" % [v[0], n / 2.2, worst / 1000.0, Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME) / 1000])
	get_tree().quit()


func tm_set(era: int) -> void:
	TimelineManager.era = era as TimelineManager.Era
	TimelineManager.target = TimelineManager.era
	TimelineManager._apply_settled()
