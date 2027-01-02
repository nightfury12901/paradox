class_name Turntable
extends Node3D
## Something long that turns on a pin. In the past a wheel sends it round its stops; in the present it lies as it was last left.

signal turned(stop: int)

@export var then: Node3D
@export var now: Node3D
@export var wheel: Interactable
@export var degrees: PackedFloat32Array = [0.0, 45.0, 90.0]
## One for each stop; empty where there is nothing to say of it.
@export var facts: Array[StringName] = []
@export var words: PackedStringArray = []
@export var look := Vector3.ZERO

var stop := 0
var _tween: Tween


func _ready() -> void:
	for i in facts.size():
		if not facts[i].is_empty() and TimelineManager.has_fact(facts[i]):
			stop = i
	then.rotation.y = deg_to_rad(degrees[stop])
	now.rotation.y = then.rotation.y
	wheel.used.connect(func(_by: Player) -> void: next())


func next() -> void:
	if not facts[stop].is_empty():
		TimelineManager.clear_fact(facts[stop])
	stop = (stop + 1) % degrees.size()
	if not facts[stop].is_empty():
		TimelineManager.set_fact(facts[stop])
	now.rotation.y = deg_to_rad(degrees[stop])
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(then, "rotation:y", deg_to_rad(degrees[stop]), 1.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	if stop < words.size():
		GameManager.say(words[stop], 5.5)
	GameManager.camera().look_at_point(look, 1.9)
	turned.emit(stop)
