class_name Rain
extends Node3D
## A mark on the floor, and a moment later what was marked for it comes down.

var move: MoveDefinition
var colour := Color(1.0, 0.5, 0.2)
var radius := 1.45
var wait := 1.05

var _t := 0.0


static func mark(at: Vector3, move: MoveDefinition, colour: Color, wait := 1.05, radius := 1.45) -> void:
	var r := Rain.new()
	r.move = move
	r.colour = colour
	r.wait = wait
	r.radius = radius
	GameManager.get_tree().current_scene.add_child(r)
	r.global_position = at


func _physics_process(delta: float) -> void:
	if _t == 0.0:
		Sigil.draw(get_parent(), Transform3D(Basis(Vector3.RIGHT, -PI / 2), global_position + Vector3.UP * 0.07), radius * 2.2, wait * 0.85, 0.15, 0.8, Color(colour, 1.0))
	_t += delta * CombatManager.clock
	if _t < wait:
		return
	set_physics_process(false)
	Bolt.between(get_parent(), global_position + Vector3.UP * 9.0, global_position, Color(colour, 1.0), 0.5)
	Burst.at(get_parent(), global_position + Vector3.UP * 0.2, 22, 7.0, 1.5, Color(colour, 1.0))
	var who := GameManager.player
	var to := who.global_position - global_position
	if Vector2(to.x, to.z).length() < radius and absf(to.y) < 2.0:
		who.spells.receive(global_position, move)
	GameManager.camera().kick(0.3)
	queue_free()
