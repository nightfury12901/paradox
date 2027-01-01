extends Node
## Camera moves for the trailers. -- --cinema --take=name   One take a run; see TAKES below.

var main: World
var player: Player
var cam: Camera3D
var cinema: Node


func _ready() -> void:
	var take := "tower"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--take="): take = arg.trim_prefix("--take=")
	var place: StringName = {"wake": &"chamber", "inside": &"tower", "dial": &"tower", "shop": &"workshop", "cupboard": &"workshop"}.get(take, &"square")
	if take in ["tower", "lamps", "mites", "hour", "orbit", "dial", "shop", "cupboard", "mask", "face", "echo"]:
		for f: StringName in [&"gear_taken", &"bridge_lowered", &"gate_raised", &"escapement_taken"]: TimelineManager.set_fact(f)
	GameManager.start_place = place
	GameManager.start_spawn = {"inside": &"floor1", "dial": &"floor4", "shop": &"door", "cupboard": &"door"}.get(take, &"start")
	main = load("res://scenes/main/main.tscn").instantiate()
	add_child(main)
	player = main.player
	cinema = load("res://tests/cinema.gd").begin(main)
	await wait(4.0)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	main.camera.set_process(false)
	cam = main.camera.camera
	player.spells.mercy = 99.0
	cinema.mark("begin " + take)
	await call(take)
	cinema.mark("end " + take)
	get_tree().quit()


## Over the bridge towards the tower, and the past washes over all of it on the way.
func tower() -> void:
	put(Vector3(6.6, 0, 0.9), 0.35)
	move(Vector3(10.0, 2.6, 8.5), Vector3(1.5, 12, -24), Vector3(8.2, 3.0, 5.2), Vector3(1, 14, -24), 9.0)
	await wait(3.6)
	player.shift_era()
	await wait(5.6)
	cinema.mark("back")
	move(Vector3(3.0, 8.5, -6), Vector3(0, 14, -24), Vector3(-3.5, 10.5, -4), Vector3(0, 19, -24), 7.5)
	await wait(2.6)
	player.shift_era()
	await wait(5.0)


## Round him, while the years turn over.
func orbit() -> void:
	put(Vector3(1.5, 0, 10), 0.0)
	round_him(0.5, 5.2, 3.3, 9.5)
	await wait(2.2)
	player.shift_era()
	await wait(3.6)
	player.shift_era()
	await wait(3.8)
	# His face, or what he has instead of one.
	cinema.mark("mask")
	TimelineManager.settle_in(TimelineManager.Era.PAST)
	move(Vector3(1.9, 1.62, 8.2), Vector3(1.5, 1.55, 10), Vector3(1.2, 1.66, 8.75), Vector3(1.5, 1.6, 10), 4.0)
	await wait(4.0)


## One by one they go out.
func lamps() -> void:
	TimelineManager.set_fact(&"clock_restored")
	put(Vector3(1.5, 0, 12), 0.0)
	await wait(0.4)
	var a: Ambush = main.place.get_node("Ambush/Director")
	a._begin()
	move(Vector3(4.6, 1.1, 16.6), Vector3(-2, 2.6, 4), Vector3(3.2, 1.3, 15.2), Vector3(1, 2.3, 4), 5.0)
	await wait(5.0)
	cinema.mark("lamp")
	var lamp := a.lamps[2]
	var w := a.watchmen[1]
	for other in a.watchmen: other.set_physics_process(false)
	var under := lamp.head.global_position
	w.global_position = Vector3(under.x, 0, under.z)
	w.rotation.y = 0.5
	put(lamp.global_position + Vector3(0.6, 0, 1.9), 0.2)
	w._play("ready")
	move(Vector3(under.x + 2.9, 1.0, 7.4), Vector3(under.x, 1.9, under.z), Vector3(under.x + 2.2, 0.9, 6.6), Vector3(under.x, 1.3, under.z), 3.6)
	await wait(1.2)
	w.set_physics_process(true)
	w._blind = 99.0
	lamp.arm(true)
	lamp.drop()
	await wait(2.6)


