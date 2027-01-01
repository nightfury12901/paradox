extends Node3D
## The Clockwork Square: connects the puzzle to the camera and runs the ending.

@export var player: Player
@export var camera: CameraRig
@export var puzzle: Puzzle
@export var mechanism: Node3D
@export var clock: Node3D
@export var clock_past: Node3D
@export var hud: Node
@export var exit: Area3D
@export var gate: Node3D
@export var page: CanvasItem

var _ending := false
var _memory := 0.0
var _shifted_once := false


func _ready() -> void:
	(page.material as ShaderMaterial).set_shader_parameter("memory", 0.0)
	TimelineManager.history_changed.connect(_on_history)
	TimelineManager.shift_finished.connect(_on_shifted)
	mechanism.lowered.connect(func() -> void: camera.kick(0.9))
	exit.body_entered.connect(_on_exit)
	gate.raised.connect(func() -> void: camera.kick(0.8))
	player.echoes.recording_started.connect(_tint.bind(0.8))
	player.echoes.recording_ended.connect(func(_kept: bool) -> void: _tint(0.0))
	hud.show_title()


func _on_history(fact: StringName) -> void:
	if fact == &"lever_pulled":
		camera.look_at_point(Vector3(0, 1.5, -7), 4.4)
	elif fact == &"gear_lost":
		camera.look_at_point(Vector3(1.2, 0.3, 1.2), 2.6)
	elif fact == &"gate_seen":
		GameManager.say("IT LIFTS FOR ONE OF US. IT WILL OPEN FOR TWO.", 5.0)
		ChronosManager.unlock(ChronosManager.TEMPORAL_ECHO)
	elif fact == &"gate_raised":
		GameManager.say("THANK YOU, WHOEVER I WAS.", 4.5)


func _tint(amount: float) -> void:
	var paper: ShaderMaterial = page.material
	var apply := func(v: float) -> void:
		_memory = v
		paper.set_shader_parameter("memory", v)
	create_tween().tween_method(apply, _memory, amount, 0.35)


func _on_shifted(era: int) -> void:
	if not _shifted_once:
		_shifted_once = true
		GameManager.say("THE SAME SQUARE. THE SAME STONES. BEFORE.", 4.5)
	elif era == TimelineManager.Era.PRESENT and TimelineManager.has_fact(&"bridge_lowered"):
		camera.look_at_point(Vector3(0, 0.5, -7), 1.6)
		GameManager.say("IT HAS BEEN STANDING HERE ALL THIS TIME.", 4.5)


func _on_exit(body: Node3D) -> void:
	if body != player or _ending or TimelineManager.era != TimelineManager.Era.PRESENT:
		return
	_ending = true
	player.busy = true
	ChronosManager.locked = true
	hud.ending = true
	await hud.fade(1.0, 1.2)
	player.global_position = Vector3(0.3, 0.05, -6.2)
	player.rotation.y = 0.0
	player.velocity = Vector3.ZERO
	camera.held = true
	camera.yaw = 0.05
	camera.pitch = 0.42
	await hud.fade(0.0, 1.6)
	await get_tree().create_timer(0.8).timeout
	clock.awake = true
	GameManager.say("THE CLOCK BEGINS TO MOVE.", 4.5)
	await get_tree().create_timer(5.2).timeout
	hud.show_end()
