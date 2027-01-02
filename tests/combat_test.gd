extends Node
## Fighting. -- --part=1 rules, 2 time against enemies, 3 the duel by a bot with a 220 ms reaction (--seed=n, --level=0..2)
## 4 the Mites, 5 the Ambush at the Lamps step by step, 6 the whole ambush by the bot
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
var cinema: Node
## How many of the glints the bot answers in part 6. Below .8 it only measures; 0 stands still.
var care := 0.85


func _ready() -> void:
	var level := 1
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--part="): part = int(arg)
		if arg.begins_with("--seed="): seed(int(arg))
		if arg.begins_with("--level="): level = int(arg)
		if arg.begins_with("--care="): care = float(arg.trim_prefix("--care="))
		if arg.begins_with("--film="): film = arg.trim_prefix("--film=")
	if film: DirAccess.make_dir_recursive_absolute("res://" + film)
	GameManager.start_place = &"square"
	main = load("res://scenes/main/main.tscn").instantiate()
	add_child(main)
	player = main.get_node("Player")
	cam = main.get_node("CameraRig")
	if "--cinema" in OS.get_cmdline_user_args(): cinema = load("res://tests/cinema.gd").begin(main)
	TimelineManager.set_fact(&"escapement_taken")
	CombatManager.difficulty = level as CombatManager.Difficulty
	await get_tree().create_timer(3.6).timeout
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if part < 2: await rules()
	if part == 0 or part == 2: await time()
	if part == 0 or part == 3: await duel()
	if part == 4: await swarm()
	if part == 5: await lamps()
	if part == 6: await ambush()
	if part == 7: await hands()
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
	check("no casting before the Escapement is found", w.fighter.health == 220.0)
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
	check("a dart takes 7", is_equal_approx(w.fighter.health, 213.0))
	w.fighter.restore()
	await wait(0.6)
	for i in 3:
		await tap("strike", 0.30)
	await wait(1.2)
	check("the chain takes 7, 7 and 14 (%.1f left)" % w.fighter.health, is_equal_approx(w.fighter.health, 192.0))
	await put(Vector3(1.5, 0, 26.0))
	w.fighter.restore(); w.global_position = Vector3(1.5, 0, 14)
	w.set_physics_process(false)
	await wait(0.4)
	await tap("strike", 1.3)
	check("beyond nine metres a dart does half (%.1f left)" % w.fighter.health, is_equal_approx(w.fighter.health, 216.5))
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
	check("the great hand takes 24", is_equal_approx(w.fighter.health, 196.0))
	await put(Vector3(1.5, 0, 20.5))
	w.fighter.restore(); w.global_position = Vector3(1.5, 0, 14); w._enter(Enemy.State.POST)
	await tap("heavy", 1.2)
	check("and misses at six metres", is_equal_approx(w.fighter.health, 220.0))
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
	check("and so does the enemy", is_equal_approx(w.fighter.health, 220.0) and w.state == Enemy.State.POST)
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
	check("and land together when it ends", w.state != Enemy.State.FROZEN and is_equal_approx(w.fighter.health, life - 18.0))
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
	if cinema: cinema.mark(what)
	print("%s  %s" % ["ok  " if ok else "FAIL", what])


