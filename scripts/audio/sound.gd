extends Node
## Everything heard. It listens to what the game already announces, so nothing else has to know about sound.
## Recordings only. The effects may be used in a game but not handed on, so they live in assets/private (not in git);
## without them the game is silent there and otherwise the same. Music: assets/audio/music, see documentation/ASSET_CREDITS.md.

const EFFECTS := "res://assets/private/audio/"
const MUSIC := "res://assets/audio/music/"
const VOICES := 20

const PLACE_MUSIC := {&"chamber": "at_rest", &"square": "night_vigil", &"tower": "long_road_ahead", &"workshop": "at_rest", &"foundry": "oppressive_gloom",
	&"forgotten": "virtutes_vocis", &"drowned": "mermaid", &"morrow": "lost_frontier", &"core": "corruption"}
const BOSS_MUSIC := {&"foundry": "crusade_heavy_industry", &"forgotten": "virtutes_instrumenti", &"drowned": "five_armies", &"morrow": "final_count"}
const BEDS := {&"chamber": "bed_hall", &"square": "bed_sanctuary", &"tower": "bed_hall", &"workshop": "bed_hall", &"foundry": "bed_fire", &"forgotten": "bed_aetherion",
	&"drowned": "bed_drowned", &"morrow": "bed_frost", &"core": "bed_cave"}
const FLOORS := {&"workshop": "step_wood", &"foundry": "step_metal", &"morrow": "step_metal"}
const ROARS := {&"foundry": "breaker_roar", &"forgotten": "ilyra_roar", &"drowned": "warden_roar", &"morrow": "monarch_roar"}
const VOICES_OF := {&"forgotten": "book_page", &"drowned": "root_creak", &"morrow": "void_tear"}
const DEATHS := {&"foundry": "breaker_death", &"forgotten": "ilyra_stagger", &"drowned": "warden_death", &"morrow": "monarch_death"}
## What is heard when something is changed for good.
const FACTS := {&"bridge_lowered": "chain_haul", &"gate_raised": "gate_bang", &"reading_gate": "gate_bang", &"runner_set": "chain_haul", &"iron_poured": "kindle", &"seed_planted": "root_burst",
	&"sluice_open": "wind_rush", &"wall_gone": "stone_rip", &"clock_restored": "toll", &"hollow_known": "void_drain", &"heart_reached": "far_bell"}

