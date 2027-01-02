class_name Shot
extends Node3D
## Something thrown at Elias: a page, a harpoon, a splinter of an hour. He can step through it or cut it out of the air.

const GIRTH := 0.42

static var _all: Array[Shot] = []

var move: MoveDefinition
var colour := Color(1.0, 0.5, 0.3)
var speed := 11.5
var bend := 1.1
var waits := 0.0
var size := 1.0

var _dir := Vector3.FORWARD
var _gone := 0.0
var _mesh := MeshInstance3D.new()
var _ribbon: Ribbon


func _ready() -> void:
	_all.append(self)
	_mesh.mesh = preload("res://resources/abilities/dart.tres")
	_mesh.rotation.x = -PI / 2
	_mesh.scale = Vector3(1.9, 1.1, 1.9) * size
	_mesh.material_override = TimeDart._paint(colour)
	_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_mesh)
	_ribbon = Ribbon.new()
	_ribbon.width = 0.16 * size
	_ribbon.life = 0.22
	_ribbon.colour = Color(colour, 1.0)
	get_parent().add_child(_ribbon)


func _exit_tree() -> void:
	_all.erase(self)


func throw(dir: Vector3) -> void:
	_dir = dir.normalized()
	look_at(global_position + _dir, Vector3.UP if absf(_dir.y) < 0.98 else Vector3.RIGHT)


static func cut_down(at: Vector3, radius: float) -> void:
	for s in _all.duplicate():
		if is_instance_valid(s) and s.waits <= 0.0 and s.global_position.distance_to(at) < radius:
			CombatManager.add_tension(5.0)
			s.end()


static func clear_all() -> void:
	for s in _all.duplicate():
		if is_instance_valid(s):
			s.end()


func _physics_process(delta: float) -> void:
	var d := delta * CombatManager.clock
	var who := GameManager.player
	var goal := who.global_position + Vector3.UP * 1.1
	if waits > 0.0:		# it hangs where it was drawn until its turn comes
		waits -= d
		throw(goal - global_position)
		return
	var want := (goal - global_position).normalized()
	if want.dot(_dir) > 0.3 and _gone < 9.0:
		_dir = _dir.slerp(want, clampf(bend * d, 0.0, 1.0)).normalized()
	var from := global_position
	var to := from + _dir * speed * d
	var wall := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from, to, 1))
	global_position = wall.position if wall else to
	_ribbon.add(global_position)
	_gone += speed * d
	var near := Geometry3D.get_closest_point_to_segment(goal, from, global_position)
	if near.distance_to(goal) < GIRTH + 0.1:
		if who.spells.receive(from, move):
			end()
			return
	if wall or _gone > move.reach:
		end()


func end() -> void:
	Burst.at(get_parent(), global_position, 9, 3.2, 1.2, Color(colour, 1.0))
	_ribbon.finish()
	queue_free()
