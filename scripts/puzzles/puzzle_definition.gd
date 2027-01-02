class_name PuzzleDefinition
extends Resource
## A puzzle is a list of facts that must become true, with a hint for each step still open.

@export var id: StringName
@export var title := ""
## The puzzle sleeps until this has happened.
@export var after_fact: StringName
@export var steps: Array[StringName] = []
@export var hints: PackedStringArray = []
## For someone who is stuck: for each step a few lines, parted by |, each plainer than the one before.
@export var help: PackedStringArray = []
@export var completion_fact: StringName
## Shown once it is solved, if no other puzzle has something to say.
@export var done_hint := ""