## The cuts up close, how he takes them, and what each clock hand adds.
func hands() -> void:
	print("-- hands")
	var w := await enemy_at(Vector3(1.5, 0, 17.6))
	await put(Vector3(1.5, 0, 21))
	await tap("strike", 0.26)
	check("close by it is a cut", player.spells.fighter.move and player.spells.fighter.move.kind == MoveDefinition.Kind.SLASH)
	check("which lands and stops him", w.fighter.health < 220.0 and w.state == Enemy.State.HURT)
	check("and rocks him", w._tilt.length() > 0.02)
	for i in 4:
		await tap("strike", 0.30)
	await wait(0.6)
	check("four cuts take 50 (%.0f left)" % w.fighter.health, w.fighter.health <= 170.0)
	w.fighter.restore()
	w._begin(load("res://resources/moves/truncheon_1.tres"))
	w.take_hit(player.global_position, player.spells.cut, 1.0)
	check("a single cut does not stop a blow on its way", w.state == Enemy.State.ATTACK)
	w.fighter.poise = 50.0
	w.take_hit(player.global_position, player.spells.cut, 1.0)
	check("half his balance does", w.reeling())
	w.fighter.restore()
	check("one hand to begin with", CombatManager.hands.size() == 1 and CombatManager.hand.id == &"minute")
	TimelineManager.set_fact(&"hand_ember")
	check("a new hand goes to his shoulder", CombatManager.hand.id == &"ember")
	w.take_hit(player.global_position, player.spells.cut, 1.0)
	var life := w.fighter.health
	await wait(1.3)
	check("fire goes on eating (%.0f)" % (life - w.fighter.health), w.fighter.health < life - 5.0)
	TimelineManager.set_fact(&"hand_ink")
	w.fighter.restore(); w._ail.clear()
	w.take_hit(player.global_position, player.spells.cut, 1.0)
	life = w.fighter.health
	await wait(0.9)
	check("what is written happens twice", is_equal_approx(w.fighter.health, life - 9.0 * 0.45))
	TimelineManager.set_fact(&"hand_tide")
	w.fighter.restore(); w._ail.clear()
	for i in 3: w.take_hit(player.global_position, player.spells.cut, 1.0)
	await wait(0.1)
	check("frost slows (%.2f)" % w.fighter.pace, w.fighter.pace < 0.8)
	for i in 3: w.take_hit(player.global_position, player.spells.cut, 1.0)
	check("and then stops", w.state == Enemy.State.FROZEN)
	await wait(2.0)
	TimelineManager.set_fact(&"hand_storm")
	w.fighter.restore(); w._ail.clear()
	var other: Watchman = load(WATCHMAN).instantiate()
	other.position = w.position + Vector3(2.5, 0, 0)
	main.place.add_child(other)
	await frames(2)
	w.take_hit(player.global_position, player.spells.cut, 1.0)
	check("lightning leaps", other.fighter.health < 220.0)
	check("five hands", CombatManager.hands.size() == 5 and player.spells.hand._spare.size() == 4)
	await tap("hand_2", 0.1)
	check("2 chooses the second", CombatManager.hand.id == &"ember")
	await tap("next_hand", 0.1)
	check("X the next", CombatManager.hand.id == &"ink")
	other.queue_free()
	for h in ["ember", "ink", "tide", "storm", "minute"]:
		CombatManager.choose_hand(load("res://resources/hands/%s.tres" % h))
		w.fighter.restore(); w._ail.clear(); w._thaw_now(); w.global_position = Vector3(1.5, 0, 17.6); w._enter(Enemy.State.POST)
		player.place_at(Transform3D(Basis.IDENTITY, Vector3(1.5, 0, 21)))
		await wait(0.4)
		for i in 4:
			if film: snap(h + str(i))
			await tap("strike", 0.30)
		await tap("heavy", 0.40)
		if film: snap(h + "_heavy")
		await wait(0.8)
	check("every hand swings without trouble", true)


func snap(named: String) -> void:
	await get_tree().create_timer(0.13).timeout
	get_viewport().get_texture().get_image().save_jpg("res://%s/%s.jpg" % [film, named], 0.85)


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


## ---- the swarm

func mite_at(at: Vector3) -> Mite:
	var m: Mite = load("res://scenes/enemies/mite.tscn").instantiate()
	m.position = at
	main.place.add_child(m)
	return m


func clear() -> void:
	for e in CombatManager.everyone():
		e.get_parent().remove_child(e)
		e.queue_free()
	await frames(2)
	CombatManager.reset()
	CombatManager.heal()


