class_name Place
extends Node3D
## One loaded part of the world. Markers under "Spawns" say where a person may come in.

@export var id: StringName
@export var title := ""
## Falling below this calls him back.
@export var fall_limit := -11.0
## Rooms have no sky to light them: multiplies the era's ambient light.
@export var ambient := 1.0
## Its own two looks, past then present. Empty: the look of the Clockwork City.
@export var looks: Array[TimelineProfile] = []
## Which sky is drawn: 0 star chart, 1 drifting pages, 2 rain and tide, 3 a plan on blue paper, 4 nothing but rings.
@export var sky := 0
@export var music := &""


func spawn(named: StringName) -> Transform3D:
	var marker := get_node_or_null("Spawns/" + String(named)) as Node3D
	return marker.global_transform if marker else global_transform


## Whether he may shift from this spot: false where something stands in the other time.
func may_shift(_to: int, _at: Vector3) -> bool:
	return true


## Called once he stands here. first is false when a save is being opened.
func arrive(_player: Player, _first: bool) -> void:
	pass
