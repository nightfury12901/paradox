class_name Sigil
extends MeshInstance3D
## A clock face drawn in gold in the air, or on the ground, in the time it takes to say it.


static func draw(parent: Node, place: Transform3D, size: float, appear: float, stay: float, turn := 0.0, colour := Color(0, 0, 0, 0)) -> Sigil:
	var s := Sigil.new()
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE * size
	s.mesh = quad
	s.material_override = preload("res://shaders/materials/sigil.tres")
	s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	s.set_instance_shader_parameter("dye", colour)
	parent.add_child(s)
	s.global_transform = place
	var t := s.create_tween()
	t.tween_method(s._reveal, 0.0, 1.0, appear)
	t.tween_interval(stay)
	t.tween_method(s._reveal, 1.0, 2.0, 0.35)
	t.tween_callback(s.queue_free)
	if turn != 0.0:
		s.create_tween().tween_property(s, "rotation:z", s.rotation.z + turn, appear + stay + 0.35)
	s._reveal(0.0)
	return s


func _reveal(v: float) -> void:
	set_instance_shader_parameter("reveal", v)
