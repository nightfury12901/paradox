extends Node
## Takes pictures of the real game. -- --shots=name:x,y,z,yaw,pitch[,era];...  --out=folder --place=tower --facts=a,b

func _ready() -> void:
	var out := "_captures"
	var shots := ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shots="): shots = arg.trim_prefix("--shots=")
		if arg.begins_with("--out="): out = arg.trim_prefix("--out=")
	DirAccess.make_dir_recursive_absolute("res://" + out)
	GameManager.start_place = &"square"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--place="): GameManager.start_place = StringName(arg.trim_prefix("--place="))
		if arg.begins_with("--facts="):
			for f in arg.trim_prefix("--facts=").split(","): TimelineManager.set_fact(StringName(f))
	var main: Node = load("res://scenes/main/main.tscn").instantiate()
	add_child(main)
	await get_tree().create_timer(0.5).timeout
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var hud := main.get_node("HUD")
	hud.visible = false
	var player: Player = main.get_node("Player")
	var cam: CameraRig = main.get_node("CameraRig")
	cam.held = true
	for spec in shots.split(";", false):
		var v := spec.get_slice(":", 1).split(",")
		var era := 1 if v.size() < 6 else int(v[5])
		TimelineManager.era = era as TimelineManager.Era
		TimelineManager.target = TimelineManager.era
		TimelineManager._apply_settled()
		player.global_position = Vector3(float(v[0]), float(v[1]), float(v[2]))
		player.rotation.y = float(v[3]) if v.size() < 7 else float(v[6])
		cam._smooth = player.global_position
		cam.yaw = float(v[3])
		cam.pitch = float(v[4])
		cam.distance = float(v[7]) if v.size() > 7 else 4.3
		cam._reach = cam.distance
		for i in 25: await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("res://%s/%s.png" % [out, spec.get_slice(":", 0)])
	get_tree().quit()
