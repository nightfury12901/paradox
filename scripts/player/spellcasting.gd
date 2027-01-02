class_name Spellcasting
extends Node
## How Elias fights: he moves his empty hands and the clock hand cuts where they point. Close by it slashes, from afar it
## throws seconds; then the great hour stroke, the returned blow and the skipped second.
## The player script owns walking; while acting() is true it asks drive() where to go instead.

signal hurt
signal undone

const BUFFER := 0.18
const BLINK := 3.2
const BLINK_TIME := 0.18
const SAFE := 0.32
## Nearer than this the light attack cuts; beyond it, it throws.
const ARMS_LENGTH := 4.8

## The chain up close, and the one from afar.
@export var cut: MoveDefinition
@export var light: MoveDefinition
@export var heavy: MoveDefinition
@export var counter: MoveDefinition
@export var finisher: MoveDefinition
@export var hand: ClockHand
@export var fighter: Fighter

var blink_age := 99.0
var hurt_left := 0.0
var mercy := 0.0

var _player: Player
var _wish := &""
var _wish_age := 99.0
var _step := 0
var _chain_left := 0.0
var _blink_dir := Vector3.ZERO
var _push := Vector3.ZERO
var _prey: Enemy
var _meshes: Array[GeometryInstance3D] = []


func _ready() -> void:
	_player = get_parent()
	fighter.released.connect(_on_released)
	fighter.finished.connect(func(_m: MoveDefinition) -> void: _prey = null)
	CombatManager.fight_changed.connect(_on_fight)
	TimelineManager.history_changed.connect(func(_f: StringName) -> void: _arm())
	_arm()


func setup(anim: AnimationPlayer, meshes: Array[GeometryInstance3D]) -> void:
	fighter.anim = anim
	_meshes = meshes


func armed() -> bool:
	return TimelineManager.has_fact(&"escapement_taken")


func _arm() -> void:
	hand.show_hand(armed())


func _on_fight(on: bool) -> void:
	if hand.mode == ClockHand.Mode.REST or hand.mode == ClockHand.Mode.HOVER:
		hand.mode = ClockHand.Mode.HOVER if on else ClockHand.Mode.REST


## True while his body is not his to walk with.
func acting() -> bool:
	return blinking() or hurt_left > 0.0 or fighter.move != null


func blinking() -> bool:
	return blink_age < BLINK_TIME + 0.14


func safe() -> bool:
	return blink_age < SAFE + 0.05 or mercy > 0.0 or (fighter.move != null and fighter.move.kind == MoveDefinition.Kind.DROP)


func ask(what: StringName) -> void:
	_wish = what
	_wish_age = 0.0


func handle(event: InputEvent) -> bool:
	if event.is_action_pressed("lock"):
		if CombatManager.in_fight or CombatManager.target:
			CombatManager.toggle_lock()
		return true
	if event.is_action_pressed("next_target") and CombatManager.in_fight:
		CombatManager.next_target()
		return true
	if not armed():
		return false
	if event.is_action_pressed("next_hand"):
		CombatManager.next_hand()
		return true
	for i in 5:
		if event.is_action_pressed("hand_%d" % (i + 1)):
			if i < CombatManager.hands.size():
				CombatManager.choose_hand(CombatManager.hands[i])
			return true
	for what: StringName in [&"strike", &"heavy", &"dodge"]:
		if event.is_action_pressed(what):
			ask(what)
			return true
	return false


## An enemy whose balance is gone, close enough to end.
func open_enemy() -> Enemy:
	for enemy in CombatManager.standing():
		if enemy.state == Enemy.State.OPEN and enemy.global_position.distance_to(_player.global_position) < 5.0:
			return enemy
	return null


func tick(delta: float) -> void:
	fighter.tick(delta)
	blink_age += delta
	hurt_left = maxf(hurt_left - delta, 0.0)
	mercy = maxf(mercy - delta, 0.0)
	_wish_age += delta
	_chain_left -= delta
	hand.target = CombatManager.target
	if _wish != &"" and _wish_age <= BUFFER and not _player.held_up():
		if _try(_wish):
			_wish = &""


