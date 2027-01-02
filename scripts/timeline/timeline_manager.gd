extends Node
## Owns the active era, the facts of history, and the wave that carries a shift outward.
## It asks registered TemporalObjects to change; it never edits the world itself.

signal shift_started(from: Era, to: Era)
signal shift_finished(era: Era)
signal history_changed(fact: StringName)

enum Era { PAST, PRESENT }

const WAVE_SPEED := 46.0
const WAVE_END := 190.0
const PROFILES := {
	Era.PAST: preload("res://resources/timelines/past.tres"),
	Era.PRESENT: preload("res://resources/timelines/present.tres"),
}

var era: Era = Era.PRESENT
var target: Era = Era.PRESENT
var shifting := false
## Things that have happened in the past and therefore stay true ever after.
var history: Dictionary[StringName, bool] = {}
## Where things were left that somebody moved in the past.
var places: Dictionary[StringName, Vector3] = {}

## How this part of the world looks, past and present; the city's own two if it has none.
var looks: Array[TimelineProfile] = []

var _objects: Array[TemporalObject] = []
var _origin := Vector3.ZERO
var _radius := 0.0


func reset() -> void:
	history.clear()
	places.clear()
	shifting = false
	era = Era.PRESENT
	target = era
	_apply_settled()


func profile(which: Era = era) -> TimelineProfile:
	return looks[which] if looks.size() > which else PROFILES[which]


func register(object: TemporalObject) -> void:
	_objects.append(object)


func unregister(object: TemporalObject) -> void:
	_objects.erase(object)


func has_fact(fact: StringName) -> bool:
	return history.get(fact, false)


func set_fact(fact: StringName) -> void:
	if fact.is_empty() or has_fact(fact):
		return
	history[fact] = true
	history_changed.emit(fact)
	if not shifting:
		for object in _objects:
			object.settle(era)


## Takes a fact back: some things in the past can be put differently again.
func clear_fact(fact: StringName) -> void:
	if not has_fact(fact):
		return
	history.erase(fact)
	history_changed.emit(fact)
	if not shifting:
		for object in _objects:
			object.settle(era)


## Puts the whole world in one era at once, without a wave.
func settle_in(which: int) -> void:
	shifting = false
	era = which as Era
	target = era
	_apply_settled()


func other_era() -> Era:
	return Era.PRESENT if era == Era.PAST else Era.PAST


## Begins a shift from a point in the world. Returns false if one is already under way.
func shift_to(to: Era, origin: Vector3) -> bool:
	if shifting or to == era:
		return false
	shifting = true
	target = to
	_origin = origin
	_radius = 0.0
	var next := profile(to)
	RenderingServer.global_shader_parameter_set("era_b_fog", next.fog)
	RenderingServer.global_shader_parameter_set("era_b_tint", next.tint)
	RenderingServer.global_shader_parameter_set("era_b_glow", next.glow)
	RenderingServer.global_shader_parameter_set("era_b_high", next.high)
	RenderingServer.global_shader_parameter_set("era_b_pen", next.pen)
	RenderingServer.global_shader_parameter_set("shift_origin", origin)
	RenderingServer.global_shader_parameter_set("shift_radius", 0.0)
	for object in _objects:
		object.begin_shift(era, to)
	shift_started.emit(era, to)
	return true


## 0 to 1 while shifting, for anything that blends with the wave.
func progress() -> float:
	return clampf(_radius / (WAVE_END * 0.55), 0.0, 1.0) if shifting else 0.0


func _process(delta: float) -> void:
	if not shifting:
		return
	_radius += delta * WAVE_SPEED * (0.35 + _radius * 0.045)
	RenderingServer.global_shader_parameter_set("shift_radius", _radius)
	RenderingServer.global_shader_parameter_set("shift_mix", smoothstep(0.0, 1.0, progress()))
	for object in _objects:
		if object.waiting and object.global_position.distance_to(_origin) <= _radius:
			object.wave_arrived(target)
	if _radius >= WAVE_END:
		shifting = false
		era = target
		_apply_settled()
		shift_finished.emit(era)


func _apply_settled() -> void:
	var now := profile()
	RenderingServer.global_shader_parameter_set("shift_radius", -10.0)
	RenderingServer.global_shader_parameter_set("shift_mix", 0.0)
	RenderingServer.global_shader_parameter_set("era_a_fog", now.fog)
	RenderingServer.global_shader_parameter_set("era_a_tint", now.tint)
	RenderingServer.global_shader_parameter_set("era_a_glow", now.glow)
	RenderingServer.global_shader_parameter_set("era_a_high", now.high)
	RenderingServer.global_shader_parameter_set("era_a_pen", now.pen)
	for object in _objects:
		object.settle(era)
