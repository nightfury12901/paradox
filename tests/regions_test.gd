extends "res://tests/playthrough.gd"
## Plays the regions after the workshop through the real controls. -- --region=quill|foundry|forgotten|drowned|morrow|core
## The small enemies are sent away first, and the keepers are worn down by the test: tests/boss_test.gd fights them properly.
## -- --film=folder saves pictures.

var region := ""
const BEFORE := {
	"quill": [], "foundry": ["quill_met"],
	"forgotten": ["quill_met", "foundry_entered", "iron_crossed", "sentinel_fallen", "hand_ember"],
	"drowned": ["quill_met", "sentinel_fallen", "hand_ember", "keeper_fallen", "order_read", "hand_ink"],
	"morrow": ["sentinel_fallen", "hand_ember", "keeper_fallen", "hand_ink", "warden_fallen", "hand_tide"],
	"core": ["hand_ember", "hand_ink", "hand_tide", "hand_storm", "architect_fallen"],
}


func _ready() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--film="): film = arg.trim_prefix("--film=")
		if arg.begins_with("--region="): region = arg.trim_prefix("--region=")
	if film: DirAccess.make_dir_recursive_absolute("res://" + film)
	GameManager.message.connect(func(t: String, _s: float) -> void: said = t)
	for fact: String in ["gear_taken", "bridge_lowered", "gate_raised", "escapement_taken", "clock_restored", "ambush_won", "ambush_done", "workshop_entered", "cupboard_moved", "drawing_read", "cupboard_done"] + BEFORE[region]:
		TimelineManager.set_fact(StringName(fact))
	GameManager.start_place = &"workshop" if region == "quill" else StringName(region)
	GameManager.start_spawn = &"door" if region == "quill" else &"start"
	main = load("res://scenes/main/main.tscn").instantiate()
	add_child(main)
	player = main.get_node("Player")
	cam = main.get_node("CameraRig")
	for a: StringName in [&"rewind", &"timeline_shift", &"freeze", &"temporal_echo"]: ChronosManager.abilities[a] = true
	await wait(0.2)
	no_foes()
	await wait(6.0)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	await shot(region + "_0")
	await call(region + "_")
	print("REGION %s: %d passed, %d failed" % [region, passed, failed])
	get_tree().quit(failed)


func no_foes() -> void:
	for e in CombatManager.everyone():
		if not e is Boss: e.queue_free()
	for e: Node in main.place.find_children("*", "Enemy", true, false):
		if not e is Boss: e.queue_free()


func use(prompt: String, after := 1.6) -> bool:
	while cam.held or player.busy: await get_tree().process_frame
	await wait(0.15)
	var ok := player.focus != null and player.focus.prompt == prompt
	check("offers: " + prompt + ("" if ok else "  (has %s at %s)" % [player.focus.prompt if player.focus else "nothing", player.global_position]), ok)
	await press("interact", after)
	return ok


func converse() -> void:
	await press("interact", 0.5)
	var n := 0
	while GameManager.scene_held and n < 20:
		n += 1
		if n == 3: await shot(region + "_talk")
		await press("interact", 0.42)
	check("the talk ends and lets him go (%d lines)" % n, n > 2 and not GameManager.scene_held)


func shift() -> void:
	while cam.held or player.busy: await get_tree().process_frame
	var was := TimelineManager.era
	await press("chronos", 0.9)
	await settle()
	check("shifts to the " + ("past" if was == 1 else "present"), TimelineManager.era != was)


func beat(fact: StringName, hand: StringName) -> void:
	var b: Boss = CombatManager.boss
	check("the fight begins", b != null)
	if not b: return
	await wait(3.0)
	await shot(region + "_boss")
	var n := 0
	while is_instance_valid(b) and b.state != Enemy.State.DEAD and n < 400:
		n += 1
		b.take_hit(player.global_position, player.spells.cut, 6.0)
		CombatManager.heal()
		await wait(0.12)
	check("it falls (%d blows)" % n, TimelineManager.has_fact(fact))
	await wait(6.5)
	check("and its hand is his", CombatManager.hand.id == hand)
	check("the way is open again", not ChronosManager.locked and not player.busy)
	await shot(region + "_won")


