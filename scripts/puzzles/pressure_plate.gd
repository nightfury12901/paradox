class_name PressurePlate
extends Area3D
## Goes down under Elias or an echo of him.

signal changed(pressed: bool)

@export var top: Node3D
@export var lamp: GeometryInstance3D

var pressed := false
## Stays down for good once its work is done.
var latched := false


func _ready() -> void:
	collision_layer = 0
	collision_mask = 4 | 8
	_light(0.12)


func _physics_process(_delta: float) -> void:
	var now := latched or not get_overlapping_bodies().is_empty()
	if now == pressed:
		return
	pressed = now
	var tween := create_tween().set_parallel()
	tween.tween_property(top, "position:y", -0.055 if now else 0.0, 0.12)
	tween.tween_method(_light, 0.12 if now else 1.0, 1.0 if now else 0.12, 0.2)
	changed.emit(now)


func _light(amount: float) -> void:
	lamp.set_instance_shader_parameter("flicker", amount)
