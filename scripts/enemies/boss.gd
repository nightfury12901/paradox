class_name Boss
extends Enemy
## The one a region has been keeping. It fights in parts: at two thirds and one third of its strength it stops, says so,
## and goes on with more to do. Light blows rock it; only its balance, broken twice over, brings it down.

signal turned(phase: int)
signal went_back

@export var turns: PackedFloat32Array = [0.66, 0.33]
## Said at each turn.
@export var turn_lines: PackedStringArray = []
@export var roar: MoveDefinition
## How much quicker it gets in each part.
@export var quicken := 0.12

var _phase := 0


func phase() -> int:
	return _phase


func reset() -> void:
	if state == State.DEAD:
		return
	super()
	_phase = 0
	for m in get_tree().get_nodes_in_group(&"brood"):
		m.queue_free()
	Shot.clear_all()
	if dozes:
		_doze()
	went_back.emit()


func _doze() -> void:
	super()
	_shine(0.25)


func can_freeze() -> bool:
	return super() and _phase < 9


## Time slides off it: it can be held for a moment, and not for three seconds.
func freeze(seconds: float) -> void:
	super(minf(seconds, 1.4))


func take_hit(from: Vector3, move: MoveDefinition, share: float) -> void:
	if state == State.ATTACK and fighter.move == roar:
		share *= 0.15
	super(from, move, share)
	if state == State.DEAD:
		return
	if state == State.OPEN and move.kind == MoveDefinition.Kind.DROP:		# midnight strikes once; then it gets up
		fighter.poise = 0.0
		_rest = 1.1
		_enter(State.STALK)
		return
	if _phase < turns.size() and fighter.health <= fighter.max_health * turns[_phase] and state != State.OPEN:
		_turn()


func _enter(next: State) -> void:
	# It got up again: the part that should have begun while it was down begins now.
	if state == State.OPEN and next == State.STALK and _phase < turns.size() and fighter.health <= fighter.max_health * turns[_phase]:
		super(next)
		_turn()
		return
	super(next)


func _turn() -> void:
	_phase += 1
	fighter.cancel()
	_drop_ribbon()
	if _ail:
		_ail.clear()
	anim.speed_scale = 1.0
	if roar:
		_begin(roar)
	if _phase - 1 < turn_lines.size():
		GameManager.say(turn_lines[_phase - 1], 4.5)
	turned.emit(_phase)


func _physics_process(delta: float) -> void:
	super(delta)
	if _phase > 0 and not (_ail and _ail.frost > 0.0):
		fighter.pace = 1.0 + quicken * _phase


func _on_fell() -> void:
	super()
	_push = Vector3.ZERO
	for m in get_tree().get_nodes_in_group(&"brood"):
		if m is Mite and m.state != State.DEAD:
			m.take_hit(global_position, Powers.after(&"unwound", 99.0, 0.0), 1.0)
	Shot.clear_all()
