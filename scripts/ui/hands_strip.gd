extends Control
## The clock hands he has, as hands on a dial at the foot of the page, and the boss's name and strength at the head of it.

const BONE := Color(0.93, 0.90, 0.84)
const INK := Color(0.045, 0.04, 0.045)
const GOLD := Color(1.0, 0.74, 0.30)

var _font: Font = preload("res://assets/fonts/paradox_scratch.ttf")
var _boss: Boss
var _shown := 0.0
var _trail := 1.0
var _changed := 99.0


func _ready() -> void:
	CombatManager.boss_changed.connect(func(b: Boss) -> void:
		if b:
			_boss = b
			_trail = 1.0)
	CombatManager.hand_changed.connect(func(_h: HandDefinition) -> void: _changed = 0.0)


func _process(delta: float) -> void:
	_changed += delta
	_shown = move_toward(_shown, 1.0 if CombatManager.boss else 0.0, delta * 1.6)
	if is_instance_valid(_boss):
		_trail = move_toward(_trail, _boss.fighter.health / _boss.fighter.max_health, delta * 0.16)
	queue_redraw()


func _draw() -> void:
	if CombatManager.hands.size() > 1:
		_draw_hands()
	if _shown > 0.0 and is_instance_valid(_boss):
		_draw_boss()
	var p := GameManager.puzzle
	if is_instance_valid(p) and p.offers() and not CombatManager.in_fight:
		_text(Vector2(size.x - 40, 92), "H  A HINT", 19, Color(GOLD, 0.9), true)


func _text(at: Vector2, text: String, fs: int, colour: Color, right := false) -> void:
	var w := _font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var x := at.x - w if right else at.x
	draw_string_outline(_font, Vector2(x, at.y), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 6, Color(INK, colour.a * 0.8))
	draw_string(_font, Vector2(x, at.y), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, colour)


func _draw_hands() -> void:
	var c := Vector2(size.x - 92, size.y - 92)
	draw_circle(c, 54, Color(INK, 0.8))
	draw_arc(c, 54, 0, TAU, 48, BONE, 2.0, true)
	draw_arc(c, 47, 0, TAU, 48, Color(GOLD, 0.5), 1.0, true)
	var n := CombatManager.hands.size()
	for i in n:
		var h := CombatManager.hands[i]
		var mine := h == CombatManager.hand
		var a := -PI / 2 + TAU * i / 5.0
		var d := Vector2.from_angle(a)
		var side := d.orthogonal()
		var long := 42.0 if mine else 31.0
		var col := h.colour if mine else Color(h.colour, 0.45)
		draw_colored_polygon([c + side * (4.5 if mine else 3.0), c + d * long, c - side * (4.5 if mine else 3.0), c - d * 8.0], col)
		_text(c + d * 68.0 + Vector2(-5, 7), str(i + 1), 18, Color(BONE, 1.0 if mine else 0.5))
	draw_circle(c, 5.0, BONE)
	_text(c + Vector2(-84, 8), CombatManager.hand.title, 23, CombatManager.hand.colour.lerp(Color.WHITE, 0.4), true)
	if _changed < 3.0:
		_text(c + Vector2(-84, 32), CombatManager.hand.about, 16, Color(BONE, clampf(3.0 - _changed, 0.0, 1.0)), true)


func _draw_boss() -> void:
	var w := minf(size.x * 0.52, 860.0)
	var x := (size.x - w) * 0.5
	var y := 46.0
	var name_w := _font.get_string_size(_boss.definition.title, HORIZONTAL_ALIGNMENT_LEFT, -1, 27).x
	_text(Vector2((size.x - name_w) * 0.5, y), _boss.definition.title, 27, Color(BONE, _shown))
	var bar := Rect2(x, y + 14, w, 9)
	draw_rect(bar.grow(3), Color(INK, 0.8 * _shown))
	draw_rect(Rect2(bar.position, Vector2(w * _trail, 9)), Color(0.72, 0.24, 0.12, _shown))
	draw_rect(Rect2(bar.position, Vector2(w * clampf(_boss.fighter.health / _boss.fighter.max_health, 0, 1), 9)), Color(BONE, _shown))
	for t in _boss.turns:
		draw_line(Vector2(x + w * t, y + 10), Vector2(x + w * t, y + 27), Color(GOLD, _shown), 2.0, true)
	draw_rect(Rect2(x, y + 27, w * _boss.fighter.poise / _boss.fighter.max_poise, 3), Color(GOLD, _shown))
