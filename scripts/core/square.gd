extends Place
## The Clockwork Square: what the camera looks at, what he says, and the door into the tower.

@export var puzzle: Puzzle
@export var mechanism: Node3D
@export var clock: Node3D
@export var exit: Area3D
@export var gate: Node3D

var _shifted_once := false


func _ready() -> void:
	clock.awake = TimelineManager.has_fact(&"clock_restored")
	TimelineManager.history_changed.connect(_on_history)
	TimelineManager.shift_finished.connect(_on_shifted)
	mechanism.lowered.connect(func() -> void: GameManager.camera().kick(0.9))
	exit.body_entered.connect(_on_exit)
	gate.raised.connect(func() -> void: GameManager.camera().kick(0.8))


func _on_history(fact: StringName) -> void:
	if not GameManager.player:
		return
	var camera := GameManager.camera()
	if fact == &"lever_pulled":
		camera.look_at_point(Vector3(0, 1.5, -7), 4.4)
	elif fact == &"gear_lost":
		camera.look_at_point(Vector3(1.2, 0.3, 1.2), 2.6)
	elif fact == &"gate_seen":
		GameManager.say("IT LIFTS FOR ONE OF US. IT WILL OPEN FOR TWO.", 5.0)
		ChronosManager.unlock(ChronosManager.TEMPORAL_ECHO)
	elif fact == &"gate_raised":
		GameManager.say("THANK YOU, WHOEVER I WAS.", 4.5)
	elif fact == &"clock_restored":
		clock.awake = true
	elif fact == &"ambush_won":
		_end()


## As far as the game goes for now.
func _end() -> void:
	GameManager.say("THEY HEARD THE CLOCK. THEN SO HAS EVERYONE ELSE.", 5.0)
	await get_tree().create_timer(6.0, false).timeout
	if is_inside_tree():
		GameManager.scene_held = true
		GameManager.player.busy = true
		GameManager.world.hud.ending = true
		GameManager.world.hud.show_end()


func _on_shifted(era: int) -> void:
	if not GameManager.player:
		return
	if not _shifted_once:
		_shifted_once = true
		GameManager.say("THE SAME SQUARE. THE SAME STONES. BEFORE.", 4.5)
	elif era == TimelineManager.Era.PRESENT and TimelineManager.has_fact(&"bridge_lowered"):
		GameManager.camera().look_at_point(Vector3(0, 0.5, -7), 1.6)
		GameManager.say("IT HAS BEEN STANDING HERE ALL THIS TIME.", 4.5)


func _on_exit(body: Node3D) -> void:
	if body is Player and TimelineManager.era == TimelineManager.Era.PRESENT and not TimelineManager.shifting:
		GameManager.world.go_to(&"tower", &"door")