func came_to(id: StringName) -> void:
	await wait(3.2)
	check("he comes to " + String(id), main.place.id == id)


func quill_() -> void:
	await walk(Vector3(-0.6, 0, 1.2))
	await walk(Vector3(-0.1, 0, 0.3))
	check("Quill can be spoken to", player.focus is Talk)
	await converse()
	check("and has been", TimelineManager.has_fact(&"quill_met"))
	await walk(Vector3(1.0, 0, -2.2))
	await walk(Vector3(3.9, 0, -2.2))
	await use("GO DOWN TO THE FOUNDRY", 0.5)
	await came_to(&"foundry")


func foundry_() -> void:
	await walk(Vector3(0, 0, 10.5), true)
	await shift()
	await shot("foundry_past")
	await walk(Vector3(-2.2, 0, 12.9))
	await use("TIP THE LADLE")
	check("not before the runner is set", said.begins_with("IT WOULD RUN") and not TimelineManager.has_fact(&"iron_poured"))
	await walk(Vector3(4.6, 0, 10.9))
	await use("TURN THE RUNNER TO THE BRIDGE MOULD", 2.0)
	await walk(Vector3(-2.2, 0, 12.9))
	await use("TIP THE LADLE", 1.2)
	await shot("foundry_pour")
	await shift()
	await walk(Vector3(0, 0, 9.5))
	await shot("foundry_bridge")
	await walk(Vector3(0, 0, -6.0), true)
	check("the iron carries him", TimelineManager.has_fact(&"iron_crossed") and player.global_position.y > -0.2)
	await walk(Vector3(0, 0, -30.9), true, 20.0)
	var h: Hammer = main.place.get_node("Hammer")
	cam.yaw = 0.0
	while h.height() < 0.97: await get_tree().physics_frame
	await press("freeze", 0.5)
	check("the hammer is held up", h.freeze_left > 0.0)
	await shot("foundry_hammer")
	await walk(Vector3(0, 0, -37.0), true)
	check("he walks under it", TimelineManager.has_fact(&"hammer_passed"))
	await walk(Vector3(0, 0, -44.6))
	await beat(&"sentinel_fallen", &"ember")
	await walk(Vector3(0, 0, -62), true)
	await walk(Vector3(0, 0, -73.2), true)
	await use("TAKE THE STAIR UP", 0.5)
	await came_to(&"forgotten")


func forgotten_() -> void:
	await walk(Vector3(0, 0, 8), true, 20.0)
	await walk(Vector3(0, 0, 2.6))
	await walk(Vector3(3.0, 0, 1.9))
	check("the Archivist can be spoken to", player.focus is Talk)
	await converse()
	await walk(Vector3(5.6, 0, -0.9))
	await walk(Vector3(6.3, 0, -0.7))
	await use("TAKE THE SEEDLING")
	await walk(Vector3(0, 0, -14.8), true)
	await shift()
	await use("PLANT THE SEEDLING")
	await shift()
	await shot("forgotten_tree")
	# roots, burrs, branch
	await walk(Vector3(4.4, 0, -14.6))
	await walk(Vector3(4.6, 0, -16.1))
	await climb(Vector3(2.3, 0, -16.2), 1.2)
	await walk(Vector3(2.0, 0, -16.5))
	check("up on the root (%s)" % player.global_position, player.global_position.y > 1.2)
	await climb(Vector3(1.5, 0, -19.2), 2.6)
	check("and the burr (%s)" % player.global_position, player.global_position.y > 2.6)
	await walk(Vector3(1.4, 0, -18.9))
	await climb(Vector3(-0.3, 0, -20.6), 4.0)
	await shot("forgotten_climb")
	await walk(Vector3(-0.15, 0, -21.3))
	await walk(Vector3(-0.1, 0, -27.0))
	check("the branch brings him to the gallery", TimelineManager.has_fact(&"gallery_reached"))
	# an echo on one plate, himself on the other
	await walk(Vector3(-4.0, 0, -36.4), true)
	await press("echo", 0.4)
	await walk(Vector3(-5.6, 0, -37))
	await wait(4.0)
	await press("echo", 0.6)
	await walk(Vector3(5.6, 0, -37), true)
	var t := 0.0
	while not TimelineManager.has_fact(&"reading_gate") and t < 14.0:
		t += 0.1
		await wait(0.1)
	check("two of him open the gate", TimelineManager.has_fact(&"reading_gate"))
	await wait(3.2)
	await walk(Vector3(0, 0, -42), true)
	await walk(Vector3(0, 0, -51.8), true)
	await beat(&"keeper_fallen", &"ink")
	await walk(Vector3(1.6, 0, -62), true)
	await walk(Vector3(0.2, 0, -64.5))
	await use("READ THE ORDER")
	await walk(Vector3(2.0, 0, -67))
	await walk(Vector3(0, 0, -72), true)
	await walk(Vector3(0, 0, -81.4), true)
	await use("GO DOWN TO THE BOATS", 0.5)
	await came_to(&"drowned")


