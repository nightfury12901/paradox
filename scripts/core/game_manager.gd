extends Node
## Input map, what Elias carries, and starting over.

signal carried_changed(item: StringName)
signal message(text: String, seconds: float)
signal hint_changed(text: String)

const KEYS := {
	"move_forward": [KEY_W, KEY_UP], "move_back": [KEY_S, KEY_DOWN],
	"move_left": [KEY_A, KEY_LEFT], "move_right": [KEY_D, KEY_RIGHT],
	"run": [KEY_SHIFT], "interact": [KEY_E], "chronos": [KEY_Q], "rewind": [KEY_R], "echo": [KEY_F], "pause": [KEY_ESCAPE],
}
const PAD := {
	"interact": JOY_BUTTON_A, "chronos": JOY_BUTTON_Y, "rewind": JOY_BUTTON_X, "echo": JOY_BUTTON_B, "run": JOY_BUTTON_LEFT_STICK, "pause": JOY_BUTTON_START,
}
const STICK := {
	"move_forward": [JOY_AXIS_LEFT_Y, -1.0], "move_back": [JOY_AXIS_LEFT_Y, 1.0],
	"move_left": [JOY_AXIS_LEFT_X, -1.0], "move_right": [JOY_AXIS_LEFT_X, 1.0],
}

var player: Player
var carried: StringName = &"":
	set(value):
		carried = value
		carried_changed.emit(value)


func _enter_tree() -> void:
	for action: String in KEYS:
		InputMap.add_action(action, 0.2)
		for key: Key in KEYS[action]:
			var event := InputEventKey.new()
			event.physical_keycode = key
			InputMap.action_add_event(action, event)
	for action: String in PAD:
		var event := InputEventJoypadButton.new()
		event.button_index = PAD[action]
		InputMap.action_add_event(action, event)
	for action: String in STICK:
		var event := InputEventJoypadMotion.new()
		event.axis = STICK[action][0]
		event.axis_value = STICK[action][1]
		InputMap.action_add_event(action, event)


func _ready() -> void:
	begin()


func begin() -> void:
	carried = &""
	ChronosManager.reset()
	TimelineManager.reset()


func restart() -> void:
	get_tree().paused = false
	begin()
	get_tree().reload_current_scene()


func say(text: String, seconds := 4.0) -> void:
	message.emit(text, seconds)


func hint(text: String) -> void:
	hint_changed.emit(text)
