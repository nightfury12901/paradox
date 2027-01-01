extends Node3D
## Keeps one named piece of a shared model and drops the rest.

@export var keep := ""


func _enter_tree() -> void:
	for piece in $Parts.get_children():
		if piece.name != keep:
			piece.free()
