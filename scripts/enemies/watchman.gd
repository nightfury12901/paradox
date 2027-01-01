class_name Watchman
extends Enemy
## The Broken Watchman: two blows on the beat, a lantern in the eyes, a whistle for his friends.
## He will drop everything to arrest an echo.


func wants_echo() -> bool:
	return state != State.ATTACK


func choose(far: float) -> MoveDefinition:
	if not _called and definition.call and fighter.health < definition.health * 0.6 and _friends_near():
		_called = true
		return definition.call
	if _special_wait <= 0.0 and definition.special and far > 2.5 and far < definition.special.reach:
		_special_wait = 11.0
		return definition.special
	return super(far)


func _friends_near() -> bool:
	for other in CombatManager.standing():
		if other != self and other.state == State.POST and other.global_position.distance_to(global_position) < definition.call.reach:
			return true
	return false


func flash(move: MoveDefinition) -> void:
	var t := create_tween()
	t.tween_property(light, "light_energy", 14.0, 0.05)
	t.tween_property(light, "light_energy", _lit, 0.7)
	var player := GameManager.player
	var to := global_position - player.global_position
	if CombatManager.inside(self, player.global_position, move) and not player.spells.safe() and player.camera.looks_at(global_position + Vector3.UP * 1.6):
		if to.length() < move.reach:
			CombatManager.blind(2.2)
			player.camera.dazzle.emit()
