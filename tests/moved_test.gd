extends Node
## Things moved in the past: where they may go, what the present shows, the save, and every way round the puzzle we could think of.

var passed := 0
var failed := 0
var main: World
var player: Player
var thing: MovedThing


func _ready() -> void:
	SaveManager.folder = "user://saves_moved_test"
	GameManager.start_place = &"workshop"
	GameManager.start_spawn = &"door"
	main = load("res://scenes/main/main.tscn").instantiate()
	add_child(main)
	player = main.player
	player.camera.held = true
	await wait(3.6)
	thing = main.place.get_node("Cupboard")
	var home := thing.spot()
	# Ways up without it.
	for z: float in [-3.0, -1.5, 0.0, 1.5, 3.0]:
		await leap(Vector3(0.6, 0.02, z) if z < 0.9 else Vector3(0.3, 0.02, z), false)
		check("no jump from the floor reaches the loft (z %.1f)" % z, player.global_position.y < 0.3)
	await leap(Vector3(2.5, 0.88, 2.2), true)
	check("nor a running jump off the bench", player.global_position.y < 1.0)
	await leap(Vector3(4.3, 1.95, -3.8), true)
	check("nor off the great gear", player.global_position.y < 2.2)
	TimelineManager.settle_in(TimelineManager.Era.PAST)
	thing._stand(Vector3(-1.88, 0, 2.0))
	await leap(Vector3(-1.9, 2.1, 2.0), false)
	check("then, the shutters stop him even from the cupboard", player.global_position.y < 2.3)
	thing._stand(home)
	# Shifting into something.
	TimelineManager.settle_in(TimelineManager.Era.PRESENT)
	check("no shift into the old stair", not main.place.may_shift(0, Vector3(0, 0, -4)) and main.place.may_shift(0, Vector3(0, 0, -2)))
	check("nor into the shutters", not main.place.may_shift(0, Vector3(-2.8, 4.1, 0)) and main.place.may_shift(0, Vector3(-4, 4.1, 2)))
	player.place_at(Transform3D(Basis.IDENTITY, Vector3(0, 0.03, -3.9)))
	await wait(0.3)
	player.shift_era()
	await wait(0.5)
	check("and he is told so", TimelineManager.era == TimelineManager.Era.PRESENT and not TimelineManager.shifting and not player.busy)
	TimelineManager.settle_in(TimelineManager.Era.PAST)
	# Where it may go: shoved about at random for a while, it never ends up inside anything.
	var rng := RandomNumberGenerator.new()
	rng.seed = 4
	var bad := 0
	var moved := 0
	player.set_physics_process(false)
	for i in 600:
		if i % 100 == 0:
			thing._stand([home, Vector3(4, 0, -1), Vector3(0, 0, -1), Vector3(-1, 0, 2), Vector3(3.4, 0, -2), Vector3(-1.5, 0, -2)][i / 100])
			await get_tree().physics_frame
		var way: Vector3 = [Vector3.LEFT, Vector3.RIGHT, Vector3.FORWARD, Vector3.BACK][rng.randi() % 4]
		player.global_position = thing.spot() - way * (1.13 if way.x != 0.0 else 0.88)
		for k in 6:
			if thing.shove(way * 0.12, player):
				player.global_position += way * 0.12
				moved += 1
		await get_tree().physics_frame
		var p := thing.spot()
		if p.x < -1.93 or p.x > 5.33 or absf(p.z) > 4.08 or (p.x < 3.48 and p.x > 0.32 and p.z > 0.58) or (p.x < 2.48 and p.z < -2.94):
			bad += 1
			if bad < 4: print("      at ", p)
	check("600 tries, %d small moves, never inside anything" % moved, bad == 0 and moved > 200)
	player.set_physics_process(true)
	# Left at the loft, it counts; taken away again, it does not.
	thing._stand(Vector3(-1.5, 0, 1))
	thing.let_go()
	check("near enough to the loft counts", TimelineManager.has_fact(&"cupboard_moved"))
	thing._stand(Vector3(0.2, 0, -1))
	thing.let_go()
	check("moved away again it does not", not TimelineManager.has_fact(&"cupboard_moved"))
	# A shift in the middle of a push.
	player.place_at(Transform3D(Basis(Vector3.UP, PI / 2), Vector3(1.5, 0.03, -1)))
	await wait(0.3)
	player.take_hold(thing, thing.then.get_node("HoldEast"))
	await wait(0.3)
	check("he has hold of it", player.held_up() and thing.held)
	var e := InputEventAction.new()
	e.action = "chronos"
	e.pressed = true
	Input.parse_input_event(e)
	await wait(0.2)
	check("asking for the Core lets go first", not thing.held and not player._hold)
	while TimelineManager.shifting or player.busy: await get_tree().process_frame
	check("and then shifts", TimelineManager.era == TimelineManager.Era.PRESENT)
	# The save.
	SaveManager.enabled = true
	SaveManager.slot = 1
	thing._stand(Vector3(-1.88, 0, 0.7))
	thing.let_go()
	SaveManager.enabled = false
	GameManager.begin()
	check("a fresh start has forgotten where it was", TimelineManager.places.is_empty())
	check("the save opens", SaveManager.restore(1))
	main.open(&"workshop", &"door")
	await wait(0.3)
	thing = main.place.get_node("Cupboard")
	check("it stands where he left it, then and now", thing.spot().distance_to(Vector3(-1.88, 0, 0.7)) < 0.01 and thing.now.position.distance_to(thing.spot()) < 0.01)
	for file in DirAccess.get_files_at(SaveManager.folder): DirAccess.remove_absolute(SaveManager.folder + "/" + file)
	DirAccess.remove_absolute(SaveManager.folder)
	print("MOVED %d passed, %d failed" % [passed, failed])
	get_tree().quit(failed)


## Runs west and jumps, pressing on towards the loft all the while.
func leap(from: Vector3, run: bool) -> void:
	player.place_at(Transform3D(Basis(Vector3.UP, PI / 2), from))
	player.camera.snap(PI / 2)
	await wait(0.15)
	if run: Input.action_press("run")
	Input.action_press("move_forward")
	var t := 0.0
	while t < 1.6 and player.global_position.x > (0.95 if run and from.y < 1.0 else 2.6 if run else -2.0):
		t += 1.0 / 60.0
		await get_tree().physics_frame
	player._jump_wish = 0.0
	await wait(1.7)
	Input.action_release("move_forward")
	Input.action_release("run")
	await wait(0.1)


func check(what: String, ok: bool) -> void:
	if ok: passed += 1
	else: failed += 1
	print("%s  %s%s" % ["ok  " if ok else "FAIL", what, "" if ok else "   at %s" % player.global_position])


func wait(s: float) -> void:
	await get_tree().create_timer(s).timeout
