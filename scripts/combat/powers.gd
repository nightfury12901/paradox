class_name Powers
extends RefCounted
## What each clock hand adds to a blow. Afterblows do not channel, so nothing here can set itself off again.

const FIRE := Color(1.0, 0.36, 0.10)
const INK := Color(0.52, 0.10, 0.16)
const FROST := Color(0.42, 0.86, 1.0)
const STORM := Color(0.80, 0.62, 1.0)

static var _after: Dictionary[StringName, MoveDefinition] = {}


static func after(name: StringName, damage: float, poise: float, stop := 0.0) -> MoveDefinition:
	if not _after.has(name):
		var m := MoveDefinition.new()
		m.id = name
		m.kind = MoveDefinition.Kind.DARTS
		_after[name] = m
	_after[name].damage = damage
	_after[name].poise = poise
	_after[name].hit_stop = stop
	return _after[name]


## Called for every blow of his that lands.
static func touch(enemy: Enemy, move: MoveDefinition, share: float) -> void:
	var hand: HandDefinition = CombatManager.hand
	if not hand:
		return
	var big := move.kind == MoveDefinition.Kind.SWEEP
	match hand.power:
		HandDefinition.Power.NONE:
			CombatManager.add_tension(3.0 * share)
		HandDefinition.Power.FIRE:
			enemy.ailment().burn(3.0 if not big else 5.0)
		HandDefinition.Power.INK:
			enemy.ailment().write(move.damage * share, move.poise * share)
		HandDefinition.Power.FROST:
			enemy.ailment().chill((1.0 if not big else 2.5) * share)
		HandDefinition.Power.STORM:
			_leap(enemy, move, share)


## What the great hour stroke leaves behind it.
static func stroke(player: Player) -> void:
	var hand: HandDefinition = CombatManager.hand
	if not hand or hand.power == HandDefinition.Power.NONE:
		return
	var tree := player.get_tree()
	var at := player.global_position
	var flat := Transform3D(Basis(Vector3.RIGHT, -PI / 2), at + Vector3.UP * 0.08)
	Sigil.draw(tree.current_scene, flat, 9.0, 0.12, 0.3, 2.4, hand.colour)
	Burst.at(tree.current_scene, at + Vector3.UP * 0.6, 34, 10.0, 1.6, hand.colour)
	for enemy in CombatManager.standing():
		var to := enemy.global_position - at
		if to.length() > 6.5:
			continue
		match hand.power:
			HandDefinition.Power.FIRE:
				enemy.ailment().burn(4.0)
			HandDefinition.Power.INK:
				enemy.shove(-to.normalized() * minf(to.length() * 2.6, 9.0))
			HandDefinition.Power.FROST:
				enemy.ailment().chill(1.5)
				enemy.shove(to.normalized() * 7.0)
			HandDefinition.Power.STORM:
				Bolt.between(tree.current_scene, at + Vector3.UP * 4.0, enemy.hurtbox.centre(), hand.colour)
				enemy.take_hit(at, after(&"thunder", 12.0, 10.0, 0.05), 1.0)


static func _leap(enemy: Enemy, move: MoveDefinition, share: float) -> void:
	var tree := enemy.get_tree()
	var from := enemy.hurtbox.centre()
	var left := 2
	for other in CombatManager.standing():
		if left == 0:
			return
		if other != enemy and other.global_position.distance_to(enemy.global_position) < 6.0:
			left -= 1
			Bolt.between(tree.current_scene, from, other.hurtbox.centre(), STORM)
			other.take_hit(enemy.global_position, after(&"leap", move.damage * 0.5, move.poise * 0.5), share)
	if left == 2:		# nobody to leap to: it strikes the same one again
		Bolt.between(tree.current_scene, from + Vector3(randf_range(-1, 1), 3.5, randf_range(-1, 1)), from, STORM)
		enemy.take_hit(enemy.global_position + Vector3.UP, after(&"leap", move.damage * 0.3, move.poise * 0.4), share)