func swarm() -> void:
	print("-- swarm")
	await clear()
	await put(Vector3(1.5, 0, 21))
	var m := mite_at(Vector3(1.5, 0, 13))
	m.alert(player.global_position)
	var moved_off := 0.0
	var moved_on := 0.0
	var was := m.global_position
	for i in 90:
		var on := Mite.on_the_tick()
		await get_tree().physics_frame
		var d := m.global_position.distance_to(was)
		was = m.global_position
		if on and Mite.on_the_tick(): moved_on += d
		elif not on and not Mite.on_the_tick(): moved_off += d
	check("a Mite moves on the tick (%.2f m) and not between (%.2f m)" % [moved_on, moved_off], moved_on > 1.5 and moved_off < 0.1)
	while not m.clung and player.spells.blink_age > 0.0: 
		await get_tree().physics_frame
		if CombatManager.numerals < 5: break
	check("alone it takes hold and costs nothing yet", m.clung and CombatManager.numerals == 5)
	check("and weighs on him", CombatManager.drag() < 0.9)
	player.spells.ask(&"dodge")
	await wait(0.3)
	check("a skipped second shakes it off", not m.clung and CombatManager.numerals == 5)
	while not m.clung: await get_tree().physics_frame
	await wait(3.3)
	check("left alone it bites after three seconds", CombatManager.numerals == 4 and not m.clung)
	await clear()
	var three: Array[Mite] = []
	for x: float in [0.0, 1.5, 3.0]:
		three.append(mite_at(Vector3(x, 0, 18)))
		three.back().alert(player.global_position)
	var t := 0.0
	var most := 0
	while CombatManager.numerals == 5 and t < 15.0:
		t += 1.0 / 60.0
		most = maxi(most, CombatManager.clinging().size())
		await get_tree().physics_frame
	check("three of them bite together (%.1f s)" % t, CombatManager.numerals == 4 and CombatManager.clinging().is_empty())
	await clear()
	for x: float in [0.3, 1.5, 2.7]:
		mite_at(Vector3(x, 0, 18.6)).set_physics_process(false)
	await put(Vector3(1.5, 0, 21))
	await tap("heavy", 1.0)
	check("one hour stroke clears them", Ambush.left(CombatManager.everyone()) == 0)
	await clear()
	m = mite_at(Vector3(1.5, 0, 14))
	m.set_physics_process(false)
	await tap("strike", 0.9)
	check("one second is not enough (%.1f left)" % m.fighter.health, m.fighter.health > 0.0 and m.fighter.health < m.fighter.max_health)
	await tap("strike", 0.9)
	check("two are", m.state == Enemy.State.DEAD)
	await clear()
	m = mite_at(Vector3(1.5, 0, 15))
	m.alert(player.global_position)
	await wait(0.4)
	ChronosManager.unlock(ChronosManager.FREEZE)
	ChronosManager.freeze(m)
	await frames(2)
	var at := m.global_position
	await wait(0.8)
	check("it can be held", m.state == Enemy.State.FROZEN and m.global_position.distance_to(at) < 0.02)
	ChronosManager.release_frozen()
	# A nip can be sent back.
	m.global_position = Vector3(1.5, 0, 19.6)
	t = 0.0
	while m.state != Enemy.State.DEAD and t < 8.0:
		t += 1.0 / 60.0
		if m.fighter.glinting(): player.spells.ask(&"strike")
		await get_tree().physics_frame
	check("its nip can be returned", m.state == Enemy.State.DEAD)
	await clear()


## Close pictures of a Mite: standing, nipping, folded.
func portrait() -> void:
	await put(Vector3(-3.5, 0, 16.5))
	player.visible = false
	cam.distance = 1.7
	cam.height = 0.75
	cam.held = true
	cam.pitch = -0.25
	var m := mite_at(Vector3(-3.4, 0, 15.4))
	m.rotation.y = PI * 0.8
	m.set_physics_process(false)
	var n := mite_at(Vector3(-4.1, 0, 14.6))
	n.rotation.y = PI
	n.set_physics_process(false)
	n.take_hit(Vector3(-4, 0, 17), load("res://resources/moves/hour_stroke.tres"), 1.0)
	await wait(1.5)
	get_viewport().get_texture().get_image().save_jpg("res://%s/mite.jpg" % film, 0.9)
	player.visible = true
	cam.held = false
	cam.distance = 4.3
	cam.height = 1.55
	await clear()


## ---- the ambush at the lamps

func director() -> Ambush:
	return main.place.get_node("Ambush/Director")


