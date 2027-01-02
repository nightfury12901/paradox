extends Node
## Frames a second in every place, standing and turning once round. Run it alone.
func _ready() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	TimelineManager.set_fact(&"escapement_taken")
	GameManager.start_place = &"square"
	var main: World = load("res://scenes/main/main.tscn").instantiate()
	add_child(main)
	await get_tree().create_timer(3.0).timeout
	for id: StringName in [&"square", &"foundry", &"forgotten", &"drowned", &"morrow", &"core"]:
		main.open(id, &"start")
		TimelineManager.settle_in(1)
		await get_tree().create_timer(1.5).timeout
		var worst := 0.0
		var n := 0
		var t := 0.0
		while t < 5.0:
			main.camera.yaw += get_process_delta_time() * 1.3
			await get_tree().process_frame
			var d := get_process_delta_time()
			worst = maxf(worst, d)
			t += d
			n += 1
		print("SPEED %s: %d a second, slowest frame %d ms, %d draws" % [id, n / t, worst * 1000.0, Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)])
	get_tree().quit()
