extends Node
## Plays the slice start to finish through the real controls, checking each step.
## -- --part=1 (gear and winch), 2 (crossing the bridge), 3 (the gate),
## 4 (the chamber), 5 (the stair and the pendulum), 6 (the lift and the clock)
## or 7 (the workshop); run them all at once.
## -- --film=folder also saves pictures at the important moments.

var main: World
var player: Player
var cam: CameraRig
var film := ""
var passed := 0
var failed := 0
var said := ""
var part := 0
var cinema: Node


func _ready() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--film="): film = arg.trim_prefix("--film=")
		if arg.begins_with("--part="): part = int(arg)
	if film: DirAccess.make_dir_recursive_absolute("res://" + film)
	GameManager.message.connect(func(t: String, _s: float) -> void: said = t)
	GameManager.start_place = {4: &"chamber", 5: &"tower", 6: &"tower"}.get(part, &"square")
	GameManager.start_spawn = {5: &"door", 6: &"floor2", 7: &"shop"}.get(part, &"start")
	if part == 7:
		for fact: StringName in [&"gear_taken", &"bridge_lowered", &"gate_raised", &"escapement_taken", &"clock_restored", &"clock_done", &"ambush_won", &"ambush_done"]: TimelineManager.set_fact(fact)
	if part == 6:
		for fact: StringName in [&"escapement_taken", &"watchman_1_fallen", &"watchman_2_fallen", &"stair_solved", &"pendulum_started", &"pendulum_crossed", &"pendulum_solved"]: TimelineManager.set_fact(fact)
	main = load("res://scenes/main/main.tscn").instantiate()
	add_child(main)
	player = main.get_node("Player")
	cam = main.get_node("CameraRig")
	if "--cinema" in OS.get_cmdline_user_args(): cinema = load("res://tests/cinema.gd").begin(main)
	await wait(1.1)
	if part < 2: await shot("01_title")
	await wait(3.3)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	match part:
		4: await chamber()
		5: await stair_and_pendulum()
		6: await lift_and_clock()
		7: await workshop()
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
	# Nor can it be jumped.
	await walk(Vector3(0, 0, 2.5))
	cam.yaw = 0.0
	Input.action_press("run")
	guard = 0
	while player.global_position.z > -1.5 and guard < 300:
		steer(Vector3(0, 0, -14)); guard += 1
		await get_tree().physics_frame
	await press("leap", 0.0)
	guard = 0
	while not player.rewinding and guard < 240:
		steer(Vector3(0, 0, -14)); guard += 1
		await get_tree().physics_frame
	release()
	check("nor can he jump it", player.rewinding)
	while player.rewinding: await get_tree().physics_frame
	await wait(0.4)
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
	check("door is barred in the past", player.global_position.z < -18.9 and player.global_position.z > -20.2 and player.global_position.y > 0.7 and main.place.id == &"square")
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
	check("gate bars the tower", player.global_position.z > -20.0 and player.global_position.y > 0.7 and main.place.id == &"square")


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
	await wait(2.5)
	check("the doorway leads into the tower", main.place.id == &"tower" and player.global_position.z > 3.0 and player.is_on_floor())


## ---- the first room

func chamber() -> void:
	check("he wakes held, with no Core", GameManager.scene_held and not ChronosManager.has(ChronosManager.TIMELINE_SHIFT) and not main.hud.dial.visible)
	await shot("20_wake")
	while player.busy: await get_tree().process_frame
	check("and is given back", not GameManager.scene_held and player.is_on_floor())
	await press("chronos", 0.5)
	check("no shift without the Core", TimelineManager.era == TimelineManager.Era.PRESENT and not TimelineManager.shifting)
	await walk(Vector3(2.2, 0, 2.2))
	check("the door is offered", player.focus != null and player.focus.prompt == "OPEN THE DOOR")
	await press("interact", 1.4)
	check("and refuses", said.begins_with("RUSTED SHUT") and main.place.id == &"chamber")
	await walk(Vector3(2.2, 0, 0.2))
	cam.yaw = -0.3
	check("the Core is offered", player.focus != null and player.focus.prompt == "REACH FOR IT")
	await shot("21_core")
	await press("interact", 4.0)
	check("it is his, and he can shift", TimelineManager.has_fact(&"core_taken") and ChronosManager.has(ChronosManager.TIMELINE_SHIFT) and main.hud.dial.visible)
	await press("chronos", 0.9)
	await settle()
	check("the same room, before", TimelineManager.era == TimelineManager.Era.PAST)
	await shot("22_before")
	await walk(Vector3(2.2, 0, 2.2))
	check("there is a key", player.focus != null and player.focus.prompt == "TURN THE KEY")
	await press("interact", 1.4)
	check("it turns", TimelineManager.has_fact(&"chamber_unlocked"))
	await press("interact", 1.4)
	check("but he cannot go out into the past", said.begins_with("THERE IS SOMEONE") and main.place.id == &"chamber")
	await press("chronos", 0.9)
	await settle()
	check("the way is open now", player.focus != null and player.focus.prompt == "OPEN THE DOOR")
	await press("interact", 1.0)
	await shot("23_door")
	await wait(3.0)
	check("he stands in the square", main.place.id == &"square" and player.global_position.z > 20.0 and not player.busy)
	await shot("24_square")


