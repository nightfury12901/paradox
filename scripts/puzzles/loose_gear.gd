extends Node3D
## The rusted gear in the present. It breaks off in Elias's hand and is lost in the chasm,
## unless the Core calls it back.

@export var recorder: TemporalRecorder
@export var take: Interactable
@export var examine: Interactable

const RADIUS := 0.42
const GRAVITY := 11.0

var _path := Curve3D.new()
var _rest: Transform3D


func _ready() -> void:
	_rest = global_transform
	take.enabled = false
	recorder.can_rewind = false
	if not TimelineManager.has_fact(&"gear_taken"):		# a save made while it lay in the chasm: it never broke off
		TimelineManager.history.erase(&"gear_lost")
	TimelineManager.history_changed.connect(_on_history)
	recorder.rewound.connect(_set_held.bind(true))
	recorder.released.connect(_set_held.bind(false))


func _set_held(held: bool) -> void:
	take.enabled = held
	examine.enabled = not held


func _on_history(fact: StringName) -> void:
	if fact == &"gear_lost":
		_break_loose()
	elif fact == &"gear_taken":
		_set_held(false)
		recorder.forget()
		recorder.can_rewind = false


## Off the axle, one bounce, a long curve across the stones, and over the edge.
func _break_loose() -> void:
	await _throw(Vector3(-1.5, 1.6, 2.4), 0.0)
	await _throw(Vector3(-1.9, 1.5, 0.9), 0.0)
	var p := global_position
	_path.clear_points()
	_path.add_point(p, Vector3.ZERO, Vector3(-1.9, 0, 0.9))
	_path.add_point(Vector3(0.3, RADIUS, 3.4), Vector3(1.7, 0, 1.5), Vector3(-0.5, 0, -1.4))
	_path.add_point(Vector3(-0.25, RADIUS, -1.75), Vector3(0, 0, 2.0), Vector3.ZERO)
	var length := _path.get_baked_length()
	var gone := 0.0
	while gone < length:
		var delta := get_physics_process_delta_time()
		gone += delta * lerpf(3.1, 4.4, gone / length)
		var here := _path.sample_baked(minf(gone, length))
		var ahead := (_path.sample_baked(minf(gone + 0.1, length)) - _path.sample_baked(maxf(gone - 0.1, 0.0))).normalized()
		var axle := Vector3.UP.cross(ahead).normalized()
		global_transform = Transform3D(Basis(ahead, Vector3.UP, axle) * Basis(Vector3.BACK, -gone / RADIUS), here)
		await get_tree().physics_frame
	await _throw(Vector3(-0.1, 0.4, -4.2), -24.0)
	recorder.can_rewind = true
	ChronosManager.unlock(ChronosManager.REWIND)


func _throw(speed: Vector3, floor_y: float) -> void:
	while true:
		var delta := get_physics_process_delta_time()
		speed.y -= GRAVITY * delta
		global_position += speed * delta
		global_basis = Basis(Vector3(speed.z, 0, -speed.x).normalized(), 3.4 * delta) * global_basis.orthonormalized()
		await get_tree().physics_frame
		if speed.y < 0.0 and global_position.y <= floor_y + RADIUS:
			return
