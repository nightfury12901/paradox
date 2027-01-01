extends Control
## "E  PULL THE LEVER", floating beside the thing itself.

var _target: Interactable
var _font: Font = preload("res://assets/fonts/paradox_scratch.ttf")


func show_for(target: Interactable) -> void:
	_target = target


func _process(_delta: float) -> void:
	if modulate.a > 0.0:
		queue_redraw()


func _draw() -> void:
	var cam := get_viewport().get_camera_3d()
	if not is_instance_valid(_target) or not _target.is_inside_tree() or not cam or cam.is_position_behind(_target.global_position):
		return
	var p := cam.unproject_position(_target.global_position + Vector3.UP * 0.55)
	var w := _font.get_string_size(_target.prompt, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x
	p = p.clamp(Vector2(60, 60), size - Vector2(w + 90, 190))
	draw_rect(Rect2(p + Vector2(-20, -21), Vector2(w + 76, 42)), Color(0.04, 0.035, 0.04, 0.84))
	draw_rect(Rect2(p + Vector2(-20, -21), Vector2(40, 42)), Color(0.93, 0.9, 0.84))
	draw_string(_font, p + Vector2(-7, 9), "E", HORIZONTAL_ALIGNMENT_LEFT, -1, 25, Color(0.05, 0.04, 0.05))
	draw_string(_font, p + Vector2(36, 8), _target.prompt, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(0.95, 0.93, 0.88))
	draw_line(p + Vector2(-22, 23), p + Vector2(w + 62, 21), Color(0.93, 0.9, 0.84), 1.6, true)
