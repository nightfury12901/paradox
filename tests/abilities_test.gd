extends Node
## Rewind and echo pushed hard, in the real game scene. Runs headless.

var passed := 0
var failed := 0
var main: Node
var player: Player


func _ready() -> void:
	GameManager.start_place = &"square"
	main = load("res://scenes/main/main.tscn").instantiate()
	add_child(main)
	player = main.get_node("Player")
	await get_tree().create_timer(3.4).timeout
	await rewind_tests()
	await echo_tests()
	print("ABILITIES %d passed, %d failed" % [passed, failed])
	get_tree().quit(failed)


func rewind_tests() -> void:
	ChronosManager.unlock(ChronosManager.REWIND)
	var box := Node3D.new()
	main.add_child(box)
	box.global_position = Vector3(5, 1, 20)
	var rec := TemporalRecorder.new()
	rec.hold_seconds = 0.5
	box.add_child(rec)
	await steps(5)
	check("a thing that never moved cannot be rewound", not rec.rewind())
	var start := box.global_transform
	for i in 90:
		box.global_position += Vector3(0.05, sin(i * 0.1) * 0.02, 0.01)
		box.rotate_y(0.03)
		await get_tree().physics_frame
	var end := box.global_transform
	await steps(90)
	check("resting costs no memory", rec._track.size() < 60)
	check("found within reach", ChronosManager.rewind_target(Vector3(5, 0, 18)) == rec)
	check("not found out of reach", ChronosManager.rewind_target(Vector3(-20, 0, 2)) != rec)
	check("rewind begins", rec.rewind())
	check("rewind cannot be doubled", not rec.rewind())
	await rec.rewound
	check("returns exactly to the start", box.global_transform.is_equal_approx(start))
	await rec.settled
	check("then lives the same future again", box.global_position.distance_to(end.origin) < 0.06)
	rec.rewind()
	await steps(8)
	rec.release()
	await rec.settled
	check("interrupted halfway, still ends where it should", box.global_position.distance_to(end.origin) < 0.06)
	for i in 900:
		box.global_position.x += 0.001
		if i % 30 == 0: await get_tree().process_frame
	rec.rewind()
	box.free()
	await steps(3)
	check("an object destroyed in mid-rewind is forgotten", ChronosManager.rewind_target(Vector3(5, 0, 18)) == null)


func echo_tests() -> void:
	var echoes := player.echoes
	player.busy = false
	echoes.toggle()
	check("no echo before it is learned", echoes.state == EchoRecorder.State.IDLE)
	ChronosManager.unlock(ChronosManager.TEMPORAL_ECHO)
	player.global_position = Vector3(0, 0.05, 20)
	await steps(20)
	# A walk is reproduced step for step.
	var path := await record(90)
	var echo := echoes.echo
	check("echo made", is_instance_valid(echo))
	check("Elias is back at the start", player.global_position.distance_to(path[0]) < 0.1)
	var worst := 0.0
	for i in path.size() - 4:
		await get_tree().physics_frame
		var best := INF
		for p in path: best = minf(best, p.distance_to(echo.global_position))
		worst = maxf(worst, best)
	check("echo follows the recorded path", worst < 0.06 and echo.global_position.distance_to(path.back()) < 0.25)
	# Shift ends it.
	ChronosManager.shift(player.global_position)
	await steps(2)
	check("shifting era ends an echo", echo.fading)
	await TimelineManager.shift_finished
	TimelineManager.shift_to(TimelineManager.Era.PRESENT, Vector3.ZERO)
	await TimelineManager.shift_finished
	# No shifting in the middle of a recording, and a hard time limit.
	echoes.max_seconds = 1.0
	echoes.toggle()
	await steps(10)
	check("no era shift while recording", not ChronosManager.shift(Vector3.ZERO) and not TimelineManager.shifting)
	await steps(75)
	check("recording stops at its limit", echoes.state != EchoRecorder.State.RECORDING)
	await settle()
	echoes.max_seconds = 10.0
	# A new echo replaces the old one.
	var old := echoes.echo
	await record(30)
	check("a new echo replaces the old", (not is_instance_valid(old) or old.fading) and is_instance_valid(echoes.echo))
	# Something now stands in the way.
	echoes.end_echo()
	await steps(40)
	player.global_position = Vector3(0, 0.05, 20)
	await steps(10)
	path = await record(90)
	var wall := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = Vector3(3, 4, 0.3)
	wall.add_child(shape)
	main.add_child(wall)
	wall.global_position = path[60] + Vector3.UP
	echo = echoes.echo
	await steps(80)
	check("a blocked echo comes apart", not is_instance_valid(echo) or echo.fading)
	wall.free()
	# Echoes obey the rules of things.
	var lever: Interactable = main.get_node("Square/Bridge/WinchPast/PullLever")
	check("echo cannot pull a lever in another era", not lever.use_as_echo() and not TimelineManager.has_fact(&"lever_pulled"))
	TimelineManager.shift_to(TimelineManager.Era.PAST, Vector3.ZERO)
	await TimelineManager.shift_finished
	check("nor one whose condition is not met", not lever.use_as_echo())
	var fit: Interactable = main.get_node("Square/Bridge/WinchPast/FitGear")
	GameManager.carried = &"winch_gear"
	check("nor use what Elias carries", not fit.use_as_echo() and GameManager.carried == &"winch_gear")
	TimelineManager.set_fact(&"gear_fitted")
	check("but may pull it when Elias could", lever.use_as_echo() and TimelineManager.has_fact(&"lever_pulled"))
	# Falling while recording throws the recording away.
	TimelineManager.shift_to(TimelineManager.Era.PRESENT, Vector3.ZERO)
	await TimelineManager.shift_finished
	player.global_position = Vector3(0, 0.05, 2)
	await steps(60)
	echoes.toggle()
	await steps(20)
	player.global_position = Vector3(0, -2, -6)
	await steps(110)
	check("a fall cancels the recording", echoes.state == EchoRecorder.State.IDLE and ChronosManager.in_use.is_empty())
	await steps(120)
	check("and he is safe afterwards", player.is_on_floor() and player.global_position.y > -0.5)


func record(length: int) -> Array[Vector3]:
	player.echoes.toggle()
	Input.action_press("move_forward")
	await steps(length)
	Input.action_release("move_forward")
	await steps(8)
	var path: Array[Vector3] = []
	for t in player.echoes._take.places: path.append(t.origin)
	player.echoes.toggle()
	await settle()
	return path


func settle() -> void:
	while player.echoes.state != EchoRecorder.State.IDLE:
		await get_tree().physics_frame


func steps(n: int) -> void:
	for i in n: await get_tree().physics_frame


func check(what: String, ok: bool) -> void:
	if ok: passed += 1
	else: failed += 1
	print("%s  %s" % ["ok  " if ok else "FAIL", what])
