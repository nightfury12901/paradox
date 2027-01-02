class_name Hammer
extends Node3D
## A steam hammer over the only way through. It is up for a moment and down for a long one; the Core can hold it up.

@export var head: AnimatableBody3D
@export var high := 3.1
@export var period := 2.4
@export var blow: MoveDefinition
## Half the anvil, either side of this.
@export var half := Vector2(1.6, 1.1)

var freeze_left := 0.0
var _phase := 0.0
var _struck := false
var _meshes: Array[GeometryInstance3D] = []


func _ready() -> void:
	add_to_group(&"freezable")
	head.sync_to_physics = false
	for mesh: GeometryInstance3D in head.find_children("*", "MeshInstance3D", true, false):
		_meshes.append(mesh)


## 0 on the anvil, 1 at the top.
func height() -> float:
	return head.position.y / high


func can_freeze() -> bool:
	return freeze_left <= 0.0 and is_visible_in_tree()


func freeze_point() -> Vector3:
	return head.global_position + Vector3.UP * 0.8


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
	if freeze_left > 0.0:
		freeze_left -= delta
		if freeze_left <= 0.0:
			unfreeze()
			ChronosManager.freeze_ended(self)
		return
	_phase = fposmod(_phase + delta / period, 1.0)
	# rises for half the beat, hangs a breath, falls all at once, and rests
	var y := smoothstep(0.0, 0.5, _phase) if _phase < 0.72 else 1.0 - pow(clampf((_phase - 0.72) / 0.08, 0.0, 1.0), 2.0)
	head.position.y = y * high
	if _phase > 0.80 and not _struck:
		_struck = true
		if GameManager.player and global_position.distance_to(GameManager.player.global_position) < 14.0 and is_visible_in_tree():
			GameManager.camera().kick(0.35)
			Sound.at("slam", global_position, 2.0)
			Burst.at(get_tree().current_scene, global_position + Vector3.UP * 0.3, 10, 4.0)
	elif _phase < 0.5:
		_struck = false
	if _phase > 0.72 and _phase < 0.86 and is_visible_in_tree():
		_catch()


func _catch() -> void:
	var player := GameManager.player
	var at := to_local(player.global_position)
	if absf(at.x) < half.x and absf(at.z) < half.y and at.y > -0.4 and at.y < head.position.y + 0.4 and not player.rewinding:
		if blow:
			player.spells.receive(global_position, blow)
		var out := signf(at.z) if at.z != 0.0 else 1.0
		player.global_position = to_global(Vector3(at.x, 0.05, out * (half.y + 0.7)))
