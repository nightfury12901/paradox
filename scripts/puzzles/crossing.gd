class_name Crossing
extends Area3D
## Sets a fact when he comes this way, and keeps the place for him.

@export var fact: StringName
@export var says := ""
@export var present_only := true


func _ready() -> void:
	collision_layer = 0
	collision_mask = 4
	body_entered.connect(_on_entered)


func _on_entered(body: Node3D) -> void:
	if not body is Player or TimelineManager.has_fact(fact) or (body as Player).rewinding:
		return
	if present_only and TimelineManager.era != TimelineManager.Era.PRESENT:
		return
	TimelineManager.set_fact(fact)
	GameManager.say(says, 5.0)
	var p := body as Player
	p.checkpoint = p.global_transform
	SaveManager.reached(GameManager.world.place.id, p.global_transform)
