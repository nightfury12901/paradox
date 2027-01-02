extends Node
## -- --place=foundry : the bot fights every ordinary enemy standing in that region, group by group.
## -- --ending=loop : plays one ending to its last page.
func _ready() -> void:
	var a := {}
	for s in OS.get_cmdline_user_args(): a[s.trim_prefix("--").get_slice("=", 0)] = s.get_slice("=", 1)
	seed(3)
	TimelineManager.set_fact(&"escapement_taken")
	GameManager.start_place = StringName(a.get("place", "core"))
	var main: World = load("res://scenes/main/main.tscn").instantiate()
	add_child(main)
	var player: Player = main.get_node("Player")
	await get_tree().create_timer(6.0).timeout
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if a.has("ending"):
		Endings.begin(StringName(a.ending))
		var t := 0.0
		while (main.hud.get_node("Title").modulate.a < 0.9 or t < 8.0) and t < 75.0:
			t += get_process_delta_time()
			await get_tree().process_frame
		print("ENDING %s: %s after %.0f s, title '%s'" % [a.ending, "ok" if t < 75.0 else "FAIL", t, main.hud.get_node("Title/Name").text])
		get_tree().quit()
		return
	var clock := 0.0
	var fought := 0
	var deaths := 0
	while clock < 100.0:
		var left := CombatManager.standing().filter(func(e: Enemy) -> bool: return not e is Boss)
		if left.is_empty(): break
		var e: Enemy = left[0]
		for i in 8:		# somewhere beside it with a floor and nothing in the way
			var spot := e.global_position + Vector3(0, 0.1, 3.4).rotated(Vector3.UP, TAU * i / 8.0)
			var space := player.get_world_3d().direct_space_state
			if space.intersect_ray(PhysicsRayQueryParameters3D.create(spot + Vector3.UP, spot + Vector3.DOWN * 0.5, 1)) and not space.intersect_ray(PhysicsRayQueryParameters3D.create(e.global_position + Vector3.UP, spot + Vector3.UP, 1)):
				player.global_position = spot
				break
		player.velocity = Vector3.ZERO
		e.alert(player.global_position)
		fought += 1
		var t := 0.0
		var rest := 0.0
		while is_instance_valid(e) and e.state != Enemy.State.DEAD and t < 35.0:
			await get_tree().physics_frame
			t += 1.0 / 60.0
			rest -= 1.0 / 60.0
			if player.rewinding:
				deaths += 1
				print("fell to ", e.definition.title, " at ", player.global_position)
				while player.rewinding: await get_tree().physics_frame
				break
			if rest <= 0.0 and player.spells.open_enemy(): player.spells.ask(&"finish"); rest = 0.5
			elif rest <= 0.0 and not player.spells.acting():
				player.spells.ask(&"dodge" if randf() < 0.2 else &"strike"); rest = randf_range(0.3, 0.55)
		clock += t
	print("MOBS %s: fought %d in %.0f s, %d left, he fell %d times" % [a.get("place"), fought, clock, CombatManager.standing().filter(func(e: Enemy) -> bool: return not e is Boss).size(), deaths])
	get_tree().quit()
