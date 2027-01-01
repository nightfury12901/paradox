extends Place
## The first room. He wakes, finds the Core, and lets himself out three hundred years ago.

@export var cradle: Interactable
@export var door: Node3D
@export var door_use: Interactable

var _shifted := false


func _ready() -> void:
	cradle.used.connect(_on_core)
	door_use.used.connect(_on_door)
	TimelineManager.shift_finished.connect(_on_shifted)


func arrive(player: Player, first: bool) -> void:
	var has_core := TimelineManager.has_fact(&"core_taken")
	player.wear_core(has_core)
	GameManager.world.hud.dial.visible = has_core
	if has_core:
		return
	GameManager.world.hud.controls.text = "W A S D  WALK     SHIFT  RUN     SPACE  JUMP     E  USE"
	ChronosManager.abilities.erase(ChronosManager.TIMELINE_SHIFT)
	if first:
		_wake(player)


func _wake(player: Player) -> void:
	GameManager.scene_held = true
	player.busy = true
	player.pose(&"wake")
	await get_tree().create_timer(2.4, false).timeout
	await player.act(&"wake", 0.0)
	if not is_inside_tree():
		return
	GameManager.scene_held = false
	player.busy = false
	GameManager.say("...WHERE IS EVERYONE?", 4.0)


func _on_core(by: Player) -> void:
	by.wear_core(true)
	by.camera.kick(0.35)
	Burst.at(get_tree().current_scene, cradle.global_position, 24, 3.5, 1.1)
	GameManager.world.hud.dial.visible = true
	await get_tree().create_timer(2.6, false).timeout
	ChronosManager.unlock(ChronosManager.TIMELINE_SHIFT)
	SaveManager.save()


func _on_shifted(era: int) -> void:
	if era == TimelineManager.Era.PAST and not _shifted and not TimelineManager.has_fact(&"chamber_unlocked"):
		_shifted = true
		GameManager.say("THE SAME ROOM. SOMEBODY HAS MADE THE BED.", 4.5)


func _on_door(_by: Player) -> void:
	create_tween().tween_property(door, "rotation:y", -1.5, 1.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	GameManager.world.go_to(&"square", &"start")
