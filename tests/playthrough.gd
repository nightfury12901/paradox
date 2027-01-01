extends Node
## Plays the slice start to finish through the real controls, checking each step.
## -- --part=1 (gear and winch), 2 (crossing the bridge) or 3 (gate and ending); run them all at once.
## -- --film=folder also saves pictures at the important moments.

var main: Node
var player: Player
var cam: CameraRig
var film := ""
var passed := 0
var failed := 0
var said := ""
var part := 0


func _ready() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--film="): film = arg.trim_prefix("--film=")
		if arg.begins_with("--part="): part = int(arg)
	if film: DirAccess.make_dir_recursive_absolute("res://" + film)
	GameManager.message.connect(func(t: String, _s: float) -> void: said = t)
	GameManager.start_place = &"square"
	main = load("res://scenes/main/main.tscn").instantiate()
	add_child(main)
	player = main.get_node("Player")
	cam = main.get_node("CameraRig")
	await wait(1.1)
	if part < 2: await shot("01_title")
	await wait(3.3)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if part < 2: await gear_and_winch()
	if part == 0 or part == 2: await crossing()
	if part == 0 or part == 3: await two_of_you()
	print("PLAYTHROUGH part %d: %d passed, %d failed" % [part, passed, failed])
	get_tree().quit(failed)


func gear_and_winch() -> void:
	check("starts in the present", TimelineManager.era == TimelineManager.Era.PRESENT)
	await shot("02_start")
	# The gap really is a gap: walk off, and be rewound.
	await walk(Vector3(0, 0, 3), true)
	await shot("03_broken")
	var guard := 0
	while not player.rewinding and guard < 300:
		steer(Vector3(0, 0, -12)); guard += 1
		await get_tree().physics_frame
	release()
	check("falls where the bridge is broken", player.rewinding)
	guard = 0
	while player.rewinding and guard < 300:
		guard += 1
		await get_tree().physics_frame
	await wait(0.4)
	check("is rewound to firm ground", player.is_on_floor() and player.global_position.z > -2.0 and player.global_position.y > -0.5)
	# The gear.
	await walk(Vector3(6.9, 0, 5.7))
	cam.yaw = 0.35
	await wait(0.3)
	check("gear is offered", player.focus != null and player.focus.prompt == "TAKE THE GEAR")
	check("rewind is not known yet", not ChronosManager.has(ChronosManager.REWIND) and player.rewind_target == null)
	await shot("04_gear")
	await press("interact", 2.6)
	await shot("04b_rolling")
	var guard2 := 0
	while player.rewind_target == null and guard2 < 500:
		guard2 += 1
		await get_tree().physics_frame
	check("gear is lost and can be called back", TimelineManager.has_fact(&"gear_lost") and player.rewind_target != null and GameManager.carried == &"")
	await wait(1.2)
	cam.yaw = 0.55
	await wait(0.2)
	await shot("04c_trail")
	await press("rewind", 0.9)
	await shot("04d_rewinding")
	guard2 = 0
	while ChronosManager.held_recorder() == null and guard2 < 400:
		guard2 += 1
		await get_tree().physics_frame
	await wait(0.3)
	await shot("04e_held")
	check("gear is held on its axle", player.focus != null and player.focus.prompt == "TAKE THE GEAR")
	await press("interact", 1.3)
	check("gear is carried", GameManager.carried == &"winch_gear")
	# Shift into the past beside the winch.
	cam.yaw = 0.55
	cam.pitch = 0.1
	await press("chronos", 0.95)
	await shot("05_shift")
	await wait(0.45)
	await shot("06_shift_far")
	await settle()
	check("reaches the past", TimelineManager.era == TimelineManager.Era.PAST)
	await walk(Vector3(7.9, 0, 5.3))
	check("lever refused without the gear", player.focus != null and player.focus.prompt == "PULL THE LEVER")
	await press("interact", 1.2)
	check("lever says why", said.begins_with("THE LEVER SWINGS") and not TimelineManager.has_fact(&"lever_pulled"))
	await walk(Vector3(6.5, 0, 5.6))
	check("gear can be fitted", player.focus != null and player.focus.prompt == "FIT THE GEAR")
	await press("interact", 1.3)
	check("gear is fitted and used up", TimelineManager.has_fact(&"gear_fitted") and GameManager.carried == &"")
	await shot("07_fitted")
	await walk(Vector3(7.9, 0, 5.3))
	await press("interact", 2.9)
	await shot("08_lowering")
	await wait(4.6)
	check("bridge comes down", TimelineManager.has_fact(&"bridge_lowered"))
	check("puzzle reports solved", (main.get_node("Square/Puzzle") as Puzzle).is_solved)
	await wait(1.5)