var _takes := {}
var _last := {}
var _flat: Array[AudioStreamPlayer] = []
var _round: Array[AudioStreamPlayer3D] = []
var _tunes: Array[AudioStreamPlayer] = []
var _bed: AudioStreamPlayer
var _bed_named := ""
var _tune := ""
var _hush := 0.0
var _place: Place
var _player: Player
var _stride := 0.0
var _was_at := Vector3.ZERO
var _in_air := 0.0
var _numerals := 5
var _was_frozen: Node
var _enemy_steps := {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for bus: String in ["Music", "Ambience", "World", "Page"]:
		AudioServer.add_bus()
		var i := AudioServer.bus_count - 1
		AudioServer.set_bus_name(i, bus)
		AudioServer.set_bus_send(i, &"Master")
	var limiter := AudioEffectHardLimiter.new()
	limiter.ceiling_db = -1.0
	AudioServer.add_bus_effect(0, limiter)
	for i in VOICES:
		var near := AudioStreamPlayer3D.new()
		near.bus = &"World"
		near.unit_size = 7.0
		near.max_distance = 45.0
		near.process_mode = Node.PROCESS_MODE_PAUSABLE
		add_child(near)
		_round.append(near)
	for i in 8:
		var page := AudioStreamPlayer.new()
		page.bus = &"Page"
		add_child(page)
		_flat.append(page)
	for i in 2:
		var tune := AudioStreamPlayer.new()
		tune.bus = &"Music"
		tune.volume_db = -60.0
		add_child(tune)
		_tunes.append(tune)
	_bed = AudioStreamPlayer.new()
	_bed.bus = &"Ambience"
	add_child(_bed)
	apply_levels()
	TimelineManager.shift_started.connect(func(_a: int, _b: int) -> void:
		page("bell_tone", -4.0, 0.7)
		page("wind_rush", -6.0))
	TimelineManager.history_changed.connect(func(f: StringName) -> void:
		if FACTS.has(f) and TimelineManager.has_fact(f) and not GameManager.scene_held: page(FACTS[f], -3.0))
	ChronosManager.use_changed.connect(func(a: StringName) -> void:
		if a == ChronosManager.REWIND: page("chain_haul", -5.0, 1.15)
		elif a == ChronosManager.TEMPORAL_ECHO: page("light_loose", -6.0))
	ChronosManager.ability_unlocked.connect(func(_a: StringName) -> void: page("chime_tone", -4.0))
	CombatManager.blow.connect(func(p: Vector3, heavy: bool) -> void: at("hit_metal_heavy" if heavy else "hit_metal", p, 0.0 if heavy else -4.0))
	CombatManager.glint.connect(func(e: Enemy) -> void: at("tell_gold", e.global_position, 2.0))
	CombatManager.evaded.connect(func() -> void: page("whoosh_heavy", -4.0))
	CombatManager.countered.connect(func(e: Enemy) -> void:
		at("parry", e.global_position, 3.0)
		page("clash_tone", -8.0))
	CombatManager.numerals_changed.connect(_on_numerals)
	CombatManager.grabbed.connect(func() -> void: page("chain_drag", -6.0))
	CombatManager.hand_changed.connect(func(h: HandDefinition) -> void:
		if h and not GameManager.scene_held: page("sword_draw", -12.0, 1.2))
	GameManager.message.connect(func(t: String, _s: float) -> void:
		if t: page("book_page", -16.0))
	get_tree().node_added.connect(_on_node)


func apply_levels() -> void:
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index(&"Music"), linear_to_db(SaveManager.music_level * 0.55))
	for bus: StringName in [&"World", &"Page"]:
		AudioServer.set_bus_volume_db(AudioServer.get_bus_index(bus), linear_to_db(SaveManager.effects_level))
	AudioServer.set_bus_mute(AudioServer.get_bus_index(&"Music"), SaveManager.music_level <= 0.0)


## All takes of one recording.
func takes(named: String) -> Array:
	if not _takes.has(named):
		var out := []
		for i in 10:
			var file := "%s%s_%d.wav" % [EFFECTS, named, i]
			if ResourceLoader.exists(file):
				out.append(load(file))
		_takes[named] = out
	return _takes[named]


func _pick(named: String) -> AudioStream:
	var all := takes(named)
	if all.is_empty():
		return null
	var i := randi() % all.size()
	if all.size() > 1 and i == _last.get(named, -1):
		i = (i + 1) % all.size()
	_last[named] = i
	return all[i]


## Somewhere in the world.
func at(named: String, where: Vector3, db := 0.0, pitch := 1.0) -> void:
	var s := _pick(named)
	if not s:
		return
	var voice := _round[0]
	for v in _round:
		if not v.playing:
			voice = v
			break
		if v.get_playback_position() > voice.get_playback_position():
			voice = v
	voice.stream = s
	voice.global_position = where
	voice.volume_db = db
	voice.pitch_scale = pitch * randf_range(0.95, 1.05)
	voice.play()


## In his head, or on the page.
func page(named: String, db := 0.0, pitch := 1.0) -> void:
	var s := _pick(named)
	if not s:
		return
	var voice := _flat[0]
	for v in _flat:
		if not v.playing:
			voice = v
			break
		if v.get_playback_position() > voice.get_playback_position():
			voice = v
	voice.stream = s
	voice.volume_db = db
	voice.pitch_scale = pitch
	voice.play()


