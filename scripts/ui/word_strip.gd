extends Control
## Words set like the title of a chart: two gold rules with a diamond at each end.

const SPEED := 42.0
const GOLD := Color(0.85, 0.63, 0.28)
var _text := ""
var _who := ""
var _shown := 0.0
var _font: Font = preload("res://assets/fonts/paradox_scratch.ttf")


func write(text: String, who := "") -> void:
	_who = who
	_text = text
	_shown = 0.0


func _process(delta: float) -> void:
	if modulate.a > 0.0:
		_shown += delta * SPEED
		queue_redraw()


func _draw() -> void:
	if _text.is_empty():
		return
	var fs := 31
	var w := _font.get_string_size(_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	while w > size.x - 240.0 and fs > 16:
		fs -= 1
		w = _font.get_string_size(_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var x := (size.x - w) * 0.5
	var dark := Color(0.035, 0.04, 0.08, 0.80)
	var none := Color(dark, 0.0)
	var left := x - 46.0
	var right := x + w + 46.0
	draw_rect(Rect2(left, 10, right - left, 54), dark)
	for side: float in [-1.0, 1.0]:
		var from := left if side < 0.0 else right
		draw_polygon(PackedVector2Array([Vector2(from, 10), Vector2(from + side * 120, 10), Vector2(from + side * 120, 64), Vector2(from, 64)]), PackedColorArray([dark, none, none, dark]))
		var tip := Vector2(from + side * 30, 37)
		draw_colored_polygon(PackedVector2Array([tip + Vector2(0, -5), tip + Vector2(5, 0), tip + Vector2(0, 5), tip + Vector2(-5, 0)]), GOLD)
	var open := clampf(_shown / 14.0, 0.0, 1.0)
	var middle := (left + right) * 0.5
	var half := (right - left) * 0.5 * open
	for y: float in [10.0, 64.0]:
		draw_line(Vector2(middle - half, y), Vector2(middle + half, y), GOLD, 1.4, true)
	if not _who.is_empty():
		var nw := _font.get_string_size(_who, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x
		draw_rect(Rect2((size.x - nw) * 0.5 - 16, -22, nw + 32, 30), Color(0.93, 0.90, 0.84))
		draw_string(_font, Vector2((size.x - nw) * 0.5, 1), _who, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(0.05, 0.04, 0.05))
	draw_string(_font, Vector2(x, 47), _text.left(int(_shown)), HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(0.95, 0.93, 0.88))