## ---- inside the tower

func stair_and_pendulum() -> void:
	check("he cannot fight yet", not player.spells.armed())
	await shot("30_tower")
	await walk(Vector3(0, 0, 7.0))
	check("the hand stands in the floor", player.focus != null and player.focus.prompt == "TAKE HOLD OF IT")
	await shot("31_escapement")
	await press("interact", 1.4)
	check("it follows him", player.spells.armed())
	await press("chronos", 0.9)
	await settle()
	var gate: Node3D = main.get_node("Tower/StairGate/Lift")
	check("the stair is shut", gate.position.y < 0.1)
	await duel(main.get_node("Tower/Watch/OnTheStair"))
	await wait(3.0)
	check("the stair is open", gate.position.y > 3.0 and not CombatManager.in_fight)
	await walk(Vector3(7.4, 0, 5.6), true)
	await walk(Vector3(9.7, 0, 4.7))
	await shot("33_stair")
	await walk(Vector3(9.7, 0, -4.6), true)
	check("he climbs to the first floor", player.global_position.y > 4.4)
	await walk(Vector3(7.5, 0, -5.2), true)
	await walk(Vector3(7.1, 0, -4.4))
	check("the brake is offered", player.focus != null and player.focus.prompt == "RELEASE THE BRAKE")
	check("freeze is not known yet", not ChronosManager.has(ChronosManager.FREEZE))
	await press("interact", 2.6)
	check("the pendulum runs, and freeze is learned", main.place.pendulum.running and ChronosManager.has(ChronosManager.FREEZE))
	await wait(6.0)
	await walk(Vector3(6.6, 0, 0))
	cam.yaw = PI / 2
	await shot("34_pendulum")
	var p: Pendulum = main.place.pendulum
	while p.swing() < 0.985: await get_tree().physics_frame
	await press("freeze", 0.5)
	check("it is held at the near side", ChronosManager.frozen == p)
	await shot("35_held")
	steer(Vector3(-10, 0, 0))
	while player.global_position.x > 5.6: await get_tree().physics_frame
	await press("leap", 0.0)
	while player.global_position.x > p.step.global_position.x + 0.3: await get_tree().physics_frame
	release()
	await wait(0.6)
	check("he stands on it", player.is_on_floor() and player.global_position.y < 5.0 and player.global_position.y > 3.5)
	await press("freeze", 0.0)
	while p.swing() > -0.96: await get_tree().physics_frame
	await shot("36_far_side")
	steer(Vector3(-10, 0, 0))
	await press("leap", 0.9)
	release()
	await wait(1.4)
	check("he steps off on the west side", TimelineManager.has_fact(&"pendulum_crossed") and player.global_position.x < -5.2)
	await walk(Vector3(-7.4, 0, 5.2), true)
	await walk(Vector3(-9.7, 0, 4.6))
	await walk(Vector3(-9.7, 0, -4.7), true)
	await wait(0.8)
	check("and up to the second floor", player.global_position.y > 8.9 and player.is_on_floor() and player._anim.current_animation == "idle")
	await shot("37_second_floor")


