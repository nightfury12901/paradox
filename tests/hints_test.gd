extends Node
## Hints for someone who is stuck: they come by themselves, they come for H, and each puzzle has something to say.

var failed := 0


func _ready() -> void:
	var dir := "res://resources/puzzles/"
	for f in DirAccess.get_files_at(dir):
		var d: PuzzleDefinition = load(dir + f.trim_suffix(".remap"))
		var want := d.hints.size() - (1 if d.hints[-1].is_empty() else 0)
		check("%s helps at every step" % d.id, d.help.size() >= want and Array(d.help).all(func(h: String) -> bool: return h.split("|").size() >= 1 and not h.is_empty()))
	GameManager.start_place = &"tower"
	GameManager.start_spawn = &"floor2"
	for fact in [&"escapement_taken", &"watchman_1_fallen", &"stair_solved", &"pendulum_started", &"pendulum_crossed", &"pendulum_solved"]:
		TimelineManager.set_fact(fact)
	add_child(load("res://scenes/main/main.tscn").instantiate())
	await get_tree().create_timer(1.0).timeout
	var p := GameManager.puzzle
	check("the lift is the puzzle now", p and p.definition.id == &"suspended_lift")
	check("its light has somewhere to stand", p.marks.size() == 2 and p.marks[0] != null and p.marks[1] != null)
	check("nothing is offered at once", not p.offers())
	p._stuck = 30.0
	check("after a while a hint is offered", p.offers())
	p._stuck = 54.9
	await get_tree().create_timer(0.4).timeout
	check("and then given", p.told == 1)
	p.tell()
	p.tell()
	check("the last one shows the place", p.told == 3 and is_instance_valid(p._beacon))
	TimelineManager.set_fact(&"lift_mid")
	check("a step on, it begins again", p.told == 0 and p.current_step() == 1)
	await get_tree().process_frame
	check("and the light goes out", not is_instance_valid(p._beacon))
	print("HINTS: %d failed" % failed)
	get_tree().quit(failed)


func check(what: String, ok: bool) -> void:
	print(("ok    " if ok else "FAIL  ") + what)
	failed += 0 if ok else 1