func crossing() -> void:
	if part == 2:		# take up the story where part 1 leaves it
		for fact: StringName in [&"gear_lost", &"gear_taken", &"gear_fitted"]: TimelineManager.set_fact(fact)
		player.global_position = Vector3(4, 0.05, 6)
		await press("chronos", 0.9)
		await settle()
		TimelineManager.set_fact(&"lever_pulled")
		await wait(7.5)
		check("bridge comes down", TimelineManager.has_fact(&"bridge_lowered"))
	# In the past the way is open but the door is barred.
	await walk(Vector3(0, 0, 2.5), true)
	await shot("09_past_bridge")
	await walk(Vector3(0, 0, -16), true)
	check("bridge carries him in the past", player.global_position.z < -14.0 and player.global_position.y > -0.5)
	await walk(Vector3(0, 0, -18.6))
	await walk(Vector3(0, 0, -24), false, 1.5)
	check("door is barred in the past", player.global_position.z < -18.9 and player.global_position.z > -20.2 and player.global_position.y > 0.7 and not main.get("_ending"))
	await shot("10_barred")
	await walk(Vector3(0, 0, -15.6))
	# Home, standing on ground that must still be there.
	await press("chronos", 0.9)
	await settle()
	await wait(3.6)
	check("present again", TimelineManager.era == TimelineManager.Era.PRESENT)
	cam.yaw = PI
	await walk(Vector3(0, 0, -7), true)
	check("bridge has survived into the present", player.global_position.y > -0.6)
	await shot("11_survived")
	cam.yaw = 0.0
	await walk(Vector3(0, 0, -15.5), true)
	await shot("12_open_door")
	await walk(Vector3(0, 0, -24), false, 3.0)
	check("gate bars the tower", player.global_position.z > -20.0 and player.global_position.y > 0.7 and not main.get("_ending"))


func two_of_you() -> void:
	if part == 3:
		for fact: StringName in [&"gear_lost", &"gear_taken", &"gear_fitted", &"lever_pulled", &"bridge_lowered"]: TimelineManager.set_fact(fact)
		player.global_position = Vector3(0, 0.05, -15.2)
		await wait(0.3)
	await walk(Vector3(0, 0, -15.4))
	cam.yaw = 0.0
	cam.pitch = 0.05
	check("echo is not known yet", not ChronosManager.has(ChronosManager.TEMPORAL_ECHO))
	await walk(Vector3(-9.2, 0, -17.2))
	await wait(0.6)
	var gate: Node3D = main.get_node("Square/GatePresent/Gate")
	check("one plate only strains the gate", gate.position.y > 0.1 and gate.position.y < 0.6 and not TimelineManager.has_fact(&"gate_raised"))
	check("echo is learned here", ChronosManager.has(ChronosManager.TEMPORAL_ECHO))
	await walk(Vector3(9.2, 0, -17.2), true)
	await wait(0.4)
	check("one man cannot do it", not TimelineManager.has_fact(&"gate_raised"))
	await walk(Vector3(-5, 0, -16.2), true)
	await wait(0.4)
	check("gate drops again", gate.position.y < 0.05)
	# Record: walk to the west plate and wait on it.
	var from := player.global_position
	await press("echo", 0.3)
	await walk(Vector3(-9.2, 0, -17.2))
	await shot("15_recording")
	await wait(0.4)
	await press("echo", 1.4)
	check("sent back to where he began", player.global_position.distance_to(from) < 0.4)
	check("an echo exists", is_instance_valid(player.echoes.echo))
	cam.yaw = 0.5
	await wait(0.5)
	await shot("16_echo")
	cam.yaw = 0.0
	await walk(Vector3(9.2, 0, -17.2), true)
	cam.yaw = 0.95
	cam.pitch = 0.0
	await wait(0.7)
	await shot("17_two_of_you")
	check("two together raise the gate", TimelineManager.has_fact(&"gate_raised"))
	await wait(2.6)
	check("gate is up", gate.position.y > 4.2)
	check("plates stay down", main.get_node("Square/PlateWest").pressed and main.get_node("Square/PlateEast").pressed)
	cam.yaw = 0.0
	await walk(Vector3(0, 0, -16.2), true)
	await shot("18_gate_up")
	await walk(Vector3(0, 0, -20.9), false, 5.0)
	check("entering the tower ends the chapter", main.get("_ending"))
	await wait(7.0)
	await shot("13_clock")
	await wait(4.5)
	check("end page appears", main.get_node("HUD/End").visible)
	await shot("14_end")


func check(what: String, ok: bool) -> void:
	if ok: passed += 1
	else: failed += 1
	print("%s  %s%s" % ["ok  " if ok else "FAIL", what, "" if ok else "   at %s, focus %s" % [player.global_position, player.focus.prompt if player.focus else "none"]])


func wait(s: float) -> void:
	await get_tree().create_timer(s).timeout


func settle() -> void:
	while TimelineManager.shifting or player.busy:
		await get_tree().process_frame


func press(action: String, after: float) -> void:
	for down in [true, false]:
		var e := InputEventAction.new()
		e.action = action
		e.pressed = down
		Input.parse_input_event(e)
		await get_tree().physics_frame
	await wait(after)


func steer(to: Vector3) -> void:
	var d := to - player.global_position
	d.y = 0
	d = Basis(Vector3.UP, -cam.yaw) * d.normalized()
	for pair: Array in [["move_right", d.x], ["move_left", -d.x], ["move_back", d.z], ["move_forward", -d.z]]:
		if pair[1] > 0.01: Input.action_press(pair[0], pair[1])
		else: Input.action_release(pair[0])


func release() -> void:
	for a in ["move_right", "move_left", "move_back", "move_forward", "run"]:
		Input.action_release(a)


func walk(to: Vector3, run := false, limit := 12.0) -> void:
	while player.busy:
		await get_tree().physics_frame
	var t := 0.0
	if run: Input.action_press("run")
	while Vector2(to.x - player.global_position.x, to.z - player.global_position.z).length() > 0.18 and t < limit:
		steer(to)
		t += 1.0 / 60.0
		await get_tree().physics_frame
	release()
	await wait(0.3)


func shot(title: String) -> void:
	if film.is_empty(): return
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://%s/%s.png" % [film, title])