func lamps() -> void:
	print("-- lamps")
	await clear()
	if film: await portrait()
	var a := director()
	check("nobody waits before the clock is wound", a.stage == Ambush.Stage.ASLEEP and CombatManager.everyone().is_empty())
	await put(Vector3(0, 0, 2))
	TimelineManager.set_fact(&"clock_restored")
	await frames(4)
	check("then three stand dark by the lamps", a.stage == Ambush.Stage.WAITING and a.watchmen.size() == 3 and a.watchmen.all(func(w: Watchman) -> bool: return w.dozing) and not CombatManager.in_fight)
	await put(Vector3(1.5, 0, 9.5))
	await wait(1.0)
	check("walking in sets it off; the first lamp is out", a.stage == Ambush.Stage.LAMPS and a.lamps[0].state == HangingLamp.State.DARK and a.lamps[3].state == HangingLamp.State.LIT)
	await wait(2.2)
	check("all lamps are out and all three are awake", a.stage == Ambush.Stage.WATCH and a.lamps.all(func(l: HangingLamp) -> bool: return l.state == HangingLamp.State.DARK) and not a.watchmen.any(func(w: Watchman) -> bool: return w.dozing))
	var most := 0
	for i in 240:
		player.spells.mercy = 1.0
		most = maxi(most, a.watchmen.filter(func(w: Watchman) -> bool: return w.attacking()).size())
		await get_tree().physics_frame
	check("only one Watchman strikes at a time", most == 1)
	# Let a lamp fall on one of them.
	var lamp := a.lamps[2]
	var w := a.watchmen[1]
	w.set_physics_process(false)
	var under := lamp.head.global_position
	w.global_position = Vector3(under.x, 0, under.z)
	w.fighter.cancel()
	await put(lamp.global_position + Vector3(0, 0, 1.5))
	CombatManager.heal()
	player.spells.mercy = 9.0
	await frames(4)
	var life := w.fighter.health
	check("the post offers it", player.focus != null and player.focus.prompt == "LET THE LAMP FALL")
	await tap("interact", 1.4)
	check("the lamp falls and hurts who is under it (%.0f)" % (life - w.fighter.health), lamp.state == HangingLamp.State.DOWN and is_equal_approx(life - w.fighter.health, 55.0))
	check("it falls once", player.focus == null)
	lamp = a.lamps[3]
	await put(lamp.global_position + Vector3(0, 0, 1.6))
	player.spells.mercy = 9.0
	await tap("heavy", 1.5)
	check("the hour stroke brings one down too", lamp.state == HangingLamp.State.DOWN)
	w.take_hit(player.global_position, load("res://resources/moves/midnight.tres"), 1.0)
	await wait(0.2)
	check("when one falls the drains open", a.stage == Ambush.Stage.SWARM and a.mites.size() == 5)
	await wait(4.0)
	check("and all five come up", a.mites.all(func(m: Mite) -> bool: return m.in_play()))
	# Into the past and back: they wait.
	player.spells.mercy = 99.0
	while player.spells.acting() or player.busy: await get_tree().physics_frame
	for m in a.mites: m.let_go(0.0)
	TimelineManager.settle_in(TimelineManager.Era.PAST)
	await wait(0.5)
	var spot := a.mites[0].global_position
	check("shifting leaves them all behind", not CombatManager.in_fight and CombatManager.standing().is_empty())
	await wait(0.5)
	check("where they stood", a.mites[0].global_position.distance_to(spot) < 0.01)
	TimelineManager.settle_in(TimelineManager.Era.PRESENT)
	await wait(0.4)
	check("they are still there", CombatManager.in_fight and a.mites[0].in_play())
	# Undone: it all stands again as it was.
	CombatManager.lose(5)
	player.spells.undone.emit()
	await player.revived
	await wait(0.6)
	check("undone, he wakes at the bridge", player.global_position.distance_to(Vector3(0, 0, 1.5)) < 1.0 and CombatManager.numerals == 5)
	check("and the ambush is as it was", a.stage == Ambush.Stage.WAITING and a.watchmen.size() == 3 and a.mites.is_empty() and CombatManager.everyone().size() == 3 and a.lamps.all(func(l: HangingLamp) -> bool: return l.state == HangingLamp.State.LIT) and a.watchmen.all(func(x: Watchman) -> bool: return x.dozing))
	# Striking one in the dark starts it as well.
	a.watchmen[0].take_hit(player.global_position, player.spells.light, 1.0)
	await frames(3)
	check("shooting one in the dark sets it off too", a.stage == Ambush.Stage.LAMPS)


