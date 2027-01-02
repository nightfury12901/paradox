class_name TimelineProfile
extends Resource
## How one era looks. Add a resource to add an era; no code changes needed.

@export var title := "THE PRESENT"
@export var fog := Color(0.36, 0.06, 0.045)
@export var tint := Color(0.8, 0.78, 0.8)
@export var glow := Color(1.0, 0.5, 0.12)
## The top of the sky.
@export var high := Color(0.068, 0.093, 0.196)
## The colour of every drawn line. Alpha: how far the whole picture is laid in one wash, like a plan on blue paper.
@export var pen := Color(0.133, 0.138, 0.22, 0.0)
@export var light_energy := 1.0
@export var ambient_energy := 0.5
@export var ember := Color(1.0, 0.4, 0.1)
