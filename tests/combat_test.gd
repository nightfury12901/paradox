extends Node
## Fighting. -- --part=1 rules, 2 time against enemies, 3 the duel by a bot with a 220 ms reaction (--seed=n, --level=0..2)
## -- --film=folder saves pictures of the duel.

const REACTION := 0.22
const WATCHMAN := "res://scenes/enemies/watchman.tscn"

var main: World
var player: Player
var cam: CameraRig
var passed := 0
var failed := 0
var part := 0
var film := ""
var shots := 0


func _ready() -> void:
	var level := 1
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--part="): part = int(arg)
		if arg.begins_with("--seed="): seed(int(arg))
		if arg.begins_with("--level="): level = int(arg)
		if arg.begins_with("--film="): film = arg.trim_prefix("--film=")
	if film: DirAccess.make_dir_recursive_absolute("res://" + film)
	GameManager.start_place = &"square"
	main = load("res://scenes/main/main.tscn").instantiate()
	add_child(main)
	player = main.get_node("Player")
	cam = main.get_node("CameraRig")
	TimelineManager.set_fact(&"escapement_taken")
	CombatManager.difficulty = level as CombatManager.Difficulty
	await get_tree().create_timer(3.6).timeout
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if part < 2: await rules()
	if part == 0 or part == 2: await time()
	if part == 0 or part == 3: await duel()
	print("COMBAT part %d: %d passed, %d failed" % [part, passed, failed])
	get_tree().quit(failed)


func enemy_at(at: Vector3, asleep := true) -> Watchman:
	for e in CombatManager.everyone():
		e.queue_free()
	await frames(2)
	var w: Watchman = load(WATCHMAN).instantiate()
	w.position = at
	w.rotation.y = PI
	main.place.add_child(w)
	if asleep:
		w._blind = 9999.0
	await frames(2)
	CombatManager.reset()
	return w


func put(at: Vector3) -> void:
	player.place_at(Transform3D(Basis.IDENTITY, at))
	cam.snap(0.0)
	await frames(3)


func rules() -> void:
	print("-- rules")
	var w := await enemy_at(Vector3(1.5, 0, 14))
	await put(Vector3(1.5, 0, 21))
	TimelineManager.history.erase(&"escapement_taken")
	await tap("strike", 0.5)
	check("no casting before the Escapement is found", w.fighter.health == 170.0)
	TimelineManager.set_fact(&"escapement_taken")
	var began := Time.get_ticks_usec()
	Input.action_press("strike")
	send("strike", true)
	while player.spells.fighter.move == null and Time.get_ticks_usec() - began < 300000:
		await get_tree().physics_frame
	var ms := (Time.get_ticks_usec() - began) / 1000.0
	check("a press changes the pose in under 50 ms (%.0f)" % ms, ms < 50.0)
	send("strike", false)
	await wait(0.8)
	check("a dart takes 6", is_equal_approx(w.fighter.health, 164.0))
	w.fighter.restore()
	await wait(0.6)
	for i in 3:
		await tap("strike", 0.30)
	await wait(1.2)
	check("the chain takes 6, 6 and 10 (%.1f left)" % w.fighter.health, is_equal_approx(w.fighter.health, 148.0))
	await put(Vector3(1.5, 0, 26.0))
	w.fighter.restore(); w.global_position = Vector3(1.5, 0, 14)
	w.set_physics_process(false)
	await wait(0.4)
	await tap("strike", 1.3)
	check("beyond nine metres a dart does half (%.1f left)" % w.fighter.health, is_equal_approx(w.fighter.health, 167.0))
	# A wall in between.
	w.global_position = Vector3(-22.6, 0, 8.6)
	w.fighter.restore()
	w.global_position = Vector3(1.5, 0, 14)
	# The great hand, near and far.
	await put(Vector3(1.5, 0, 17.4))
	w.set_physics_process(true)
	w._blind = 9999.0
	w._enter(Enemy.State.POST)
	await tap("heavy", 1.2)
	check("the great hand takes 22", is_equal_approx(w.fighter.health, 148.0))
	await put(Vector3(1.5, 0, 20.5))
	w.fighter.restore(); w.global_position = Vector3(1.5, 0, 14); w._enter(Enemy.State.POST)
	await tap("heavy", 1.2)
	check("and misses at six metres", is_equal_approx(w.fighter.health, 170.0))
	w.set_physics_process(false)
	w._enter(Enemy.State.POST)
	CombatManager.reset()
	await wait(1.0)
	# Blink.
	await put(Vector3(1.5, 0, 21))
	var from := player.global_position
	await tap("dodge", 0.6)
	var went := from.distance_to(player.global_position)
	check("a skipped second covers 3.2 m (%.2f)" % went, absf(went - 3.2) < 0.25)
	var blow: MoveDefinition = load("res://resources/moves/truncheon_1.tres")
	check("a blow lands when he stands still", player.spells.receive(player.global_position + Vector3.FORWARD, blow) and CombatManager.numerals == 4)
	check("and cannot land twice at once", not player.spells.receive(player.global_position + Vector3.FORWARD, blow))
	await wait(1.3)
	player.spells.ask(&"dodge")
	await frames(3)
	check("a blow passes through a skipped second", not player.spells.receive(player.global_position, blow) and CombatManager.numerals == 4)
	check("just in time, everything else slows", CombatManager._slow_left > 0.5 and CombatManager.tension >= 25.0)
	await wait(0.25)
	check("the slowing reaches the enemies and not Elias", CombatManager.clock < 0.5 and player.spells.fighter.rate() == 1.0)
	await wait(1.2)
	check("and wears off", CombatManager.clock == 1.0)
	# Poise, open, and the end.
	w = await enemy_at(Vector3(1.5, 0, 17))
	await put(Vector3(1.5, 0, 21))
	w.take_hit(player.global_position, player.spells.counter, 1.0)
	check("one returned blow staggers a Watchman", w.state == Enemy.State.HURT)
	w.take_hit(player.global_position, player.spells.counter, 1.0)
	w.take_hit(player.global_position, player.spells.counter, 1.0)
	check("a third takes his balance", w.state == Enemy.State.OPEN)
	await tap("interact", 0.5)
	check("E begins the ending", player.spells.fighter.move and player.spells.fighter.move.id == &"midnight")
	await wait(1.2)
	check("midnight ends it", w.state == Enemy.State.DEAD)
	check("and gives back a numeral", CombatManager.numerals == 5)
	# It cannot hit through or beyond its reach.
	w = await enemy_at(Vector3(1.5, 0, 12))
	await put(Vector3(1.5, 0, 21))
	w._begin(blow)
	await wait(1.0)
	check("a truncheon does not reach nine metres", CombatManager.numerals == 5)
	w._begin(w.definition.special)
	await wait(0.4)
	w.take_hit(player.global_position, player.spells.heavy, 1.0)
	check("a heavy blow interrupts a windup", w.state == Enemy.State.HURT)
	w = await enemy_at(Vector3(1.5, 0, 13), false)
	await put(Vector3(1.5, 0, 21))
	await wait(10.0)
	check("someone who does nothing gets hurt (%d left)" % CombatManager.numerals, CombatManager.numerals < 5)
	await undoing(w)


