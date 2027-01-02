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
@onready var menu: Control = $Menu
@onready var slots: Control = $Slots

## The slots page is choosing where a new game goes, over what was there.
var _overwriting := false
var _say_until := 0.0
var _hint_text := ""
var _telling: Tween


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
	$Pause/Box/Restart.pressed.connect(func() -> void: GameManager.restart())
	$Pause/Box/Difficulty.pressed.connect(_next_difficulty)
	$Pause/Box/Music.pressed.connect(_next_level.bind(&"music_level"))
	$Pause/Box/Effects.pressed.connect(_next_level.bind(&"effects_level"))
	_name_levels()
	$Pause/Box/Title.pressed.connect(func() -> void: GameManager.restart(true))
	_name_difficulty()
	$Pause/Box/Quit.pressed.connect(get_tree().quit)
	$End/Box/Again.pressed.connect(func() -> void: GameManager.restart(true))
	menu.visible = false
	slots.visible = false
	$Menu/Box/Continue.pressed.connect(func() -> void: _open_slot(SaveManager.latest()))
	$Menu/Box/New.pressed.connect(_new_game)
	$Menu/Box/Load.pressed.connect(_show_slots.bind(false))
	$Menu/Box/Quit.pressed.connect(get_tree().quit)
	for i in range(1, 4):
		get_node("Slots/Box/Slot%d" % i).pressed.connect(_pick_slot.bind(i))
	$Slots/Box/Back.pressed.connect(show_menu)
	$End/Box/Quit.pressed.connect(get_tree().quit)


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") and not ending and not menu.visible and not slots.visible:
		toggle_pause()
		get_viewport().set_input_as_handled()


func toggle_pause() -> void:
	var on := not get_tree().paused
	get_tree().paused = on
	pause.visible = on
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if on else Input.MOUSE_MODE_CAPTURED
	if on:
		$Pause/Box/Resume.grab_focus()


func _next_difficulty() -> void:
	CombatManager.difficulty = ((CombatManager.difficulty + 1) % 3) as CombatManager.Difficulty
	SaveManager.save_settings()
	_name_difficulty()


func _name_difficulty() -> void:
	$Pause/Box/Difficulty.text = "FIGHTS: " + ["STORY", "BALANCED", "HARD"][CombatManager.difficulty]


## Ten steps and round again to none.
func _next_level(which: StringName) -> void:
	SaveManager.set(which, fmod(roundf(SaveManager.get(which) * 10.0) + 1.0, 11.0) / 10.0)
	SaveManager.save_settings()
	Sound.apply_levels()
	_name_levels()


func _name_levels() -> void:
	$Pause/Box/Music.text = "MUSIC: %d" % roundi(SaveManager.music_level * 10.0)
	$Pause/Box/Effects.text = "SOUND: %d" % roundi(SaveManager.effects_level * 10.0)


func show_menu() -> void:
	veil.color.a = 0.0
	title.modulate.a = 0.0
	dial.visible = false
	hint.visible = false
	menu.visible = true
	slots.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var any := SaveManager.latest() > 0
	$Menu/Box/Continue.visible = any
	$Menu/Box/Load.visible = any
	(($Menu/Box/Continue if any else $Menu/Box/New) as Button).grab_focus()


func _show_slots(overwriting: bool) -> void:
	_overwriting = overwriting
	menu.visible = false
	slots.visible = true
	$Slots/Sub.text = "WHICH PAGE SHALL BE WRITTEN OVER?" if overwriting else "WHERE WERE YOU?"
	for i in range(1, 4):
		var b: Button = get_node("Slots/Box/Slot%d" % i)
		b.text = SaveManager.describe(i)
		b.disabled = not overwriting and SaveManager.peek(i).is_empty()
	$Slots/Box/Back.grab_focus()


func _pick_slot(which: int) -> void:
	if _overwriting:
		_begin_in(which)
	else:
		_open_slot(which)


func _open_slot(which: int) -> void:
	GameManager.load_slot = which
	GameManager.begin()
	get_tree().reload_current_scene()


func _new_game() -> void:
	var free := SaveManager.empty_slot()
	if free == 0:
		_show_slots(true)
	else:
		_begin_in(free)


func _begin_in(which: int) -> void:
	menu.visible = false
	slots.visible = false
	await fade(1.0, 0.8)
	GameManager.new_game(which)
	var world := GameManager.world
	world.camera.drift = 0.0
	GameManager.player.visible = true
	dial.visible = true
	hint.visible = true
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	world.open(&"chamber", &"start")
	show_title()


