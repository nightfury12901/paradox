class_name TemporalObject
extends Node3D
## Exists in some eras and not others, and may depend on what happened in the past.
## Put the models, lights and colliders for that state underneath it.

@export_flags("Past", "Present") var exists_in := 3
## Only exists if this has happened.
@export var needs_fact: StringName
## Stops existing once this has happened.
@export var unless_fact: StringName

var waiting := false
var active := true

var _geometry: Array[GeometryInstance3D] = []
var _bodies: Array[CollisionObject3D] = []
var _lights: Array[Light3D] = []


func _ready() -> void:
	_collect(self)
	TimelineManager.register(self)
	settle(TimelineManager.era)


func _exit_tree() -> void:
	TimelineManager.unregister(self)


## After something has been added underneath it or taken away.
func collect_again() -> void:
	_geometry.clear()
	_bodies.clear()
	_lights.clear()
	_collect(self)
	if not TimelineManager.shifting:
		settle(TimelineManager.era)


func exists(era: int) -> bool:
	if not exists_in & (1 << era):
		return false
	if not needs_fact.is_empty() and not TimelineManager.has_fact(needs_fact):
		return false
	return unless_fact.is_empty() or not TimelineManager.has_fact(unless_fact)


## Things underneath may have been broken or carried off since they were counted.
func _forget_lost() -> void:
	_geometry = _geometry.filter(func(x: Variant) -> bool: return is_instance_valid(x))
	_bodies = _bodies.filter(func(x: Variant) -> bool: return is_instance_valid(x))
	_lights = _lights.filter(func(x: Variant) -> bool: return is_instance_valid(x))


func settle(era: int) -> void:
	_forget_lost()
	waiting = false
	active = exists(era)
	visible = active
	_set_solid(active)
	_mask(0.0)
	for light in _lights:
		light.visible = true


func begin_shift(from: int, to: int) -> void:
	_forget_lost()
	var was := exists(from)
	var will := exists(to)
	if was == will:
		return
	waiting = true
	visible = true
	_mask(1.0 if will else -1.0)
	for light in _lights:
		light.visible = was


func wave_arrived(to: int) -> void:
	_forget_lost()
	waiting = false
	active = exists(to)
	_set_solid(active)
	for light in _lights:
		light.visible = active


func _collect(node: Node) -> void:
	for child in node.get_children():
		if child is TemporalObject:
			continue
		if child is GeometryInstance3D:
			_geometry.append(child)
		elif child is CollisionObject3D:
			_bodies.append(child)
		elif child is Light3D:
			_lights.append(child)
		_collect(child)


func _mask(value: float) -> void:
	for item in _geometry:
		item.set_instance_shader_parameter("era_show", value)


func _set_solid(solid: bool) -> void:
	for body in _bodies:
		body.process_mode = Node.PROCESS_MODE_INHERIT if solid else Node.PROCESS_MODE_DISABLED