func undoing(w: Watchman) -> void:
	var blow: MoveDefinition = load("res://resources/moves/truncheon_1.tres")
	SaveManager.place = &"elsewhere"
	w.fighter.take(w.global_position, player.spells.light)
	for i in 5:
		player.spells.mercy = 0.0
		player.spells.blink_age = 9.0
		player.spells.receive(player.global_position + Vector3.FORWARD, blow)
	check("at no numerals time runs back", player.rewinding)
	await wait(3.0)
	check("he stands at the last clock, whole", not player.rewinding and CombatManager.numerals == 5 and player.global_position.distance_to(player.checkpoint.origin) < 0.5)
	check("and so does the enemy", is_equal_approx(w.fighter.health, 170.0) and w.state == Enemy.State.POST)
	check("the Core is not left locked", not ChronosManager.locked and ChronosManager.can_shift())


func time() -> void:
	print("-- time")
	ChronosManager.unlock(ChronosManager.FREEZE)
	ChronosManager.unlock(ChronosManager.REWIND)
	ChronosManager.unlock(ChronosManager.TEMPORAL_ECHO)
	var w := await enemy_at(Vector3(1.5, 0, 14), false)
	await put(Vector3(1.5, 0, 22))
	await wait(1.4)
	check("it notices him", w.fighting() and CombatManager.in_fight)
	check("and is marked", CombatManager.target == w)
	CombatManager.tension = 0.0
	await tap("freeze", 0.2)
	check("no tension, no freeze in a fight", w.state != Enemy.State.FROZEN)
	CombatManager.add_tension(100.0)
	await tap("freeze", 0.2)
	check("freeze holds it", w.state == Enemy.State.FROZEN and is_equal_approx(CombatManager.tension, 75.0))
	var where := w.global_position
	var life := w.fighter.health
	await put(w.global_position + Vector3(0, 0, 4))
	await tap("strike", 0.5)
	await tap("strike", 0.8)
	check("blows wait with it", is_equal_approx(w.fighter.health, life) and w._stored.size() == 2)
	check("it does not move", w.global_position.is_equal_approx(where))
	await wait(2.0)
	check("and land together when it ends", w.state != Enemy.State.FROZEN and is_equal_approx(w.fighter.health, life - 12.0))
	check("the Core is free again", ChronosManager.frozen == null)
	# Rewind: it forgets.
	w = await enemy_at(Vector3(1.5, 0, 12), false)
	await put(Vector3(1.5, 0, 22))
	await wait(3.2)
	CombatManager.add_tension(100.0)
	var near := w.global_position.distance_to(player.global_position)
	await tap("rewind", 0.05)
	await frames(4)
	check("rewind takes hold of it", w.state == Enemy.State.BACK)
	await wait(1.3)
	check("it goes back where it was", w.global_position.distance_to(player.global_position) > near + 1.0)
	check("and has forgotten he was seen", w.state == Enemy.State.POST and not CombatManager.in_fight)
	await wait(3.0)
	check("until it sees him again", w.fighting())
	# Echo: it arrests the wrong man.
	w = await enemy_at(Vector3(1.5, 0, 13), false)
	await put(Vector3(1.5, 0, 20))
	await wait(1.6)
	CombatManager.add_tension(100.0)
	Input.action_press("move_right")
	await wait(0.9)
	Input.action_release("move_right")
	var t := CombatManager.tension
	await tap("echo", 0.1)
	check("an echo can be called in a fight for 20", is_instance_valid(player.echoes.echo) and CombatManager.tension <= t - 19.0)
	var held := false
	for i in 420:
		await get_tree().physics_frame
		if w.state == Enemy.State.ARREST and w.anim.current_animation == "arrest":
			held = true
			break
	check("the Watchman arrests the echo", held)
	# Shift: left behind.
	w = await enemy_at(Vector3(1.5, 0, 14), false)
	w.reparent(main.place.get_node("Ruin"))
	(main.place.get_node("Ruin") as TemporalObject)._collect(main.place.get_node("Ruin"))
	await put(Vector3(1.5, 0, 21))
	await wait(1.5)
	check("it is fighting", CombatManager.in_fight)
	await tap("chronos", 6.0)
	check("shifting leaves it behind and ends the fight", TimelineManager.era == TimelineManager.Era.PAST and not CombatManager.in_fight and not w.in_play())
	w.queue_free()
	await frames(2)


