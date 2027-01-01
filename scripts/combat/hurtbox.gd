class_name Hurtbox
extends Node3D
## The part of a body that can be struck: an upright capsule.

@export var radius := 0.42
@export var height := 1.9
@export var fighter: Fighter


func centre() -> Vector3:
	return global_position + Vector3.UP * height * 0.55


func in_play() -> bool:
	return can_process() and is_visible_in_tree() and not fighter.dead


## How far this body is from the segment a-b, measured to its surface. Negative is inside.
func distance_to_path(a: Vector3, b: Vector3) -> float:
	var low := global_position + Vector3.UP * radius
	var high := global_position + Vector3.UP * (height - radius)
	var pair := Geometry3D.get_closest_points_between_segments(a, b, low, high)
	return pair[0].distance_to(pair[1]) - radius
