class_name Ailment
extends Node
## What clings to an enemy after a hand has touched it: fire that eats, ink that repeats the blow, frost that slows.

const BITE := 0.5

var fire := 0.0
var flames := 0
var frost := 0.0
var ink := 0.0

var _enemy: Enemy
var _bite := 0.0
var _echoes: Array[Dictionary] = []


func _init(enemy: Enemy) -> void:
	_enemy = enemy


## The third time he sets it alight it bursts, and lights whoever stands close.
func burn(seconds: float) -> void:
	fire = maxf(fire, seconds)
	flames += 1
	if flames >= 5:
		flames = 0
		var at := _enemy.hurtbox.centre()
		Burst.at(get_tree().current_scene, at, 40, 9.0, 1.8, Powers.FIRE)
		CombatManager.blow.emit(at, true)
		for other in CombatManager.standing():
			var d := other.global_position.distance_to(_enemy.global_position)
			if d < 3.2:
				if other != _enemy:
					other.ailment().fire = 3.0
				other.take_hit.call_deferred(_enemy.global_position, Powers.after(&"flare", 16.0, 14.0, 0.05), 1.0)


## What the Ink Hand writes happens twice.
func write(damage: float, poise: float) -> void:
	ink = 1.0
	_echoes.append({"in": 0.55, "damage": damage * 0.45, "poise": poise * 0.45})


func chill(amount: float) -> void:
	frost = minf(frost + amount, 7.0)
	if frost >= 5.5:
		frost = 3.0
		Burst.at(get_tree().current_scene, _enemy.hurtbox.centre(), 30, 6.0, 1.5, Powers.FROST)
		if _enemy.definition.small and _enemy.can_freeze():
			_enemy.freeze(1.7)
		else:
			_enemy.fighter.hit_stop(0.5)


func clear() -> void:
	fire = 0.0
	frost = 0.0
	ink = 0.0
	flames = 0
	_echoes.clear()
	_enemy.fighter.pace = 1.0
	_enemy.stain(Color(0, 0, 0, 0))


func _physics_process(delta: float) -> void:
	if _enemy.state == Enemy.State.DEAD:
		if fire + frost + ink > 0.0:
			clear()
		return
	var d := delta * CombatManager.clock
	fire = maxf(fire - d, 0.0)
	frost = maxf(frost - d * 0.55, 0.0)
	ink = maxf(ink - d, 0.0)
	_enemy.fighter.pace = lerpf(1.0, 0.55, clampf(frost / 4.0, 0.0, 1.0))
	if fire > 0.0:
		_bite += d
		if _bite >= BITE:
			_bite = 0.0
			_enemy.singe(3.0)
			if is_inside_tree():
				Burst.at(get_tree().current_scene, _enemy.hurtbox.centre() + Vector3(randf_range(-0.2, 0.2), 0.2, randf_range(-0.2, 0.2)), 5, 2.4, 1.2, Powers.FIRE)
	for e in _echoes.duplicate():
		e.in -= d
		if e.in <= 0.0:
			_echoes.erase(e)
			if _enemy.in_play():
				Burst.at(get_tree().current_scene, _enemy.hurtbox.centre(), 12, 4.0, 1.3, Powers.INK)
				_enemy.take_hit(_enemy.global_position - _enemy.global_basis.z, Powers.after(&"rewritten", e.damage, e.poise, 0.03), 1.0)
	if _enemy.state == Enemy.State.DEAD:
		return
	if fire > 0.0:
		_enemy.stain(Color(Powers.FIRE, 0.55 + 0.25 * sin(CombatManager.beat * 18.0)))
	elif frost > 0.0:
		_enemy.stain(Color(Powers.FROST, clampf(frost / 4.0, 0.15, 0.85)))
	else:
		_enemy.stain(Color(Powers.INK, ink * 0.7))
