class_name Talk
extends Interactable
## Two people talking. Lines are "WHO|WHAT"; E brings the next one. What it sets, it sets at the end.

signal finished

## Different words once this has happened, and again.
@export var lines: PackedStringArray = []
## Said the next time, and every time after.
@export var again: PackedStringArray = []
@export var other_lines: PackedStringArray = []
@export var other_after: StringName
## Where the other one's head is.
@export var face: Node3D
@export var starts_by_itself := false

var speaking := false
var _said := false
var _next := false
var _shown_at := 0.0


func use(by: Player) -> void:
	if speaking or not available():
		return
	speak(by)


func speak(by: Player) -> void:
	speaking = true
	GameManager.scene_held = true
	by.busy = true
	var words := lines
	if not other_after.is_empty() and TimelineManager.has_fact(other_after) and not other_lines.is_empty():
		words = other_lines
	elif (_said or TimelineManager.has_fact(sets_fact)) and not again.is_empty():
		words = again
	var cam := GameManager.camera()
	if face:
		var to := face.global_position - by.global_position
		by.rotation.y = atan2(-to.x, -to.z)
		cam.converse(face, by)
	by._anim.play("idle", 0.3)
	for line in words:
		var cutat := line.find("|")
		var who := line.left(cutat) if cutat > 0 else ""
		GameManager.world.hud.speak(who, line.substr(cutat + 1))
		_next = false
		_shown_at = Time.get_ticks_msec() * 0.001
		var patience := 3.0 + line.length() * 0.065
		while not _next and is_inside_tree() and Time.get_ticks_msec() * 0.001 - _shown_at < patience:
			await get_tree().process_frame
		if not is_inside_tree():
			return
	GameManager.world.hud.speak("", "")
	cam.stop_conversing()
	_said = true
	speaking = false
	GameManager.scene_held = false
	by.busy = false
	TimelineManager.set_fact(sets_fact)
	used.emit(by)
	finished.emit()


func _unhandled_input(event: InputEvent) -> void:
	if speaking and Time.get_ticks_msec() * 0.001 - _shown_at > 0.25:
		if event.is_action_pressed("interact") or event.is_action_pressed("strike") or event.is_action_pressed("leap"):
			_next = true
			get_viewport().set_input_as_handled()
