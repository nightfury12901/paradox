class_name Player
extends CharacterBody3D
## Elias: walking, using things, shifting era, and being rewound when he falls.

signal focus_changed(target: Interactable)
signal rewind_target_changed(target: TemporalRecorder)

const WALK := 2.0
const RUN := 4.6
const REACH := 2.3
const FALL_LIMIT := -11.0
const HISTORY := 420

@export var camera: CameraRig
@export var model: Node3D

var busy := false
var rewinding := false
var focus: Interactable
var rewind_target: TemporalRecorder

var _anim: AnimationPlayer
var _skeleton: Skeleton3D
var _core_ring := -1
var _core_hand := -1
var _core_angle := 0.0
var _core_speed := 0.4
var _clip_speed := 1.0
var _trail: Array[Transform3D] = []
var _trail_safe: Array[bool] = []
var _touching: Array[Interactable] = []
var _gear_in_hand: Node3D

@onready var echoes: EchoRecorder = $EchoRecorder
@onready var _sensor: Area3D = $Sensor


func _ready() -> void:
	GameManager.player = self
	_anim = model.find_child("AnimationPlayer", true, false)
	_skeleton = model.find_child("Skeleton3D", true, false)
	_core_ring = _skeleton.find_bone("core_ring")
	_core_hand = _skeleton.find_bone("core_hand")
	for clip in ["idle", "walk", "run", "fall"]:
		_anim.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
	_anim.playback_default_blend_time = 0.22
	_anim.play("idle")
	_sensor.area_entered.connect(func(a: Area3D) -> void: if a is Interactable: _touching.append(a))
	_sensor.area_exited.connect(func(a: Area3D) -> void: _touching.erase(a))
	_gear_in_hand = model.find_child("CarriedGear", true, false)
	GameManager.carried_changed.connect(_on_carried)
	_on_carried(GameManager.carried)


func _on_carried(item: StringName) -> void:
	if _gear_in_hand:
		_gear_in_hand.visible = item == &"winch_gear"


func _unhandled_input(event: InputEvent) -> void:
	if busy or rewinding:
		return
	if event.is_action_pressed("chronos"):
		shift_era()
	elif event.is_action_pressed("interact") and focus:
		interact(focus)
	elif event.is_action_pressed("rewind") and rewind_target:
		rewind_object(rewind_target)
	elif event.is_action_pressed("echo") and is_on_floor():
		echoes.toggle()


func shift_era() -> void:
	if not is_on_floor() or not ChronosManager.can_shift():
		return
	busy = true
	_anim.play("shift", 0.12)
	_core_speed = 14.0
	await get_tree().create_timer(0.34).timeout
	ChronosManager.shift(global_position + Vector3.UP * 1.3)
	camera.kick(0.5)
	await get_tree().create_timer(0.75).timeout
	busy = false


func rewind_object(target: TemporalRecorder) -> void:
	if not target.rewind():
		return
	busy = true
	_anim.play("shift", 0.12)
	_core_speed = -18.0
	camera.kick(0.35)
	await get_tree().create_timer(0.7).timeout
	busy = false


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
	_anim.play("idle")


func interact(target: Interactable) -> void:
	busy = true
	var to := target.global_position - global_position
	var yaw := atan2(-to.x, -to.z)
	create_tween().tween_property(self, "rotation:y", rotation.y + angle_difference(rotation.y, yaw), 0.2)
	var clip := target.animation if target.satisfied() else &"interact"
	_anim.play(clip, 0.15)
	await get_tree().create_timer(target.acts_at).timeout
	echoes.note_interaction(target)
	target.use(self)
	await get_tree().create_timer(maxf(_anim.get_animation(clip).length - target.acts_at - 0.2, 0.1)).timeout
	busy = false


func _physics_process(delta: float) -> void:
	if rewinding:
		return
	var input := Vector2.ZERO if busy else Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var wish := (Basis(Vector3.UP, camera.yaw) * Vector3(input.x, 0, input.y)).limit_length()
	var top := RUN if Input.is_action_pressed("run") else WALK
	var flat := Vector3(velocity.x, 0, velocity.z).move_toward(wish * top, delta * (15.0 if wish else 20.0))
	velocity = Vector3(flat.x, velocity.y - 20.0 * delta if not is_on_floor() else -1.0, flat.z)
	if wish.length() > 0.1:
		var yaw := atan2(-wish.x, -wish.z)
		rotation.y = lerp_angle(rotation.y, yaw, 1.0 - exp(-11.0 * delta))
	move_and_slide()
	_remember()
	_animate(flat.length())
	echoes.record(_anim.current_animation, _clip_speed)
	_find_focus()
	_find_rewind()
	if global_position.y < FALL_LIMIT:
		_rewind()


func _animate(speed: float) -> void:
	if busy:
		return
	if not is_on_floor() and velocity.y < -3.0:
		_move_clip("fall", 1.0)
	elif speed > 3.0:
		_move_clip("run", speed / RUN)
	elif speed > 0.25:
		_move_clip("walk", clampf(speed / WALK, 0.6, 1.5))
	else:
		_move_clip("idle", 1.0)


func _move_clip(clip: StringName, speed: float) -> void:
	_clip_speed = speed
	_anim.play(clip, -1, speed)


func _process(delta: float) -> void:
	_core_speed = lerpf(_core_speed, 0.4, 1.0 - exp(-1.6 * delta))
	_core_angle += _core_speed * delta
	_skeleton.set_bone_pose_rotation(_core_ring, _skeleton.get_bone_rest(_core_ring).basis.get_rotation_quaternion() * Quaternion(Vector3.UP, _core_angle))
	_skeleton.set_bone_pose_rotation(_core_hand, _skeleton.get_bone_rest(_core_hand).basis.get_rotation_quaternion() * Quaternion(Vector3.UP, -_core_angle * 0.37))


func _find_focus() -> void:
	var best: Interactable = null
	var score := INF
	if not busy:
		for item in _touching:
			if not item.available():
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
	var found := null if busy else ChronosManager.rewind_target(global_position)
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
	reset_physics_interpolation()
	rewinding = false
