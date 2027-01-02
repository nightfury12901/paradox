class_name Fighter
extends Node
## Anyone who can fight: runs one move at a time through startup, active and recovery, and takes blows.

signal began(move: MoveDefinition)
signal glinted(move: MoveDefinition)
signal released(move: MoveDefinition)
signal finished(move: MoveDefinition)
signal struck(move: MoveDefinition, from: Vector3, amount: float)
signal opened
## Half of its balance has gone at once: it staggers, whatever it was doing.
signal reeled(from: Vector3)
signal fell

@export var max_health := 100.0
@export var max_poise := 45.0
## Enemies live by the combat clock, which a timed evade slows. Elias does not.
@export var on_combat_clock := true

var health := 100.0
var poise := 0.0
var dead := false
var move: MoveDefinition
## Seconds into the move.
var time := 0.0
## Set by whoever owns the body; 0 while time is held still for it.
var held := false
## Below 1 while something has slowed it: frost, mostly.
var pace := 1.0
var anim: AnimationPlayer

var _stop := 0.0
var _since_hit := 99.0
var _hit_already: Array[Fighter] = []


func _ready() -> void:
	health = max_health


func rate() -> float:
	if held or _stop > 0.0:
		return 0.0
	return CombatManager.clock * pace if on_combat_clock else 1.0


## Advances by one physics step and returns how much time passed for this fighter.
func tick(delta: float) -> float:
	_stop = maxf(_stop - delta, 0.0)
	var d := delta * rate()
	if anim:
		anim.speed_scale = rate()
	_since_hit += d
	if _since_hit > 3.0:
		poise = maxf(poise - d * 12.0, 0.0)
	if move:
		var was := time
		time += d
		if move.glint > 0.0 and _crossed(was, move.startup - move.glint):
			glinted.emit(move)
		if move and _crossed(was, move.startup):
			released.emit(move)
		if move and time >= move.length():
			var done := move
			move = null
			finished.emit(done)
	return d


func _crossed(was: float, mark: float) -> bool:
	return was < mark and time >= mark or (was == 0.0 and mark <= 0.0 and time > 0.0)


func begin(what: MoveDefinition) -> void:
	move = what
	time = 0.0
	_hit_already.clear()
	anim.stop(true)
	anim.play(what.clip, 0.07, what.speed)
	began.emit(what)


func cancel() -> void:
	move = null


func in_startup() -> bool:
	return move != null and time < move.startup


func in_active() -> bool:
	return move != null and time >= move.startup and time < move.startup + move.active


func in_recovery() -> bool:
	return move != null and time >= move.startup + move.active


## True while a counter will catch the blow that is on its way.
func glinting() -> bool:
	return move != null and move.glint > 0.0 and time >= move.startup - move.glint * CombatManager.window() and time < move.startup + 0.02


func hit_stop(seconds: float) -> void:
	_stop = maxf(_stop, seconds)


## Once per swing per body.
func may_hit(other: Fighter) -> bool:
	if other in _hit_already:
		return false
	_hit_already.append(other)
	return true


func take(from: Vector3, by: MoveDefinition, share := 1.0) -> void:
	if dead:
		return
	_since_hit = 0.0
	health = maxf(health - by.damage * share, 0.0)
	var was := poise
	poise = minf(poise + by.poise * share, max_poise)
	hit_stop(by.hit_stop)
	struck.emit(by, from, by.damage * share)
	if health <= 0.0:
		dead = true
		cancel()
		fell.emit()
	elif was < max_poise and poise >= max_poise:
		cancel()
		opened.emit()
	elif was < max_poise * 0.5 and poise >= max_poise * 0.5:
		reeled.emit(from)


func restore() -> void:
	health = max_health
	poise = 0.0
	dead = false
	_stop = 0.0
	cancel()