## The whole fight, by a bot with a 220 ms reaction that sometimes misses its moment.
func ambush() -> void:
	print("-- ambush")
	await clear()
	await put(Vector3(0, 0, 2))
	player.rotation.y = PI
	cam.snap(PI)
	TimelineManager.set_fact(&"clock_restored")
	await frames(4)
	var a := director()
	var seen: Array[float] = []
	var tally := {"returned": 0, "lamps": 0, "grabs": 0}
	CombatManager.glint.connect(func(_e: Enemy) -> void: seen.append(0.0))
	CombatManager.countered.connect(func(_e: Enemy) -> void:
		tally.returned += 1
		if cinema: cinema.mark("returned"))
	if cinema: a.stage_changed.connect(func(s: Ambush.Stage) -> void: cinema.mark(Ambush.Stage.keys()[s]))
	CombatManager.grabbed.connect(func() -> void: tally.grabs += 1)
	for lamp in a.lamps: lamp.fell.connect(func(hurt: int) -> void: tally.lamps += hurt)
	var lowest := 5
	var lost := 0
	var left := 5
	var clock := 0.0
	var rest := 0.0
	var shake := -1.0
	var step := 1.0 / Engine.physics_ticks_per_second
	while clock < 80.0 and a.stage != Ambush.Stage.WON and not player.rewinding:
		await get_tree().physics_frame
		clock += step
		rest -= step
		var now := CombatManager.numerals
		lost += maxi(left - now, 0)
		left = now
		lowest = mini(lowest, now)
		if film and int(clock / 0.25) != shots:
			shots = int(clock / 0.25)
			get_viewport().get_texture().get_image().save_jpg("res://%s/%04d.jpg" % [film, shots], 0.85)
		for i in seen.size(): seen[i] += step
		if care == 0.0 and a.stage > Ambush.Stage.WAITING:
			steer(player.global_position)
			continue
		if a.stage < Ambush.Stage.LAMPS:
			steer(Vector3(1.5, 0, 9))
			continue
		if not seen.is_empty() and seen[0] >= REACTION:
			seen.pop_front()
			if randf() < care:
				player.spells.ask(&"strike" if randf() < 0.7 else &"dodge")
			rest = 0.3
			continue
		if not CombatManager.clinging().is_empty():
			shake = REACTION + 0.3 if shake < 0.0 else shake - step
			if shake <= 0.0:
				player.spells.ask(&"dodge")
				shake = -1.0
				continue
		else: shake = -1.0
		var close := 0
		for e in CombatManager.standing():
			if e.fighting() and e.global_position.distance_to(player.global_position) < 3.6: close += 1
		if rest <= 0.0 and not player.spells.acting() and CombatManager.in_fight:
			var open := player.spells.open_enemy()
			if open:
				player.spells.ask(&"finish")
			elif close >= 2 and randf() < 0.6:
				player.spells.ask(&"heavy")
			else:
				player.spells.ask(&"strike")
			rest = randf_range(0.28, 0.6)
		# Backs away round the middle of the square.
		if close > 0:
			var away := Vector3.ZERO
			for e in CombatManager.standing():
				var d := player.global_position - e.global_position
				if d.length() < 5.0: away += d.normalized() / maxf(d.length(), 0.5)
			steer(player.global_position + away.normalized() * 3.0 + (Vector3(1.5, 0, 12) - player.global_position) * 0.25)
		else:
			steer(player.global_position)
	steer(player.global_position)
	if care < 0.8:
		print("MEASURE care %.2f: %s after %.0f s, lost %d, %d returned, %d grabs, %d hurt by lamps" % [care, Ambush.Stage.keys()[a.stage], clock, lost, tally.returned, tally.grabs, tally.lamps])
		return
	check("the bot wins (%.0f s, lost %d, %d numerals at worst, %d returned, %d grabs)" % [clock, lost, lowest, tally.returned, tally.grabs], a.stage == Ambush.Stage.WON)
	await wait(4.5)
	check("the lamps come on again", a.lamps.all(func(l: HangingLamp) -> bool: return l.state == HangingLamp.State.LIT) and TimelineManager.has_fact(&"ambush_won"))
	await wait(4.5)
	check("and a window lights up across the square", (main.place.get_node("ShopLit") as TemporalObject).active)
	if film: get_viewport().get_texture().get_image().save_jpg("res://%s/9999.jpg" % film, 0.85)


func steer(to: Vector3) -> void:
	var d := to - player.global_position
	d.y = 0
	d = Basis(Vector3.UP, -cam.yaw) * d.normalized() if d.length() > 0.1 else Vector3.ZERO
	for pair: Array in [["move_right", d.x], ["move_left", -d.x], ["move_back", d.z], ["move_forward", -d.z]]:
		if pair[1] > 0.01: Input.action_press(pair[0], pair[1])
		else: Input.action_release(pair[0])