func _try(what: StringName) -> bool:
	if hurt_left > 0.12 or blink_age < 0.05 + BLINK_TIME:
		return false
	var m := fighter.move
	if what == &"dodge":
		if m and not (fighter.in_startup() and not m.armoured) and not (fighter.in_recovery() and fighter.time >= m.startup + m.active + m.cancel_after):
			return false
		if not _player.is_on_floor():
			return false
		_blink()
		return true
	if what == &"finish":
		var enemy := open_enemy()
		if not enemy or (m and not fighter.in_recovery()):
			return false
		_prey = enemy
		enemy.hold_for_finish()
		_face(enemy, 1.0)
		fighter.begin(finisher)
		hand.drop(enemy.global_position, finisher.startup * 2.0)
		Sigil.draw(get_tree().current_scene, Transform3D(Basis(Vector3.RIGHT, -PI / 2), enemy.global_position + Vector3.UP * 0.05), 4.2, 0.6, 0.5, 1.2)
		return true
	if not _player.is_on_floor():
		return false
	if what == &"strike":
		var threat := _glinting_enemy()
		if threat and (not m or not fighter.in_active()):
			_counter(threat)
			return true
	if m and not fighter.in_recovery():
		return false
	if what == &"heavy":
		_begin(heavy)
		hand.sweep(heavy.startup / 0.52)
		Sigil.draw(get_tree().current_scene, Transform3D(Basis(Vector3.RIGHT, -PI / 2), _player.global_position + Vector3.UP * 0.06), heavy.reach * 2.0, heavy.startup, 0.5, 0.8)
		return true
	if _chain_left <= 0.0:
		_step = 0
	var step := _next_in_chain()
	_begin(step)
	if step.kind == MoveDefinition.Kind.SLASH:
		hand.slash(step.way, (step.startup + step.active) / 0.88)
	_step = _step + 1 if step.next else 0
	_chain_left = step.length() + 0.35
	return true


func _next_in_chain() -> MoveDefinition:
	var foe := CombatManager.aim()
	var close := not foe or _gap(foe) < ARMS_LENGTH or not CombatManager.clinging().is_empty()
	var step := cut if close else light
	for i in _step:
		if step.next:
			step = step.next
	return step


func _gap(foe: Enemy) -> float:
	var to := foe.global_position - _player.global_position
	return Vector2(to.x, to.z).length() - foe.definition.girth


func _begin(m: MoveDefinition) -> void:
	_face(CombatManager.aim(), 1.0)
	fighter.begin(m)


func _face(enemy: Enemy, weight: float) -> void:
	var dir := Basis(Vector3.UP, _player.camera.yaw) * Vector3.FORWARD
	if is_instance_valid(enemy):
		dir = enemy.global_position - _player.global_position
	_player.rotation.y = lerp_angle(_player.rotation.y, atan2(-dir.x, -dir.z), weight)


func _glinting_enemy() -> Enemy:
	for enemy in CombatManager.standing():
		if enemy.fighter.glinting() and enemy.global_position.distance_to(_player.global_position) < enemy.fighter.move.reach + 2.2:
			return enemy
	return null


func _counter(enemy: Enemy) -> void:
	_face(enemy, 1.0)
	fighter.begin(counter)
	mercy = 0.5
	var mid := _player.global_position + Vector3.UP * 1.3 - _player.global_basis.z * 0.9
	Sigil.draw(get_tree().current_scene, Transform3D(_player.global_basis.orthonormalized(), mid), 1.7, 0.08, 0.35, 2.0)
	Burst.at(get_tree().current_scene, mid, 22, 6.0, 1.3)
	_player.camera.kick(0.6)
	CombatManager.add_tension(20.0)
	CombatManager.countered.emit(enemy)
	enemy.take_hit(_player.global_position, counter, 1.0)


func _blink() -> void:
	fighter.cancel()
	_step = 0
	blink_age = 0.0
	var wish := _player.wish_direction()
	_blink_dir = wish if wish.length() > 0.1 else _player.global_basis.z
	var back := _blink_dir.dot(-_player.global_basis.z) < -0.3
	if not back:
		_player.rotation.y = atan2(-_blink_dir.x, -_blink_dir.z)
	fighter.anim.stop(true)
	fighter.anim.play("blink_b" if back else "blink", 0.03)
	_ghost()
	_gild(true)


## What he was a moment ago stays where it stood, in gold line.
func _ghost() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var ghost := Node3D.new()
	get_tree().current_scene.add_child(ghost)
	var copies: Array[MeshInstance3D] = []
	for mesh in _meshes:
		if mesh is MeshInstance3D and mesh.skin:
			var still := MeshInstance3D.new()
			still.mesh = (mesh as MeshInstance3D).bake_mesh_from_current_skeleton_pose()
			still.material_override = preload("res://shaders/materials/echo.tres")
			still.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			ghost.add_child(still)
			still.global_transform = mesh.global_transform
			copies.append(still)
	var show := func(v: float) -> void:
		for c in copies: c.set_instance_shader_parameter("presence", v)
	show.call(0.8)
	var t := ghost.create_tween()
	t.tween_method(show, 0.8, 0.0, 0.45)
	t.tween_callback(ghost.queue_free)


