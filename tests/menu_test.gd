extends Node
## The title page for real: new game, out to the title, continue, the slots page. Runs headless, in its own folder.

static var stage := 0
static var passed := 0
static var failed := 0


func _ready() -> void:
	SaveManager.folder = "user://menu_test"
	if stage == 0: clean()
	stage += 1
	var main: World = load("res://scenes/main/main.tscn").instantiate()
	add_child(main)
	await wait(0.5)
	var hud := main.hud
	match stage:
		1:
			check("the title page is up", hud.menu.visible and not main.player.visible and not hud.get_node("Menu/Box/Continue").visible)
			hud.get_node("Menu/Box/New").pressed.emit()
			await wait(8.5)
			check("a new game begins in the first room", main.place.id == &"chamber" and main.player.visible and not main.player.busy)
			check("and is saved already", not SaveManager.peek(1).is_empty())
			main.go_to(&"square", &"start")
			await wait(2.5)
			check("a door saves", SaveManager.peek(1).get("place") == "square")
			hud.toggle_pause()
			check("pause holds the game", get_tree().paused and hud.pause.visible)
			hud.get_node("Pause/Box/Title").pressed.emit()
		2:
			check("back at the title, with something to continue", hud.menu.visible and hud.get_node("Menu/Box/Continue").visible and not get_tree().paused)
			hud.get_node("Menu/Box/Load").pressed.emit()
			check("three pages, one written", hud.slots.visible and not hud.get_node("Slots/Box/Slot1").disabled and hud.get_node("Slots/Box/Slot2").disabled)
			hud.get_node("Slots/Box/Back").pressed.emit()
			hud.get_node("Menu/Box/Continue").pressed.emit()
		3:
			await wait(3.5)
			check("continue opens the square", main.place.id == &"square" and not hud.menu.visible and not main.player.busy and SaveManager.enabled)
			hud.get_node("Pause/Box/Restart").pressed.emit()
		4:
			await wait(3.5)
			check("back to the last clock does the same", main.place.id == &"square" and not main.player.busy)
			SaveManager.enabled = false
			clean()
			print("MENU %d passed, %d failed" % [passed, failed])
			get_tree().quit(failed)


func wait(s: float) -> void:
	await get_tree().create_timer(s).timeout


## Only this test's own folder.
func clean() -> void:
	for i in range(1, 4):
		for end: String in ["", ".bak", ".new"]:
			var p := "user://menu_test/slot_%d.json%s" % [i, end]
			if FileAccess.file_exists(p): DirAccess.remove_absolute(p)


func check(what: String, ok: bool) -> void:
	if ok: passed += 1
	else: failed += 1
	print("%s  %s" % ["ok  " if ok else "FAIL", what])
