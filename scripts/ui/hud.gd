extends CanvasLayer
## Everything drawn over the picture: the Core dial, prompts, words, titles and the pause page.

const INK := Color(0.045, 0.04, 0.045)
const BONE := Color(0.93, 0.90, 0.84)

var ending := false

@onready var dial: Control = $Dial
@onready var prompt: Control = $Prompt
@onready var words: Control = $Words
@onready var hint: Label = $Hint
@onready var title: Control = $Title
@onready var veil: ColorRect = $Veil
@onready var pause: Control = $Pause
@onready var end_page: Control = $End
@onready var controls: Label = $Controls

var _say_until := 0.0
var _hint_text := ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	GameManager.message.connect(_on_message)
	GameManager.hint_changed.connect(_on_hint)
	GameManager.player.focus_changed.connect(_on_focus)
	TimelineManager.shift_started.connect(func(_a: int, b: int) -> void: dial.turn_to(b))
	ChronosManager.ability_unlocked.connect(_on_unlocked)
	words.modulate.a = 0.0
	prompt.modulate.a = 0.0
	hint.modulate.a = 0.0
	controls.modulate.a = 0.0
	pause.visible = false
	end_page.visible = false
	$Pause/Box/Resume.pressed.connect(toggle_pause)
	$Pause/Box/Restart.pressed.connect(GameManager.restart)
	$Pause/Box/Quit.pressed.connect(get_tree().quit)
	$End/Box/Again.pressed.connect(GameManager.restart)
	$End/Box/Quit.pressed.connect(get_tree().quit)


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") and not ending:
		toggle_pause()
		get_viewport().set_input_as_handled()


func toggle_pause() -> void:
	var on := not get_tree().paused
	get_tree().paused = on
	pause.visible = on
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if on else Input.MOUSE_MODE_CAPTURED
	if on:
		$Pause/Box/Resume.grab_focus()


func show_title() -> void:
	veil.color.a = 1.0
	title.modulate.a = 0.0
	GameManager.player.busy = true
	var t := create_tween()
	t.tween_property(title, "modulate:a", 1.0, 1.0)
	t.tween_property(veil, "color:a", 0.0, 2.2)
	t.tween_callback(func() -> void: GameManager.player.busy = false)
	t.tween_property(title, "modulate:a", 0.0, 1.0)
	t.tween_property(controls, "modulate:a", 1.0, 0.6)
	t.parallel().tween_property(hint, "modulate:a", 1.0, 0.6)
	t.tween_interval(9.0)
	t.tween_property(controls, "modulate:a", 0.0, 1.5)


func show_end() -> void:
	end_page.modulate.a = 0.0
	end_page.visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	create_tween().tween_property(end_page, "modulate:a", 1.0, 1.4)
	$End/Box/Again.grab_focus()


func fade(to: float, seconds: float) -> void:
	var t := create_tween()
	t.tween_property(veil, "color:a", to, seconds)
	await t.finished


func _on_message(text: String, seconds: float) -> void:
	if text.is_empty():
		return
	words.write(text)
	_say_until = Time.get_ticks_msec() / 1000.0 + seconds
	create_tween().tween_property(words, "modulate:a", 1.0, 0.2)


func _on_hint(text: String) -> void:
	if text == _hint_text:
		return
	_hint_text = text
	hint.text = text


func _on_unlocked(ability: StringName) -> void:
	controls.text = {
		ChronosManager.REWIND: "R  REWIND.  STAND NEAR WHAT MOVED, AND CALL IT BACK",
		ChronosManager.TEMPORAL_ECHO: "F  ECHO.  PRESS TO RECORD YOURSELF, PRESS AGAIN TO SEND IT OUT",
	}.get(ability, "")
	var t := create_tween()
	t.tween_property(controls, "modulate:a", 1.0, 0.6)
	t.tween_interval(11.0)
	t.tween_property(controls, "modulate:a", 0.0, 1.5)


func _on_focus(target: Interactable) -> void:
	if target:
		prompt.show_for(target)
	create_tween().tween_property(prompt, "modulate:a", 1.0 if target else 0.0, 0.14)


func _process(_delta: float) -> void:
	if words.modulate.a >= 1.0 and Time.get_ticks_msec() / 1000.0 > _say_until:
		create_tween().tween_property(words, "modulate:a", 0.0, 0.5)
	if ending:
		dial.visible = false
		hint.visible = false
