class_name ClockPost
extends Interactable
## A clock that still goes. Setting himself by it makes him whole, and he comes back to it.


func _ready() -> void:
	super()
	used.connect(_on_used)


func _on_used(by: Player) -> void:
	CombatManager.heal()
	by.checkpoint = by.global_transform
	SaveManager.reached(GameManager.world.place.id, by.global_transform)
	Burst.at(get_tree().current_scene, global_position + Vector3.UP * 0.8, 18, 3.0)
	Sigil.draw(get_tree().current_scene, Transform3D(Basis(Vector3.RIGHT, -PI / 2), by.global_position + Vector3.UP * 0.05), 3.0, 0.5, 0.5, 1.0)
