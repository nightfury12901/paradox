class_name HangingLamp
extends Node3D
## A street lamp that can go out, be lit again, and be let fall on whoever stands under it:
## by hand at the post, or by the hour stroke passing through it.

signal fell(hurt: int)

enum State { LIT, DARK, DOWN }

const RADIUS := 2.0
const FALL := 0.42

@export var head: Node3D
@export var light: OmniLight3D
@export var use: Interactable
@export var blow: MoveDefinition

var state := State.LIT

var _rest: Transform3D
var _energy := 0.0
var _meshes: Array[GeometryInstance3D] = []


func _ready() -> void:
	_rest = head.transform
	_energy = light.light_energy
	for mesh: GeometryInstance3D in head.find_children("*", "MeshInstance3D", true, false):
		_meshes.append(mesh)
	_glow(1.0)
	use.enabled = false
	use.used.connect(func(_by: Player) -> void: drop())
	if GameManager.player:		# some tests show the square with nobody in it
		GameManager.player.spells.fighter.released.connect(_on_cast)


func _glow(v: float) -> void:
	for mesh in _meshes:
		mesh.set_instance_shader_parameter("flicker", v)
	light.light_energy = _energy * v


## Lamps may only be let fall while there is someone to let them fall on.
func arm(on: bool) -> void:
	use.enabled = on and state != State.DOWN


func go_dark() -> void:
	if state != State.LIT:
		return
	state = State.DARK
	var t := create_tween()
	t.tween_method(_glow, 1.0, 0.35, 0.10)
	t.tween_method(_glow, 1.25, 0.0, 0.28)


## Whole and lit, as it was.
func mend(seconds := 0.0) -> void:
	state = State.LIT
	head.transform = _rest
	use.enabled = false
	if seconds <= 0.0:
		_glow(1.0)
	else:
		create_tween().tween_method(_glow, 0.0, 1.0, seconds)


func _on_cast(move: MoveDefinition) -> void:
	if use.enabled and move.kind == MoveDefinition.Kind.SWEEP and is_visible_in_tree():
		var to := GameManager.player.global_position - global_position
		to.y = 0.0
		if to.length() < move.reach:
			drop()


func drop() -> void:
	if state == State.DOWN or not is_inside_tree():
		return
	state = State.DOWN
	use.enabled = false
	_glow(1.0)
	var t := create_tween()
	t.tween_property(head, "position", Vector3(_rest.origin.x, 0.05, _rest.origin.z), FALL).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_callback(_land)
	t.tween_method(_glow, 2.2, 0.0, 1.6)


func _land() -> void:
	head.rotation += Vector3(0.2, 0.5, 1.2)
	var at := head.global_position
	var hurt := 0
	for enemy in CombatManager.standing():
		var to := enemy.global_position - at
		to.y = 0.0
		if to.length() < RADIUS:
			enemy.take_hit(at, blow, 1.0)
			hurt += 1
	Sigil.draw(get_tree().current_scene, Transform3D(Basis(Vector3.RIGHT, -PI / 2), at + Vector3.UP * 0.06), RADIUS * 2.0, 0.06, 0.5, 1.5)
	Burst.at(get_tree().current_scene, at + Vector3.UP * 0.3, 40, 8.0, 1.5)
	GameManager.camera().kick(0.8)
	fell.emit(hurt)