## Up out of the drains.
func mites() -> void:
	TimelineManager.set_fact(&"clock_restored")
	put(Vector3(1.6, 0, 12.5), 0.0)
	await wait(0.3)
	var a: Ambush = main.place.get_node("Ambush/Director")
	for w in a.watchmen: w.get_parent().remove_child(w)
	a.watchmen.clear()
	a.stage = Ambush.Stage.SWARM
	for lamp in a.lamps: lamp.go_dark()
	a._open_drains()
	a._open_drains()
	move(Vector3(3.2, 0.35, 7.8), Vector3(1.6, 0.2, 5.4), Vector3(2.9, 0.5, 8.8), Vector3(1.6, 0.4, 6.0), 2.6)
	await wait(2.6)
	cinema.mark("swarm")
	move(Vector3(2.6, 0.5, 15.0), Vector3(1.6, 0.9, 11), Vector3(0.6, 0.7, 15.0), Vector3(1.6, 0.9, 11), 3.4)
	await wait(2.3)
	player.spells.ask(&"heavy")
	await wait(1.8)


## The great hand, close.
func hour() -> void:
	put(Vector3(1.0, 0, 8), PI)
	main.camera.yaw = PI
	for p: Vector3 in [Vector3(-0.7, 0, 10.0), Vector3(2.5, 0, 10.2)]:
		var w: Watchman = load("res://scenes/enemies/watchman.tscn").instantiate()
		w.position = p
		w._blind = 99.0
		main.place.add_child(w)
	await wait(0.4)
	move(Vector3(1.3, 0.9, 14.2), Vector3(0.8, 2.7, 7.5), Vector3(0.6, 0.8, 13.6), Vector3(0.9, 2.7, 7.5), 5.0)
	await wait(0.6)
	player.spells.ask(&"heavy")
	await wait(1.7)
	player.spells.ask(&"heavy")
	await wait(2.6)


func wake() -> void:
	move(Vector3(0.9, 0.7, 0.6), Vector3(-1.4, 0.5, -0.9), Vector3(0.5, 1.2, 0.9), Vector3(-1.4, 1.0, -0.9), 7.0)
	await wait(7.0)
	cinema.mark("core")
	put(Vector3(2.5, 0, 0.5), 0.0)
	move(Vector3(1.2, 1.5, 0.9), Vector3(2.6, 1.2, -0.9), Vector3(1.6, 1.4, 0.4), Vector3(2.6, 1.2, -0.9), 4.0)
	await wait(4.0)


## The whole height of the tower from within.
func inside() -> void:
	TimelineManager.set_fact(&"pendulum_started")
	TimelineManager.settle_in(TimelineManager.Era.PAST)
	put(Vector3(7.0, 4.55, -3), PI / 2)
	move(Vector3(3.5, 1.2, 8.5), Vector3(0, 7, -2), Vector3(-4.5, 7.5, 8.0), Vector3(0, 11, -2), 9.0)
	await wait(4.6)
	TimelineManager.shift_to(TimelineManager.Era.PRESENT, Vector3(0, 2, 0))
	await wait(4.6)


func dial() -> void:
	put(Vector3(0, 18.03, 4.9), PI)
	move(Vector3(2.4, 19.2, 0.4), Vector3(0, 20.4, 9), Vector3(1.2, 19.6, 1.6), Vector3(0, 21, 9), 7.0)
	await wait(1.6)
	TimelineManager.set_fact(&"clock_restored")
	await wait(5.4)


## The workshop, both ways round.
func shop() -> void:
	put(Vector3(0.2, 0, 0.6), 1.2)
	TimelineManager.settle_in(TimelineManager.Era.PAST)
	move(Vector3(4.9, 1.9, 3.9), Vector3(-1.5, 2.0, -1.5), Vector3(4.4, 2.6, 3.2), Vector3(-2, 2.6, -1), 8.0)
	await wait(3.6)
	TimelineManager.shift_to(TimelineManager.Era.PRESENT, player.global_position)
	await wait(4.4)