## A quarter of a second's notice, like a person. Darts from range, the blow sent back when it glints.
func duel(w: Enemy) -> void:
	var seen: Array[float] = []
	var on_glint := func(_e: Enemy) -> void: seen.append(0.0)
	CombatManager.glint.connect(on_glint)
	var t := 0.0
	var rest := 0.0
	var lowest := 5
	var pictured := false
	while t < 45.0 and w.state != Enemy.State.DEAD and not player.rewinding:
		await get_tree().physics_frame
		t += 1.0 / 60.0
		rest -= 1.0 / 60.0
		lowest = mini(lowest, CombatManager.numerals)
		for i in seen.size(): seen[i] += 1.0 / 60.0
		if not seen.is_empty() and seen[0] > 0.22:
			seen.pop_front()
			player.spells.ask(&"strike")
			rest = 0.3
			if not pictured:
				pictured = true
				await shot("32_duel")
		elif rest <= 0.0 and CombatManager.in_fight and not player.spells.acting():
			player.spells.ask(&"finish" if player.spells.open_enemy() else &"strike")
			rest = 0.45
	CombatManager.glint.disconnect(on_glint)
	check("the Watchman on the stair falls (%.0f s, %d numerals at worst)" % [t, lowest], w.state == Enemy.State.DEAD)


func lift_and_clock() -> void:
	check("the stair to the third floor is gone: the lift hangs low", main.place.get_node("LiftWorks/Present/Wreck").position.y < 9.1)
	await press("chronos", 0.9)
	await settle()
	await walk(Vector3(3.0, 0, -3.9), true)
	check("the lever is offered", player.focus != null and player.focus.prompt == "PULL THE LIFT LEVER")
	cam.yaw = 0.6
	await press("interact", 2.6)
	for i in 2: await press("interact", 2.6)
	check("three pulls bring it round again", not TimelineManager.has_fact(&"lift_mid") and not TimelineManager.has_fact(&"lift_high"))
	await press("interact", 4.6)
	await shot("40_lift")
	check("one more leaves it between floors", TimelineManager.has_fact(&"lift_mid") and absf(main.place.get_node("LiftWorks/Past/Cage").position.y - 11.1) < 0.05)
	await press("chronos", 0.9)
	await settle()
	await walk(Vector3(0, 0, -4.6))
	cam.yaw = 0.0
	await shot("41_wreck")
	await climb(Vector3(0, 0, -12), 11.0)
	check("he climbs on to the wreck", player.global_position.y > 11.0 and player.is_on_floor())
	await walk(Vector3(0, 0, -7.9))
	cam.yaw = PI
	await climb(Vector3(0, 0, 0), 13.4)
	check("and from it to the third floor", player.global_position.y > 13.4 and TimelineManager.has_fact(&"lift_solved"))
	await shot("42_third_floor")
	await walk(Vector3(1.5, 0, -5.4))
	await walk(Vector3(7.6, 0, -5.4), true)
	await walk(Vector3(9.5, 0, -5.0))
	await walk(Vector3(9.7, 0, 4.0), true)
	check("up the last stair", player.global_position.y > 17.9)
	await walk(Vector3(6, 0, 3.0), true)
	await walk(Vector3(0, 0, 4.4), true)
	cam.yaw = PI
	check("the wheel is offered", player.focus != null and player.focus.prompt == "WIND THE CLOCK")
	await shot("43_drive")
	await press("interact", 5.0)
	check("the clock is wound", TimelineManager.has_fact(&"clock_restored"))
	await shot("44_dial")
	await wait(6.5)
	check("and the story goes on", not main.get_node("HUD/End").visible and not player.busy)
	await walk(Vector3(0, 0, 3.0))
	await walk(Vector3(-5.2, 0, 3.0))
	cam.yaw = 0
	await wait(0.4)
	check("the weight is offered", player.focus != null and player.focus.prompt == "RIDE THE WEIGHT DOWN")
	await shot("45_weight")
	await press("interact", 4.0)
	check("it takes him down to the square", main.place.id == &"square")
	var ambush: Ambush = main.place.get_node_or_null("Ambush/Director")
	check("where three are waiting in the dark", ambush != null and ambush.stage == Ambush.Stage.WAITING and ambush.watchmen.size() == 3)
	cam.yaw = PI
	await wait(0.5)
	await shot("46_square_again")