func drowned_() -> void:
	await walk(Vector3(0.3, 0, 38.8))
	check("the Ferryman can be spoken to", player.focus is Talk)
	await converse()
	await walk(Vector3(0, 0, 24), true)
	await walk(Vector3(-9.6, 0, 13.4), true)
	# the water is no floor
	var n := 0
	while not player.rewinding and n < 400:
		n += 1
		steer(Vector3(-9.6, 0, 0))
		await get_tree().physics_frame
	release()
	check("the basin is too deep to walk into", player.rewinding)
	while player.rewinding: await get_tree().physics_frame
	await walk(Vector3(8.2, 0, 15.5), true)
	await use("TRY THE SLUICE")
	await shift()
	await use("OPEN THE SLUICE", 2.0)
	check("the sea is let out", TimelineManager.has_fact(&"sluice_open"))
	await walk(Vector3(0, 0, 14), true)
	await walk(Vector3(-9.6, 0, 13.4), true)
	await walk(Vector3(-9.6, 0, 3), true)
	check("there is a floor under it", player.global_position.y < -2.9 and not player.rewinding)
	await shot("drowned_basin_past")
	await walk(Vector3(3.5, 0, -4.9), true)
	await press("interact", 0.6)
	var bell: MovedThing = main.place.get_node("Bell")
	await lean_on(Vector3(3.5, 0, -40), func() -> bool: return bell.spot().z < -15.15, 12.0)
	await press("interact", 0.5)
	check("he rolls the bell to the far wall (%.2f)" % bell.spot().z, bell.spot().z < -14.9)
	await shift()
	await shot("drowned_bell")
	await climb(Vector3(3.5, 0, -18), -1.9)
	check("he stands on it (%.2f)" % player.global_position.y, player.global_position.y > -2.0)
	await climb(Vector3(3.5, 0, -18), -0.05)
	await walk(Vector3(3.0, 0, -18.4))
	check("and is up on the far quay", TimelineManager.has_fact(&"far_quay"))
	await walk(Vector3(-6.6, 0, -23.6), true)
	check("Seraphine can be heard", player.focus is Talk)
	await converse()
	await walk(Vector3(0, 0, -28), true)
	await walk(Vector3(0, 0, -45), true)
	await beat(&"warden_fallen", &"tide")
	await walk(Vector3(0, 0, -64), true)
	await walk(Vector3(0, 0, -76.3), true)
	await use("CLIMB TO THE LIGHT", 0.5)
	await came_to(&"morrow")


