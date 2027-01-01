class_name CameraRig
extends Node3D
## Controlled third-person camera. Exploration by default; look_at_point() for puzzle moments.

@export var target: Node3D
@export var distance := 4.3
@export var height := 1.55
@export var sensitivity := 0.0023

var yaw := 0.0
var pitch := 0.10
var held := false

var _focus := Vector3.ZERO
var _focus_weight := 0.0
var _trauma := 0.0
var _smooth := Vector3.ZERO
var _reach := 4.3

@onready var camera: Camera3D = $Camera


func _ready() -> void:
	top_level = true
	_smooth = target.global_position
	if DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and not held:
		yaw -= event.relative.x * sensitivity
		pitch = clampf(pitch - event.relative.y * sensitivity, -0.95, 0.85)


func kick(amount: float) -> void:
	_trauma = maxf(_trauma, amount)


## Turns to show something important, then gives the camera back.
func look_at_point(point: Vector3, seconds: float) -> void:
	held = true
	_focus = point
	var tween := create_tween()
	tween.tween_property(self, "_focus_weight", 1.0, 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_interval(seconds)
	tween.tween_callback(func() -> void:
		var d := (point - camera.global_position).normalized()
		yaw = atan2(-d.x, -d.z)
		pitch = clampf(asin(d.y), -0.3, 0.5))
	tween.tween_property(self, "_focus_weight", 0.0, 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_callback(func() -> void: held = false)


func _process(delta: float) -> void:
	if not held:
		var stick := Vector2(Input.get_joy_axis(0, JOY_AXIS_RIGHT_X), Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y))
		if stick.length() > 0.18:
			yaw -= stick.x * 2.4 * delta
			pitch = clampf(pitch - stick.y * 1.7 * delta, -0.95, 0.85)
	_smooth = _smooth.lerp(target.global_position, 1.0 - exp(-12.0 * delta))
	var look := Basis.from_euler(Vector3(pitch, yaw, 0))
	var pivot := _smooth + Vector3.UP * height + look.x * 0.42
	# Keep the camera out of walls.
	var query := PhysicsRayQueryParameters3D.create(_smooth + Vector3.UP * height, pivot + look.z * (distance + 0.25), 1)
	query.exclude = [(target as CollisionObject3D).get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	var want := distance
	if hit:
		want = clampf(pivot.distance_to(hit.position) - 0.3, 0.7, distance)
	_reach = want if want < _reach else lerpf(_reach, want, 1.0 - exp(-4.0 * delta))
	var place := pivot + look.z * _reach
	place.y = maxf(place.y, _smooth.y + 0.22)
	_trauma = maxf(_trauma - delta * 1.1, 0.0)
	var t := Time.get_ticks_msec() * 0.001
	var shake := Vector3(sin(t * 41.0), sin(t * 53.0 + 1.0), 0) * _trauma * _trauma * 0.05
	var free := Transform3D(look, place + look * shake)
	if _focus_weight > 0.0:
		var aimed := free.looking_at(_focus, Vector3.UP)
		free.basis = Basis(Quaternion(free.basis).slerp(Quaternion(aimed.basis), _focus_weight))
	camera.global_transform = free
