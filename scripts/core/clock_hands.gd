extends Node3D
## The tower clock: it runs in the past, and has stopped in the present.

@export var runs_in_past := true
@export var hour_hand: Node3D
@export var minute_hand: Node3D

const STOPPED := 11.0 * 60.0 + 53.0

var awake := false
var _minutes := 9.0 * 60.0 + 20.0
var _woken := STOPPED


func _process(delta: float) -> void:
	var minutes := STOPPED
	if awake:
		_woken = minf(_woken + delta * 1.4, 720.0)
		minutes = floorf(_woken) + smoothstep(0.7, 1.0, fposmod(_woken, 1.0))
	elif TimelineManager.era == TimelineManager.Era.PAST or TimelineManager.target == TimelineManager.Era.PAST:
		_minutes += delta * 0.5
		minutes = floorf(_minutes) + smoothstep(0.85, 1.0, fposmod(_minutes, 1.0))
	minute_hand.rotation.z = -TAU * minutes / 60.0
	hour_hand.rotation.z = -TAU * minutes / 720.0
