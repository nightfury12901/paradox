extends Node3D
## Lifts out of the way once something has happened.

@export var fact: StringName
@export var height := 3.3
@export var seconds := 2.2


func _ready() -> void:
	if TimelineManager.has_fact(fact):
		position.y += height
		return
	TimelineManager.history_changed.connect(_on_history)


func _on_history(f: StringName) -> void:
	if f == fact:
		TimelineManager.history_changed.disconnect(_on_history)
		create_tween().tween_property(self, "position:y", position.y + height, seconds).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