func workshop() -> void:
	await walk(Vector3(19.0, 0, 20.05))
	cam.yaw = -PI / 2
	await wait(0.3)
	check("the shop is lit and lets him in", player.focus != null and player.focus.prompt == "GO IN")
	await shot("50_shop")
	await press("interact", 3.5)
	check("he stands in the workshop", main.place.id == &"workshop")
	await shot("51_workshop")
	while cam.held: await get_tree().process_frame
	await walk(Vector3(-1.9, 0, 1.0))
	cam.yaw = PI / 2
	await climb(Vector3(-5, 0, 1.0), 3.9)
	check("the loft is out of reach", player.global_position.y < 0.2)
	await walk(Vector3(-1.5, 0, 0.3))
	await walk(Vector3(4.2, 0, 0.3))
	await walk(Vector3(4.1, 0, 2.3))
	check("now, the cupboard will not move", player.focus != null and player.focus.prompt == "MOVE THE CUPBOARD")
	await shot("52_cupboard_now")
	await press("chronos", 0.9)
	await settle()
	check("then, it can be taken hold of", player.focus != null and player.focus.prompt == "TAKE HOLD")
	var thing: MovedThing = main.place.get_node("Cupboard")
	await press("interact", 0.6)
	cam.yaw = PI / 2
	await lean_on(Vector3(-9, 0, 2.3), func() -> bool: return thing.spot().x < 4.45)
	check("he draws it out from the wall", thing.spot().x < 4.5)
	await shot("53_pull")
	await press("interact", 0.4)
	# Round to its south side, and push it north past the bench.
	await walk(Vector3(3.35, 0, 3.55))
	await walk(Vector3(4.45, 0, 3.55))
	await press("interact", 0.6)
	cam.yaw = 0.0
	await lean_on(Vector3(4.45, 0, -9), func() -> bool: return thing.spot().z < -0.2)
	check("north, past the bench", thing.spot().z < -0.1)
	await press("interact", 0.4)
	await walk(Vector3(5.55, 0, 1.1))
	await walk(Vector3(5.6, 0, -0.2))
	await press("interact", 0.6)
	cam.yaw = PI / 2
	await lean_on(Vector3(-9, 0, -0.2), func() -> bool: return thing.spot().x < 1.5)
	await shot("54_push")
	await lean_on(Vector3(-9, 0, -0.2), func() -> bool: return thing.spot().x < -1.80)
	await press("interact", 0.5)
	check("and up against the loft", TimelineManager.has_fact(&"cupboard_moved"))
	await shot("55_placed")
	await press("chronos", 0.9)
	await settle()
	while cam.held: await get_tree().process_frame
	check("it still stands there now", thing.now.global_position.distance_to(thing.then.global_position) < 0.01 and (thing.now.get_parent() as TemporalObject).active)
	await shot("56_still_there")
	cam.yaw = PI / 2
	await walk(Vector3(-0.3, 0, -0.2))
	await climb(Vector3(-5, 0, -0.2), 1.9)
	check("he climbs on to it", player.global_position.y > 1.9 and player.global_position.y < 2.3)
	await climb(Vector3(-5, 0, -0.2), 4.0)
	check("and from it to the loft", player.global_position.y > 4.0)
	await shot("57_loft")
	await walk(Vector3(-3.45, 0, 0.0))
	check("the drawing is offered", player.focus != null and player.focus.prompt == "READ THE DRAWING")
	await press("interact", 2.0)
	check("it says who took the gear", said.contains("SHORT THE SAME GEAR"))
	await shot("58_drawing")
	await wait(8.5)
	check("and the story goes on from there", not main.get_node("HUD/End").visible and not player.busy)
	await shot("59_end")


func lean_on(towards: Vector3, until: Callable, limit := 14.0) -> void:
	var t := 0.0
	while not until.call() and t < limit:
		steer(towards)
		t += 1.0 / 60.0
		await get_tree().physics_frame
	release()
	await wait(0.4)


func climb(towards: Vector3, height: float) -> void:
	for tries in 3:
		steer(towards)
		await wait(0.35)
		steer(towards)
		await press("leap", 1.9)
		release()
		if player.global_position.y > height and player.is_on_floor(): return


func check(what: String, ok: bool) -> void:
	if ok: passed += 1
	else: failed += 1
	if cinema: cinema.mark(what)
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
