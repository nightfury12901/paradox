extends Control
## The Chronos Core as the player reads it: one hand, two hours.

const BRASS := Color(0.72, 0.54, 0.29)
const BONE := Color(0.93, 0.90, 0.84)
const INK := Color(0.045, 0.04, 0.045, 0.86)

var _hand := 0.0
var _name := "THE PRESENT"
var _font: Font = preload("res://assets/fonts/paradox_scratch.ttf")


const NUMBERS := ["I", "II", "III", "IV", "V"]
var _fight := 0.0
var _lost := 0.0


func _ready() -> void:
	CombatManager.numerals_changed.connect(func(_v: int) -> void: _lost = 1.0)


func turn_to(era: int) -> void:
	_name = TimelineManager.profile(era as TimelineManager.Era).title
	var goal := _hand + PI
	create_tween().tween_property(self, "_hand", goal, 1.0).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _process(_delta: float) -> void:
	_fight = move_toward(_fight, 1.0 if CombatManager.in_fight or CombatManager.numerals < CombatManager.NUMERALS else 0.0, _delta * 3.0)
	_lost = maxf(_lost - _delta * 1.5, 0.0)
	queue_redraw()


func _wobbly_ring(c: Vector2, r: float, col: Color, w: float, seed_: float) -> void:
	var pts := PackedVector2Array()
	for i in 49:
		var a := TAU * i / 48.0
		pts.append(c + Vector2.from_angle(a) * (r + sin(a * 5.0 + seed_) * 0.7 + sin(a * 11.0 + seed_ * 2.0) * 0.5))
	draw_polyline(pts, col, w, true)


func _draw() -> void:
	var c := Vector2(70, size.y - 70)
	draw_circle(c, 50, INK)
	_wobbly_ring(c, 50, BONE, 2.4, 1.0)
	_wobbly_ring(c, 44, BRASS, 1.4, 3.0)
	for i in 24:
		var d := Vector2.from_angle(TAU * i / 24.0 + _hand * 0.25)
		draw_line(c + d * 37, c + d * (42 if i % 6 else 31), BRASS, 1.6, true)
	var glow: Color = TimelineManager.profile(TimelineManager.target).glow
	var tip := Vector2.from_angle(_hand - PI / 2.0)
	var side := tip.orthogonal()
	draw_colored_polygon([c + side * 4.0, c + tip * 34.0, c - side * 4.0, c - tip * 11.0], BONE)
	draw_circle(c, 7.5, INK)
	draw_circle(c, 5.0, glow)
	draw_string(_font, c + Vector2(66, -4), _name, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, BONE)
	# Abilities, lit when the Core can do them at this moment.
	var player := GameManager.player
	var x := 66.0
	var row: Array = [["Q  SHIFT", ChronosManager.can_shift()]]
	if ChronosManager.has(ChronosManager.REWIND):
		row.append(["R  REWIND", is_instance_valid(player) and player.rewind_target != null])
	if ChronosManager.has(ChronosManager.TEMPORAL_ECHO):
		row.append(["F  ECHO", CombatManager.can_pay(20.0) and ChronosManager.can_use(ChronosManager.TEMPORAL_ECHO) or ChronosManager.in_use == ChronosManager.TEMPORAL_ECHO])
	if ChronosManager.has(ChronosManager.FREEZE):
		row.append(["C  FREEZE", CombatManager.can_pay(25.0) and ChronosManager.can_use(ChronosManager.FREEZE)])
	for item: Array in row:
		draw_string(_font, c + Vector2(x, 22), item[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color(BONE, 0.85 if item[1] else 0.28))
		x += _font.get_string_size(item[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x + 22.0
	_draw_fight(c, glow)
	_draw_timer(c, player, glow)
	if GameManager.carried == &"winch_gear":
		var g := Vector2(size.x - 70, size.y - 70)
		draw_circle(g, 38, INK)
		_wobbly_ring(g, 38, BONE, 2.0, 2.0)
		_wobbly_ring(g, 17, BRASS, 5.0, 4.0)
		for i in 10:
			var d := Vector2.from_angle(TAU * i / 10.0)
			draw_line(g + d * 18, g + d * 26, BRASS, 6.0, true)
		draw_string(_font, g + Vector2(-230, 7), "BRONZE GEAR", HORIZONTAL_ALIGNMENT_RIGHT, 180, 19, BONE)


## A band around the Core: how much recording is left, or how long a held moment or an echo will last.
func _draw_timer(c: Vector2, player: Player, glow: Color) -> void:
	if not is_instance_valid(player):
		return
	var left := 0.0
	var label := ""
	var held := ChronosManager.held_recorder()
	if player.echoes.state == EchoRecorder.State.RECORDING:
		left = 1.0 - player.echoes.seconds() / player.echoes.max_seconds
		label = "RECORDING.  F TO STOP"
	elif ChronosManager.freeze_left() > 0.0:
		left = ChronosManager.freeze_left()
		label = "HELD STILL.  C TO LET GO"
	elif held:
		left = held.hold_left()
		label = "HOLDING THE MOMENT"
	elif is_instance_valid(player.echoes.echo):
		left = player.echoes.echo.life()
		label = "ECHO"
	if label.is_empty():
		return
	draw_arc(c, 57.0, -PI / 2.0, -PI / 2.0 + TAU * left, 48, glow, 7.0, true)
	draw_string(_font, c + Vector2(66, -36), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 21, glow)


## Five numerals are what he has left; the gold band is tension, spent on time in a fight.
func _draw_fight(c: Vector2, glow: Color) -> void:
	if _fight <= 0.01:
		return
	var turn := CombatManager.tension / 100.0
	draw_arc(c, 62.0, PI * 0.75, PI * 0.75 + PI * 1.5, 64, Color(INK, 0.7 * _fight), 9.0, true)
	draw_arc(c, 62.0, PI * 0.75, PI * 0.75 + PI * 1.5 * turn, 64, Color(glow, _fight), 5.0, true)
	for i in 3:		# a mark for every twenty-five
		var d := Vector2.from_angle(PI * 0.75 + PI * 1.5 * (i + 1) * 0.25)
		draw_line(c + d * 57.0, c + d * 67.0, Color(BONE, _fight), 2.0, true)
	for i in CombatManager.NUMERALS:
		var at := c + Vector2(-44 + i * 40, -96)
		var has := i < CombatManager.numerals
		var jolt := sin(_lost * 40.0) * 5.0 * _lost if i == CombatManager.numerals else 0.0
		var box := Rect2(at + Vector2(-17 + jolt, -21), Vector2(34, 42))
		draw_rect(box, Color(BONE if has else Color(0.05, 0.045, 0.05), (0.95 if has else 0.6) * _fight))
		draw_rect(box, Color(INK if has else BONE, 0.8 * _fight), false, 1.6)
		var w := _font.get_string_size(NUMBERS[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x
		draw_string(_font, at + Vector2(-w * 0.5 + jolt, 9), NUMBERS[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color(Color(0.05, 0.04, 0.05) if has else BONE, (1.0 if has else 0.3) * _fight))
