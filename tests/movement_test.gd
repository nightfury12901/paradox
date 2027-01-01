extends Node
## Jumping, ledges and freeze, on a little course of boxes built above the square. -- --film=folder

var main: World
var player: Player
var cam: CameraRig
var passed := 0
var failed := 0
var film := ""

const O := Vector3(0, 200, 0)


func _ready() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--film="): film = arg.trim_prefix("--film=")
	if film: DirAccess.make_dir_recursive_absolute("res://" + film)
	GameManager.start_place = &"square"
	main = load("res://scenes/main/main.tscn").instantiate()
	add_child(main)
	player = main.get_node("Player")
	cam = main.get_node("CameraRig")
	await get_tree().create_timer(3.4).timeout
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	player.fall_limit = 185.0
	box(Vector3(0, -0.5, 4), Vector3(6, 1, 12))			# start, top at 0, north edge at z=-2
	box(Vector3(0, -0.5, -8.3), Vector3(6, 1, 6))		# 3.3 m gap, then -5.3 to -11.3
	box(Vector3(12, -0.5, 4), Vector3(6, 1, 12))
	box(Vector3(12, 0.5, -3), Vector3(6, 1, 2))			# a knee-high step, top 1.0
	box(Vector3(12, 1.1, -6), Vector3(6, 2.2, 4))		# a wall 2.2 high, top 2.2
	box(Vector3(24, -0.5, 4), Vector3(6, 1, 12))
	box(Vector3(24, 2.0, -4), Vector3(6, 4, 4))			# 4 m: too high
	await jumps()
	await ledges()
	await freezing()
	print("MOVEMENT %d passed, %d failed" % [passed, failed])
	get_tree().quit(failed)


func box(at: Vector3, size: Vector3) -> StaticBody3D:
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = size
	body.add_child(shape)
	var mesh := MeshInstance3D.new()
	mesh.mesh = BoxMesh.new()
	mesh.mesh.size = size
	body.add_child(mesh)
	body.position = O + at
	add_child(body)
	return body


func put(at: Vector3) -> void:
	player.place_at(Transform3D(Basis.IDENTITY, O + at))
	cam.snap(0.0)
	await frames(6)


func jumps() -> void:
	await put(Vector3(0, 0, 4))
	var base := player.global_position.y
	send("leap", true); await frames(2); send("leap", false)
	var top := base
	for i in 70:
		await get_tree().physics_frame
		top = maxf(top, player.global_position.y)
	check("a jump rises 1.1 m (%.2f)" % (top - base), absf(top - base - 1.1) < 0.1)
	check("and lands", player.is_on_floor())
	await put(Vector3(0, 0, 4))
	Input.action_press("run"); Input.action_press("move_forward")
	while player.global_position.z > O.z - 1.75: await get_tree().physics_frame
	send("leap", true); await frames(2); send("leap", false)
	await wait(0.25)
	await shot("jump")
	await wait(1.1)
	release()
	await wait(0.4)
	check("a running jump crosses 3.3 m (at z %.1f)" % player.global_position.z, player.is_on_floor() and player.global_position.y > O.y - 0.2 and player.global_position.z < O.z - 5.0)
	await put(Vector3(0, 0, 0))
	Input.action_press("move_forward")
	await wait(3.2)
	release()
	await wait(1.6)
	check("walking off, he is brought back", player.is_on_floor() and player.global_position.z > O.z - 2.1)
	var w: Watchman = load("res://scenes/enemies/watchman.tscn").instantiate()
	w.position = O + Vector3(0, 0, 2)
	w.rotation.y = PI
	main.place.add_child(w)
	TimelineManager.set_fact(&"escapement_taken")
	await put(Vector3(0, 0, 8))
	await wait(1.5)
	send("leap", true); await frames(2); send("leap", false)
	await frames(3)
	check("in a fight the same key skips a second instead", CombatManager.in_fight and player.spells.blinking() and player.is_on_floor())
	w.queue_free()
	TimelineManager.history.erase(&"escapement_taken")
	await wait(0.8)


