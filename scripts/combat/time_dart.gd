class_name TimeDart
extends Node3D
## A stolen second, thrown. It bends a little towards what it was meant for and is checked along its whole path,
## so it cannot pass through anything between two frames.

const SPEED := 24.0
const TURN := 7.0
const GIRTH := 0.14

var move: MoveDefinition
var share := 1.0
var target: Enemy
var reach := 15.0

var _dir := Vector3.FORWARD
var _gone := 0.0
var _ribbon: Ribbon


func _ready() -> void:
	var mesh := MeshInstance3D.new()
	mesh.mesh = preload("res://resources/abilities/dart.tres")
	mesh.rotation.x = -PI / 2
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mesh)
	_ribbon = Ribbon.new()
	_ribbon.width = 0.07
	_ribbon.life = 0.16
	get_parent().add_child(_ribbon)


func aim(dir: Vector3) -> void:
	_dir = dir.normalized()
	if is_instance_valid(target):
		var d := (target.hurtbox.centre() - global_position).normalized()
		_dir = _dir.slerp(d, 0.7)
	look_at(global_position + _dir, Vector3.UP if absf(_dir.y) < 0.98 else Vector3.RIGHT)


func _physics_process(delta: float) -> void:
	if is_instance_valid(target) and target.in_play():
		var want := (target.hurtbox.centre() - global_position).normalized()
		if want.dot(_dir) > 0.2:
			_dir = _dir.slerp(want, clampf(TURN * delta, 0.0, 1.0)).normalized()
	var from := global_position
	var to := from + _dir * SPEED * delta
	var ray := PhysicsRayQueryParameters3D.create(from, to, 1)
	var wall := get_world_3d().direct_space_state.intersect_ray(ray)
	if wall:
		to = wall.position
	for enemy in CombatManager.standing():
		if enemy.hurtbox.distance_to_path(from, to) <= GIRTH:
			enemy.take_hit(from, move, share * (1.0 if _gone < 9.0 else 0.5))
			_end(to)
			return
	global_position = to
	_ribbon.add(to)
	_gone += SPEED * delta
	look_at(global_position + _dir, Vector3.UP if absf(_dir.y) < 0.98 else Vector3.RIGHT)
	if wall or _gone > reach:
		_end(to)


func _end(at: Vector3) -> void:
	Burst.at(get_parent(), at, 7, 2.6)
	_ribbon.finish()
	queue_free()
