class_name ClockHand
extends Node3D
## The clock hand he strikes with. It rests beside the Core, hovers at his shoulder in a fight, and grows when it is asked
## to strike. The others he has gathered stand behind his back like hours on a dial, and join the last blow of a chain.

enum Mode { REST, HOVER, SWEEP, DROP, SLASH }

const GROWN := 2.9
const CUT := 1.75

@export var bearer: Node3D

var mode := Mode.REST
var target: Node3D

var _t := 0.0
var _length := 1.0
var _grow := 1.0
var _drop_at := Vector3.ZERO
var _ribbon: Ribbon
var _mesh: Node3D
var _way := 0.0
var _spare: Array[Node3D] = []
var _spare_who: Array[HandDefinition] = []
var _join := 99.0
var _join_at := Vector3.ZERO


func _ready() -> void:
	top_level = true
	_mesh = get_child(0)
	_ribbon = Ribbon.new()
	_ribbon.width = 0.5
	_ribbon.life = 0.22
	add_child(_ribbon)
	global_transform = _seat()
	CombatManager.hand_changed.connect(func(_h: HandDefinition) -> void: _take_up())
	_take_up()


## Puts the chosen hand at his shoulder and the rest at his back.
func _take_up() -> void:
	for s in _spare:
		s.queue_free()
	_spare.clear()
	_spare_who.clear()
	var hand := CombatManager.hand
	if not hand:
		return
	var seen := _mesh.visible
	if hand.model:
		_mesh.queue_free()
		_mesh = hand.model.instantiate()
		_mesh.visible = seen
		add_child(_mesh)
	_ribbon.dye(CombatManager.hand_colour())
	for other in CombatManager.hands:
		if other != hand and other.model:
			var s: Node3D = other.model.instantiate()
			s.top_level = true
			add_child(s)
			s.global_transform = global_transform
			_spare.append(s)
			_spare_who.append(other)
	if seen and is_inside_tree():
		Burst.at(get_tree().current_scene, global_position, 14, 3.0, 1.0, CombatManager.hand_colour())


func show_hand(on: bool) -> void:
	_mesh.visible = on


## One cut of a chain. seconds is until the blow has passed.
func slash(way: float, seconds: float) -> void:
	mode = Mode.SLASH
	_way = way
	_t = 0.0
	_length = seconds


## The others fly to where the last blow falls.
func join(at: Vector3) -> void:
	_join = 0.0
	_join_at = at


func sweep(seconds: float) -> void:
	mode = Mode.SWEEP
	_t = 0.0
	_length = seconds


func drop(at: Vector3, seconds: float) -> void:
	mode = Mode.DROP
	_drop_at = at
	_t = 0.0
	_length = seconds


func _seat() -> Transform3D:
	var b := bearer.global_basis.orthonormalized()
	var o := bearer.global_position
	var time := Time.get_ticks_msec() * 0.001
	if mode == Mode.REST:
		return Transform3D(b * Basis.from_euler(Vector3(0.10, 0, 0.42 + sin(time * 0.9) * 0.02)), o + b * Vector3(-0.10, 1.02 + sin(time * 1.3) * 0.015, 0.42))
	var aim := b * Basis.from_euler(Vector3(-0.55 + sin(time * 1.7) * 0.05, 0, -0.35))
	if is_instance_valid(target):
		var to := (target.global_position + Vector3.UP - o).normalized()
		aim = Basis.looking_at(to) * Basis.from_euler(Vector3(-0.75, 0, -0.30))
	return Transform3D(aim, o + b * Vector3(0.52, 1.50 + sin(time * 2.1) * 0.04, 0.16))


