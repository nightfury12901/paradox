extends Node
## Pictures of Elias's animations from the side, and of the pause page. Output: _captures/poses

func _ready() -> void:
	DirAccess.make_dir_recursive_absolute("res://_captures/poses")
	var main: Node = load("res://scenes/main/main.tscn").instantiate()
	add_child(main)
	await get_tree().create_timer(5.0).timeout
	var player: Player = main.get_node("Player")
	var cam: CameraRig = main.get_node("CameraRig")
	var hud: CanvasLayer = main.get_node("HUD")
	hud.visible = false
	player.set_physics_process(false)
	player.rotation.y = PI / 2
	cam.held = true
	cam.height = 0.9
	cam.pitch = 0.0
	cam.distance = 2.6
	var anim: AnimationPlayer = player.model.find_child("AnimationPlayer", true, false)
	anim.playback_default_blend_time = 0.0
	for spec: Array in [["walk", 0.0], ["walk", 0.25], ["run", 0.0], ["run", 0.25], ["shift", 0.35], ["interact", 0.45], ["pull", 0.3], ["pull", 0.66]]:
		anim.play(spec[0])
		anim.seek(anim.get_animation(spec[0]).length * spec[1], true)
		anim.pause()
		for i in 12: await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("res://_captures/poses/%s_%d.png" % [spec[0], spec[1] * 100])
	hud.visible = true
	hud.toggle_pause()
	for i in 12: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://_captures/poses/z_pause.png")
	get_tree().quit()
