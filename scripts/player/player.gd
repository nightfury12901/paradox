class_name Player
extends CharacterBody3D
## Elias: walking, jumping, climbing, using things, and asking the Core for time.
## How he fights is in Spellcasting.

signal focus_changed(target: Interactable)
signal rewind_target_changed(target: TemporalRecorder)
signal revived

const WALK := 2.0
const RUN := 4.6
const LEAP_RUN := 5.3
const GUARDED := 2.9
const GRAVITY := 20.0
const JUMP := 6.7
const REACH := 2.3
const FALL_LIMIT := -11.0
const HISTORY := 420
const HANG := 2.02
const LOOPS: Array[StringName] = [&"idle", &"walk", &"run", &"fall", &"air", &"hang", &"push", &"drag", &"brace", &"ready", &"ready_f", &"ready_b", &"ready_l", &"ready_r"]

@export var camera: CameraRig
@export var model: Node3D
@export var fall_limit := FALL_LIMIT

var busy := false
var rewinding := false
var focus: Interactable
var rewind_target: TemporalRecorder
## Where he stands again if he is undone.
var checkpoint: Transform3D

var _anim: AnimationPlayer
var _skeleton: Skeleton3D
var _core_ring := -1
var _core_hand := -1
var _core_angle := 0.0
var _core_speed := 0.4
var _wears_core := true
var _clip_speed := 1.0
var _trail: Array[Transform3D] = []
var _trail_safe: Array[bool] = []
var _touching: Array[Interactable] = []
var _gear_in_hand: Node3D
var _once_left := 0.0
var _air := 0.0
var _jumped := false
var _jump_wish := 99.0
var _ledge := {}
var _climb := {}
var _let_go := 0.0
var _hold: MovedThing
var _hold_way := Vector3.ZERO
var _hold_speed := 0.0
var _falling := 0.0

@onready var echoes: EchoRecorder = $EchoRecorder
@onready var spells: Spellcasting = $Spells
@onready var _sensor: Area3D = $Sensor


func _ready() -> void:
	GameManager.player = self
	_anim = model.find_child("AnimationPlayer", true, false)
	_skeleton = model.find_child("Skeleton3D", true, false)
	_core_ring = _skeleton.find_bone("core_ring")
	_core_hand = _skeleton.find_bone("core_hand")
	prepare_clips(_anim)
	_anim.playback_default_blend_time = 0.22
	_anim.play("idle")
	_sensor.area_entered.connect(func(a: Area3D) -> void: if a is Interactable: _touching.append(a))
	_sensor.area_exited.connect(func(a: Area3D) -> void: _touching.erase(a))
	_gear_in_hand = model.find_child("CarriedGear", true, false)
	GameManager.carried_changed.connect(_on_carried)
	_on_carried(GameManager.carried)
	var meshes: Array[GeometryInstance3D] = []
	for mesh: GeometryInstance3D in _skeleton.find_children("*", "MeshInstance3D", true, false):
		meshes.append(mesh)
	spells.setup(_anim, meshes)
	spells.undone.connect(_undone)
	checkpoint = global_transform


static func prepare_clips(anim: AnimationPlayer) -> void:
	for clip in LOOPS:
		anim.get_animation(clip).loop_mode = Animation.LOOP_LINEAR


## Before he finds the Core there is only an empty harness.
func wear_core(on: bool) -> void:
	_wears_core = on
	$Model/CoreLight.visible = on


## Plays one clip to its end; the caller holds his hands meanwhile.
func act(clip: StringName, blend := 0.15) -> void:
	_anim.play(clip, blend)
	await _anim.animation_finished


## Holds the first picture of a clip.
func pose(clip: StringName) -> void:
	_anim.play(clip, 0.0)
	_anim.seek(0.0, true)
	_anim.pause()


func _on_carried(item: StringName) -> void:
	if _gear_in_hand:
		_gear_in_hand.visible = item == &"winch_gear"


