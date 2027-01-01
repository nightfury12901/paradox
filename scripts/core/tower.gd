extends Place
## Inside the clock tower: the Escapement, the Watchman on the stair, the pendulum, the lift, and the great dial.

@export var exit: Area3D
@export var pendulum: Pendulum
@export var wheel: Node3D
@export var dial_light: OmniLight3D
@export var weight: Interactable

var _told_counter := false


func _ready() -> void:
	exit.body_entered.connect(_on_exit)
	weight.used.connect(func(_by: Player) -> void: GameManager.world.go_to(&"square", &"tower"))
	TimelineManager.history_changed.connect(_on_history)
	CombatManager.glint.connect(_on_glint)
	dial_light.light_energy = 6.0 if TimelineManager.has_fact(&"clock_restored") else 2.5


func arrive(_player: Player, first: bool) -> void:
	if first and not TimelineManager.has_fact(&"escapement_taken"):
		GameManager.say("FIVE FLOORS, ONCE. I CAN SEE THE SKY THROUGH MOST OF THEM.", 5.0)


func _physics_process(_delta: float) -> void:
	var player := GameManager.player
	if not player.is_on_floor():
		return
	var p := player.global_position
	if p.x < -5.3 and p.y > 4.2 and p.y < 5.0 and TimelineManager.has_fact(&"pendulum_started") and not TimelineManager.has_fact(&"pendulum_crossed"):
		TimelineManager.set_fact(&"pendulum_crossed")
		_mark_clock()
	elif p.y > 13.3 and not TimelineManager.has_fact(&"lift_solved"):
		TimelineManager.set_fact(&"lift_solved")
		_mark_clock()


## Where he comes back to, here and in the save.
func _mark_clock() -> void:
	var player := GameManager.player
	player.checkpoint = player.global_transform
	SaveManager.reached(id, player.global_transform)


func _on_history(fact: StringName) -> void:
	match fact:
		&"escapement_taken":
			GameManager.camera().kick(0.5)
			GameManager.world.hud._on_unlocked(&"escapement")
			_mark_clock()
		&"watchman_1_fallen":
			GameManager.say("HE WAS ONLY KEEPING THE STAIR.", 4.5)
			_mark_clock.call_deferred()
		&"pendulum_started":
			GameManager.camera().look_at_point(pendulum.step.global_position, 2.2)
			ChronosManager.unlock(ChronosManager.FREEZE)
			_mark_clock()
		&"clock_restored":
			_wake_clock()


func _on_glint(_enemy: Enemy) -> void:
	if _told_counter:
		return
	_told_counter = true
	GameManager.world.hud.tell("STRIKE AS IT GLINTS, AND THE BLOW GOES BACK")


func _wake_clock() -> void:
	_mark_clock()
	GameManager.scene_held = true
	create_tween().tween_property(wheel, "rotation:z", -TAU * 2.0, 5.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	create_tween().tween_property(dial_light, "light_energy", 6.0, 3.5)
	GameManager.camera().kick(0.8)
	await get_tree().create_timer(1.6, false).timeout
	GameManager.camera().look_at_point(Vector3(0, 21.0, 11), 5.0)
	GameManager.say("THERE. NOW SOMEBODY WILL KNOW WHAT TIME IT IS.", 5.0)
	await get_tree().create_timer(6.5, false).timeout
	if is_inside_tree():
		GameManager.scene_held = false
		GameManager.player.busy = false


func _on_exit(body: Node3D) -> void:
	if body is Player and TimelineManager.era == TimelineManager.Era.PRESENT and not TimelineManager.shifting:
		GameManager.world.go_to(&"square", &"tower")
