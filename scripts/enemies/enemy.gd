class_name Enemy
extends CharacterBody3D
## Walks a beat, notices, stalks, and attacks in turn. Time can be held still for it, or run back.

signal noticed
signal died
## Struck while it was still standing dark.
signal disturbed

enum State { POST, NOTICE, STALK, ATTACK, HURT, OPEN, FROZEN, BACK, ARREST, SEARCH, DEAD }

const LOOPS: Array[StringName] = [&"post", &"patrol", &"stalk", &"ready", &"ready_b", &"ready_l", &"ready_r", &"open"]

@export var definition: EnemyDefinition
@export var fighter: Fighter
@export var hurtbox: Hurtbox
@export var recorder: TemporalRecorder
@export var model: Node3D
@export var light: OmniLight3D
## Where the blow gathers, for the glint.
@export var weapon_tip: Node3D
## Corners of its walk, relative to where it stands. Empty: it keeps its post.
@export var beat_points: PackedVector3Array = []
## Fact set when it falls, and which keeps it fallen afterwards.
@export var fact: StringName
@export var greets := false
## Stands dark and still until wake().
@export var dozes := false
## Share of its kind's health.
@export var vigour := 1.0

var state := State.POST
var anim: AnimationPlayer
var freeze_left := 0.0
var dozing := false

var _home: Transform3D
var _timer := 0.0
var _rest := 0.0
var _special_wait := 4.0
var _called := false
var _blind := 0.0
var _seen := 0.0
var _flinch_wait := 0.0
var _unseen := 0.0
var _leg := 0
var _strafe := 1.0
var _push := Vector3.ZERO
var _stored: Array[Dictionary] = []
var _before: State = State.POST
var _hold := false
var _last_seen := Vector3.ZERO
var _lit := 1.6
var _meshes: Array[GeometryInstance3D] = []
var _ribbon: Ribbon


func _ready() -> void:
	collision_layer = 64
	collision_mask = 1 | 4 | 64
	anim = model.find_child("AnimationPlayer", true, false)
	for clip in LOOPS:
		if anim.has_animation(clip):
			anim.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
	anim.playback_default_blend_time = 0.2
	for mesh: GeometryInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		_meshes.append(mesh)
	fighter.anim = anim
	fighter.max_health = definition.health * vigour
	fighter.max_poise = definition.poise
	fighter.restore()
	fighter.released.connect(_on_released)
	fighter.finished.connect(_on_finished)
	fighter.glinted.connect(func(_m: MoveDefinition) -> void: CombatManager.glint.emit(self))
	fighter.opened.connect(_on_opened)
	fighter.fell.connect(_on_fell)
	_home = global_transform
	if light:
		_lit = light.light_energy
	if recorder:
		recorder.rewound.connect(_on_rewound)
	add_to_group(&"freezable")
	if TimelineManager.has_fact(fact):
		_lie_down()
	else:
		anim.play("post")
		if dozes:
			_doze()


func _enter_tree() -> void:
	CombatManager.register(self)


func _exit_tree() -> void:
	CombatManager.unregister(self)


func in_play() -> bool:
	return state != State.DEAD and is_inside_tree() and can_process() and is_visible_in_tree()


func fighting() -> bool:
	return state not in [State.POST, State.DEAD, State.SEARCH] and not (state == State.FROZEN and _before == State.POST)


func attacking() -> bool:
	return state == State.ATTACK


func _doze() -> void:
	dozing = true
	anim.seek(0.4, true)
	anim.pause()
	_shine(0.0)


## The lantern comes on, and it has already seen him.
func wake() -> void:
	if not dozing:
		return
	dozing = false
	create_tween().tween_method(_shine, 0.0, 1.0, 0.35)
	alert(GameManager.player.global_position)


func _shine(v: float) -> void:
	for mesh in _meshes:
		mesh.set_instance_shader_parameter("flicker", v)
	if light:
		light.light_energy = _lit * v


## Back to its post, whole, as if nothing had happened.
func reset() -> void:
	if state == State.DEAD:
		return
	fighter.restore()
	_thaw_now()
	global_transform = _home
	velocity = Vector3.ZERO
	_hold = false
	_called = false
	_blind = 1.5
	_special_wait = 4.0
	if recorder:
		recorder.forget()
	_enter(State.POST)


## ---- thinking

