class_name World
extends Node3D
## Opens and closes places, and runs the title page, endings and returns to the last clock.

const PLACES := {
	&"chamber": ["res://scenes/environments/awakening_chamber.tscn", "THE AWAKENING CHAMBER", "Chamber"],
	&"square": ["res://scenes/environments/clockwork_square.tscn", "THE CLOCKWORK SQUARE", "Square"],
	&"workshop": ["res://scenes/environments/workshop.tscn", "THE CLOCKMAKER'S WORKSHOP", "Workshop"],
	&"tower": ["res://scenes/environments/tower_interior.tscn", "THE CLOCK TOWER", "Tower"],
	&"foundry": ["res://scenes/environments/foundry.tscn", "THE FOUNDRY", "Foundry"],
	&"forgotten": ["res://scenes/environments/forgotten.tscn", "THE FORGOTTEN CITY", "Forgotten"],
	&"drowned": ["res://scenes/environments/drowned.tscn", "THE DROWNED DISTRICT", "Drowned"],
	&"morrow": ["res://scenes/environments/morrow.tscn", "THE HOUR TO COME", "Morrow"],
	&"core": ["res://scenes/environments/core.tscn", "THE FRACTURED CORE", "Fracture"],
}

@export var player: Player
@export var camera: CameraRig
@export var hud: Node
@export var page: CanvasItem

var place: Place
var moving := false

var _memory := 0.0


static func title_of(id: StringName) -> String:
	return PLACES[id][1] if PLACES.has(id) else "SOMEWHERE"


func _ready() -> void:
	GameManager.world = self
	(page.material as ShaderMaterial).set_shader_parameter("memory", 0.0)
	player.echoes.recording_started.connect(_tint.bind(0.8))
	player.echoes.recording_ended.connect(func(_kept: bool) -> void: _tint(0.0))
	if not GameManager.start_place.is_empty():		# tests, and "start again"
		open(GameManager.start_place, GameManager.start_spawn)
		hud.show_title()
	elif GameManager.load_slot > 0 and SaveManager.restore(GameManager.load_slot):
		SaveManager.enabled = true
		GameManager.load_slot = 0
		open(SaveManager.place, &"", SaveManager.checkpoint)
		hud.show_title()
	else:
		SaveManager.enabled = false
		open(&"square", &"view")
		player.visible = false
		player.busy = true
		camera.pitch = 0.16
		camera.yaw = 0.25
		camera.drift = 0.02
		hud.show_menu()


## Swaps the loaded place at once. Use go_to() in play.
func open(id: StringName, spawn: StringName, at := Transform3D.IDENTITY) -> void:
	if place:
		remove_child(place)
		place.queue_free()
	place = (load(PLACES[id][0]) as PackedScene).instantiate()
	place.name = PLACES[id][2]
	TimelineManager.looks = place.looks
	RenderingServer.global_shader_parameter_set("sky_kind", float(place.sky))
	add_child(place)
	move_child(place, 0)
	TimelineManager.settle_in(TimelineManager.era)
	var where := place.spawn(spawn) if at == Transform3D.IDENTITY else at
	player.fall_limit = place.fall_limit
	player.place_at(where)
	camera.snap(where.basis.get_euler().y)
	CombatManager.forget_boss()
	CombatManager.reset()
	SaveManager.reached(id, where)
	place.arrive(player, at == Transform3D.IDENTITY)


## Through a door: fade, open, fade.
func go_to(id: StringName, spawn: StringName) -> void:
	if moving:
		return
	moving = true
	player.busy = true
	ChronosManager.locked = true
	await hud.fade(1.0, 0.7)
	open(id, spawn)
	await get_tree().create_timer(0.25).timeout
	ChronosManager.locked = false
	player.busy = GameManager.scene_held
	moving = false
	await hud.fade(0.0, 0.9)


## He has been undone: everyone goes home, and he stands at the last true clock.
func return_to_clock() -> void:
	await hud.fade(1.0, 0.35)
	for enemy in CombatManager.everyone():
		enemy.reset()
	CombatManager.reset()
	player.place_at(SaveManager.checkpoint if SaveManager.place == place.id else player.checkpoint)
	camera.snap(player.rotation.y)
	await get_tree().create_timer(0.2).timeout
	hud.fade(0.0, 0.6)


func _tint(amount: float) -> void:
	var paper: ShaderMaterial = page.material
	var apply := func(v: float) -> void:
		_memory = v
		paper.set_shader_parameter("memory", v)
	create_tween().tween_method(apply, _memory, amount, 0.35)
