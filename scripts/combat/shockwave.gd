class_name Shockwave
extends MeshInstance3D
## A ring that runs out along the ground. It is dodged through, or jumped.

var move: MoveDefinition
var colour := Color(1.0, 0.6, 0.2)
var speed := 9.5

var _r := 0.8
var _hit := false
var _paint := StandardMaterial3D.new()


static func spread(at: Vector3, move: MoveDefinition, colour: Color, speed := 9.5) -> void:
	var s := Shockwave.new()
	s.move = move
	s.colour = colour
	s.speed = speed
	GameManager.get_tree().current_scene.add_child(s)
	s.global_position = at + Vector3.UP * 0.12
	GameManager.camera().kick(0.6)


func _ready() -> void:
	var t := TorusMesh.new()
	t.inner_radius = 0.90
	t.outer_radius = 1.0
	t.rings = 64
	t.ring_segments = 4
	mesh = t
	_paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_paint.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_paint.disable_fog = true
	material_override = _paint
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _physics_process(delta: float) -> void:
	_r += speed * delta * CombatManager.clock
	scale = Vector3(_r, 2.4, _r)
	_paint.albedo_color = Color(colour, clampf(1.3 * (1.0 - _r / move.reach), 0.0, 1.0))
	var who := GameManager.player
	var to := who.global_position - global_position
	if not _hit and absf(Vector2(to.x, to.z).length() - _r) < 0.45 and to.y < 0.35 and to.y > -1.5:
		_hit = true
		who.spells.receive(global_position, move)
	if _r > move.reach:
		queue_free()
