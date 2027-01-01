class_name Pendulum
extends Node3D
## The tower's great pendulum: two rods and a maintenance step between them, which stays level as it swings.
## Too quick to board while it runs; the Core can hold it still.

@export var step: AnimatableBody3D
@export var rods: Node3D
@export var length := 12.85
@export var reach_degrees := 17.7
@export var period := 3.6
## It runs once this has happened. Empty: see running.
@export var needs_fact: StringName
@export var running := false

var freeze_left := 0.0

var _phase := 0.0
var _amount := 0.0
var _meshes: Array[GeometryInstance3D] = []


func _ready() -> void:
	add_to_group(&"freezable")
	for mesh: GeometryInstance3D in find_children("*", "MeshInstance3D", true, false):
		_meshes.append(mesh)
	if TimelineManager.has_fact(needs_fact):
		running = true
		_amount = 1.0
	TimelineManager.history_changed.connect(func(f: StringName) -> void:
		if f == needs_fact and TimelineManager.has_fact(f): running = true)
	_pose()


## -1 to 1: how far along its swing, +1 on its own +X side.
func swing() -> float:
	return sin(_phase) * _amount


func can_freeze() -> bool:
	return running and freeze_left <= 0.0


func freeze_point() -> Vector3:
	return step.global_position


func freeze(seconds: float) -> void:
	freeze_left = seconds
	_gild(1.0)


func unfreeze() -> void:
	freeze_left = 0.0
	_gild(0.0)


func _gild(v: float) -> void:
	for mesh in _meshes:
		mesh.set_instance_shader_parameter("held", v)


func _physics_process(delta: float) -> void:
	if not running:
		return
	if freeze_left > 0.0:
		freeze_left -= delta
		if freeze_left <= 0.0:
			unfreeze()
			ChronosManager.freeze_ended(self)
		return
	_phase = fposmod(_phase + delta * TAU / period, TAU)
	_amount = move_toward(_amount, 1.0, delta * 0.16)
	_pose()


func _pose() -> void:
	var a := deg_to_rad(reach_degrees) * swing()
	rods.rotation.z = a
	step.position = Vector3(sin(a) * length, -cos(a) * length, 0)
