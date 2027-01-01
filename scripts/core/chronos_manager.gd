extends Node
## What the Chronos Core can do so far, and whether it may be used right now.
## One ability runs at a time.

signal ability_unlocked(ability: StringName)
signal use_changed(ability: StringName)

const TIMELINE_SHIFT := &"timeline_shift"
const REWIND := &"rewind"
const TEMPORAL_ECHO := &"temporal_echo"
const COOLDOWN := 0.35

var abilities: Dictionary[StringName, bool] = {}
var locked := false
## The ability running now, or empty.
var in_use: StringName = &""

var _ready_at := 0.0
var _recorders: Array[TemporalRecorder] = []


func reset() -> void:
	abilities = {TIMELINE_SHIFT: true}
	locked = false
	in_use = &""


func has(ability: StringName) -> bool:
	return abilities.get(ability, false)


func unlock(ability: StringName) -> void:
	if has(ability):
		return
	abilities[ability] = true
	ability_unlocked.emit(ability)


func can_use(ability: StringName) -> bool:
	return has(ability) and not locked and in_use.is_empty() and not TimelineManager.shifting


func begin_use(ability: StringName) -> bool:
	if not can_use(ability):
		return false
	in_use = ability
	use_changed.emit(in_use)
	return true


func end_use(ability: StringName) -> void:
	if in_use == ability:
		in_use = &""
		use_changed.emit(in_use)


func can_shift() -> bool:
	return can_use(TIMELINE_SHIFT) and Time.get_ticks_msec() / 1000.0 >= _ready_at


func shift(origin: Vector3) -> bool:
	if not can_shift():
		return false
	_ready_at = Time.get_ticks_msec() / 1000.0 + COOLDOWN
	return TimelineManager.shift_to(TimelineManager.other_era(), origin)


func register_recorder(recorder: TemporalRecorder) -> void:
	_recorders.append(recorder)


func unregister_recorder(recorder: TemporalRecorder) -> void:
	_recorders.erase(recorder)


## The nearest thing whose past is within reach of this point, or null.
func rewind_target(from: Vector3) -> TemporalRecorder:
	if not can_use(REWIND):
		return null
	var best: TemporalRecorder = null
	var nearest := INF
	for recorder in _recorders:
		if not recorder.is_ready():
			continue
		var d := recorder.distance_to(from)
		if d <= recorder.reach and d < nearest:
			nearest = d
			best = recorder
	return best


## Whatever the Core is holding in place now, for the HUD.
func held_recorder() -> TemporalRecorder:
	for recorder in _recorders:
		if recorder.state == TemporalRecorder.State.HELD:
			return recorder
	return null
