extends Node
## Three slots in user://saves. Each write goes to a second file and is then swapped in, keeping the last good one.
## Settings are kept apart, in user://settings.cfg.

signal saved

const VERSION := 1
const SLOTS := 3

var folder := "user://saves"
var settings_path := "user://settings.cfg"
var slot := 1
## Off in tests and on the title page.
var enabled := false
var place: StringName = &""
var checkpoint := Transform3D.IDENTITY
var played := 0.0
var music_level := 0.7
var effects_level := 0.9


func _ready() -> void:
	load_settings()


func _process(delta: float) -> void:
	if enabled and not get_tree().paused:
		played += delta


func _notification(what: int) -> void:
	# A phone may never come back from the background.
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_GO_BACK_REQUEST:
		save()


func path(which: int) -> String:
	return "%s/slot_%d.json" % [folder, which]


## Call at doors and clocks: this is where he will stand again.
func reached(where: StringName, at: Transform3D) -> void:
	place = where
	checkpoint = at
	save()


func snapshot() -> Dictionary:
	var facts: Array = TimelineManager.history.keys().filter(func(f: StringName) -> bool: return TimelineManager.history[f])
	return {
		"version": VERSION,
		"place": String(place),
		"at": [checkpoint.origin.x, checkpoint.origin.y, checkpoint.origin.z, checkpoint.basis.get_euler().y],
		"era": int(TimelineManager.era),
		"facts": facts.map(func(f: StringName) -> String: return String(f)),
		"places": _spots(),
		"abilities": ChronosManager.abilities.keys().map(func(a: StringName) -> String: return String(a)),
		"carried": String(GameManager.carried),
		"played": played,
		"saved_at": int(Time.get_unix_time_from_system()),
	}


func _spots() -> Dictionary:
	var out := {}
	for what in TimelineManager.places:
		var p := TimelineManager.places[what]
		out[String(what)] = [p.x, p.y, p.z]
	return out


func save() -> bool:
	if not enabled or place.is_empty():
		return false
	return write(slot, snapshot())


func write(which: int, data: Dictionary) -> bool:
	DirAccess.make_dir_recursive_absolute(folder)
	var goal := path(which)
	var file := FileAccess.open(goal + ".new", FileAccess.WRITE)
	if not file:
		push_warning("Could not save: %s" % error_string(FileAccess.get_open_error()))
		return false
	file.store_string(JSON.stringify(data, "\t"))
	file.close()
	if read_file(goal + ".new").is_empty():
		push_warning("The new save could not be read back; the old one is kept.")
		return false
	if FileAccess.file_exists(goal):
		DirAccess.rename_absolute(goal, goal + ".bak")
	if DirAccess.rename_absolute(goal + ".new", goal) != OK:
		return false
	saved.emit()
	return true


## The slot's contents, or an empty dictionary. Falls back to the last good copy if the file is damaged.
func peek(which: int) -> Dictionary:
	var data := read_file(path(which))
	return data if not data.is_empty() else read_file(path(which) + ".bak")


func read_file(file: String) -> Dictionary:
	if not FileAccess.file_exists(file):
		return {}
	var parser := JSON.new()
	if parser.parse(FileAccess.get_file_as_string(file)) != OK or not parser.data is Dictionary:
		return {}
	var data: Dictionary = parser.data
	if not data.has_all(["version", "place", "at", "facts", "abilities"]) or int(data.version) > VERSION:
		return {}
	return data if data.at is Array and data.at.size() == 4 and data.facts is Array and data.abilities is Array else {}


func latest() -> int:
	var best := 0
	var when := -1.0
	for i in range(1, SLOTS + 1):
		var data := peek(i)
		if not data.is_empty() and float(data.get("saved_at", 0)) > when:
			when = float(data.get("saved_at", 0))
			best = i
	return best


func empty_slot() -> int:
	for i in range(1, SLOTS + 1):
		if peek(i).is_empty():
			return i
	return 0


## Puts facts, abilities and pockets back. The world is then asked to open the place.
func restore(which: int) -> bool:
	var data := peek(which)
	if data.is_empty():
		return false
	slot = which
	GameManager.begin()
	for f: String in data.facts:
		TimelineManager.history[StringName(f)] = true
	var spots: Variant = data.get("places", {})		# saves from before there were any have none
	if spots is Dictionary:
		for what: String in spots:
			var p: Variant = spots[what]
			if p is Array and p.size() == 3:
				TimelineManager.places[StringName(what)] = Vector3(p[0], p[1], p[2])
	ChronosManager.abilities.clear()
	for a: String in data.abilities:
		ChronosManager.abilities[StringName(a)] = true
	GameManager.carried = StringName(data.get("carried", ""))
	TimelineManager.settle_in(int(data.get("era", TimelineManager.Era.PRESENT)))
	played = float(data.get("played", 0.0))
	place = StringName(data.place)
	checkpoint = Transform3D(Basis(Vector3.UP, float(data.at[3])), Vector3(data.at[0], data.at[1], data.at[2]))
	return true


func describe(which: int) -> String:
	var data := peek(which)
	if data.is_empty():
		return "%d   AN EMPTY PAGE" % which
	return "%d   %s   %d MIN" % [which, World.title_of(StringName(data.place)), int(float(data.get("played", 0)) / 60.0)]


func load_settings() -> void:
	var config := ConfigFile.new()
	if config.load(settings_path) == OK:
		CombatManager.difficulty = clampi(int(config.get_value("play", "difficulty", CombatManager.Difficulty.BALANCED)), 0, 2) as CombatManager.Difficulty
		music_level = clampf(float(config.get_value("sound", "music", 0.7)), 0.0, 1.0)
		effects_level = clampf(float(config.get_value("sound", "effects", 0.9)), 0.0, 1.0)


func save_settings() -> void:
	var config := ConfigFile.new()
	config.set_value("play", "difficulty", CombatManager.difficulty)
	config.set_value("sound", "music", music_level)
	config.set_value("sound", "effects", effects_level)
	config.save(settings_path)
