class_name Ambush
extends Node3D
## Set-piece 2, the Ambush at the Lamps. The great clock has been heard. Three Watchmen stand dark beside the lamps;
## the lamps go out one by one and their lanterns come on instead. When one has fallen, the drains open.
## If Elias is undone it all stands again as it was.

signal stage_changed(stage: Stage)

enum Stage { ASLEEP, WAITING, LAMPS, WATCH, SWARM, WON }

const WATCHMAN := preload("res://scenes/enemies/watchman.tscn")
const MITE := preload("res://scenes/enemies/mite.tscn")

@export var temporal: TemporalObject
## In the order they go out.
@export var lamps: Array[HangingLamp] = []
## Where the Watchmen stand. Each wakes with one of the last lamps.
@export var posts: Array[Node3D] = []
@export var drains: Array[Node3D] = []
@export var needs_fact: StringName = &"clock_restored"
@export var fact: StringName = &"ambush_won"
@export var trigger_radius := 6.5
@export var vigour := 0.85
## How many come up when the first Watchman falls, and how many when the second does.
@export var waves: Array[int] = [5, 4]
## Seconds after which the drains open even if no Watchman has fallen.
@export var patience := 28.0
## He comes back to this marker if he is undone.
@export var checkpoint: Node3D

var stage := Stage.ASLEEP
var watchmen: Array[Watchman] = []
var mites: Array[Mite] = []

var _t := 0.0
var _out := 0
var _wave := 0
var _told_grab := false


func _ready() -> void:
	if not GameManager.player:		# some tests show the square with nobody in it
		return
	TimelineManager.history_changed.connect(func(f: StringName) -> void: if f == needs_fact and TimelineManager.has_fact(f): _set_scene.call_deferred())
	GameManager.player.revived.connect(_set_scene)
	CombatManager.grabbed.connect(_on_grabbed)
	_set_scene.call_deferred()


func _set_scene() -> void:
	if stage == Stage.WON or not is_inside_tree() or TimelineManager.has_fact(fact) or not TimelineManager.has_fact(needs_fact):
		return
	for enemy: Enemy in watchmen + mites:
		enemy.get_parent().remove_child(enemy)
		enemy.queue_free()
	watchmen.clear()
	mites.clear()
	_wave = 0
	for lamp in lamps:
		lamp.mend()
	for post in posts:
		var w: Watchman = WATCHMAN.instantiate()
		w.dozes = true
		w.vigour = vigour
		w.transform = post.transform
		temporal.add_child(w)
		w.disturbed.connect(_begin)
		watchmen.append(w)
	temporal.collect_again()
	_go(Stage.WAITING)


func _go(next: Stage) -> void:
	stage = next
	_t = 0.0
	stage_changed.emit(next)


func _begin() -> void:
	if stage != Stage.WAITING:
		return
	_out = 0
	if checkpoint:
		SaveManager.reached(&"square", checkpoint.global_transform)
		GameManager.player.checkpoint = checkpoint.global_transform
	GameManager.say("ONE. TWO. THEY ARE PUTTING THEM OUT IN ORDER.", 4.0)
	_go(Stage.LAMPS)


func _physics_process(delta: float) -> void:
	if stage == Stage.ASLEEP or stage == Stage.WON:
		return
	var player := GameManager.player
	if not temporal.active or TimelineManager.shifting or player.rewinding:
		return
	_t += delta
	match stage:
		Stage.WAITING:
			var to := player.global_position - global_position
			if Vector2(to.x, to.z).length() < trigger_radius:
				_begin()
		Stage.LAMPS:
			if _t > 0.3 + _out * 0.65:
				if _out < lamps.size():
					lamps[_out].go_dark()
					var who := _out - (lamps.size() - watchmen.size())
					if who >= 0 and watchmen[who].state != Enemy.State.DEAD:
						watchmen[who].wake()
					_out += 1
				else:
					for lamp in lamps:
						lamp.arm(true)
					GameManager.world.hud.tell("E AT A LAMP POST  LETS THE LAMP FALL.     TAB  MARKS SOMEONE ELSE")
					_go(Stage.WATCH)
		Stage.WATCH:
			if left(watchmen) < watchmen.size() or _t > patience:
				_open_drains()
		Stage.SWARM:
			if _wave < waves.size() and (left(watchmen) <= watchmen.size() - 1 - _wave or _t > patience):
				_open_drains()
			elif left(watchmen) + left(mites) == 0:
				_win()


static func left(who: Array) -> int:
	return who.filter(func(e: Enemy) -> bool: return e.state != Enemy.State.DEAD).size()


func _open_drains() -> void:
	if _wave == 0:
		GameManager.say("SOMETHING IS WINDING ITSELF UP UNDER THE STREET.", 4.0)
	_go(Stage.SWARM)
	_wave += 1
	for i in waves[_wave - 1]:
		var m: Mite = MITE.instantiate()
		temporal.add_child(m)
		m.climb_out(drains[i % drains.size()].global_position, i * 0.32)
		mites.append(m)
	temporal.collect_again()


func _on_grabbed() -> void:
	if not _told_grab and is_inside_tree():
		_told_grab = true
		GameManager.world.hud.tell("SPACE  SKIPS A SECOND, AND SHAKES THEM OFF")


func _win() -> void:
	_go(Stage.WON)
	for lamp in lamps:
		lamp.arm(false)
	await get_tree().create_timer(1.4, false).timeout
	for lamp in lamps:
		lamp.mend(0.7)
		await get_tree().create_timer(0.35, false).timeout
	CombatManager.heal()
	TimelineManager.set_fact(fact)
	SaveManager.reached(&"square", GameManager.player.global_transform)
