extends Node3D
## The tower's lift. In the past a lever sends the cage round three heights; in the present its wreck
## hangs wherever it was last left.

const HEIGHTS: Array[float] = [9.0, 11.1, 13.5]
## What he makes of each.
const WORDS: Array[String] = ["LOW AGAIN. THAT IS WHERE I FOUND IT, AND IT IS NO USE THERE.", "BETWEEN TWO FLOORS. NOBODY SENSIBLE WOULD LEAVE IT THERE. I WILL.", "ALL THE WAY UP, AND SHUT IN BEHIND ITS GATE. NO USE TO ME."]
const FACTS: Array[StringName] = [&"", &"lift_mid", &"lift_high"]

@export var cage: Node3D
@export var wreck: Node3D
@export var lever: Interactable

var stop := 0

var _tween: Tween


func _ready() -> void:
	for i in [1, 2]:
		if TimelineManager.has_fact(FACTS[i]):
			stop = i
	cage.position.y = HEIGHTS[stop]
	wreck.position.y = HEIGHTS[stop]
	lever.used.connect(func(_by: Player) -> void: next())


func next() -> void:
	if not FACTS[stop].is_empty():
		TimelineManager.clear_fact(FACTS[stop])
	stop = (stop + 1) % HEIGHTS.size()
	TimelineManager.set_fact(FACTS[stop])
	wreck.position.y = HEIGHTS[stop]
	if _tween:
		_tween.kill()
	_tween = create_tween()
	GameManager.say(WORDS[stop], 6.5)
	GameManager.camera().step_aside = 4.0
	GameManager.camera().look_at_point(Vector3(cage.global_position.x, HEIGHTS[stop] + 1.3, cage.global_position.z), 1.5)
	_tween.tween_property(cage, "position:y", HEIGHTS[stop], 2.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
