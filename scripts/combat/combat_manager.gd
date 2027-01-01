extends Node
## Keeps the fight: who is in it, whose turn it is, how fast it runs, and what Elias has left.

signal tension_changed(value: float)
signal numerals_changed(value: int)
signal fight_changed(on: bool)
signal target_changed(enemy: Enemy)
signal glint(enemy: Enemy)
signal blow(at: Vector3, heavy: bool)
signal evaded
signal countered(enemy: Enemy)

enum Difficulty { STORY, BALANCED, HARD }

const NUMERALS := 5
const WINDOWS := [1.6, 1.0, 0.75]
const SLOW := 0.35

var difficulty := Difficulty.BALANCED
## How fast time runs for enemies and what they throw. Elias always runs at 1.
var clock := 1.0
var tension := 0.0
var numerals := NUMERALS
var in_fight := false
var target: Enemy
var auto_lock := true

var _enemies: Array[Enemy] = []
var _slow_left := 0.0
var _turn: Enemy
var _blind_left := 0.0


func reset() -> void:
	clock = 1.0
	_slow_left = 0.0
	_turn = null
	tension = 0.0
	heal()
	_set_target(null)
	_set_fight(false)
	tension_changed.emit(tension)


func heal(amount := NUMERALS) -> void:
	numerals = mini(numerals + amount, NUMERALS)
	numerals_changed.emit(numerals)


func lose(amount: int) -> void:
	numerals = maxi(numerals - amount, 0)
	numerals_changed.emit(numerals)


func window() -> float:
	return WINDOWS[difficulty]


func add_tension(amount: float) -> void:
	tension = clampf(tension + amount, 0.0, 100.0)
	tension_changed.emit(tension)


## Time is free outside a fight, and costs tension inside one.
func can_pay(cost: float) -> bool:
	return not in_fight or tension >= cost


func pay(cost: float) -> bool:
	if not can_pay(cost):
		return false
	if in_fight and cost > 0.0:
		add_tension(-cost)
	return true


func register(enemy: Enemy) -> void:
	_enemies.append(enemy)


func unregister(enemy: Enemy) -> void:
	_enemies.erase(enemy)
	if _turn == enemy:
		_turn = null
	if target == enemy:
		_set_target(null)


func everyone() -> Array[Enemy]:
	return _enemies.duplicate()


## Enemies that are here, in this era, and alive.
func standing() -> Array[Enemy]:
	return _enemies.filter(func(e: Enemy) -> bool: return is_instance_valid(e) and e.in_play())


## Small enemies take turns. Returns true if this one may attack now.
func ask_turn(enemy: Enemy) -> bool:
	if _turn and _turn != enemy and is_instance_valid(_turn) and _turn.in_play() and _turn.state == Enemy.State.ATTACK:
		return false
	_turn = enemy
	return true


func slow(seconds: float) -> void:
	_slow_left = maxf(_slow_left, seconds)


func timed_evade() -> void:
	slow(0.9)
	add_tension(25.0)
	evaded.emit()


func toggle_lock() -> void:
	if target:
		auto_lock = false
		_set_target(null)
	else:
		auto_lock = true
		_blind_left = 0.0
		_set_target(_best_target())


## A lantern in the eyes: the lock breaks and cannot be had again for a moment.
func blind(seconds: float) -> void:
	_blind_left = seconds
	_set_target(null)


func _physics_process(delta: float) -> void:
	_slow_left = maxf(_slow_left - delta, 0.0)
	_blind_left = maxf(_blind_left - delta, 0.0)
	clock = move_toward(clock, SLOW if _slow_left > 0.0 else 1.0, delta * 6.0)
	var any := false
	for enemy in standing():
		any = any or enemy.fighting()
	_set_fight(any)
	if target and (not is_instance_valid(target) or not target.in_play() or target.global_position.distance_to(GameManager.player.global_position) > 18.0):
		_set_target(null)
	if not target and auto_lock and in_fight and _blind_left <= 0.0:
		_set_target(_best_target())


## Whom a spell is meant for: the marked one, or whoever he is plainly looking at.
func aim() -> Enemy:
	if target:
		return target
	var best := _best_target()
	if best:
		var to := best.global_position - GameManager.player.global_position
		if to.normalized().dot(Basis(Vector3.UP, GameManager.player.camera.yaw) * Vector3.FORWARD) > 0.9:
			return best
	return null


func _best_target() -> Enemy:
	var player := GameManager.player
	if not is_instance_valid(player):
		return null
	var best: Enemy = null
	var score := INF
	var look := Basis(Vector3.UP, player.camera.yaw) * Vector3.FORWARD
	for enemy in standing():
		var to := enemy.global_position - player.global_position
		if to.length() > 14.0:
			continue
		var s := to.length() * (1.6 - to.normalized().dot(look)) + (0.0 if enemy.fighting() else 8.0)
		if s < score:
			score = s
			best = enemy
	return best


func _set_target(enemy: Enemy) -> void:
	if enemy == target:
		return
	target = enemy
	target_changed.emit(enemy)


func _set_fight(on: bool) -> void:
	if on == in_fight:
		return
	in_fight = on
	if not on:
		auto_lock = true
		_set_target(null)
	fight_changed.emit(on)


## ---- spells

## Lets a spell go from a caster's hand. Echoes use it too, at a smaller share.
func cast_darts(caster: Node3D, move: MoveDefinition, at: Enemy, share := 1.0) -> void:
	var fwd := -caster.global_basis.z
	var side := caster.global_basis.x
	for i in move.count:
		var dart := TimeDart.new()
		var lane := (i - (move.count - 1) * 0.5)
		dart.move = move
		dart.share = share / move.count
		dart.target = at
		dart.reach = move.reach
		get_tree().current_scene.add_child(dart)
		dart.global_position = caster.global_position + Vector3.UP * 1.38 + fwd * 0.75 + side * lane * 0.28
		dart.aim(fwd.rotated(Vector3.UP, -lane * 0.22))


## Everything standing in a fan in front of the caster.
func fan(caster: Node3D, fighter: Fighter, move: MoveDefinition) -> int:
	var count := 0
	for enemy in standing():
		if inside(caster, enemy.global_position, move) and fighter.may_hit(enemy.fighter):
			enemy.take_hit(caster.global_position, move, 1.0)
			count += 1
	return count


func inside(from: Node3D, point: Vector3, move: MoveDefinition, girth := 0.4) -> bool:
	var to := point - from.global_position
	if absf(to.y) > 1.6:
		return false
	to.y = 0.0
	if to.length() > move.reach + girth:
		return false
	return to.length() < 0.5 or rad_to_deg((-from.global_basis.z).angle_to(to)) <= move.arc * 0.5
