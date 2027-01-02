class_name Door
extends Interactable
## A way to another place.

@export var to: StringName
@export var spawn: StringName = &"start"


func _ready() -> void:
	super()
	used.connect(func(_by: Player) -> void: GameManager.world.go_to(to, spawn))
