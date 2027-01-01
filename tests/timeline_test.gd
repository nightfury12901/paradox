extends Node
## Hard use of the time system, without a player in the way: run headless.

var passed := 0
var failed := 0
var tm := TimelineManager


func _ready() -> void:
	add_child((load("res://scenes/environments/clockwork_square.tscn") as PackedScene).instantiate())
	await get_tree().physics_frame
	Engine.time_scale = 4.0
	check("present shows the wreck", on("Bridge/BridgeWreck") and not on("Bridge/BridgePast") and not on("Bridge/BridgeAged"))
	check("no bridge to stand on", not solid(Vector3(0, 0, -7)))
	check("shift starts", tm.shift_to(tm.Era.PAST, Vector3.ZERO))
	check("second shift refused while one runs", not tm.shift_to(tm.Era.PRESENT, Vector3.ZERO))
	await tm.shift_finished
	check("past is settled", tm.era == tm.Era.PAST and on("Bridge/BridgePast") and not on("Bridge/BridgeWreck"))
	check("shift to the same era refused", not tm.shift_to(tm.Era.PAST, Vector3.ZERO))
	for i in 12:
		tm.shift_to(tm.other_era(), Vector3(randf_range(-20, 20), 1, randf_range(-30, 30)))
		await tm.shift_finished
	await get_tree().physics_frame
	var wrong := 0
	for object: TemporalObject in find_children("*", "TemporalObject", true, false):
		if object.visible != object.exists(tm.era) or object.active != object.visible or object.waiting: wrong += 1
	check("12 repeated shifts leave nothing behind", wrong == 0 and tm.era == tm.Era.PAST)
	# A fact learned in the middle of a wave must still land correctly.
	tm.shift_to(tm.Era.PRESENT, Vector3(0, 1, 5))
	await get_tree().process_frame
	tm.set_fact(&"bridge_lowered")
	await tm.shift_finished
	await get_tree().physics_frame
	await get_tree().physics_frame
	check("history changes the present", on("Bridge/BridgeAged") and not on("Bridge/BridgeWreck"))
	check("the aged bridge bears weight", solid(Vector3(0, 0, -4)) and solid(Vector3(0, 0, -10)))
	tm.shift_to(tm.Era.PAST, Vector3.ZERO)
	await tm.shift_finished
	tm.shift_to(tm.Era.PRESENT, Vector3.ZERO)
	await tm.shift_finished
	check("history is kept after leaving and returning", on("Bridge/BridgeAged"))
	tm.reset()
	check("starting again forgets everything", on("Bridge/BridgeWreck") and tm.history.is_empty())
	print("TIMELINE %d passed, %d failed" % [passed, failed])
	get_tree().quit(failed)


func on(path: String) -> bool:
	var o: TemporalObject = get_node("ClockworkSquare/" + path)
	return o.visible and o.active


func solid(at: Vector3) -> bool:
	var q := PhysicsRayQueryParameters3D.create(at + Vector3.UP, at + Vector3.DOWN * 1.5, 1)
	return not get_viewport().world_3d.direct_space_state.intersect_ray(q).is_empty()


func check(what: String, ok: bool) -> void:
	if ok: passed += 1
	else: failed += 1
	print("%s  %s" % ["ok  " if ok else "FAIL", what])
