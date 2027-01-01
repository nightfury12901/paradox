extends Node
## Saving: round trip, a damaged file, three slots, what must not be saved. Runs headless, in its own folder.

var passed := 0
var failed := 0
var main: World


func _ready() -> void:
	SaveManager.folder = "user://saves_test"
	clean()
	GameManager.start_place = &"square"
	main = load("res://scenes/main/main.tscn").instantiate()
	add_child(main)
	await get_tree().create_timer(0.3).timeout
	check("nothing is written while saving is off", SaveManager.latest() == 0 and not SaveManager.save())
	GameManager.new_game(2)
	main.open(&"tower", &"floor2")
	TimelineManager.set_fact(&"escapement_taken")
	TimelineManager.set_fact(&"lift_mid")
	TimelineManager.set_fact(&"lift_high")
	TimelineManager.clear_fact(&"lift_high")
	ChronosManager.unlock(ChronosManager.FREEZE)
	GameManager.carried = &"winch_gear"
	TimelineManager.settle_in(TimelineManager.Era.PAST)
	check("saves", SaveManager.save())
	var at := SaveManager.checkpoint
	GameManager.begin()
	SaveManager.place = &""
	check("a fresh start has forgotten", not TimelineManager.has_fact(&"escapement_taken") and not ChronosManager.has(ChronosManager.FREEZE))
	check("restores", SaveManager.restore(2))
	check("facts come back", TimelineManager.has_fact(&"escapement_taken") and TimelineManager.has_fact(&"lift_mid") and not TimelineManager.has_fact(&"lift_high"))
	check("abilities come back", ChronosManager.has(ChronosManager.FREEZE) and ChronosManager.has(ChronosManager.TIMELINE_SHIFT) and not ChronosManager.has(ChronosManager.REWIND))
	check("pockets, era, place and spot come back", GameManager.carried == &"winch_gear" and TimelineManager.era == TimelineManager.Era.PAST and SaveManager.place == &"tower" and SaveManager.checkpoint.origin.distance_to(at.origin) < 0.01)
	main.open(SaveManager.place, &"", SaveManager.checkpoint)
	await get_tree().create_timer(0.4).timeout
	check("the world opens there", main.place.id == &"tower" and main.player.global_position.distance_to(at.origin) < 0.3 and is_equal_approx(main.place.get_node("LiftWorks/Present/Wreck").position.y, 11.1))
	check("other slots are empty", SaveManager.peek(1).is_empty() and SaveManager.peek(3).is_empty() and SaveManager.empty_slot() == 1 and SaveManager.latest() == 2)
	check("the slot describes itself", SaveManager.describe(2).contains("CLOCK TOWER"))
	# Damage: the last good copy is used.
	TimelineManager.set_fact(&"second_save")
	SaveManager.save()
	scribble(SaveManager.path(2), "{\"version\": 1, \"pla")
	check("a torn file falls back to the copy before it", SaveManager.restore(2) and TimelineManager.has_fact(&"escapement_taken") and not TimelineManager.has_fact(&"second_save"))
	scribble(SaveManager.path(2) + ".bak", "nonsense")
	check("two torn files are an empty page, not a crash", SaveManager.peek(2).is_empty() and not SaveManager.restore(2))
	scribble(SaveManager.path(3), "{\"version\": 99, \"place\": \"tower\", \"at\": [0,0,0,0], \"facts\": [], \"abilities\": []}")
	check("a save from a newer game is not opened", SaveManager.peek(3).is_empty())
	# The chamber, half way: no Core means no shift.
	GameManager.new_game(1)
	main.open(&"chamber", &"start")
	await get_tree().create_timer(0.2).timeout
	check("a save without the Core cannot shift", SaveManager.restore(1))
	main.open(SaveManager.place, &"", SaveManager.checkpoint)
	check("and is still in the first room", main.place.id == &"chamber" and not ChronosManager.has(ChronosManager.TIMELINE_SHIFT))
	await get_tree().create_timer(0.3).timeout
	check("he is free to walk", not GameManager.scene_held)
	# Settings live apart.
	var before := CombatManager.difficulty
	SaveManager.settings_path = "user://settings_test.cfg"
	CombatManager.difficulty = CombatManager.Difficulty.HARD
	SaveManager.save_settings()
	CombatManager.difficulty = CombatManager.Difficulty.STORY
	SaveManager.load_settings()
	check("settings are kept", CombatManager.difficulty == CombatManager.Difficulty.HARD)
	CombatManager.difficulty = before
	DirAccess.remove_absolute(SaveManager.settings_path)
	SaveManager.enabled = false
	clean()
	print("SAVES %d passed, %d failed" % [passed, failed])
	get_tree().quit(failed)


func scribble(path: String, text: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(text)


## Only this test's own folder.
func clean() -> void:
	for i in range(1, 4):
		for end: String in ["", ".bak", ".new"]:
			var p := "user://saves_test/slot_%d.json%s" % [i, end]
			if FileAccess.file_exists(p): DirAccess.remove_absolute(p)


func check(what: String, ok: bool) -> void:
	if ok: passed += 1
	else: failed += 1
	print("%s  %s" % ["ok  " if ok else "FAIL", what])
