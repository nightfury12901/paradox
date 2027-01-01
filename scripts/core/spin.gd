extends Node3D
## Turns a gear. `stall` makes it strain and slip back instead, as the broken ones do.

@export var axis := Vector3.BACK
@export var degrees_per_second := 12.0
@export var stall := false

var _t := randf() * 9.0
var _rest: Basis


func _ready() -> void:
	_rest = basis


func _process(delta: float) -> void:
	_t += delta
	var angle := deg_to_rad(degrees_per_second) * _t
	if stall:
		var beat := fposmod(_t, 2.0)
		angle = deg_to_rad(4.0) * (smoothstep(0.0, 0.12, beat) - smoothstep(0.12, 0.7, beat))
	basis = _rest * Basis(axis, angle)
