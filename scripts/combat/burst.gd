class_name Burst
extends RefCounted
## Gold leaf struck off something. What leaves an enemy is springs, paper or light; never blood.


static func at(parent: Node, point: Vector3, count := 12, speed := 4.0, size := 1.0, colour := Color(0, 0, 0, 0)) -> void:
	var p := CPUParticles3D.new()
	p.mesh = preload("res://resources/abilities/spark.tres")
	p.amount = count
	p.one_shot = true
	p.explosiveness = 1.0
	p.lifetime = 0.45
	p.direction = Vector3.UP
	p.spread = 180.0
	p.initial_velocity_min = speed * 0.4
	p.initial_velocity_max = speed
	p.gravity = Vector3(0, -7, 0)
	p.scale_amount_min = 0.4 * size
	p.scale_amount_max = 1.3 * size
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.set_instance_shader_parameter("dye", colour)
	parent.add_child(p)
	p.global_position = point
	p.emitting = true
	p.get_tree().create_timer(1.0, false).timeout.connect(p.queue_free)
