class_name Place
extends Node3D
## One loaded part of the world. Markers under "Spawns" say where a person may come in.

@export var id: StringName
@export var title := ""
## Falling below this calls him back.
@export var fall_limit := -11.0
## Rooms have no sky to light them: multiplies the era's ambient light.
@export var ambient := 1.0


func spawn(named: StringName) -> Transform3D:
	var marker := get_node_or_null("Spawns/" + String(named)) as Node3D
	return marker.global_transform if marker else global_transform


## Whether he may shift from this spot: false where something stands in the other time.
func may_shift(_to: int, _at: Vector3) -> bool:
	return true


## Called once he stands here. first is false when a save is being opened.
func arrive(_player: Player, _first: bool) -> void:
	pass
