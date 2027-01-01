extends Node
## Contact sheets of a character's clips. -- --clips=light1:0,0.1,0.2;dodge:0,0.3 [--who=res://...tscn] [--yaw=50] [--out=name] [--dist=3.4]
## Each row is a clip, each column a moment in seconds.

const CELL := Vector2i(330, 430)


func _ready() -> void:
	var args := {"clips": "idle:0;walk:0,0.3;run:0,0.17;shift:0.5", "yaw": "50", "out": "poses", "dist": "3.4", "who": "", "high": "0.95"}
	for arg in OS.get_cmdline_user_args():
		var kv := arg.trim_prefix("--").split("=", true, 1)
		if kv.size() == 2: args[kv[0]] = kv[1]
	DirAccess.make_dir_recursive_absolute("res://_captures/poses")
	GameManager.start_place = &"square"
	var main: Node = load("res://scenes/main/main.tscn").instantiate()
	add_child(main)
	await get_tree().create_timer(0.6).timeout
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var player: Player = main.get_node("Player")
	var cam: CameraRig = main.get_node("CameraRig")
	main.get_node("HUD").visible = false
	player.process_mode = Node.PROCESS_MODE_DISABLED
	cam.set_process(false)
	TimelineManager.era = TimelineManager.Era.PAST
	TimelineManager.target = TimelineManager.era
	TimelineManager._apply_settled()
	player.global_position = Vector3(1.5, 0, 21)
	player.rotation.y = 0
	var who: Node3D = player.model
	if not args.who.is_empty():
		who = load(args.who).instantiate()
		who.process_mode = Node.PROCESS_MODE_DISABLED
		player.visible = false
		main.add_child(who)
		who.global_position = player.global_position
	else:
		for n in [["Escapement", true], ["Folded", false]]:
			var w := who.find_child(n[0], true, false) as Node3D
			if w: w.visible = n[1]
	var anim: AnimationPlayer = who.find_child("AnimationPlayer", true, false)
	anim.process_mode = Node.PROCESS_MODE_ALWAYS
	anim.playback_default_blend_time = 0.0
	var a := deg_to_rad(float(args.yaw))
	var at := player.global_position + Vector3.UP * float(args.high)
	cam.camera.fov = 40
	cam.camera.global_position = at + Vector3(sin(a), 0.18, -cos(a)) * float(args.dist)
	cam.camera.look_at(at)
	var rows: PackedStringArray = args.clips.split(";", false)
	var wide := 0
	for r in rows: wide = maxi(wide, r.get_slice(":", 1).split(",").size())
	var sheet := Image.create(CELL.x * wide, CELL.y * rows.size(), false, Image.FORMAT_RGB8)
	for y in rows.size():
		var clip := rows[y].get_slice(":", 0)
		var times := rows[y].get_slice(":", 1).split(",")
		for x in times.size():
			anim.play(clip)
			anim.seek(float(times[x]), true)
			anim.pause()
			for i in 3: await get_tree().process_frame
			await RenderingServer.frame_post_draw
			var img := get_viewport().get_texture().get_image()
			img.convert(Image.FORMAT_RGB8)
			var h := img.get_height()
			var w := h * CELL.x / CELL.y
			img = img.get_region(Rect2i((img.get_width() - w) / 2, 0, w, h))
			img.resize(CELL.x, CELL.y, Image.INTERPOLATE_LANCZOS)
			sheet.blit_rect(img, Rect2i(Vector2i.ZERO, CELL), Vector2i(x * CELL.x, y * CELL.y))
	sheet.save_jpg("res://_captures/poses/%s.jpg" % args.out, 0.88)
	get_tree().quit()