func _physics_process(delta: float) -> void:
	if state == State.DEAD or dozing:
		return
	if state == State.FROZEN:
		fighter.tick(delta)
		freeze_left -= delta
		if freeze_left <= 0.0:
			_thaw()
		return
	if recorder and recorder.state == TemporalRecorder.State.REWINDING:
		if state != State.BACK:
			fighter.cancel()
			_enter(State.BACK)
			anim.speed_scale = -1.6
		return
	var d := fighter.tick(delta)
	if d <= 0.0:
		return
	_timer += d
	_rest -= d
	_special_wait -= d
	_blind -= d
	_flinch_wait -= d
	var go := Vector3.ZERO
	match state:
		State.POST: go = _keep_post(d)
		State.NOTICE: go = _notice(d)
		State.STALK: go = _stalk(d)
		State.ATTACK: go = _attack(d)
		State.HURT:
			go = _push
			_push = _push.move_toward(Vector3.ZERO, d * 12.0)
			if _timer > 0.36:
				_enter(State.STALK)
		State.OPEN:
			if _timer > definition.open_seconds and not _hold:
				fighter.poise = 0.0
				_enter(State.STALK)
		State.SEARCH: go = _search(d)
		State.ARREST: go = _arrest(d)
	var fall := velocity.y - 20.0 * d if not is_on_floor() else -1.0
	var k := d / delta
	velocity = Vector3(go.x * k, fall, go.z * k)
	move_and_slide()


func _enter(next: State) -> void:
	state = next
	_timer = 0.0
	match next:
		State.POST: _play("patrol" if beat_points.size() > 1 else "post")
		State.NOTICE: _play("ready")
		State.OPEN: _play("open", 0.15)
		State.ARREST: _play("stalk")


func _play(clip: StringName, blend := 0.2, speed := 1.0) -> void:
	if anim.current_animation != clip or not anim.is_playing():
		anim.play(clip, blend, speed)


func mark() -> Node3D:
	var player := GameManager.player
	if not is_instance_valid(player):
		return null
	var echo := player.echoes.echo
	if is_instance_valid(echo) and not echo.fading and wants_echo() and global_position.distance_to(echo.global_position) < definition.sight:
		return echo
	return player


func wants_echo() -> bool:
	return false


func _sees(who: Node3D) -> bool:
	if not who or _blind > 0.0 or (who is Player and who.rewinding):
		return false
	var to := who.global_position - global_position
	if absf(to.y) > 3.0 or to.length() > definition.sight:
		return false
	if state == State.POST or state == State.SEARCH:
		if to.length() > definition.hearing and rad_to_deg((-global_basis.z).angle_to(Vector3(to.x, 0, to.z))) > definition.sight_angle * 0.5:
			return false
	var ray := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 1.6, who.global_position + Vector3.UP * 1.3, 1)
	return get_world_3d().direct_space_state.intersect_ray(ray).is_empty()


func _turn_to(point: Vector3, d: float, speed := 6.0) -> void:
	var to := point - global_position
	if Vector2(to.x, to.z).length() > 0.05:
		rotation.y = lerp_angle(rotation.y, atan2(-to.x, -to.z), 1.0 - exp(-speed * d))


func _keep_post(d: float) -> Vector3:
	if _sees(mark()):
		noticed.emit()
		_enter(State.NOTICE)
		return Vector3.ZERO
	var spot := _home.origin
	if beat_points.size() > 1:
		spot = _home * beat_points[_leg]
	var to := spot - global_position
	to.y = 0.0
	if to.length() < 0.25:
		if beat_points.size() > 1:
			_leg = (_leg + 1) % beat_points.size()
		else:
			rotation.y = lerp_angle(rotation.y, _home.basis.get_euler().y, 1.0 - exp(-4.0 * d))
			_play("post")
		return Vector3.ZERO
	_play("patrol")
	_turn_to(spot, d, 4.0)
	return to.normalized() * definition.walk


func _notice(d: float) -> Vector3:
	var who := mark()
	if who:
		_turn_to(who.global_position, d)
	if _timer > 0.45:
		_rest = 0.6
		_enter(State.STALK)
	return Vector3.ZERO