## Then, he pushes it. Now, he climbs it. The camera hardly moves between.
func cupboard() -> void:
	var thing: MovedThing = main.place.get_node("Cupboard")
	TimelineManager.settle_in(TimelineManager.Era.PAST)
	TimelineManager.set_fact(&"drawing_read")
	main.place._shown = true
	thing._stand(Vector3(1.3, 0, -0.7))
	put(Vector3(2.45, 0, -0.7), PI / 2)
	main.camera.yaw = PI / 2
	await wait(0.3)
	player.take_hold(thing, thing.then.get_node("HoldEast"))
	move(Vector3(1.9, 1.5, 3.9), Vector3(0.4, 1.5, -0.7), Vector3(0.3, 1.5, 3.9), Vector3(-1.4, 2.1, -0.7), 4.0)
	await wait(0.4)
	Input.action_press("move_forward")
	await wait(3.3)
	Input.action_release("move_forward")
	player.let_go_of_thing()
	await wait(0.5)
	cinema.mark("shift")
	player.shift_era()
	await wait(2.2)
	while TimelineManager.shifting or player.busy: await get_tree().process_frame
	cinema.mark("climb")
	move(Vector3(0.3, 1.5, 3.9), Vector3(-1.4, 2.1, -0.7), Vector3(0.9, 2.6, 3.9), Vector3(-2.2, 3.6, -0.7), 4.0)
	Input.action_press("move_forward")
	for i in 2:
		player._jump_wish = 0.0
		await wait(2.1)
	Input.action_release("move_forward")
	await wait(1.0)


## What he has instead of a face, with the tower behind him.
func mask() -> void:
	put(Vector3(1.0, 0, 6), PI)
	move(Vector3(1.7, 1.45, 8.6), Vector3(0.9, 1.7, 6), Vector3(1.15, 1.6, 7.25), Vector3(0.95, 1.68, 6), 5.0)
	await wait(5.0)


## The years turn over behind him, seen from in front.
func face() -> void:
	put(Vector3(0.6, 0, 6), PI)
	move(Vector3(2.2, 0.8, 10.2), Vector3(0.4, 3.4, 0), Vector3(-0.9, 1.0, 9.8), Vector3(0.3, 3.8, 0), 8.0)
	await wait(1.9)
	player.shift_era()
	await wait(3.0)
	player.shift_era()
	await wait(3.1)


## He walks it once, goes back, and walks beside himself.
func echo() -> void:
	ChronosManager.unlock(ChronosManager.TEMPORAL_ECHO)
	put(Vector3(-1.3, 0, 8.6), -PI / 2)
	main.camera.yaw = -PI / 2
	move(Vector3(-0.7, 1.5, 15.2), Vector3(-0.9, 2.6, 6), Vector3(-1.1, 1.4, 14.4), Vector3(-1.1, 2.5, 6), 12.0)
	await wait(0.3)
	player.echoes.toggle()
	Input.action_press("move_forward")
	await wait(0.45)
	Input.action_release("move_forward")
	await wait(0.5)
	player.spells.ask(&"heavy")
	await wait(2.0)
	player.echoes.toggle()
	while player.echoes.state != EchoRecorder.State.IDLE: await get_tree().process_frame
	cinema.mark("two of him")
	main.camera.yaw = 0.0
	Input.action_press("move_back")
	await wait(0.25)
	Input.action_release("move_back")
	await wait(0.55)
	player.spells.ask(&"heavy")
	await wait(3.4)


## ---- camera

var _tween: Tween


func put(at: Vector3, yaw: float) -> void:
	player.place_at(Transform3D(Basis(Vector3.UP, yaw), at + Vector3.UP * 0.03))


func move(from: Vector3, look: Vector3, to: Vector3, look_to: Vector3, seconds: float) -> void:
	if _tween: _tween.kill()
	_tween = create_tween()
	_tween.tween_method(func(k: float) -> void: cam.global_transform = Transform3D(Basis.IDENTITY, from.lerp(to, k)).looking_at(look.lerp(look_to, k), Vector3.UP), 0.0, 1.0, seconds).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func round_him(from: float, to: float, far: float, seconds: float, high := 1.0) -> void:
	if _tween: _tween.kill()
	_tween = create_tween()
	_tween.tween_method(func(a: float) -> void:
		var mid := player.global_position + Vector3.UP * 1.25
		cam.global_transform = Transform3D(Basis.IDENTITY, player.global_position + Vector3(sin(a) * far, high, cos(a) * far)).looking_at(mid, Vector3.UP), from, to, seconds)


func wait(s: float) -> void:
	await get_tree().create_timer(s).timeout