func play_tune(named: String, seconds := 2.5) -> void:
	if named == _tune:
		return
	_tune = named
	_tunes.reverse()
	var old := _tunes[1]
	var fresh := _tunes[0]
	create_tween().tween_property(old, "volume_db", -60.0, seconds).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	var file := MUSIC + named + ".ogg"
	if named.is_empty() or not ResourceLoader.exists(file):
		fresh.stop()
		return
	var s: AudioStreamOggVorbis = load(file)
	s.loop = true
	fresh.stream = s
	fresh.volume_db = -36.0
	fresh.play()
	create_tween().tween_property(fresh, "volume_db", 0.0, seconds)


func _on_numerals(now: int) -> void:
	if now < _numerals:
		page("kael_pain", -4.0)
		page("hit_flesh", -3.0)
	_numerals = now


func _on_node(node: Node) -> void:
	if node is Enemy:
		_hear_enemy.call_deferred(node)
	elif node is Player:
		_hear_player.call_deferred(node)
	elif node is BaseButton:
		node.pressed.connect(func() -> void: page("staff_catch", -12.0, 1.3))
		node.focus_entered.connect(func() -> void: page("step_cloth", -12.0, 1.4))
	elif node is Interactable:
		node.used.connect(func(_by: Player) -> void:
			if is_instance_valid(node): at("hit_wood", node.global_position, -10.0))
	elif node is Turntable:
		node.turned.connect(func(_i: int) -> void: at("stone_shift", node.global_position, 0.0))
	elif node is Shockwave:
		page("giant_step", -2.0)
	elif node is Shot:
		_from_node.call_deferred(node, "light_loose", -6.0)


func _from_node(node: Variant, named: String, db: float) -> void:
	if is_instance_valid(node) and node.is_inside_tree():
		at(named, node.global_position, db)


func _hear_player(p: Player) -> void:
	if not is_instance_valid(p):
		return
	p.spells.fighter.began.connect(_he_begins)
	p.revived.connect(func() -> void: page("chime_tone", -6.0))


func _hear_enemy(e: Variant) -> void:
	if not is_instance_valid(e) or not e.is_inside_tree() or e.has_meta(&"heard"):
		return
	e.set_meta(&"heard", true)
	var big: bool = e is Boss
	var f: Fighter = e.fighter
	f.began.connect(func(m: MoveDefinition) -> void:
		if m.id == &"roar":
			at(ROARS.get(_place.id if _place else &"", "breaker_roar"), e.global_position, 5.0)
		elif m.glint <= 0.0 and m.kind == MoveDefinition.Kind.MELEE:
			at("tell_red", e.global_position, -2.0)
		else:
			at(_voice(), e.global_position, -6.0 if not big else -2.0, 0.85 if big else 1.0))
	f.released.connect(_it_lets_go.bind(e, big))
	f.opened.connect(func() -> void: at("plate_break", e.global_position, 2.0))
	f.reeled.connect(func(_from: Vector3) -> void: at("blade_grind", e.global_position, -4.0))
	f.fell.connect(func() -> void:
		at("plate_fall", e.global_position, 2.0)
		if big:
			_hush = 6.0
			at(DEATHS.get(_place.id if _place else &"", "breaker_death"), e.global_position, 5.0)
		else:
			at("body_fall", e.global_position, -4.0))


## Each region's people wind up with something of their own.
func _voice() -> String:
	var here := _place.id if is_instance_valid(_place) else &""
	return VOICES_OF.get(here, "chain_haul")


func _process(delta: float) -> void:
	var world := GameManager.world
	if not is_instance_valid(world) or not is_instance_valid(GameManager.player):
		return
	_player = GameManager.player
	if world.place != _place:
		_place = world.place
		_was_at = _player.global_position
		_enemy_steps.clear()
		_set_bed()
	_hush = maxf(_hush - delta, 0.0)
	play_tune(_wanted_tune(world), 1.2 if CombatManager.in_fight else 3.0)
	if get_tree().paused:
		return
	_ambience(delta)
	_steps(delta)
	if ChronosManager.frozen != _was_frozen:
		page("chime_tone" if ChronosManager.frozen else "ice_break", -6.0)
		_was_frozen = ChronosManager.frozen


