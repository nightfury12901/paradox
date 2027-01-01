class_name EnemyDefinition
extends Resource
## Everything that makes one kind of enemy different in numbers.

@export var id: StringName
@export var title := ""
@export var health := 100.0
@export var poise := 45.0
@export var small := true
@export_group("Senses")
@export var sight := 12.0
@export var sight_angle := 130.0
@export var hearing := 3.0
## It gives up and goes home beyond this distance from its post.
@export var leash := 22.0
@export_group("Movement")
@export var walk := 1.5
@export var stalk := 2.0
@export var hurry := 3.6
@export var keep_distance := 2.7
@export_group("Attacks")
## The combination it uses at arm's length.
@export var combo: MoveDefinition
## Used once, the first time it sees Elias, if set.
@export var greeting: MoveDefinition
@export var special: MoveDefinition
@export var call: MoveDefinition
@export var rest_min := 1.2
@export var rest_max := 2.2
@export var open_seconds := 2.5
## Enemies of one crowd share their turns; this many of them may attack at once.
@export var crowd := &"men"
@export var at_once := 1
## Attacks begin on this beat.
@export var beat := 0.5
