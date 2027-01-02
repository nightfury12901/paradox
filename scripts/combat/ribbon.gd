class_name Ribbon
extends MeshInstance3D
## A stroke of gold that follows a moving point and thins away behind it.

var width := 0.08
var life := 0.2
## Alpha 0 leaves it gold.
var colour := Color(0, 0, 0, 0)

var _points: PackedVector3Array = []
var _ages: PackedFloat32Array = []
var _ending := false
var _im := ImmediateMesh.new()


func _ready() -> void:
	mesh = _im
	top_level = true
	global_transform = Transform3D.IDENTITY
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	material_override = preload("res://shaders/materials/ribbon.tres")
	set_instance_shader_parameter("dye", colour)
	custom_aabb = AABB(Vector3.ONE * -500, Vector3.ONE * 1000)


func add(point: Vector3) -> void:
	_points.append(point)
	_ages.append(0.0)


func dye(with: Color) -> void:
	colour = with
	set_instance_shader_parameter("dye", with)


func finish() -> void:
	_ending = true


func _process(delta: float) -> void:
	for i in _ages.size():
		_ages[i] += delta
	while not _ages.is_empty() and _ages[0] > life:
		_ages.remove_at(0)
		_points.remove_at(0)
	_im.clear_surfaces()
	if _points.size() < 2:
		if _ending and _points.is_empty():
			queue_free()
		return
	var cam := get_viewport().get_camera_3d()
	if not cam:
		return
	_im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in _points.size():
		var along := _points[mini(i + 1, _points.size() - 1)] - _points[maxi(i - 1, 0)]
		var k := 1.0 - _ages[i] / life
		var side := along.cross(cam.global_position - _points[i]).normalized() * width * k * 0.5
		_im.surface_set_color(Color(k, k, k, k))
		_im.surface_set_uv(Vector2(float(i) / _points.size(), 0))
		_im.surface_add_vertex(_points[i] + side)
		_im.surface_set_uv(Vector2(float(i) / _points.size(), 1))
		_im.surface_add_vertex(_points[i] - side)
	_im.surface_end()
