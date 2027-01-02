class_name Mite
extends Enemy
## The Clockwork Mite: a winding key on six wire legs. The swarm moves only on the tick and stands still between.
## One nip only takes hold of the coat. It bites after three seconds, or at once when three are holding on.
## A skipped second throws them all off.

const TICK := 0.5
const DASH := 0.24
const HOLD := 3.0
const CLIPS := {&"post": 1.0, &"patrol": 1.0, &"stalk": 1.0, &"ready": 1.0, &"ready_b": 1.0, &"ready_l": 1.0, &"ready_r": 1.0, &"open": 1.0, &"nip": 1.3, &"hit": 0.36, &"hit_b": 0.36, &"death": 0.8}

@export var body: Node3D
@export var key: Node3D
@export var legs: Array[Node3D] = []

var clung := false

var _held_for := 0.0
var _seat := Vector3.ZERO
var _rise := 0.0
var _drain := Vector3.ZERO
var _phase := randf() * TAU
var _side := 1.0 if randf() < 0.5 else -1.0
var _was := Vector3.ZERO
var _wind := 0.0
var _fussing := 0.0


func _ready() -> void:
	var player := AnimationPlayer.new()
	player.name = "AnimationPlayer"
	var clips := AnimationLibrary.new()
	for clip: StringName in CLIPS:		# lengths only: the pose is worked out below
		var a := Animation.new()
		a.length = CLIPS[clip]
		clips.add_animation(clip, a)
	player.add_animation_library(&"", clips)
	model.add_child(player)
	super()
	_was = global_position


## Comes up out of a drain and goes straight for him.
func climb_out(from: Vector3, after: float) -> void:
	_drain = from
	_rise = 0.7 + after
	global_position = from + Vector3.DOWN * 0.6
	visible = false


func in_play() -> bool:
	return super() and _rise <= 0.0


func wants_echo() -> bool:
	return not clung


func attacking() -> bool:
	return state == State.ATTACK and not clung


static func on_the_tick() -> bool:
	return fposmod(CombatManager.beat, TICK) < DASH


func _physics_process(delta: float) -> void:
	if _rise > 0.0:
		_climb(delta * CombatManager.clock)
		return
	if clung and state != State.DEAD:
		_hang_on(delta * fighter.rate())
		return
	super(delta)


func _climb(d: float) -> void:
	_rise -= d
	if _rise < 0.7:
		visible = true
	global_position = _drain + Vector3.UP * lerpf(0.05, -0.6, smoothstep(0.0, 0.7, _rise))
	if _rise <= 0.0:
		_was = global_position
		Burst.at(get_tree().current_scene, _drain + Vector3.UP * 0.1, 5, 2.0, 0.7)
		alert(GameManager.player.global_position)


func _notice(_d: float) -> Vector3:
	if _timer > 0.2:
		_rest = randf_range(0.6, 1.8)
		_enter(State.STALK)
	return Vector3.ZERO


func _search(_d: float) -> Vector3:
	_enter(State.STALK)
	return Vector3.ZERO


func _stalk(d: float) -> Vector3:
	var who := mark()
	if not who or (who is Player and who.rewinding):
		return Vector3.ZERO
	var to := who.global_position - global_position
	to.y = 0.0
	var far := to.length()
	if who is TemporalEcho and far < 1.3:
		_fussing += d
		if _fussing > 3.5:
			_fussing = 0.0
			who.fade("")
		_turn_to(who.global_position, d, 9.0)
		return Vector3.ZERO
	if not on_the_tick():
		return Vector3.ZERO
	_turn_to(who.global_position, d, 16.0)
	if who is Player and far < 1.9 and _rest <= 0.0 and CombatManager.ask_turn(self):
		_begin(definition.combo)
		return Vector3.ZERO
	# Out of the great hand's reach they go round him; when one is ready it runs in.
	var fwd := to.normalized()
	var round_him := fwd.cross(Vector3.UP) * _side
	if _rest <= 0.0 and CombatManager.attackers_besides(self) < definition.at_once:
		return (fwd + round_him * 0.25 + _apart(0.8)).limit_length() * definition.hurry
	var go := fwd if far > 5.4 else (Vector3.ZERO if far > 4.4 else -fwd)
	return (go + round_him * 0.5 + _apart(0.9)).limit_length() * definition.hurry


func _attack(d: float) -> Vector3:
	var m := fighter.move
	if not m:
		_rest = randf_range(definition.rest_min, definition.rest_max)
		_enter(State.STALK)
		return Vector3.ZERO
	var who := GameManager.player
	if fighter.in_startup():
		if fighter.time < m.startup - m.glint * 0.5:
			_turn_to(who.global_position, d, 14.0)
		return Vector3.ZERO
	if fighter.in_active():
		if global_position.distance_to(who.global_position) < m.reach and fighter.may_hit(who.spells.fighter) and who.spells.caught(global_position):
			_take_hold(who)
			return Vector3.ZERO
		return -global_basis.z * m.step / m.active
	return Vector3.ZERO