func _wanted_tune(world: World) -> String:
	if world.hud.ending:
		return "the_parting"
	if world.hud.menu.visible or world.hud.slots.visible:
		return "lost_time"
	if _hush > 0.0 or not is_instance_valid(_place):
		return ""
	if is_instance_valid(CombatManager.boss):
		return BOSS_MUSIC.get(_place.id, "clash_defiant")
	if CombatManager.in_fight:
		return "clash_defiant"
	return PLACE_MUSIC.get(_place.id, "")


func _set_bed() -> void:
	var named: String = BEDS.get(_place.id, "")
	if named == _bed_named:
		return
	_bed_named = named
	_bed.stop()
	var file := EFFECTS + named + ".ogg"
	if named and ResourceLoader.exists(file):
		var s: AudioStreamOggVorbis = load(file)
		s.loop = true
		_bed.stream = s
		_bed.play()


## As the Hollow Man comes near, the world goes quiet round him.
func _ambience(delta: float) -> void:
	var near := INF
	if is_instance_valid(_place):
		for h: Node in get_tree().get_nodes_in_group(&"hollow"):
			if (h as Node3D).is_visible_in_tree():
				near = minf(near, h.global_position.distance_to(_player.global_position))
	var open := clampf((near - 4.0) / 16.0, 0.0, 1.0)
	_bed.volume_db = lerpf(_bed.volume_db, linear_to_db(maxf(open * 0.5 * SaveManager.effects_level, 0.001)), 1.0 - exp(-3.0 * delta))
	if near < 20.0:
		_tunes[0].volume_db = minf(_tunes[0].volume_db, linear_to_db(maxf(open, 0.001)))


func _steps(delta: float) -> void:
	var p := _player.global_position
	var went := Vector2(p.x - _was_at.x, p.z - _was_at.z).length()
	_was_at = p
	if not _player.is_on_floor():
		_in_air += delta
	else:
		var sole: String = FLOORS.get(_place.id, "step_stone")
		if _place.id == &"drowned" and (p.z > 20.0 or p.y < -2.0):
			sole = "step_wood" if p.z > 20.0 else "step_water"
		if _in_air > 0.25:
			at(sole, p, -2.0, 0.85)
			_stride = 0.0
		_in_air = 0.0
		if went < 0.5:
			_stride += went
		if _stride > (1.45 if _player.velocity.length() > 3.0 else 0.85):
			_stride = 0.0
			at(sole, p, -9.0)
	for e in CombatManager.standing():
		var d := e.global_position.distance_to(p)
		var last: Vector3 = _enemy_steps.get(e.get_instance_id(), e.global_position)
		if d < 16.0 and last.distance_to(e.global_position) > (1.5 if e is Boss else 1.0):
			_enemy_steps[e.get_instance_id()] = e.global_position
			at("giant_step" if e is Boss else "iron_step", e.global_position, -7.0 if not e.definition.small else -18.0, 1.0 if not e.definition.small else 1.6)
		elif not _enemy_steps.has(e.get_instance_id()):
			_enemy_steps[e.get_instance_id()] = e.global_position


func _he_begins(m: MoveDefinition) -> void:
	match m.kind:
		MoveDefinition.Kind.SLASH: page("swing_light", -3.0)
		MoveDefinition.Kind.DARTS: page("light_loose", -5.0)
		MoveDefinition.Kind.SWEEP: page("swing_heavy", -2.0)
		MoveDefinition.Kind.DROP: page("toll", -3.0)
		_: page("glide", -6.0)


func _it_lets_go(m: MoveDefinition, e: Enemy, big: bool) -> void:
	match m.kind:
		MoveDefinition.Kind.RING: at("slam", e.global_position, 3.0)
		MoveDefinition.Kind.RAIN: at("void_tear", e.global_position, -3.0)
		MoveDefinition.Kind.STEP: at("glide", e.global_position)
		MoveDefinition.Kind.MELEE, MoveDefinition.Kind.SWEEP: at("swing_heavy" if big else "swing_light", e.global_position)
