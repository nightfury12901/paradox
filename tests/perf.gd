extends Node
## Frame rate with the limiter off, at the heaviest views. Run alone.

func _ready() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	GameManager.start_place = &"square"
	var main: Node = load("res://scenes/main/main.tscn").instantiate()
	add_child(main)
	var cam: CameraRig = main.get_node("CameraRig")
	var player: Player = main.get_node("Player")
	await get_tree().create_timer(5.0).timeout
	print("GPU ", RenderingServer.get_video_adapter_name(), "  ", get_viewport().get_visible_rect().size, " window ", DisplayServer.window_get_size())
	for v: Array in [["start, present", 21.0, 0.05, 1], ["start, past", 21.0, 0.05, 0], ["whole square from the bridge", 1.0, PI, 1], ["during a shift", 21.0, 0.05, 1]]:
		tm_set(v[3])
		player.global_position = Vector3(1, 0.05, v[1])
		cam.yaw = v[2]
		await get_tree().create_timer(0.6).timeout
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