func _take_hold(who: Player) -> void:
	_drop_ribbon()
	fighter.cancel()
	clung = true
	_held_for = 0.0
	collision_layer = 0
	collision_mask = 0
	var others := CombatManager.clinging().size()
	_seat = [Vector3(0.20, 0.72, 0.16), Vector3(-0.22, 0.95, 0.10), Vector3(0.05, 1.15, 0.24), Vector3(-0.08, 0.55, -0.22)][others % 4]
	who.camera.kick(0.15)
	CombatManager.grabbed.emit()


func _hang_on(d: float) -> void:
	var who := GameManager.player
	if state == State.FROZEN or who.rewinding or not who.visible:
		let_go(0.5)
		return
	_held_for += d
	global_position = who.global_position + who.global_basis * _seat
	rotation.y = who.rotation.y + atan2(_seat.x, _seat.z)
	if who.spells.blink_age < 0.1:
		let_go(1.5)
		Burst.at(get_tree().current_scene, global_position, 6, 4.0)
	elif _held_for > 0.35 and (_held_for > HOLD or CombatManager.clinging().size() >= 3):
		var bit := who.spells.receive(global_position, definition.combo)
		for other in CombatManager.clinging():
			other.let_go(0.9 if bit else 0.5)


## Off the coat and on to the ground, dazed for a moment.
func let_go(daze: float) -> void:
	if not clung:
		return
	clung = false
	var who := GameManager.player
	var out := global_position - who.global_position
	out.y = 0.0
	out = out.normalized() if out.length() > 0.05 else who.global_basis.z
	global_position = who.global_position + out * 0.6 + Vector3.UP * 0.3
	collision_layer = 64
	collision_mask = 1 | 64
	if state == State.DEAD:
		collision_layer = 0
		return
	_rest = daze + randf_range(0.6, 1.4)
	_push = out * 5.5
	_enter(State.HURT)
	anim.play("hit")


func freeze(seconds: float) -> void:
	let_go(0.3)
	super(seconds)


func take_hit(from: Vector3, move: MoveDefinition, share: float) -> void:
	super(from, move, share)
	if state == State.DEAD and clung:
		clung = false
		global_position.y = GameManager.player.global_position.y + 0.1


## ---- how it looks

func _process(delta: float) -> void:
	_react(delta)
	if not body:
		return
	var d := delta * fighter.rate() if state != State.FROZEN else 0.0
	var moved := global_position - _was
	_was = global_position
	moved.y = 0.0
	var speed := moved.length() / maxf(delta, 0.001) if not clung else 0.0
	_phase += d * clampf(speed, 0.0, 7.0) * 6.5
	var tick := 1.0 - clampf(fposmod(CombatManager.beat, TICK) / 0.12, 0.0, 1.0)
	var k := anim.current_animation_position if anim.is_playing() else (anim.current_animation_length if anim.current_animation else 9.0)
	var height := 0.235 + tick * 0.018
	var pitch := 0.0
	var fold := 0.0
	var spin := 1.2
	if state == State.DEAD:
		# The spring lets go all at once: the key whirls, the legs fold.
		var t: float = k if anim.is_playing() else 0.8
		spin = 40.0 * maxf(1.0 - t / 0.7, 0.0)
		fold = smoothstep(0.1, 0.45, t)
		height = lerpf(0.235, 0.105, fold) + sin(clampf(t / 0.3, 0.0, 1.0) * PI) * 0.12
		pitch = fold * 0.35
	elif state == State.ATTACK and fighter.move and not clung:
		var m := fighter.move
		if fighter.in_startup():
			var w := smoothstep(0.0, m.startup * 0.7, fighter.time)
			pitch = -0.55 * w
			height -= 0.07 * w
			spin = 9.0
		elif fighter.in_active():
			var w := (fighter.time - m.startup) / m.active
			height += sin(w * PI) * 0.55
			pitch = 0.2
		else:
			height -= 0.05 * (1.0 - smoothstep(0.0, 0.3, fighter.time - m.startup - m.active))
	elif state == State.HURT:
		height += sin(clampf(_timer / 0.36, 0.0, 1.0) * PI) * 0.35
		pitch = sin(_timer * 30.0) * 0.5
	elif clung:
		pitch = -1.1 + sin(_held_for * 40.0) * 0.08
		height = 0.05
		spin = 14.0
	_wind += spin * d
	body.position.y = height
	body.rotation.x = pitch
	key.rotation.y = _wind
	for i in legs.size():
		var side := 1.0 if i < 3 else -1.0
		var step := _phase + (PI if (i + (0 if i < 3 else 1)) % 2 else 0.0)
		var going := clampf(speed / 2.0, 0.0, 1.0)
		var yaw := (0.0 if side > 0.0 else PI) + side * (float(i % 3) - 1.0) * -0.75 + side * sin(step) * 0.38 * going
		var lift := maxf(cos(step), 0.0) * 0.42 * going + fold * 1.0 + (0.5 if clung else 0.0)
		legs[i].rotation = Vector3(0, yaw, lift - (height - 0.235) * 1.2 * (1.0 - fold))
