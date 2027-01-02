extends Node
## Input map, what Elias carries, and starting over.

signal carried_changed(item: StringName)
signal message(text: String, seconds: float)
signal hint_changed(text: String)

const KEYS := {
	"move_forward": [KEY_W, KEY_UP], "move_back": [KEY_S, KEY_DOWN],
	"move_left": [KEY_A, KEY_LEFT], "move_right": [KEY_D, KEY_RIGHT],
	"run": [KEY_SHIFT], "interact": [KEY_E], "chronos": [KEY_Q], "rewind": [KEY_R], "echo": [KEY_F], "freeze": [KEY_C], "leap": [KEY_SPACE], "dodge": [KEY_CTRL], "strike": [], "heavy": [], "lock": [KEY_T], "next_target": [KEY_TAB], "next_hand": [KEY_X], "hint": [KEY_H], "hand_1": [KEY_1], "hand_2": [KEY_2], "hand_3": [KEY_3], "hand_4": [KEY_4], "hand_5": [KEY_5], "pause": [KEY_ESCAPE],
}
const MOUSE := {"strike": MOUSE_BUTTON_LEFT, "heavy": MOUSE_BUTTON_RIGHT, "lock": MOUSE_BUTTON_MIDDLE, "next_target": MOUSE_BUTTON_WHEEL_DOWN, "next_hand": MOUSE_BUTTON_WHEEL_UP}
const PAD := {
	"interact": JOY_BUTTON_A, "leap": JOY_BUTTON_A, "heavy": JOY_BUTTON_RIGHT_SHOULDER, "freeze": JOY_BUTTON_LEFT_SHOULDER, "lock": JOY_BUTTON_RIGHT_STICK, "next_target": JOY_BUTTON_DPAD_RIGHT, "next_hand": JOY_BUTTON_DPAD_UP, "hint": JOY_BUTTON_DPAD_DOWN, "chronos": JOY_BUTTON_Y, "rewind": JOY_BUTTON_X, "echo": JOY_BUTTON_B, "run": JOY_BUTTON_LEFT_STICK, "pause": JOY_BUTTON_START,
}
const STICK := {
	"strike": [JOY_AXIS_TRIGGER_RIGHT, 1.0], "dodge": [JOY_AXIS_TRIGGER_LEFT, 1.0],
	"move_forward": [JOY_AXIS_LEFT_Y, -1.0], "move_back": [JOY_AXIS_LEFT_Y, 1.0],
	"move_left": [JOY_AXIS_LEFT_X, -1.0], "move_right": [JOY_AXIS_LEFT_X, 1.0],
}

var player: Player
var world: World
## The puzzle whose hint is on the page.
var puzzle: Puzzle
## A scene is being played and keeps his hands.
var scene_held := false
## Where to begin without a title page: set by tests and by restarting.
var start_place: StringName = &""
var start_spawn: StringName = &"start"
## Which save to open when the main scene loads; 0 shows the title page.
var load_slot := 0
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
	for action: String in MOUSE:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE[action]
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
	CombatManager.reset()
	scene_held = false


## Opens the last save again, or the title page if there is none.
func restart(to_title := false) -> void:
	get_tree().paused = false
	load_slot = SaveManager.slot if SaveManager.enabled and not to_title else 0
	begin()
	get_tree().reload_current_scene()


func new_game(slot: int) -> void:
	begin()
	SaveManager.slot = slot
	SaveManager.played = 0.0
	SaveManager.enabled = true


func camera() -> CameraRig:
	return player.camera


func return_to_clock() -> void:
	if world:
		await world.return_to_clock()


func say(text: String, seconds := 4.0) -> void:
	message.emit(text, seconds)


func hint(text: String) -> void:
	hint_changed.emit(text)
