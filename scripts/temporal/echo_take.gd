class_name EchoTake
extends RefCounted
## One recording: where Elias was at every physics step, and what he used.

var era := 0
var places: Array[Transform3D] = []
var grounded: Array[bool] = []
var clips: Array[StringName] = []
var speeds: Array[float] = []
## {"step": int, "target": Interactable}
var actions: Array[Dictionary] = []


func add(place: Transform3D, on_floor: bool, clip: StringName, speed: float) -> void:
	places.append(place)
	grounded.append(on_floor)
	clips.append(clip)
	speeds.append(speed)


func seconds() -> float:
	return places.size() / float(Engine.physics_ticks_per_second)
