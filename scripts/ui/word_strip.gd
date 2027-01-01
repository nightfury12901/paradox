extends Control
## Words written over a dry-brush stroke.

const SPEED := 42.0
var _text := ""
var _shown := 0.0
var _rows: Array[Vector3] = []
var _font: Font = preload("res://assets/fonts/paradox_scratch.ttf")


func write(text: String) -> void:
	_text = text
	_shown = 0.0
	var rng := RandomNumberGenerator.new()
	rng.seed = text.hash()
	_rows.clear()
	for i in 20:
		_rows.append(Vector3(rng.randf_range(0, 70), rng.randf_range(0, 70), rng.randf_range(0.5, 0.95)))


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
	for i in _rows.size():
		var r := _rows[i]
		var edge := absf(i - 9.5) / 9.5
		draw_rect(Rect2(x - 90 + r.x + edge * 26, i * 3.7, w + 180 - r.x - r.y - edge * 52, 3.9), Color(0.03, 0.026, 0.03, r.z * (0.92 - edge * 0.35)))
	draw_string(_font, Vector2(x, 47), _text.left(int(_shown)), HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(0.95, 0.93, 0.88))
