class_name TemporalRecorder
extends Node3D
## Remembers how its parent moved, and can run that motion backwards.
## Only movement is stored, so an object at rest never forgets how it got there.

signal rewound
signal released
signal settled

enum State { RECORDING, REWINDING, HELD, REPLAYING }

@export var samples_per_second := 30.0
@export var buffer_seconds := 12.0
@export var rewind_speed := 2.6
@export var hold_seconds := 7.0
## How close Elias must be to any point of the recorded path.
@export var reach := 9.0
@export var can_rewind := true
## Off for living things: they do not act out what happened again, they simply go on from there.
@export var replays := true

var state := State.RECORDING

var _track: Array[Transform3D] = []
var _clock := 0.0
var _cursor := 0.0
var _hold_left := 0.0
var _trail: MultiMeshInstance3D

@onready var _subject: Node3D = get_parent()


func _ready() -> void:
	ChronosManager.register_recorder(self)
	_track.append(_subject.global_transform)
	_trail = MultiMeshInstance3D.new()
	_trail.top_level = true
	_trail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_trail.multimesh = MultiMesh.new()
	_trail.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	_trail.multimesh.mesh = preload("res://resources/abilities/trail_mark.tres")
	_trail.visible = false
	add_child(_trail)


func _exit_tree() -> void:
	ChronosManager.unregister_recorder(self)


func has_history() -> bool:
	return _track.size() > 4


func is_ready() -> bool:
	return can_rewind and state == State.RECORDING and has_history() and is_visible_in_tree()


func distance_to(point: Vector3) -> float:
	var best := INF
	for i in range(0, _track.size(), 4):
		best = minf(best, _track[i].origin.distance_to(point))
	return best


func rewind() -> bool:
	if not is_ready():
		return false
	_cursor = _track.size() - 1
	state = State.REWINDING
	return true


## Stops rewinding or holding and lets time carry the object on.
func release() -> void:
	if state == State.REWINDING or state == State.HELD:
		state = State.REPLAYING
		released.emit()


## Forgets everything: the object has left this history for good.
func forget() -> void:
	_track = [_subject.global_transform]
	state = State.RECORDING
	_trail.visible = false


func hold_left() -> float:
	return _hold_left / hold_seconds if state == State.HELD else 0.0


func show_trail(on: bool) -> void:
	if on and not _trail.visible:
		_draw_trail()
	_trail.visible = on


func _physics_process(delta: float) -> void:
	match state:
		State.RECORDING:
			_clock += delta
			if _clock < 1.0 / samples_per_second:
				return
			_clock = 0.0
			var now := _subject.global_transform
			if not now.is_equal_approx(_track.back()):
				_track.append(now)
				if _track.size() > int(samples_per_second * buffer_seconds):
					_track.pop_front()
		State.REWINDING:
			_cursor = maxf(_cursor - delta * samples_per_second * rewind_speed, 0.0)
			_pose()
			if _cursor <= 0.0 and not replays:
				forget()
				rewound.emit()
			elif _cursor <= 0.0:
				state = State.HELD
				_hold_left = hold_seconds
				rewound.emit()
		State.HELD:
			_hold_left -= delta
			if _hold_left <= 0.0:
				release()
		State.REPLAYING:
			_cursor = minf(_cursor + delta * samples_per_second, _track.size() - 1.0)
			_pose()
			if _cursor >= _track.size() - 1.0:
				state = State.RECORDING
				settled.emit()


func _pose() -> void:
	var i := int(_cursor)
	var j := mini(i + 1, _track.size() - 1)
	_subject.global_transform = _track[i].interpolate_with(_track[j], _cursor - i)


func _draw_trail() -> void:
	var points: Array[Vector3] = []
	var last := Vector3.INF
	for t in _track:
		if t.origin.distance_to(last) > 0.3:
			last = t.origin
			points.append(last)
	_trail.global_transform = Transform3D.IDENTITY
	_trail.multimesh.instance_count = points.size()
	for i in points.size():
		_trail.multimesh.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * (1.0 if i % 4 else 2.0)), points[i]))
