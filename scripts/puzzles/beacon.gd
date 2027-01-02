class_name Beacon
extends MeshInstance3D
## A thread of gold standing over a place, for someone who has looked long enough.

var over: Node3D

var _paint := StandardMaterial3D.new()


func _ready() -> void:
	var c := CylinderMesh.new()
	c.top_radius = 0.03
	c.bottom_radius = 0.10
	c.height = 7.0
	c.radial_segments = 8
	mesh = c
	top_level = true
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_paint.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_paint.disable_fog = true
	_paint.no_depth_test = true
	material_override = _paint


func _process(_delta: float) -> void:
	if is_instance_valid(over):
		global_position = over.global_position + Vector3.UP * 3.9
	_paint.albedo_color = Color(1.0, 0.74, 0.3, 0.30 + 0.16 * sin(Time.get_ticks_msec() * 0.004))
