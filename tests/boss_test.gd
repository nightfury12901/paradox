extends Node
## Fights a keeper the way a person would: waits, answers most glints late by a human's reaction, rolls through rings.
## -- --place=foundry --fact=sentinel_fallen --needs=a,b --at=0,0.05,-45 [--seed=1] [--level=1] [--film=folder] [--hands=ember,ink]

const REACTION := 0.24

var main: World
var player: Player
var args := {}
var frame := 0


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		var two := a.trim_prefix("--").split("=")
		args[two[0]] = two[1] if two.size() > 1 else ""
	seed(int(args.get("seed", "1")))
	if args.has("film"): DirAccess.make_dir_recursive_absolute("res://" + args.film)
	for f: String in ["escapement_taken"] + Array(String(args.get("needs", "")).split(",", false)): TimelineManager.set_fact(StringName(f))
	for h: String in String(args.get("hands", "")).split(",", false): TimelineManager.set_fact(StringName("hand_" + h))
	GameManager.start_place = StringName(args.place)
	main = load("res://scenes/main/main.tscn").instantiate()
	add_child(main)
	player = main.get_node("Player")
	CombatManager.difficulty = int(args.get("level", "1")) as CombatManager.Difficulty
	await get_tree().create_timer(0.3).timeout
	for e: Node in main.place.find_children("*", "Enemy", true, false):
		if not e is Boss: e.queue_free()
	await get_tree().create_timer(6.0).timeout
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var p := String(args.at).split(",")
	player.global_position = Vector3(float(p[0]), float(p[1]), float(p[2]))
	while main.camera.held: await get_tree().process_frame
	main.camera.snap(0.0)
	player.rotation.y = 0.0
	await fight()
	get_tree().quit()


func fight() -> void:
	Input.action_press("move_forward")
	var t := 0.0
	while CombatManager.boss == null and t < 6.0:
		t += 1.0 / 60.0
		await get_tree().physics_frame
	Input.action_release("move_forward")
	if CombatManager.boss == null:
		print("BOSS %s: FAIL it never began, he is at %s busy %s rewinding %s in play %s" % [args.place, player.global_position, player.busy, player.rewinding, main.place.find_children("*", "Arena", true, false)[0].boss.in_play()])
		return
	var b: Boss = CombatManager.boss
	while player.busy: await get_tree().physics_frame
	CombatManager.toggle_lock()
	var seen: Array[float] = []
	var hit := [0, 0]
	CombatManager.glint.connect(func(_e: Enemy) -> void: seen.append(0.0))
	CombatManager.countered.connect(func(_e: Enemy) -> void: hit[0] += 1)
	var lowest := 5
	var last := CombatManager.numerals
	var clock := 0.0
	var rest := 0.0
	var moves := {}
	while clock < float(args.get("limit", "110")) and b.state != Enemy.State.DEAD and not player.rewinding and CombatManager.numerals > 0:
		await get_tree().physics_frame
		clock += 1.0 / 60.0
		rest -= 1.0 / 60.0
		if CombatManager.numerals < last: hit[1] += last - CombatManager.numerals
		last = CombatManager.numerals
		lowest = mini(lowest, last)
		if args.has("log") and int(clock * 2.0) != int((clock - 1.0 / 60.0) * 2.0): print("%5.1f  health %4.0f  poise %3.0f  state %s  phase %d" % [clock, b.fighter.health, b.fighter.poise, Enemy.State.keys()[b.state], b.phase()])
		if b.fighter.move: moves[b.fighter.move.id] = true
		if args.has("film") and int(clock / 0.5) != frame:
			frame = int(clock / 0.5)
			get_viewport().get_texture().get_image().save_jpg("res://%s/%04d.jpg" % [args.film, frame], 0.85)
		for i in seen.size(): seen[i] += 1.0 / 60.0
		if not seen.is_empty() and seen[0] >= REACTION:
			seen.pop_front()
			player.spells.ask(&"strike" if randf() < 0.7 else &"dodge")
			rest = 0.35
			continue
		# a ring about to reach him, or a mark under his feet
		for w: Node in get_tree().current_scene.find_children("*", "", false, false):
			var danger := false
			if w is Shockwave:
				var flat: Vector3 = w.global_position - player.global_position
				danger = not w._hit and absf(Vector2(flat.x, flat.z).length() - w._r - 1.1) < 0.35
			elif w is Rain:
				danger = w._t > 0.65 and w.global_position.distance_to(player.global_position) < w.radius + 0.3
			if danger and rest <= 0.2 and randf() < 0.85:
				player.spells.ask(&"dodge")
				rest = 0.35
		var gap := b.global_position.distance_to(player.global_position)
		if player.spells.open_enemy() and rest <= 0.0:
			player.spells.ask(&"finish")
			rest = 0.5
		elif rest <= 0.0 and b.state != Enemy.State.ATTACK and not player.spells.acting():
			player.spells.ask(&"heavy" if randf() < 0.3 else &"strike")
			rest = randf_range(0.3, 0.6)
		var want := 1 if gap > 4.2 else (-1 if gap < 2.0 and b.state != Enemy.State.OPEN else 0)
		if want > 0: Input.action_press("move_forward")
		else: Input.action_release("move_forward")
		if want < 0: Input.action_press("move_back")
		else: Input.action_release("move_back")
	Input.action_release("move_forward"); Input.action_release("move_back")
	var how := "won" if b.state == Enemy.State.DEAD else ("LOST" if CombatManager.numerals <= 0 or player.rewinding else "time ran out")
	print("BOSS %s seed %s: %s in %.0f s, boss at %.0f%%, lowest %d, lost %d, returned %d, used %s" % [args.place, args.get("seed", "1"), how, clock, 100.0 * b.fighter.health / b.definition.health, lowest, hit[1], hit[0], moves.keys()])
	await get_tree().create_timer(1.0).timeout
