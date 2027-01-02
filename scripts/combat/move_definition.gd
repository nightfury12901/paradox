class_name MoveDefinition
extends Resource
## One spell or blow: which clip, when it bites, what it does. All numbers live here, none in code.

## SLASH is the floating hand cutting for Elias. RING runs out along the ground, VOLLEY throws, RAIN marks the floor and
## falls on it, STEP is a skipped second, BROOD winds up Mites.
enum Kind { MELEE, DARTS, SWEEP, DROP, FLASH, CALL, SLASH, RING, VOLLEY, RAIN, STEP, BROOD }

@export var id: StringName
@export var clip: StringName
@export var kind := Kind.MELEE
## How fast the clip is played.
@export var speed := 1.0
@export_group("Timing, in seconds")
@export var startup := 0.13
@export var active := 0.09
@export var recovery := 0.20
## Seconds into the recovery after which a dodge may cut it short.
@export var cancel_after := 0.06
## The gold glint that says "now" shows this long before the blow. 0 for none.
@export var glint := 0.0
@export_group("Effect")
@export var damage := 8.0
@export var poise := 8.0
## What it takes from Elias.
@export var numerals := 1
@export var reach := 2.2
@export var arc := 110.0
@export var count := 1
## Metres moved forward during the startup.
@export var step := 0.0
@export var hit_stop := 0.045
## Small blows cannot interrupt it.
@export var armoured := false
@export var tension_cost := 0.0
## The clock hand in use adds its own power to this.
@export var channels := false
## For SLASH: -1 and 1 are the two ways across, 0 is a thrust, 2 comes down from above.
@export var way := 0.0
@export_group("When an enemy chooses it")
@export var near := 0.0
@export var far := 4.0
## Only from this phase of a boss onwards.
@export var phase := 0
@export var weight := 1.0
@export var wait := 0.0
## What follows if the attack is repeated, or if an enemy goes on.
@export var next: MoveDefinition


func length() -> float:
	return startup + active + recovery
