extends Node
## What the Chronos Core can do so far, and whether it may be used right now.
## One ability runs at a time.

signal ability_unlocked(ability: StringName)
signal use_changed(ability: StringName)

const TIMELINE_SHIFT := &"timeline_shift"
const REWIND := &"rewind"
const TEMPORAL_ECHO := &"temporal_echo"
const FREEZE := &"freeze"
const FREEZE_REACH := 16.0
const COOLDOWN := 0.35

var abilities: Dictionary[StringName, bool] = {}
var locked := false
## The ability running now, or empty.
var in_use: StringName = &""
## The one thing held still, or null. Things that can be held are in the group "freezable".
var frozen: Node

var _ready_at := 0.0
var _recorders: Array[TemporalRecorder] = []


func reset() -> void:
	abilities = {TIMELINE_SHIFT: true}
	locked = false
	in_use = &""
	frozen = null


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


## The moving thing he is looking at, or whatever he has locked on to.
func freeze_target(from: Vector3, look: Vector3) -> Node:
	if not can_use(FREEZE) or frozen:
		return null
	if CombatManager.target and CombatManager.target.can_freeze():
		return CombatManager.target
	var best: Node = null
	var score := INF
	for thing in get_tree().get_nodes_in_group(&"freezable"):
		if not thing.can_freeze():
			continue
		var to: Vector3 = thing.freeze_point() - from
		if to.length() > FREEZE_REACH:
			continue
		var s := to.length() * (1.7 - to.normalized().dot(look))
		if s < score:
			score = s
			best = thing
	return best


func freeze(thing: Node) -> void:
	frozen = thing
	thing.freeze(3.0 if thing is Enemy else 6.0)


func release_frozen() -> void:
	if is_instance_valid(frozen):
		frozen.unfreeze()
	frozen = null


## Called by the thing itself when its time moves again.
func freeze_ended(thing: Node) -> void:
	if frozen == thing:
		frozen = null


## 1 to 0 while something is held.
func freeze_left() -> float:
	if not is_instance_valid(frozen):
		frozen = null
		return 0.0
	return clampf(frozen.freeze_left / (3.0 if frozen is Enemy else 6.0), 0.0, 1.0)
