class_name ClockHand
extends Node3D
## The Escapement. It rests beside the Core, hovers at his shoulder in a fight, and grows when it is asked to strike.

enum Mode { REST, HOVER, SWEEP, DROP }

const GROWN := 2.9

@export var bearer: Node3D

var mode := Mode.REST
var target: Node3D

var _t := 0.0
var _length := 1.0
var _grow := 1.0
var _drop_at := Vector3.ZERO
var _ribbon: Ribbon
var _mesh: Node3D


func _ready() -> void:
	top_level = true
	_mesh = get_child(0)
	_ribbon = Ribbon.new()
	_ribbon.width = 0.5
	_ribbon.life = 0.22
	add_child(_ribbon)
	global_transform = _seat()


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