## True when his hands and feet are spoken for by something other than a fight.
func held_up() -> bool:
	return busy or rewinding or not _ledge.is_empty() or not _climb.is_empty() or _hold != null


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_released("freeze") or rewinding:
		return
	if not _ledge.is_empty():
		if event.is_action_pressed("leap") or event.is_action_pressed("move_forward"):
			_climb_up()
		elif event.is_action_pressed("move_back") or event.is_action_pressed("dodge"):
			_drop()
		return
	if busy or not _climb.is_empty():
		return
	if _hold:
		if event.is_action_pressed("interact") or event.is_action_pressed("leap") or event.is_action_pressed("dodge"):
			let_go_of_thing()
		elif event.is_action_pressed("chronos"):
			let_go_of_thing()
			shift_era()
		return
	if event.is_action_pressed("interact") and spells.open_enemy():
		spells.ask(&"finish")
	elif event.is_action_pressed("interact") and focus and not spells.acting():
		interact(focus)
	elif event.is_action_pressed("leap"):
		if CombatManager.in_fight and spells.armed():
			spells.ask(&"dodge")
		else:
			_jump_wish = 0.0
	elif spells.handle(event) or spells.acting():
		return
	elif event.is_action_pressed("chronos"):
		shift_era()
	elif event.is_action_pressed("rewind") and rewind_target:
		rewind_object(rewind_target)
	elif event.is_action_pressed("freeze"):
		freeze_object()
	elif event.is_action_pressed("echo") and is_on_floor():
		if CombatManager.in_fight:
			if CombatManager.can_pay(20.0) and echoes.echo_of_now():
				CombatManager.pay(20.0)
		else:
			echoes.toggle()


func shift_era() -> void:
	if not is_on_floor() or not ChronosManager.can_shift():
		return
	if GameManager.world and not GameManager.world.place.may_shift(TimelineManager.other_era(), global_position):
		GameManager.say("NOT HERE. SOMETHING STANDS IN THIS SPOT, THEN.")
		return
	busy = true
	_anim.play("shift", 0.12)
	_core_speed = 14.0
	await get_tree().create_timer(0.34, false).timeout
	ChronosManager.shift(global_position + Vector3.UP * 1.3)
	camera.kick(0.5)
	await get_tree().create_timer(0.75, false).timeout
	busy = false


func rewind_object(target: TemporalRecorder) -> void:
	if not CombatManager.can_pay(25.0) or not target.rewind():
		return
	CombatManager.pay(25.0)
	busy = true
	_anim.play("shift", 0.12)
	_core_speed = -18.0
	camera.kick(0.35)
	await get_tree().create_timer(0.7 if not CombatManager.in_fight else 0.35, false).timeout
	busy = false


## Holds one moving thing still; pressing again lets it go.
func freeze_object() -> void:
	if ChronosManager.frozen:
		ChronosManager.release_frozen()
		return
	var target := ChronosManager.freeze_target(global_position, Basis(Vector3.UP, camera.yaw) * Vector3.FORWARD)
	if not target or not CombatManager.can_pay(25.0):
		return
	CombatManager.pay(25.0)
	var to: Vector3 = target.freeze_point() - global_position
	rotation.y = atan2(-to.x, -to.z)
	_once("cast", 0.55)
	_core_speed = 0.0
	ChronosManager.freeze(target)
	camera.kick(0.3)


func _once(clip: StringName, seconds: float) -> void:
	_anim.stop(true)
	_anim.play(clip, 0.08)
	_once_left = seconds


## Used when a recording ends: he is taken back along his own path.
func carry_to(place: Transform3D) -> void:
	rewinding = true
	_core_speed = -26.0
	global_transform = place
	velocity = Vector3.ZERO


func put_down() -> void:
	rewinding = false
	_trail.clear()
	_trail_safe.clear()
	_falling = 0.0
	_anim.play("idle")


## Sets him down somewhere new, at peace.
func place_at(where: Transform3D) -> void:
	_hold = null
	_ledge = {}
	_climb = {}
	spells.calm()
	echoes.cancel()
	global_transform = Transform3D(Basis(Vector3.UP, where.basis.get_euler().y), where.origin)
	velocity = Vector3.ZERO
	checkpoint = global_transform
	put_down()


func interact(target: Interactable) -> void:
	busy = true
	var to := target.global_position - global_position
	var yaw := atan2(-to.x, -to.z)
	create_tween().tween_property(self, "rotation:y", rotation.y + angle_difference(rotation.y, yaw), 0.2)
	var clip := target.animation if target.satisfied() else &"interact"
	_anim.play(clip, 0.15)
	await get_tree().create_timer(target.acts_at, false).timeout
	if not is_instance_valid(target):
		busy = false
		return
	echoes.note_interaction(target)
	target.use(self)
	await get_tree().create_timer(maxf(_anim.get_animation(clip).length - target.acts_at - 0.2, 0.1), false).timeout
	if not GameManager.scene_held:
		busy = false


