class_name HandDefinition
extends Resource
## One of the clock hands Elias gathers. They all cut alike; each does one more thing of its own.

enum Power { NONE, FIRE, INK, FROST, STORM }

@export var id: StringName
@export var title := ""
@export var about := ""
@export var power := Power.NONE
@export var colour := Color(1.0, 0.72, 0.30)
@export var model: PackedScene
## The fact that says he has it.
@export var fact: StringName