func morrow_() -> void:
	await walk(Vector3(0, 0, 14), true)
	await walk(Vector3(4.4, 0, 4.6), true)
	await shift()
	await shot("morrow_plan")
	await use("TURN THE LINE ON THE PLAN", 2.4)
	await use("TURN THE LINE ON THE PLAN", 2.4)
	check("the bridge lies true", TimelineManager.has_fact(&"bridge_true"))
	await shift()
	await walk(Vector3(0, 0, 0.5))
	await shot("morrow_bridge")
	await walk(Vector3(0, 0, -17.4), true)
	check("it carries him", player.global_position.y > -0.3)
	await shift()
	await walk(Vector3(0, 0, -18.2))
	await use("RUB OUT THE WALL")
	await shift()
	await walk(Vector3(0, 0, -24), true)
	check("and the wall was never built", player.global_position.z < -22)
	await walk(Vector3(0, 0, -29.5))
	await shot("morrow_hollow")
	await wait(1.6)
	check("somebody was watching", TimelineManager.has_fact(&"hollow_seen"))
	await walk(Vector3(4.2, 0, -30))
	await use("READ THE LABELS")
	await walk(Vector3(0, 0, -36), true)
	await walk(Vector3(0, 0, -49), true)
	await beat(&"architect_fallen", &"storm")
	await walk(Vector3(0, 0, -70), true)
	await walk(Vector3(0, 0, -81.6), true)
	await use("STEP INTO THE FRACTURE", 0.5)
	await came_to(&"core")


func hop(to: Vector3) -> void:
	cam.yaw = atan2(player.global_position.x - to.x, player.global_position.z - to.z)
	Input.action_press("run")
	var n := 0
	var jumped := false
	while Vector2(to.x - player.global_position.x, to.z - player.global_position.z).length() > 0.35 and n < 240:
		n += 1
		steer(to)
		if not jumped and n > 6 and not player.test_move(player.global_transform.translated(-player.global_basis.z * 0.45), Vector3.DOWN * 0.8):
			jumped = true
			Input.action_press("leap")
		elif jumped: Input.action_release("leap")
		await get_tree().physics_frame
	Input.action_release("leap")
	release()
	await wait(0.4)


func core_() -> void:
	await walk(Vector3(0, 0, 39.5), true)
	for to: Vector3 in [Vector3(0, 0, 34.2), Vector3(1.6, 0, 30.0), Vector3(-0.6, 0, 26.0), Vector3(0, 0, 21.5)]:
		await hop(to)
	check("he crosses the pieces (%s)" % player.global_position, player.global_position.z < 23.0 and player.global_position.y > 0.3)
	await shot("core_hall")
	await walk(Vector3(3.2, 0, 8.4), true)
	await use("KNEEL")
	await walk(Vector3(-2.4, 0, 3.4))
	check("Seraphine is here", player.focus is Talk)
	await converse()
	check("her name is known", TimelineManager.has_fact(&"name_known"))
	await walk(Vector3(3.0, 0, 13.5), true)
	await shift()
	await use("TAKE THE GEAR BACK")
	check("the gear is carried", GameManager.carried == &"winch_gear")
	await shift()
	await walk(Vector3(0, 0, -7.5), true)
	var n := 0
	while not TimelineManager.has_fact(&"hollow_known") and n < 420:
		n += 1
		if n == 90: await shot("core_hollow")
		await wait(0.1)
	check("he stands still, and learns who it is", TimelineManager.has_fact(&"hollow_known"))
	while GameManager.scene_held: await get_tree().process_frame
	for i in range(1, 9): TimelineManager.set_fact(StringName("mem_%d" % i))
	check("with every memory the whole truth is known", TimelineManager.has_fact(&"whole_truth"))
	await walk(Vector3(0, 0, -25.5), true)
	await shot("core_heart")
	check("the heart is reached", TimelineManager.has_fact(&"heart_reached"))
	await walk(Vector3(2.0, 0, -27.0))
	check("the Architect can be spoken to", player.focus is Talk)
	var other := player.focus
	await walk(Vector3(5.6, 0, -34.2), true)
	await walk(Vector3(6.6, 0, -35.0))
	await use("PUT THE GEAR BACK", 0.3)
	check("there are two ways to end this", other is Talk)
	await wait(6.0)
	check("the ending opens on the square, then", main.place.id == &"square" and TimelineManager.era == TimelineManager.Era.PAST)
	await shot("core_ending")
	await wait(32.0)
	check("and goes on", main.place.id == &"square")
	await shot("core_ending2")
	await wait(20.0)
	await shot("core_credits")