func show_title() -> void:
	veil.color.a = 1.0
	title.modulate.a = 0.0
	GameManager.player.busy = true
	var t := create_tween()
	t.tween_property(title, "modulate:a", 1.0, 1.0)
	t.tween_property(veil, "color:a", 0.0, 2.2)
	t.tween_callback(func() -> void: GameManager.player.busy = GameManager.scene_held)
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


## Names over a black page, one at a time. "A|B" puts B large under A.
func roll(names: Array) -> void:
	words.modulate.a = 0.0
	controls.modulate.a = 0.0
	remove_child(title)
	add_child(title)		# above the veil
	for entry: String in names:
		var two := entry.split("|")
		$Title/Name.text = two[0] if two.size() == 1 else ""
		$Title/Chapter.text = "" if two.size() == 1 else two[0] + "\n\n" + two[1]
		var t := create_tween()
		t.tween_property(title, "modulate:a", 1.0, 0.7)
		t.tween_interval(2.2)
		t.tween_property(title, "modulate:a", 0.0, 0.7)
		await t.finished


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


## One line of a conversation; empty puts it away.
func speak(who: String, text: String) -> void:
	if text.is_empty():
		_say_until = 0.0
		return
	words.write(text, who)
	_say_until = INF
	create_tween().tween_property(words, "modulate:a", 1.0, 0.15)


## A clock hand that is his now.
func show_hand(what: HandDefinition) -> void:
	if not what:
		return
	var big: Label = $Title/Name
	var small: Label = $Title/Chapter
	var was := [big.text, small.text]
	big.text = what.title
	small.text = what.about
	big.modulate = what.colour
	var t := create_tween()
	t.tween_property(title, "modulate:a", 1.0, 0.5)
	t.tween_interval(3.4)
	t.tween_property(title, "modulate:a", 0.0, 0.8)
	t.tween_callback(func() -> void:
		big.text = was[0]
		small.text = was[1]
		big.modulate = Color.WHITE)
	tell("1 TO 5, OR X  CHOOSE A HAND")


## The name of a place or a chapter, once.
func show_chapter(name: String, under: String) -> void:
	$Title/Name.text = name
	$Title/Chapter.text = under
	var t := create_tween()
	t.tween_property(title, "modulate:a", 1.0, 0.9)
	t.tween_interval(2.6)
	t.tween_property(title, "modulate:a", 0.0, 1.0)


func _on_hint(text: String) -> void:
	if text == _hint_text:
		return
	_hint_text = text
	hint.text = text


func _on_unlocked(ability: StringName) -> void:
	controls.text = {
		&"escapement": "LEFT MOUSE  STRIKE     RIGHT MOUSE  THE HOUR STROKE     SPACE  SKIP A SECOND",
		ChronosManager.REWIND: "R  REWIND.  STAND NEAR WHAT MOVED, AND CALL IT BACK",
		ChronosManager.TIMELINE_SHIFT: "Q  SHIFT.  THE SAME PLACE, IN ANOTHER TIME",
		ChronosManager.FREEZE: "C  FREEZE.  HOLDS ONE MOVING THING STILL.  C AGAIN LETS IT GO",
		ChronosManager.TEMPORAL_ECHO: "F  ECHO.  PRESS TO RECORD YOURSELF, PRESS AGAIN TO SEND IT OUT",
	}.get(ability, "")
	tell(controls.text)


## A line about the controls, for a while.
func tell(text: String) -> void:
	controls.text = text
	if _telling:
		_telling.kill()
	_telling = create_tween()
	var t := _telling
	t.tween_property(controls, "modulate:a", 1.0, 0.6)
	t.tween_interval(11.0)
	t.tween_property(controls, "modulate:a", 0.0, 1.5)


func _on_focus(target: Interactable) -> void:
	if target:
		prompt.show_for(target)
	create_tween().tween_property(prompt, "modulate:a", 1.0 if target else 0.0, 0.14)


func _process(_delta: float) -> void:
	if words.modulate.a >= 1.0 and _say_until != INF and Time.get_ticks_msec() / 1000.0 > _say_until:
		create_tween().tween_property(words, "modulate:a", 0.0, 0.5)
	# What to do next can wait until the fight is over.
	hint.self_modulate.a = move_toward(hint.self_modulate.a, 0.0 if CombatManager.in_fight else 1.0, _delta * 2.0)
	if ending:
		dial.visible = false
		hint.visible = false