func ledges() -> void:
	await put(Vector3(12, 0, 0))
	Input.action_press("move_forward")
	await wait(0.9)
	send("leap", true); await frames(2); send("leap", false)
	await wait(1.6)
	check("climbs a step of 1 m", player.global_position.y > O.y + 0.95)
	await wait(0.5)
	send("leap", true); await frames(2); send("leap", false)
	await wait(2.2)
	release()
	check("and on to 2.2 m", player.global_position.y > O.y + 2.1 and player.is_on_floor())
	box(Vector3(36, -0.5, 4), Vector3(6, 1, 12))
	box(Vector3(36, 1.1, -4), Vector3(6, 2.2, 4))
	await put(Vector3(36, 0, -1.2))
	Input.action_press("move_forward")
	await frames(6)
	send("leap", true); await frames(2); send("leap", false)
	var hung := false
	for i in 60:
		await get_tree().physics_frame
		if not player._ledge.is_empty():
			hung = true
			Input.action_release("move_forward")
			break
	check("from the ground he catches the edge of a 2.2 m wall", hung)
	cam.yaw = 0.9
	await wait(0.6)
	await shot("hang")
	check("hangs there", not player._ledge.is_empty() and player.velocity.length() < 0.1)
	send("move_back", true); await frames(2); send("move_back", false)
	await wait(0.9)
	check("lets go when told", player.is_on_floor() and player.global_position.y < O.y + 0.1)
	cam.yaw = 0.0
	Input.action_press("move_forward")
	await wait(0.3)
	send("leap", true); await frames(2); send("leap", false)
	await wait(0.75)
	cam.yaw = 0.9
	await shot("climb")
	release()
	cam.yaw = 0.0
	await wait(1.4)
	check("and pulls himself up", player.is_on_floor() and player.global_position.y > O.y + 2.1)
	await put(Vector3(24, 0, 0))
	Input.action_press("move_forward")
	await wait(1.2)
	send("leap", true); await frames(2); send("leap", false)
	await wait(1.5)
	release()
	check("4 m is too high", player.global_position.y < O.y + 0.2)


func freezing() -> void:
	var p: Pendulum = load("res://scenes/objects/pendulum.tscn").instantiate()
	p.position = O + Vector3(60, 12.85, 0)
	p.running = true
	main.place.add_child(p)
	box(Vector3(60 + 9.2, -0.5, 0), Vector3(8, 1, 8))
	box(Vector3(60 - 9.2, -0.5, 0), Vector3(8, 1, 8))
	player.place_at(Transform3D(Basis(Vector3.UP, PI / 2), O + Vector3(67, 0, 0)))
	cam.snap(PI / 2)
	await wait(0.4)
	send("freeze", true); await frames(2)
	check("no freezing before it is learned", ChronosManager.frozen == null)
	ChronosManager.unlock(ChronosManager.FREEZE)
	while p.swing() < 0.995: await get_tree().physics_frame
	send("freeze", true); await frames(2)
	check("the pendulum stops at the top of its swing", ChronosManager.frozen == p and p.swing() > 0.98)
	var at := p.step.global_position
	await wait(0.3)
	await shot("frozen")
	check("and stays", p.step.global_position.is_equal_approx(at))
	Input.action_press("move_forward")
	while player.global_position.x > O.x + 65.9: await get_tree().physics_frame
	send("leap", true); await frames(2); send("leap", false)
	while player.global_position.x > at.x + 0.25: await get_tree().physics_frame
	release()
	await wait(0.5)
	check("he can stand on it", player.is_on_floor() and player.global_position.distance_to(at) < 1.2)
	send("freeze", true); await frames(2)
	check("a second press lets it go", ChronosManager.frozen == null)
	while p.swing() > -0.97: await get_tree().physics_frame
	check("it carries him across", player.global_position.x < O.x + 57.5 and player.global_position.y > O.y - 1.0)
	await shot("carried")
	Input.action_press("move_forward")
	send("leap", true); await frames(2); send("leap", false)
	await wait(0.9)
	release()
	await wait(0.6)
	check("and he steps off on the far side", player.is_on_floor() and player.global_position.x < O.x + 55.3 and player.global_position.y > O.y - 0.2)
	while p.swing() < 0.99: await get_tree().physics_frame
	send("freeze", true); await frames(2)
	await wait(5.0)
	check("it is held for six seconds", ChronosManager.frozen == p)
	await wait(1.4)
	check("and no longer", ChronosManager.frozen == null)


func release() -> void:
	for a in ["move_forward", "move_back", "run"]: Input.action_release(a)


func shot(n: String) -> void:
	if film.is_empty(): return
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://%s/%s.png" % [film, n])


func check(what: String, ok: bool) -> void:
	if ok: passed += 1
	else: failed += 1
	print("%s  %s%s" % ["ok  " if ok else "FAIL", what, "" if ok else "   at %s" % (player.global_position - O)])


func wait(s: float) -> void:
	await get_tree().create_timer(s).timeout


func frames(n: int) -> void:
	for i in n: await get_tree().physics_frame


func send(action: String, down: bool) -> void:
	var e := InputEventAction.new()
	e.action = action
	e.pressed = down
	Input.parse_input_event(e)
