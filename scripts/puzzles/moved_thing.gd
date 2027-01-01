class_name MovedThing
extends Node3D
## Something heavy that Elias can push and pull in the past. Wherever he leaves it, it still stands there in the present,
## with the years on it. The spot is kept in the history, and so in the save.
## Only he decides where it goes: nothing is solved here, the place watches where it was left.

signal left_at(spot: Vector3)

@export var id: StringName
## The one that can be moved, in the past.
@export var then: AnimatableBody3D
@export var then_shape: CollisionShape3D
## The same thing, now.
@export var now: Node3D
@export var pace := 1.15

var held := false

var _box := BoxShape3D.new()


func _ready() -> void:
	then.sync_to_physics = false
	var whole := (then_shape.shape as BoxShape3D).size
	_box.size = whole - Vector3(0.03, 0.12, 0.03)
	if TimelineManager.places.has(id):
		_stand(TimelineManager.places[id])
	else:
		_stand(then.position)
	for handle: Interactable in then.find_children("*", "Interactable", true, false):
		handle.used.connect(func(by: Player) -> void: by.take_hold(self, handle))


func spot() -> Vector3:
	return then.position


func _stand(at: Vector3) -> void:
	then.position = at
	now.position = at


## Moves it by this much if there is room for it and for him. Returns whether it moved.
func shove(by: Vector3, who: Player) -> bool:
	var space := get_world_3d().direct_space_state
	var query := PhysicsShapeQueryParameters3D.new()
	query.collision_mask = 1
	query.exclude = [then.get_rid(), who.get_rid()]
	query.shape = _box
	query.transform = Transform3D(then.global_basis, then_shape.global_position + by + Vector3.UP * 0.05)
	if not space.intersect_shape(query, 1).is_empty():
		return false
	var body := CapsuleShape3D.new()
	body.radius = 0.24
	body.height = 1.5
	query.shape = body
	query.transform = Transform3D(Basis.IDENTITY, who.global_position + by + Vector3.UP * 0.95)
	if not space.intersect_shape(query, 1).is_empty():
		return false
	_stand(then.position + by)
	return true


func let_go() -> void:
	held = false
	TimelineManager.places[id] = then.position
	left_at.emit(then.position)
	SaveManager.save()
