extends Node3D
## A gate that lifts only while every plate is down at once, then locks open.

signal raised

@export var plates: Array[PressurePlate] = []
@export var fact: StringName = &"gate_raised"
@export var seen_fact: StringName = &"gate_seen"
@export var lift := 4.3
@export var temporal: TemporalObject

var _open := false
var _tween: Tween


func _ready() -> void:
	for plate in plates:
		plate.changed.connect(_on_plate)
	if TimelineManager.has_fact(fact):
		_open = true
		position.y = lift
		for plate in plates:
			plate.latched = true


func _on_plate(down: bool) -> void:
	if _open or not temporal.active:
		return
	var count := 0
	for plate in plates:
		count += int(plate.pressed)
	if _tween:
		_tween.kill()
	_tween = create_tween()
	if count == plates.size():
		_open = true
		for plate in plates:
			plate.latched = true
		_tween.tween_property(self, "position:y", lift, 2.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
		_tween.tween_callback(func() -> void: raised.emit())
		TimelineManager.set_fact(fact)
	elif count > 0:		# it strains, and shows what it would do
		_tween.tween_property(self, "position:y", 0.32, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		if down:
			TimelineManager.set_fact(seen_fact)
	else:
		_tween.tween_property(self, "position:y", 0.0, 0.18).set_ease(Tween.EASE_IN)
