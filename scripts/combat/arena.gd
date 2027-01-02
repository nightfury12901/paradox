class_name Arena
extends Node3D
## Where a boss is met: the way closes behind him, the fight is had, and the way opens again.

signal began
signal won

@export var boss: Boss
@export var trigger: Area3D
## Walls that stand only during the fight.
@export var bars: Array[Node3D] = []
@export var back_at: Marker3D
@export var opening := ""
@export var closing := ""
## The hand it was keeping, if any.
@export var gives: StringName
@export var needs_fact: StringName

var fighting := false


func _ready() -> void:
	boss.died.connect(_on_won)
	boss.went_back.connect(_stand_down)
	trigger.body_entered.connect(_on_entered)
	_bar(false)


func done() -> bool:
	return TimelineManager.has_fact(boss.fact)


func _on_entered(body: Node3D) -> void:
	if not body is Player or fighting or done() or not boss.in_play() or TimelineManager.shifting:
		return
	if not needs_fact.is_empty() and not TimelineManager.has_fact(needs_fact):
		return
	fighting = true
	var player := GameManager.player
	if back_at:
		player.checkpoint = back_at.global_transform
		SaveManager.reached(GameManager.world.place.id, back_at.global_transform)
	_bar(true)
	ChronosManager.locked = true
	player.busy = true
	GameManager.camera().look_at_point(boss.hurtbox.centre() + Vector3.UP * 0.4, 1.9)
	GameManager.say(opening, 4.5)
	CombatManager.boss = boss
	CombatManager.boss_changed.emit(boss)
	await get_tree().create_timer(1.0, false).timeout
	if not is_inside_tree():
		return
	boss.wake()
	GameManager.camera().kick(0.7)
	await get_tree().create_timer(1.7, false).timeout
	player.busy = GameManager.scene_held
	began.emit()


func _bar(on: bool) -> void:
	for b in bars:
		b.visible = on
		for c in b.find_children("*", "CollisionShape3D", true, false):
			c.set_deferred("disabled", not on)


func _stand_down() -> void:
	fighting = false
	ChronosManager.locked = false
	CombatManager.boss = null
	CombatManager.boss_changed.emit(null)
	_bar(false)


func _on_won() -> void:
	_stand_down()
	CombatManager.slow(1.6)
	GameManager.camera().kick(1.0)
	await get_tree().create_timer(2.2, false).timeout
	if not is_inside_tree():
		return
	CombatManager.heal()
	if not gives.is_empty():
		TimelineManager.set_fact(gives)
		GameManager.world.hud.show_hand(CombatManager.hands.back())
	if not closing.is_empty():
		GameManager.say(closing, 6.0)
	var player := GameManager.player
	player.checkpoint = player.global_transform
	SaveManager.reached(GameManager.world.place.id, player.global_transform)
	won.emit()