func _process(delta: float) -> void:
	if not _mesh.visible:
		return
	var want := _seat()
	var size := 1.0
	var pull := 14.0
	match mode:
		Mode.SLASH:
			_t += delta
			var k := clampf(_t / _length, 0.0, 1.0)
			var b := bearer.global_basis.orthonormalized()
			var from := bearer.global_position + Vector3.UP * 1.25
			size = lerpf(1.25, CUT, smoothstep(0.0, 0.5, k))
			pull = 48.0
			if _way == 0.0:		# a thrust: drawn back beside him, then straight through
				var go := smoothstep(0.50, 0.80, k)
				var up := (-b.z + Vector3.UP * 0.02).normalized()
				want = Transform3D(Basis(b.x, up, b.x.cross(up)), from + b.x * 0.30 * (1.0 - go) - b.z * lerpf(-0.5, 2.1, go))
			elif _way == 2.0:		# both ways at once, from above
				var go := smoothstep(0.48, 0.82, k)
				var angle := lerpf(deg_to_rad(-25), deg_to_rad(105), go)
				var up := (Vector3.UP * cos(angle) - b.z * sin(angle)).normalized()
				want = Transform3D(Basis(b.x, up, b.x.cross(up)), from + up * 0.9 - b.z * 0.5)
				size = lerpf(1.25, CUT * 1.35, smoothstep(0.0, 0.5, k))
			else:
				var go := smoothstep(0.46, 0.84, k)
				var angle := lerpf(deg_to_rad(105), deg_to_rad(-100), go) * _way
				var out := b * Vector3(sin(-angle), 0, -cos(angle))
				var up := (out + Vector3.UP * lerpf(0.45, -0.30, go) * 0.8).normalized()
				var across := up.cross(Vector3.UP).normalized()
				want = Transform3D(Basis(across, up, across.cross(up)), from + out * 0.95)
			if k > 0.46 and k < 0.95:
				_ribbon.add(global_position + global_basis.y * 1.0)
			if k >= 1.0:
				mode = Mode.HOVER
		Mode.SWEEP:
			_t += delta
			# The wind-back is slow and the stroke itself takes the move's active time.
			var k := clampf(_t / _length, 0.0, 1.0)
			var stroke := smoothstep(0.52, 0.86, k)
			var angle := lerpf(deg_to_rad(125), deg_to_rad(-115), stroke)
			var b := bearer.global_basis.orthonormalized()
			var out := b * Vector3(sin(-angle), 0, -cos(angle))
			var tilt := lerpf(0.5, -0.10, smoothstep(0.35, 0.60, k))
			var up := (out + Vector3.UP * tilt).normalized()
			size = lerpf(1.0, GROWN, smoothstep(0.0, 0.5, k) * (1.0 - smoothstep(0.90, 1.0, k)))
			want = Transform3D(Basis(up.cross(Vector3.UP).normalized(), up, up.cross(Vector3.UP).normalized().cross(up)), bearer.global_position + Vector3.UP * 1.15 + out * 0.75)
			pull = 55.0
			if stroke > 0.02 and stroke < 0.98:
				_ribbon.add(global_position + global_basis.y.normalized() * 1.0 * global_basis.y.length())
			if k >= 1.0:
				mode = Mode.HOVER
		Mode.DROP:
			_t += delta
			var k := clampf(_t / _length, 0.0, 1.0)
			var fall := pow(clampf((k - 0.40) / 0.10, 0.0, 1.0), 2.0)
			size = lerpf(1.0, GROWN, smoothstep(0.0, 0.35, k) * (1.0 - smoothstep(0.82, 1.0, k)))
			var high := _drop_at + Vector3.UP * 7.2
			want = Transform3D(Basis.from_euler(Vector3(PI, k * 2.0, 0)), high.lerp(_drop_at + Vector3.UP * 3.15, fall))
			pull = 18.0 if k < 0.40 else 200.0
			if fall > 0.0 and fall < 1.0:
				_ribbon.add(global_position)
			if k >= 1.0:
				mode = Mode.HOVER
	_grow = lerpf(_grow, size, 1.0 - exp(-18.0 * delta))
	var f := 1.0 - exp(-pull * delta)
	var q := Quaternion(global_basis.orthonormalized()).slerp(Quaternion(want.basis.orthonormalized()), f)
	global_transform = Transform3D(Basis(q).scaled(Vector3.ONE * _grow), global_position.lerp(want.origin, f))
	_seat_spares(delta)


## Hours on a dial behind his shoulders; for the last blow of a chain they strike with him.
func _seat_spares(delta: float) -> void:
	_join += delta
	var b := bearer.global_basis.orthonormalized()
	var time := Time.get_ticks_msec() * 0.001
	var n := _spare.size()
	for i in n:
		var s := _spare[i]
		s.visible = _mesh.visible
		var a := deg_to_rad(lerpf(-62.0, 62.0, (i + 0.5) / n)) + sin(time * 0.8 + i) * 0.05
		var open := 1.0 if mode != Mode.REST else 0.55
		var up := (b.y * cos(a) + b.x * sin(a)).normalized()
		var goal := Transform3D(Basis(up.cross(b.z).normalized(), up, b.z).orthonormalized(), bearer.global_position + b * Vector3(0, 1.18, 0.34) + up * 0.62 * open)
		var grow := 0.62
		var quick := 10.0
		var late := _join - i * 0.05
		if late > 0.0 and late < 0.34:
			var k := smoothstep(0.0, 0.16, late)
			var dir := (_join_at - s.global_position).normalized() if late < 0.14 else -s.global_basis.y.normalized() * -1.0
			if dir.length() > 0.5:
				var x := dir.cross(Vector3.UP if absf(dir.y) < 0.9 else Vector3.RIGHT).normalized()
				goal = Transform3D(Basis(x, dir, x.cross(dir)), goal.origin.lerp(_join_at + dir * 0.9, k))
			grow = 1.1
			quick = 40.0
		var f := 1.0 - exp(-quick * delta)
		var q := Quaternion(s.global_basis.orthonormalized()).slerp(Quaternion(goal.basis.orthonormalized()), f)
		s.global_transform = Transform3D(Basis(q).scaled(Vector3.ONE * lerpf(s.global_basis.y.length(), grow, f)), s.global_position.lerp(goal.origin, f))
