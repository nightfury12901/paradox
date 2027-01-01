class_name Puzzle
extends Node
## Watches history and reports when its definition has been satisfied.

signal solved

@export var definition: PuzzleDefinition

var is_solved := false


func _ready() -> void:
	is_solved = TimelineManager.has_fact(definition.completion_fact)
	TimelineManager.history_changed.connect(func(_fact: StringName) -> void: check())
	check.call_deferred()


func current_step() -> int:
	for i in definition.steps.size():
		if not TimelineManager.has_fact(definition.steps[i]):
			return i
	return definition.steps.size()


func check() -> void:
	if not definition.after_fact.is_empty() and not TimelineManager.has_fact(definition.after_fact):
		return
	var step := current_step()
	if step < definition.steps.size():
		GameManager.hint(definition.hints[step])
	elif not is_solved:
		is_solved = true
		GameManager.hint(definition.done_hint)
		TimelineManager.set_fact(definition.completion_fact)
		SaveManager.save()
		solved.emit()