func wish_direction() -> Vector3:
	if busy:
		return Vector3.ZERO
	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	return (Basis(Vector3.UP, camera.yaw) * Vector3(input.x, 0, input.y)).limit_length()


func _physics_process(delta: float) -> void:
	if rewinding:
		return
	spells.tick(delta)
	_let_go = maxf(_let_go - delta, 0.0)
	_once_left = maxf(_once_left - delta, 0.0)
	_jump_wish += delta
	if not _climb.is_empty():
		_climbing(delta)
	elif not _ledge.is_empty():
		_hanging(delta)
	elif _hold:
		_shoving(delta)
	else:
		_moving(delta)
	_remember()
	echoes.record(_anim.current_animation, _clip_speed)
	_find_focus()
	_find_rewind()
	if global_position.y < fall_limit:
		_rewind()


func _moving(delta: float) -> void:
	var wish := wish_direction()
	var floor_now := is_on_floor()
	var flat := Vector3(velocity.x, 0, velocity.z)
	var guarded := CombatManager.in_fight and spells.armed()
	var runs := Input.is_action_pressed("run")
	if spells.acting():
		flat = spells.drive(delta)
	elif _once_left > 0.0 and floor_now:
		flat = flat.move_toward(Vector3.ZERO, delta * 20.0)
	else:
		var top := RUN if runs else (GUARDED if guarded else WALK)
		top *= CombatManager.drag()
		if not floor_now:
			top = maxf(top, flat.length())
		flat = flat.move_toward(wish * top, delta * ((15.0 if wish else 20.0) if floor_now else 7.0))
		if guarded and CombatManager.target and not runs:
			var to := CombatManager.target.global_position - global_position
			rotation.y = lerp_angle(rotation.y, atan2(-to.x, -to.z), 1.0 - exp(-12.0 * delta))
		elif wish.length() > 0.1:
			rotation.y = lerp_angle(rotation.y, atan2(-wish.x, -wish.z), 1.0 - exp(-11.0 * delta))
	var rise := velocity.y - GRAVITY * delta if not floor_now else -1.0
	if _jump_wish < 0.15 and _air < 0.1 and not _jumped and not spells.acting():
		_jump_wish = 99.0
		_jumped = true
		rise = JUMP
		_once_left = 0.0
		if runs and wish.length() > 0.5:
			flat = wish.normalized() * LEAP_RUN
		_anim.play("jump", 0.06)
		if echoes.state == EchoRecorder.State.IDLE:
			pass
	velocity = Vector3(flat.x, rise, flat.z)
	_falling = minf(velocity.y, 0.0) if not floor_now else _falling
	move_and_slide()
	spells.active_hits()
	if is_on_floor():
		if _air > 0.25 and _falling < -5.0 and not spells.acting() and wish.length() < 0.3:
			_once("land", 0.28)
		_air = 0.0
		if velocity.y <= 0.1:
			_jumped = false
		_falling = 0.0
	else:
		_air += delta
		_reach_for_ledge(wish)
	_animate(flat, wish)


func _animate(flat: Vector3, _wish: Vector3) -> void:
	if busy or spells.acting() or _once_left > 0.0 or not _ledge.is_empty() or not _climb.is_empty():
		return
	var speed := flat.length()
	if not is_on_floor() and (_jumped or _air > 0.12):
		if velocity.y < -9.0:
			_move_clip("fall", 1.0)
		elif _anim.current_animation != "jump":
			_move_clip("air", 1.0)
	elif CombatManager.in_fight and spells.armed() and speed < 3.2:
		if speed < 0.3:
			_move_clip("ready", 1.0)
		else:
			var local := global_basis.inverse() * flat
			var clip := "ready_f"
			if absf(local.x) > absf(local.z):
				clip = "ready_r" if local.x > 0.0 else "ready_l"
			elif local.z > 0.0:
				clip = "ready_b"
			_move_clip(clip, clampf(speed / 2.0, 0.6, 1.7))
	elif speed > 3.0:
		_move_clip("run", speed / RUN)
	elif speed > 0.25:
		_move_clip("walk", clampf(speed / WALK, 0.6, 1.5))
	else:
		_move_clip("idle", 1.0)


func _move_clip(clip: StringName, speed: float) -> void:
	_clip_speed = speed
	_anim.play(clip, -1, speed)


## ---- moving heavy things