func _stalk(d: float) -> Vector3:
	var who := mark()
	if not who:
		return Vector3.ZERO
	if _sees(who):
		_seen = 0.0
		_last_seen = who.global_position
	else:
		_seen += d
		if _seen > 3.0:
			_enter(State.SEARCH)
			return Vector3.ZERO
	if global_position.distance_to(_home.origin) > definition.leash:
		_blind = 3.0
		_enter(State.POST)
		return Vector3.ZERO
	if who is TemporalEcho:
		_enter(State.ARREST)
		return Vector3.ZERO
	_turn_to(who.global_position, d, 7.0)
	var to := who.global_position - global_position
	to.y = 0.0
	var far := to.length()
	if greets and definition.greeting and far < 4.8:
		greets = false
		_begin(definition.greeting)
		return Vector3.ZERO
	# Nobody strikes from behind the picture without waiting a while first.
	_unseen = 0.0 if GameManager.camera().looks_at(global_position + Vector3.UP) else _unseen + d
	if not greets and _rest <= 0.0 and _on_the_beat() and (_unseen <= 0.0 or _unseen > 1.5):
		var next := choose(far)
		if next and CombatManager.ask_turn(self):
			_begin(next)
			return Vector3.ZERO
	if _timer > 1.6:
		_timer = 0.0
		_strafe = 1.0 if randf() < 0.5 else -1.0
	var fwd := to.normalized()
	# While another has the turn, he stands off.
	var waiting := CombatManager.attackers_besides(self) >= definition.at_once
	var keep := definition.keep_distance + (1.4 if waiting else 0.0)
	if far > definition.keep_distance + 3.0:
		_play("stalk", 0.2, definition.hurry / definition.stalk * 0.8)
		return (fwd + _apart(2.2)).limit_length() * definition.hurry
	if far > keep + 0.3 or (_rest <= 0.0 and not waiting):
		_play("stalk")
		return (fwd + _apart(2.2)).limit_length() * definition.stalk
	if far < keep - 0.9:
		_play("ready_b")
		return -fwd * definition.stalk * 0.7
	_play("ready_l" if _strafe > 0.0 else "ready_r")
	return fwd.cross(Vector3.UP) * -_strafe * definition.stalk * 0.45


## A push away from others of its kind, so that they come from several sides.
func _apart(room: float) -> Vector3:
	var push := Vector3.ZERO
	for other in CombatManager.standing():
		if other == self or other.definition.crowd != definition.crowd:
			continue
		var off := global_position - other.global_position
		off.y = 0.0
		var d := off.length()
		if d < room and d > 0.01:
			push += off / d * (1.0 - d / room)
	return push


func _on_the_beat() -> bool:
	return definition.beat <= 0.0 or fposmod(Time.get_ticks_msec() * 0.001, definition.beat) < 0.06


## What to do now that the range is this. Kinds of enemy override it.
func choose(far: float) -> MoveDefinition:
	return definition.combo if far < 3.6 else null


func _begin(move: MoveDefinition) -> void:
	state = State.ATTACK
	_timer = 0.0
	if move.kind == MoveDefinition.Kind.MELEE and weapon_tip:
		_ribbon = Ribbon.new()
		_ribbon.width = 0.22
		_ribbon.life = 0.16
		get_tree().current_scene.add_child(_ribbon)
	fighter.begin(move)


func _attack(d: float) -> Vector3:
	var m := fighter.move
	if not m:
		_enter(State.STALK)
		return Vector3.ZERO
	var who := GameManager.player
	if fighter.in_startup():
		# He follows Elias round until the glint, and is committed after it.
		if fighter.time < m.startup - maxf(m.glint, 0.1):
			_turn_to(who.global_position, d, 8.0)
		var near := Vector2(who.global_position.x - global_position.x, who.global_position.z - global_position.z).length()
		if near > 1.3 and m.step > 0.0 and fighter.time > m.startup * 0.45:
			return -global_basis.z * m.step / (m.startup * 0.55)
	elif fighter.in_active() and m.kind == MoveDefinition.Kind.MELEE:
		if _ribbon:
			_ribbon.add(weapon_tip.global_position)
		if CombatManager.inside(self, who.global_position, m, 0.3) and fighter.may_hit(who.spells.fighter):
			if who.spells.receive(global_position, m):
				fighter.hit_stop(0.06)
	return Vector3.ZERO


func _on_released(move: MoveDefinition) -> void:
	if move.kind == MoveDefinition.Kind.FLASH:
		flash(move)
	elif move.kind == MoveDefinition.Kind.CALL:
		for other in CombatManager.standing():
			if other != self and other.state == State.POST and other.global_position.distance_to(global_position) < move.reach:
				other.alert(GameManager.player.global_position)


func flash(_move: MoveDefinition) -> void:
	pass


func alert(_point: Vector3) -> void:
	_blind = 0.0
	_enter(State.NOTICE)


func _drop_ribbon() -> void:
	if is_instance_valid(_ribbon):
		_ribbon.finish()
	_ribbon = null


func _on_finished(move: MoveDefinition) -> void:
	_drop_ribbon()
	if state != State.ATTACK:
		return
	if move.next and global_position.distance_to(GameManager.player.global_position) < 4.2:
		_begin(move.next)
		return
	_rest = randf_range(definition.rest_min, definition.rest_max)
	_enter(State.STALK)


func _search(d: float) -> Vector3:
	if _sees(mark()):
		_enter(State.STALK)
		return Vector3.ZERO
	var to := _last_seen - global_position
	to.y = 0.0
	if _timer > 5.0 or to.length() < 0.5:
		_enter(State.POST)
		return Vector3.ZERO
	_turn_to(_last_seen, d)
	_play("stalk")
	return to.normalized() * definition.stalk