func _gild(on: bool) -> void:
	for mesh in _meshes:
		mesh.material_override = preload("res://shaders/materials/echo.tres") if on else null


func drive(delta: float) -> Vector3:
	if blink_age < BLINK_TIME:
		return _blink_dir * BLINK / BLINK_TIME
	if blink_age - delta < BLINK_TIME and _meshes and _meshes[0].material_override:
		_gild(false)
	if hurt_left > 0.0:
		_push = _push.move_toward(Vector3.ZERO, delta * 14.0)
		return _push
	var m := fighter.move
	if not m:
		return Vector3.ZERO
	if fighter.in_startup():
		var foe := _prey if _prey else CombatManager.aim()
		_face(foe, 1.0 - exp(-14.0 * delta))
		var go := m.step
		if m.kind == MoveDefinition.Kind.SLASH and is_instance_valid(foe):		# steps to where the blow will reach, and no nearer
			go = clampf(_gap(foe) - 1.7, 0.0, m.step * 2.0)
		return -_player.global_basis.z * go / m.startup
	return Vector3.ZERO


func _on_released(m: MoveDefinition) -> void:
	match m.kind:
		MoveDefinition.Kind.DARTS:
			CombatManager.cast_darts(_player, m, CombatManager.aim())
			_player.echoes.note_cast(m)
		MoveDefinition.Kind.SWEEP:
			_player.camera.kick(0.45)
			Powers.stroke(_player)
		MoveDefinition.Kind.SLASH:
			if not m.next:
				_all_together(m)
		MoveDefinition.Kind.DROP:
			if is_instance_valid(_prey):
				_prey.take_hit(_player.global_position, m, 1.0)
				Burst.at(get_tree().current_scene, _prey.global_position + Vector3.UP * 0.4, 30, 8.0, 1.5)
			CombatManager.heal(1)
			_player.camera.kick(1.0)


## The last blow of a chain: every other hand he has gathered strikes too.
func _all_together(m: MoveDefinition) -> void:
	var others := CombatManager.hands.size() - 1
	var foe := CombatManager.aim()
	if others < 1 or not is_instance_valid(foe) or _gap(foe) > m.reach + 0.5:
		return
	hand.join(foe.hurtbox.centre())
	await get_tree().create_timer(0.13, false).timeout
	if is_instance_valid(foe) and foe.in_play():
		foe.take_hit(_player.global_position, Powers.after(&"together", 5.0 * others, 4.0 * others, 0.05), 1.0)


func active_hits() -> void:
	if fighter.in_active() and fighter.move.kind == MoveDefinition.Kind.SLASH:
		Shot.cut_down(_player.global_position + Vector3.UP * 1.1 - _player.global_basis.z * 1.2, 1.9)
		if CombatManager.fan(_player, fighter, fighter.move) > 0:
			fighter.hit_stop(fighter.move.hit_stop)
			_player.camera.kick(0.16 if fighter.move.next else 0.38)
	if fighter.in_active() and fighter.move.kind == MoveDefinition.Kind.SWEEP:
		if CombatManager.fan(_player, fighter, fighter.move) > 0:
			fighter.hit_stop(fighter.move.hit_stop)


## Something reaches him. Returns false if he was not there: blinking, finishing someone, or just hurt.
func caught(_from: Vector3) -> bool:
	if blink_age < SAFE:
		if blink_age <= 0.14 * CombatManager.window():
			CombatManager.timed_evade()
			Burst.at(get_tree().current_scene, _player.global_position + Vector3.UP, 16, 5.0)
		return false
	return not (safe() or _player.rewinding)


## A blow arrives. Returns true if it landed.
func receive(from: Vector3, move: MoveDefinition) -> bool:
	if not caught(from):
		return false
	_player.echoes.cancel()
	fighter.cancel()
	_step = 0
	_prey = null
	CombatManager.lose(move.numerals)
	CombatManager.blow.emit(_player.global_position + Vector3.UP * 1.2, move.numerals > 1)
	_player.camera.kick(0.35 + 0.25 * move.numerals)
	mercy = 0.9
	hurt_left = 0.38
	var away := _player.global_position - from
	away.y = 0.0
	_push = away.normalized() * 4.2
	fighter.anim.stop(true)
	fighter.anim.play("hit" if randf() < 0.5 else "hit_b", 0.03)
	hurt.emit()
	if CombatManager.numerals <= 0:
		undone.emit()
	return true


func calm() -> void:
	fighter.cancel()
	_gild(false)
	blink_age = 99.0
	hurt_left = 0.0
	_wish = &""
	_prey = null