## Both hands on it; he faces it squarely and then walks it to and fro.
func take_hold(thing: MovedThing, handle: Node3D) -> void:
	var to := thing.then.global_position - handle.global_position
	to.y = 0.0
	_hold_way = Vector3(signf(to.x), 0, 0) if absf(to.x) * 0.64 > absf(to.z) else Vector3(0, 0, signf(to.z))
	_hold = thing
	_hold_speed = 0.0
	thing.held = true
	velocity = Vector3.ZERO
	var half := (thing.then_shape.shape as BoxShape3D).size * 0.5
	var stand := thing.then.global_position - _hold_way * (absf(half.dot(_hold_way)) + 0.43)
	stand.y = global_position.y
	var yaw := atan2(-_hold_way.x, -_hold_way.z)
	create_tween().tween_property(self, "global_position", stand, 0.18)
	create_tween().tween_property(self, "rotation:y", rotation.y + angle_difference(rotation.y, yaw), 0.18)
	GameManager.world.hud.tell("FORWARD AND BACK  MOVE IT     E  LET GO")


func let_go_of_thing() -> void:
	if not _hold:
		return
	var thing := _hold
	_hold = null
	_anim.play("idle", 0.2)
	thing.let_go()


func _shoving(delta: float) -> void:
	if busy:
		_move_clip("brace", 1.0)
		return
	var push := wish_direction().dot(_hold_way)
	var goal := signf(push) * _hold.pace if absf(push) > 0.35 else 0.0
	_hold_speed = move_toward(_hold_speed, goal, delta * 3.0)
	if absf(_hold_speed) > 0.02:
		var by := _hold_way * _hold_speed * delta
		if _hold.shove(by, self):
			global_position += by
		else:
			_hold_speed = 0.0
			if absf(goal) > 0.0 and camera._trauma <= 0.0:
				camera.kick(0.12)
	if absf(_hold_speed) > 0.1:
		_move_clip("push" if _hold_speed > 0.0 else "drag", absf(_hold_speed) / 1.0)
	else:
		_move_clip("brace", 1.0)


## ---- ledges

## Looks for an edge in front of him between knee height and a full stretch.
func find_ledge() -> Dictionary:
	var space := get_world_3d().direct_space_state
	var fwd := -global_basis.z
	var wall := {}
	for h: float in [0.5, 1.1, 1.7]:
		var ray := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * h, global_position + Vector3.UP * h + fwd * 0.72, 1)
		var hit := space.intersect_ray(ray)
		if hit and absf(hit.normal.y) < 0.35 and (wall.is_empty() or hit.position.distance_squared_to(global_position) < wall.position.distance_squared_to(global_position)):
			wall = hit
	if wall.is_empty():
		return {}
	var out := Vector3(wall.normal.x, 0, wall.normal.z).normalized()
	var over: Vector3 = Vector3(wall.position.x, global_position.y + 2.55, wall.position.z) - out * 0.28
	var down := space.intersect_ray(PhysicsRayQueryParameters3D.create(over, over + Vector3.DOWN * 2.05, 1))
	if down.is_empty() or down.normal.y < 0.7:
		return {}
	var top: Vector3 = down.position
	var body := CapsuleShape3D.new()
	body.radius = 0.24
	body.height = 1.5
	var room := PhysicsShapeQueryParameters3D.new()
	room.shape = body
	room.collision_mask = 1
	room.transform = Transform3D(Basis.IDENTITY, top + Vector3.UP * 0.9)
	if not space.intersect_shape(room, 1).is_empty():
		return {}
	return {"top": top, "out": out, "face": Vector3(wall.position.x, top.y, wall.position.z), "height": top.y - global_position.y}


func _reach_for_ledge(wish: Vector3) -> void:
	if _let_go > 0.0 or velocity.y > 2.5 or spells.acting() or wish.dot(-global_basis.z) < 0.3:
		return
	var edge := find_ledge()
	if edge.is_empty() or edge.height > 2.25:
		return
	velocity = Vector3.ZERO
	rotation.y = atan2(edge.out.x, edge.out.z)
	if edge.height > 1.45:
		_ledge = edge
		_ledge.time = 0.0
		_ledge.from = global_position
		_anim.play("hang", 0.1)
		_clip_speed = 1.0
	else:
		_climb = {"from": global_position, "to": edge.top, "t": 0.40, "length": 1.0}
		_anim.play("climb", 0.1)
		_anim.seek(0.40, true)


