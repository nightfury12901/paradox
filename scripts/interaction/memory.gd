class_name Memory
extends Interactable
## A small watch that was somebody's, still holding one moment. There are eight.

const ALL: Array[StringName] = [&"mem_1", &"mem_2", &"mem_3", &"mem_4", &"mem_5", &"mem_6", &"mem_7", &"mem_8"]

@export var model: Node3D


static func count() -> int:
	var n := 0
	for m in ALL:
		n += int(TimelineManager.has_fact(m))
	return n


func _ready() -> void:
	super()
	used.connect(func(_by: Player) -> void:
		GameManager.world.hud.tell("MEMORIES  %d OF %d" % [count(), ALL.size()])
		Burst.at(get_tree().current_scene, global_position, 16, 2.5)
		_hide())
	if TimelineManager.has_fact(sets_fact):
		_hide()


func _hide() -> void:
	enabled = false
	model.visible = false


func _process(delta: float) -> void:
	model.rotate_y(delta * 0.8)
	model.position.y = sin(Time.get_ticks_msec() * 0.0015) * 0.07
