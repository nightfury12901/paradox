extends Node3D
## Masonry that came loose from its moment and never landed.

@export var height := 0.35
@export var turn := 2.5
@export var children_only := false

var _t := randf() * 20.0
var _items: Array[Node3D] = []
var _rest: Array[Transform3D] = []


func _ready() -> void:
	if children_only:
		for node in find_children("*", "MeshInstance3D", true, false):
			if String(node.name).begins_with("Adrift") or String(node.name).begins_with("Float"):
				_items.append(node)
	else:
		_items.append(self)
	for item in _items:
		_rest.append(item.transform)


func _process(delta: float) -> void:
	_t += delta
	for i in _items.size():
		var k := _t * 0.35 + i * 1.7
		var spin := Basis.from_euler(Vector3(sin(k * 0.7), sin(k * 0.5 + 1.0), cos(k * 0.6)) * deg_to_rad(turn))
		_items[i].transform = Transform3D(_rest[i].basis * spin, _rest[i].origin + Vector3.UP * sin(k) * height)
