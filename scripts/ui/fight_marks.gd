extends Control
## What a fight needs on the glass: who is marked, the gold glint that says "now", and the lantern in the eyes.

const BONE := Color(0.93, 0.90, 0.84)
const GOLD := Color(1.0, 0.74, 0.30)
const INK := Color(0.045, 0.04, 0.045)

var _glints: Array[Dictionary] = []
var _dazzle := 0.0
var _hurt := 0.0
var _slow := 0.0
var _font: Font = preload("res://assets/fonts/paradox_scratch.ttf")


func _ready() -> void:
	CombatManager.glint.connect(func(e: Enemy) -> void: _glints.append({"who": e, "t": 0.0}))
	GameManager.player.camera.dazzle.connect(func() -> void: _dazzle = 1.0)
	GameManager.player.spells.hurt.connect(func() -> void: _hurt = 1.0)


func _process(delta: float) -> void:
	_dazzle = maxf(_dazzle - delta * 1.1, 0.0)
	_hurt = maxf(_hurt - delta * 2.2, 0.0)
	_slow = move_toward(_slow, 1.0 if CombatManager.clock < 0.9 else 0.0, delta * 6.0)
	for g in _glints:
		g.t += delta * CombatManager.clock
	_glints = _glints.filter(func(g: Dictionary) -> bool: return g.t < 0.42)
	queue_redraw()


func _on_glass(point: Vector3) -> Vector2:
	var cam := get_viewport().get_camera_3d()
	return Vector2.INF if not cam or cam.is_position_behind(point) else cam.unproject_position(point)


## The same, but what is off the picture is shown at its edge.
func _in_sight(point: Vector3) -> Vector2:
	var p := _on_glass(point)
	var frame := Rect2(Vector2.ZERO, size).grow(-46.0)
	if p != Vector2.INF and frame.has_point(p):
		return p
	var cam := get_viewport().get_camera_3d()
	if not cam:
		return Vector2.INF
	var local := cam.global_transform.affine_inverse() * point
	var d := Vector2(local.x, -local.y * 0.4).normalized()
	var k := minf(frame.size.x * 0.5 / maxf(absf(d.x), 0.001), frame.size.y * 0.5 / maxf(absf(d.y), 0.001))
	return size * 0.5 + d * k


func _draw() -> void:
	if _slow > 0.0:		# ruled edges: time is being held back
		for i in 9:
			var k := i * 7.0 + 6.0
			draw_rect(Rect2(Vector2.ONE * k, size - Vector2.ONE * k * 2.0), Color(GOLD, 0.34 * _slow * (1.0 - i / 9.0)), false, 1.4)
	if _hurt > 0.0:
		for i in 26:
			var y := size.y * (i + 0.5) / 26.0
			var w := (120.0 + 90.0 * sin(i * 2.3)) * _hurt
			for s: float in [0.0, 1.0]:
				var x := s * size.x
				draw_line(Vector2(x, y), Vector2(x + (w if s == 0.0 else -w), y + 8), Color(0.55, 0.08, 0.05, 0.55 * _hurt), 3.0, true)
	var foe := CombatManager.target
	if is_instance_valid(foe):
		_draw_mark(foe)
	var open := GameManager.player.spells.open_enemy() if is_instance_valid(GameManager.player) else null
	if open:
		var p := _on_glass(open.global_position + Vector3.UP * 1.9)
		if p != Vector2.INF:
			draw_rect(Rect2(p + Vector2(-20, -21), Vector2(40, 42)), BONE)
			draw_string(_font, p + Vector2(-7, 9), "E", HORIZONTAL_ALIGNMENT_LEFT, -1, 25, INK)
			draw_string_outline(_font, p + Vector2(32, 8), "END IT", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, 7, INK)
			draw_string(_font, p + Vector2(32, 8), "END IT", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, GOLD)
	for g in _glints:
		if is_instance_valid(g.who) and g.who.weapon_tip:
			_draw_star(_in_sight(g.who.weapon_tip.global_position), g.t / 0.42, 0.6 if g.who is Mite else 1.0)
	if _dazzle > 0.0:
		draw_rect(Rect2(Vector2.ZERO, size), Color(1.0, 0.90, 0.66, smoothstep(0.0, 0.75, _dazzle) * 0.96))


func _draw_mark(foe: Enemy) -> void:
	var p := _on_glass(foe.hurtbox.centre())
	if p == Vector2.INF:
		return
	var r := 30.0 if foe is not Mite else 19.0
	var life := foe.fighter.health / foe.fighter.max_health
	var lean := foe.fighter.poise / foe.fighter.max_poise
	draw_arc(p, r, -PI / 2, PI * 1.5, 48, Color(INK, 0.75), 7.0, true)
	draw_arc(p, r, -PI / 2, -PI / 2 + TAU * life, 48, BONE, 3.4, true)
	if lean > 0.0:
		draw_arc(p, r + 7.0, -PI / 2, -PI / 2 + TAU * lean, 48, GOLD, 2.6, true)
	for i in 4:
		var d := Vector2.from_angle(TAU * i / 4.0)
		draw_line(p + d * (r + 4.0), p + d * (r + 13.0), BONE, 2.0, true)


func _draw_star(p: Vector2, k: float, scale_by := 1.0) -> void:
	if p == Vector2.INF:
		return
	var s := sin(k * PI) * scale_by
	for i in 4:
		var d := Vector2.from_angle(TAU * i / 4.0 + 0.2)
		var side := d.orthogonal() * 6.0 * s
		var l := (96.0 if i % 2 == 0 else 58.0) * s
		if l > 2.0:
			draw_colored_polygon([p + side, p + d * l, p - side], Color(1.0, 0.93, 0.70, 0.95))
	draw_arc(p, (20.0 + 60.0 * k) * scale_by, 0, TAU, 40, Color(GOLD, 1.0 - k), 3.0, true)
