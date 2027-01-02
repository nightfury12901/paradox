class_name CameraRig
extends Node3D
## Controlled third-person camera. Exploration by default; look_at_point() for puzzle moments.

signal dazzle

@export var target: Node3D
@export var distance := 4.3
@export var height := 1.55
@export var sensitivity := 0.0023

var yaw := 0.0
var pitch := 0.10
var held := false
## Slow turning by itself, for the title page.
var drift := 0.0
## Above 0 the picture follows yaw and pitch softly, for filming.
var soft := 0.0

var _shown := Vector2.ZERO
var _focus := Vector3.ZERO
var _focus_weight := 0.0
var _trauma := 0.0
var _smooth := Vector3.ZERO
var _reach := 4.3
var _away := 0.0
## 1 while he moves something heavy: the camera steps aside so that it can be seen past him.
var _aside := 0.0
## Seconds it goes on standing aside.
var step_aside := 0.0

## A talk: whose face is looked at, over whose shoulder.
var _face: Node3D
var _from: Node3D
var _close := 0.0

@onready var camera: Camera3D = $Camera


func _ready() -> void:
	top_level = true
	_smooth = target.global_position
	if DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and CombatManager.target and not held:
		pitch = clampf(pitch - event.relative.y * sensitivity * 0.5, -0.6, 0.5)
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and not held:
		yaw -= event.relative.x * sensitivity
		pitch = clampf(pitch - event.relative.y * sensitivity, -0.95, 0.85)


## Puts the camera behind him at once.
func snap(to_yaw: float) -> void:
	yaw = to_yaw
	_smooth = target.global_position
	_reach = distance
	_shown = Vector2(pitch, yaw)


## Whether a point is somewhere in front of the lens.
func looks_at(point: Vector3) -> bool:
	return (point - camera.global_position).normalized().dot(-camera.global_basis.z) > 0.35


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


func converse(face: Node3D, from: Node3D) -> void:
	_face = face
	_from = from
	held = true


func stop_conversing() -> void:
	_from = null
	held = false


func _process(delta: float) -> void:
	if not held:
		var stick := Vector2(Input.get_joy_axis(0, JOY_AXIS_RIGHT_X), Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y))
		if stick.length() > 0.18:
			yaw -= stick.x * 2.4 * delta
			pitch = clampf(pitch - stick.y * 1.7 * delta, -0.95, 0.85)
	yaw += drift * delta
	# In a fight the camera stands back and keeps both of them in the picture.
	var foe := CombatManager.target
	_away = lerpf(_away, 1.0 if CombatManager.in_fight else 0.0, 1.0 - exp(-2.5 * delta))
	if foe and not held:
		var to := foe.global_position - target.global_position
		if Vector2(to.x, to.z).length() > 0.6:
			yaw = lerp_angle(yaw, atan2(-to.x, -to.z) + 0.05, 1.0 - exp(-5.0 * delta))
		pitch = lerpf(pitch, clampf(-0.13 + to.y * 0.06, -0.4, 0.4), 1.0 - exp(-1.6 * delta))
	step_aside = maxf(step_aside - delta, 0.0)
	_aside = lerpf(_aside, 1.0 if step_aside > 0.0 or (target is Player and target._hold) else 0.0, 1.0 - exp(-3.0 * delta))
	_smooth = _smooth.lerp(target.global_position, 1.0 - exp(-12.0 * delta))
	var ease_by := 1.0 - exp(-soft * delta) if soft > 0.0 else 1.0
	_shown = Vector2(lerpf(_shown.x, pitch, ease_by), lerp_angle(_shown.y, yaw, ease_by))
	var look := Basis.from_euler(Vector3(_shown.x, _shown.y, 0))
	var pivot := _smooth + Vector3.UP * (height + 0.55 * _aside) + look.x * lerpf(lerpf(0.42, 1.0, _away), 1.5, _aside)
	# Keep the camera out of walls.
	var query := PhysicsRayQueryParameters3D.create(_smooth + Vector3.UP * height, pivot + look.z * (distance + _away * -0.2 + 0.25), 1)
	query.exclude = [(target as CollisionObject3D).get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	var far := distance + _away * -0.2
	var want := far
	if hit:
		want = clampf(pivot.distance_to(hit.position) - 0.3, 0.7, far)
	_reach = want if want < _reach else lerpf(_reach, want, 1.0 - exp(-4.0 * delta))
	var place := pivot + look.z * _reach
	place.y = maxf(place.y, _smooth.y + 0.22)
	_trauma = maxf(_trauma - delta * 1.1, 0.0)
	var t := Time.get_ticks_msec() * 0.001
	var shake := Vector3(sin(t * 41.0), sin(t * 53.0 + 1.0), 0) * _trauma * _trauma * 0.05
	var free := Transform3D(look, place + look * shake)
	if _focus_weight > 0.0:
		var aimed := free.looking_at(_focus, Vector3.UP)
		var ahead := Basis(Quaternion(free.basis).slerp(Quaternion(aimed.basis), _focus_weight))
		free = free.looking_at(free.origin - ahead.z, Vector3.UP)		# level: the blend alone would tip the horizon
	_close = move_toward(_close, 1.0 if _from else 0.0, delta * 1.3)
	if _close > 0.0 and is_instance_valid(_face):
		var at := _face.global_position
		var mine := target.global_position + Vector3.UP * 1.6
		var back := (mine - at)
		back.y = 0.0
		back = back.normalized()
		var side := back.cross(Vector3.UP)
		var eye := mine + back * 1.15 + side * 0.85 + Vector3.UP * 0.18
		var ray := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(mine, eye + (eye - mine).normalized() * 0.25, 1))
		if ray:
			eye = ray.position - (eye - mine).normalized() * 0.25
		var two := Transform3D(Basis.IDENTITY, eye).looking_at(at.lerp(mine, 0.18) + Vector3.DOWN * 0.12)
		free = free.interpolate_with(two, smoothstep(0.0, 1.0, _close))
	camera.global_transform = free
	_see_past()


## Whoever gets between the lens and him in a fight is left out of the picture, all but the shadow.
func _see_past() -> void:
	var eye := camera.global_position
	var him := target.global_position + Vector3.UP * 1.3
	for enemy in CombatManager.everyone():
		if not is_instance_valid(enemy) or enemy.definition.small:
			continue
		var line := him - eye
		var to := enemy.global_position + Vector3.UP * 1.3 - eye
		var along := clampf(to.dot(line) / line.length_squared(), 0.0, 1.0)
		var off := to - line * along
		off.y *= 0.3
		var blocks := along < 0.72 and off.length() < enemy.definition.girth + 0.75
		if enemy.get_meta(&"blocks", false) != blocks:
			enemy.set_meta(&"blocks", blocks)
			for m: GeometryInstance3D in enemy.find_children("*", "MeshInstance3D", true, false):
				m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY if blocks else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