func _hanging(delta: float) -> void:
	_ledge.time += delta
	var spot: Vector3 = _ledge.face + _ledge.out * 0.36
	spot.y = _ledge.top.y - HANG
	global_position = _ledge.from.lerp(spot, smoothstep(0.0, 0.12, _ledge.time))
	# Still pushing towards it after a moment: he goes on up.
	if _ledge.time > 0.32 and wish_direction().dot(-global_basis.z) > 0.5:
		_climb_up()


func _climb_up() -> void:
	_climb = {"from": global_position, "to": _ledge.top, "t": 0.0, "length": 1.0}
	_ledge = {}
	_anim.play("climb", 0.1)


func _drop() -> void:
	_ledge = {}
	_let_go = 0.4
	_jumped = true
	_anim.play("air")


func _climbing(delta: float) -> void:
	_climb.t += delta
	var k: float = clampf(_climb.t / _climb.length, 0.0, 1.0)
	var start: float = 0.0 if _climb.from.y < _climb.to.y - 1.45 else 0.40
	var p: Vector3 = _climb.from.lerp(_climb.to, smoothstep(0.5, 0.95, k))
	p.y = lerpf(_climb.from.y, _climb.to.y, smoothstep(start, 0.72, k))
	global_position = p
	if k >= 1.0:
		_climb = {}
		_air = 0.0
		_jumped = false
		_falling = 0.0
		velocity = Vector3.ZERO
		_anim.play("idle", 0.15)


func _process(delta: float) -> void:
	_core_speed = lerpf(_core_speed, 0.4, 1.0 - exp(-1.6 * delta))
	_core_angle += _core_speed * delta
	_skeleton.set_bone_pose_rotation(_core_ring, _skeleton.get_bone_rest(_core_ring).basis.get_rotation_quaternion() * Quaternion(Vector3.UP, _core_angle))
	_skeleton.set_bone_pose_rotation(_core_hand, _skeleton.get_bone_rest(_core_hand).basis.get_rotation_quaternion() * Quaternion(Vector3.UP, -_core_angle * 0.37))
	var size := Vector3.ONE if _wears_core else Vector3.ONE * 0.001
	_skeleton.set_bone_pose_scale(_core_ring, size)
	_skeleton.set_bone_pose_scale(_core_hand, size)


func _find_focus() -> void:
	var best: Interactable = null
	var score := INF
	if not held_up():
		for item in _touching:
			if not is_instance_valid(item) or not item.available():
				continue
			var to := item.global_position - global_position
			to.y = 0.0
			var s := to.length() - 0.5 * to.normalized().dot(-global_basis.z)
			if to.length() < REACH and s < score:
				score = s
				best = item
	if best != focus:
		focus = best
		focus_changed.emit(focus)


func _find_rewind() -> void:
	var found := null if held_up() else ChronosManager.rewind_target(global_position)
	if found == rewind_target:
		return
	if is_instance_valid(rewind_target):
		rewind_target.show_trail(false)
	rewind_target = found
	if found:
		found.show_trail(true)
	rewind_target_changed.emit(found)


func _remember() -> void:
	_trail.append(global_transform)
	_trail_safe.append(is_on_floor())
	if _trail.size() > HISTORY:
		_trail.pop_front()
		_trail_safe.pop_front()


## The Core will not let him die: the fall plays backwards to firm ground.
func _rewind() -> void:
	echoes.cancel()
	rewinding = true
	_core_speed = -30.0
	_anim.play("fall")
	var firm := 0
	while not _trail.is_empty():
		for i in 3:
			if _trail.is_empty() or firm > 32:
				break
			firm = firm + 1 if _trail_safe.back() else firm
			global_transform = _trail.pop_back()
			_trail_safe.pop_back()
		if firm > 32:
			break
		await get_tree().physics_frame
	velocity = Vector3.ZERO
	_ledge = {}
	_climb = {}
	reset_physics_interpolation()
	rewinding = false


## All five numerals gone: the last seconds run backwards, and he stands at the last true clock.
func _undone() -> void:
	if rewinding:
		return
	rewinding = true
	spells.calm()
	_core_speed = -30.0
	ChronosManager.locked = true
	_anim.play("fall", 0.1)
	for i in 75:
		for j in 3:
			if not _trail.is_empty():
				global_transform = _trail.pop_back()
				_trail_safe.pop_back()
		await get_tree().physics_frame
	await GameManager.return_to_clock()
	ChronosManager.locked = false
	revived.emit()