## Plays like a person: sees things 220 ms late, answers the glint, strikes when there is room, steps away otherwise.
func duel() -> void:
	print("-- duel")
	var w := await enemy_at(Vector3(1.5, 0, 12), false)
	w.greets = true
	await put(Vector3(1.5, 0, 21))
	CombatManager.reset()
	var seen: Array[float] = []
	var answers := [0, 0]
	CombatManager.glint.connect(func(_e: Enemy) -> void: seen.append(0.0))
	CombatManager.countered.connect(func(_e: Enemy) -> void: answers[0] += 1)
	var lowest := 5
	var clock := 0.0
	var rest := 0.0
	var step := 1.0 / Engine.physics_ticks_per_second
	var windup_ok := true
	while clock < 75.0 and w.state != Enemy.State.DEAD and not player.rewinding:
		await get_tree().physics_frame
		clock += step
		rest -= step
		lowest = mini(lowest, CombatManager.numerals)
		if film and int(clock / 0.12) != shots:
			shots = int(clock / 0.12)
			get_viewport().get_texture().get_image().save_jpg("res://%s/%04d.jpg" % [film, shots], 0.85)
		for i in seen.size(): seen[i] += step
		if not seen.is_empty() and seen[0] >= REACTION:
			seen.pop_front()
			player.spells.ask(&"strike" if randf() < 0.75 else &"dodge")
			rest = 0.35
			continue
		var gap := w.global_position.distance_to(player.global_position)
		if player.spells.open_enemy() and rest <= 0.0:
			player.spells.ask(&"finish")
			rest = 0.5
		elif rest <= 0.0 and w.state != Enemy.State.ATTACK and not player.spells.acting():
			player.spells.ask(&"heavy" if gap < 3.6 and randf() < 0.4 else &"strike")
			rest = randf_range(0.28, 0.6)
		if gap < 2.4 and w.state != Enemy.State.OPEN: Input.action_press("move_back")
		else: Input.action_release("move_back")
		if w.fighter.in_startup() and w.fighter.move.startup < 0.45: windup_ok = false
	Input.action_release("move_back")
	check("the bot wins (%.0f s, %d numerals at worst, %d blows returned)" % [clock, lowest, answers[0]], w.state == Enemy.State.DEAD and not player.rewinding)
	check("no windup is shorter than 0.45 s", windup_ok)
	await wait(2.0)
	check("the fight is over", not CombatManager.in_fight and CombatManager.target == null)


func check(what: String, ok: bool) -> void:
	if ok: passed += 1
	else: failed += 1
	print("%s  %s" % ["ok  " if ok else "FAIL", what])


func wait(s: float) -> void:
	await get_tree().create_timer(s).timeout


func frames(n: int) -> void:
	for i in n: await get_tree().physics_frame


func send(action: String, down: bool) -> void:
	var e := InputEventAction.new()
	e.action = action
	e.pressed = down
	Input.parse_input_event(e)


func tap(action: String, after: float) -> void:
	send(action, true)
	await frames(2)
	send(action, false)
	await wait(after)