func _arrest(d: float) -> Vector3:
	var echo := mark() as TemporalEcho
	if not echo:
		_rest = 0.8
		_enter(State.STALK)
		return Vector3.ZERO
	_turn_to(echo.global_position, d)
	var to := echo.global_position - global_position
	to.y = 0.0
	if to.length() > 1.05:
		_timer = 0.0
		_play("stalk")
		return to.normalized() * definition.hurry
	_play("arrest", 0.15)
	if _timer > 3.5:
		echo.fade("")
	return Vector3.ZERO


## ---- being hit

func take_hit(from: Vector3, move: MoveDefinition, share: float) -> void:
	if state == State.DEAD:
		return
	if dozing:
		disturbed.emit()
		wake()
	if state == State.FROZEN:
		# Time is held: the blow waits with it.
		_stored.append({"from": from, "move": move, "share": share})
		Burst.at(get_tree().current_scene, hurtbox.centre(), 5, 2.0)
		return
	var chest := hurtbox.centre() + (from - global_position).normalized() * 0.3
	Burst.at(get_tree().current_scene, chest, 8 + int(move.poise * 0.4), 3.0 + move.poise * 0.08)
	CombatManager.blow.emit(chest, move.poise > 30.0)
	if move.kind != MoveDefinition.Kind.DROP and CombatManager.in_fight:
		CombatManager.add_tension(4.0 * share)
	var was := state
	# Midnight ends anything small outright.
	fighter.take(from, move, 100.0 if definition.small and move.kind == MoveDefinition.Kind.DROP else share)
	if state == State.DEAD or state == State.OPEN:
		return
	var heavy := move.poise >= 20.0
	if heavy or (was != State.ATTACK and _flinch_wait <= 0.0 and move.poise >= 8.0):
		_flinch_wait = 2.0
		fighter.cancel()
		_drop_ribbon()
		var away := global_position - from
		away.y = 0.0
		_push = away.normalized() * (3.6 if heavy else 1.6)
		_enter(State.HURT)
		anim.stop(true)
		anim.play("hit" if randf() < 0.5 else "hit_b", 0.04)
	_last_seen = GameManager.player.global_position
	if state == State.POST or state == State.SEARCH:		# nobody is shot and goes on looking at the wall
		alert(_last_seen)


func hold_for_finish() -> void:
	_hold = true


func _on_opened() -> void:
	_drop_ribbon()
	_hold = false
	_enter(State.OPEN)


func _on_fell() -> void:
	_drop_ribbon()
	state = State.DEAD
	ChronosManager.freeze_ended(self)
	_clear_held()
	if recorder:
		recorder.can_rewind = false
	anim.speed_scale = 1.0
	anim.play("death", 0.08)
	collision_layer = 0
	collision_mask = 1
	if light:
		create_tween().tween_property(light, "light_energy", 0.0, 0.9)
	Burst.at(get_tree().current_scene, global_position + Vector3.UP * 1.2, 26, 6.0, 1.4)
	TimelineManager.set_fact(fact)
	died.emit()


func _lie_down() -> void:
	state = State.DEAD
	fighter.dead = true
	collision_layer = 0
	if light:
		light.light_energy = 0.0
	anim.play("death")
	anim.seek(anim.get_animation("death").length, true)


## ---- time

func can_freeze() -> bool:
	return in_play() and not dozing and state != State.FROZEN and state != State.BACK


func freeze(seconds: float) -> void:
	_before = state
	state = State.FROZEN
	freeze_left = seconds
	fighter.held = true
	_stored.clear()
	_gild(1.0)


func freeze_point() -> Vector3:
	return hurtbox.centre()


func unfreeze() -> void:
	if state == State.FROZEN:
		_thaw()


func _gild(v: float) -> void:
	for mesh in _meshes:
		mesh.set_instance_shader_parameter("held", v)


func _clear_held() -> void:
	fighter.held = false
	freeze_left = 0.0
	_gild(0.0)


func _thaw_now() -> void:
	_clear_held()
	_stored.clear()


## Everything that happened to him while he was held arrives at once.
func _thaw() -> void:
	_clear_held()
	state = _before
	ChronosManager.freeze_ended(self)
	var blows := _stored.duplicate()
	_stored.clear()
	for b in blows:
		take_hit(b.from, b.move, b.share)
	if not blows.is_empty():
		Burst.at(get_tree().current_scene, hurtbox.centre(), 24, 7.0, 1.3)


## Three seconds ago he had not seen anyone.
func _on_rewound() -> void:
	anim.speed_scale = 1.0
	fighter.poise = 0.0
	_blind = 2.5
	_seen = 0.0
	velocity = Vector3.ZERO
	_enter(State.POST)
