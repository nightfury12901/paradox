class_name EchoRecorder
extends Node
## Records what Elias does, sends him back to where he began, and lets an echo do it again.

signal recording_started
signal recording_ended(kept: bool)
signal echo_changed(echo: TemporalEcho)

enum State { IDLE, RECORDING, RETURNING }

@export var max_seconds := 10.0
@export var echo_scene: PackedScene

var state := State.IDLE
var echo: TemporalEcho

var _take: EchoTake
var _player: Player


func _ready() -> void:
	_player = get_parent()
	TimelineManager.shift_started.connect(func(_a: int, _b: int) -> void: end_echo())


func seconds() -> float:
	return _take.seconds() if _take else 0.0


func toggle() -> void:
	if state == State.IDLE:
		start()
	elif state == State.RECORDING:
		finish()


func start() -> void:
	if state != State.IDLE or not ChronosManager.begin_use(ChronosManager.TEMPORAL_ECHO):
		return
	end_echo()
	_take = EchoTake.new()
	_take.era = TimelineManager.era
	state = State.RECORDING
	recording_started.emit()


## Called by the player every physics step.
func record(clip: StringName, speed: float) -> void:
	if state != State.RECORDING:
		return
	_take.add(_player.global_transform, _player.is_on_floor(), clip, speed)
	if _take.seconds() >= max_seconds:
		finish()


func note_interaction(target: Interactable) -> void:
	if state == State.RECORDING:
		_take.actions.append({"step": _take.places.size(), "target": target})


## Drops the recording without making an echo, for instance after a fall.
func cancel() -> void:
	if state != State.RECORDING:
		return
	state = State.IDLE
	_take = null
	ChronosManager.end_use(ChronosManager.TEMPORAL_ECHO)
	recording_ended.emit(false)


func finish() -> void:
	if state != State.RECORDING:
		return
	if _take.places.size() < 10:
		cancel()
		return
	state = State.RETURNING
	recording_ended.emit(true)
	var steps := _take.places.size()
	var frames := clampi(steps / 9, 14, 48)
	for i in frames:
		var t := 1.0 - smoothstep(0.0, 1.0, float(i + 1) / frames)
		_player.carry_to(_take.places[int(t * (steps - 1))])
		await get_tree().physics_frame
	_player.carry_to(_take.places[0])
	_player.put_down()
	echo = echo_scene.instantiate()
	echo.take = _take
	_player.get_parent().add_child(echo)
	echo.finished.connect(_on_echo_finished.bind(echo))
	_take = null
	state = State.IDLE
	ChronosManager.end_use(ChronosManager.TEMPORAL_ECHO)
	echo_changed.emit(echo)


func end_echo() -> void:
	if is_instance_valid(echo):
		echo.fade("")


func _on_echo_finished(which: TemporalEcho) -> void:
	if echo == which:
		echo = null
		echo_changed.emit(null)
