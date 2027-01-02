class_name Puzzle
extends Node
## Watches history and reports when its definition has been satisfied. If he stays on one step for long, it says a little
## more each time, and in the end shows him the place itself.

signal solved

## Seconds on one step before the first help, and between one help and the next.
const PATIENCE := 55.0
const AGAIN := 40.0
const OFFER := 25.0

@export var definition: PuzzleDefinition
## What each step is done with: the last help puts a light on it.
@export var marks: Array[Node3D] = []

var is_solved := false
var told := 0

var _step := -1
var _stuck := 0.0
var _beacon: Beacon


func _ready() -> void:
	is_solved = TimelineManager.has_fact(definition.completion_fact)
	TimelineManager.history_changed.connect(func(_fact: StringName) -> void: check())
	check.call_deferred()


func _exit_tree() -> void:
	if GameManager.puzzle == self:
		GameManager.puzzle = null


func current_step() -> int:
	for i in definition.steps.size():
		if not TimelineManager.has_fact(definition.steps[i]):
			return i
	return definition.steps.size()


func check() -> void:
	if not definition.after_fact.is_empty() and not TimelineManager.has_fact(definition.after_fact):
		return
	var step := current_step()
	if step != _step:
		_step = step
		_stuck = 0.0
		told = 0
		_light(false)
	if step < definition.steps.size():
		GameManager.puzzle = self
		GameManager.hint(definition.hints[step])
	elif not is_solved:
		is_solved = true
		if GameManager.puzzle == self:
			GameManager.puzzle = null
		GameManager.hint(definition.done_hint)
		TimelineManager.set_fact(definition.completion_fact)
		SaveManager.save()
		solved.emit()


func helps() -> PackedStringArray:
	return definition.help[_step].split("|", false) if _step >= 0 and _step < definition.help.size() else PackedStringArray()


## Whether the offer "H  A HINT" stands.
func offers() -> bool:
	return _stuck > OFFER and told < helps().size()


func _process(delta: float) -> void:
	if GameManager.puzzle != self or is_solved or CombatManager.in_fight or GameManager.scene_held:
		return
	_stuck += delta
	if told < helps().size() and _stuck > PATIENCE + AGAIN * told:
		tell()


func _unhandled_input(event: InputEvent) -> void:
	if GameManager.puzzle == self and event.is_action_pressed("hint") and not is_solved:
		tell()


func tell() -> void:
	var all := helps()
	if all.is_empty():
		return
	GameManager.say(all[mini(told, all.size() - 1)], 8.0)
	told += 1
	_stuck = maxf(_stuck, PATIENCE + AGAIN * (told - 1))
	if told >= all.size():
		_light(true)


func _light(on: bool) -> void:
	if is_instance_valid(_beacon):
		_beacon.queue_free()
	_beacon = null
	if on and _step < marks.size() and marks[_step]:
		_beacon = Beacon.new()
		_beacon.over = marks[_step]
		add_child(_beacon)
