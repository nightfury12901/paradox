extends Node3D
## The two leaves of the bridge, as they move in the past.

signal lowered

@export var near_leaf: Node3D
@export var far_leaf: Node3D
@export var chains: Node3D
@export var winch_gear: Node3D
@export var raised_angle := 74.0

var _open := 1.0


func _ready() -> void:
	_pose(1.0)
	winch_gear.visible = TimelineManager.has_fact(&"gear_fitted")
	if TimelineManager.has_fact(&"lever_pulled"):
		_pose(0.0)
		TimelineManager.set_fact.call_deferred(&"bridge_lowered")
	TimelineManager.history_changed.connect(_on_history)


func _on_history(fact: StringName) -> void:
	if fact == &"gear_fitted":
		winch_gear.visible = true
	elif fact == &"lever_pulled":
		lower()


func lower() -> void:
	var tween := create_tween()
	tween.tween_method(_pose, 1.0, 0.0, 4.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_method(_pose, 0.0, 0.035, 0.14).set_ease(Tween.EASE_OUT)
	tween.tween_method(_pose, 0.035, 0.0, 0.16).set_ease(Tween.EASE_IN)
	tween.tween_callback(func() -> void:
		TimelineManager.set_fact(&"bridge_lowered")
		lowered.emit())


func _pose(amount: float) -> void:
	_open = amount
	near_leaf.rotation_degrees.x = raised_angle * amount
	far_leaf.rotation_degrees.x = raised_angle * amount
	winch_gear.rotation.z = amount * 22.0
