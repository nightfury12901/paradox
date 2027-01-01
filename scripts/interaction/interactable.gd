class_name Interactable
extends Area3D
## Anything Elias can use. What it needs, gives and changes is set in the inspector.

signal used(by: Player)

@export var prompt := "EXAMINE"
@export_multiline var says := ""
@export var enabled := true
## Levers and the like. Echoes carry nothing, so never for things that give or need an item.
@export var echo_can_use := false
@export_group("Conditions")
@export var needs_item: StringName
@export var needs_fact: StringName
@export var unless_fact: StringName
@export_multiline var refusal := ""
@export_group("Results")
@export var gives_item: StringName
@export var uses_up_item := false
@export var sets_fact: StringName
@export var animation: StringName = &"interact"
## Seconds into the animation when the result happens.
@export var acts_at := 0.55

var _owner_object: TemporalObject


func _ready() -> void:
	collision_layer = 2
	collision_mask = 0
	var node := get_parent()
	while node and not node is TemporalObject:
		node = node.get_parent()
	_owner_object = node as TemporalObject


func available() -> bool:
	if not enabled:
		return false
	if _owner_object and not _owner_object.active:
		return false
	if not unless_fact.is_empty() and TimelineManager.has_fact(unless_fact):
		return false
	return not (not gives_item.is_empty() and GameManager.carried == gives_item)


func satisfied() -> bool:
	if not needs_item.is_empty() and GameManager.carried != needs_item:
		return false
	return needs_fact.is_empty() or TimelineManager.has_fact(needs_fact)


## An echo obeys the same conditions, silently.
func use_as_echo() -> bool:
	if not echo_can_use or not available() or not satisfied() or not needs_item.is_empty() or not gives_item.is_empty():
		return false
	TimelineManager.set_fact(sets_fact)
	return true


func use(by: Player) -> void:
	if not available():
		return
	if not satisfied():
		GameManager.say(refusal)
		return
	if uses_up_item:
		GameManager.carried = &""
	if not gives_item.is_empty():
		GameManager.carried = gives_item
	if not says.is_empty():
		GameManager.say(says, 3.0 + says.length() * 0.045)
	TimelineManager.set_fact(sets_fact)
	used.emit(by)
