class_name TemporalEcho
extends AnimatableBody3D
## Elias, a few seconds ago. It presses plates and pulls levers for itself, by the same rules he obeys,
## and it comes apart if the world no longer allows what it remembers.

signal finished

@export var linger_seconds := 12.0

var take: EchoTake
var fading := false

var _step := 0
var _left := 0.0
var _anim: AnimationPlayer
var _meshes: Array[GeometryInstance3D] = []
var _clip: StringName
var _space := PhysicsShapeQueryParameters3D.new()


func _ready() -> void:
	_anim = find_child("AnimationPlayer", true, false)
	Player.prepare_clips(_anim)
	for mesh: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		mesh.material_override = preload("res://shaders/materials/echo.tres")
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_meshes.append(mesh)
	var body := CapsuleShape3D.new()
	body.radius = 0.2
	body.height = 1.1
	_space.shape = body
	_space.collision_mask = 1
	_left = linger_seconds
	global_transform = take.places[0]
	_show(1.0)


## 1 while replaying, then falling to 0 as the last moment wears out.
func life() -> float:
	return clampf(_left / linger_seconds, 0.0, 1.0)


func _physics_process(delta: float) -> void:
	if fading:
		return
	if _step < take.places.size():
		if not _possible(take.places[_step], take.grounded[_step]):
			fade("THE ECHO REMEMBERS A WAY THAT IS NO LONGER THERE.")
			return
		global_transform = take.places[_step]
		_play(take.clips[_step], take.speeds[_step])
		for action in take.actions:
			if action.step == _step and is_instance_valid(action.target):
				(action.target as Interactable).use_as_echo()
		for cast in take.casts:
			if cast.step == _step:
				CombatManager.cast_darts(self, cast.move, CombatManager.target, 0.5)
		_step += 1
	else:
		_play(&"idle", 1.0)
		_left -= delta
		if _left < 2.0:
			_show(maxf(_left / 2.0, 0.25))
		if _left <= 0.0:
			fade("")


func fade(reason: String) -> void:
	if fading:
		return
	fading = true
	collision_layer = 0
	if not reason.is_empty():
		GameManager.say(reason)
	finished.emit()
	var tween := create_tween()
	tween.tween_method(_show, 0.8, 0.0, 0.5)
	tween.tween_callback(queue_free)


func _possible(place: Transform3D, on_floor: bool) -> bool:
	var space := get_world_3d().direct_space_state
	_space.transform = Transform3D(Basis.IDENTITY, place.origin + Vector3.UP * 1.1)
	if not space.intersect_shape(_space, 1).is_empty():
		return false
	if not on_floor:
		return true
	var ray := PhysicsRayQueryParameters3D.create(place.origin + Vector3.UP * 0.5, place.origin + Vector3.DOWN * 0.7, 1)
	return not space.intersect_ray(ray).is_empty()


func _play(clip: StringName, speed: float) -> void:
	if clip != _clip and not clip.is_empty():
		_clip = clip
		_anim.play(clip, 0.2, speed)


func _show(amount: float) -> void:
	for mesh in _meshes:
		mesh.set_instance_shader_parameter("presence", amount)
