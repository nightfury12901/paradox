extends Node
## Is anything missing, and does each place play its own? Nobody here can hear: it checks files and states only.
func _ready() -> void:
	var bad := 0
	var text := FileAccess.get_file_as_string("res://scripts/audio/sound.gd")
	var re := RegEx.create_from_string("(?:page|at)\\(\"([a-z_]+)\"|: \"((?:step|breaker|ilyra|warden|monarch)_[a-z]+)\"|return \"([a-z]+_[a-z]+)\"|_node.call_deferred\\(node, \"([a-z_]+)\"")
	for m in re.search_all(text):
		var n := m.get_string(1) + m.get_string(2) + m.get_string(3) + m.get_string(4)
		if n in ["the_parting", "lost_time", "clash_defiant"]: continue
		if Sound.takes(n).is_empty(): bad += 1; print("MISSING ", n)
	for f: String in Sound.FACTS.values():
		if Sound.takes(f).is_empty(): bad += 1; print("MISSING ", f)
	for n: String in Sound.PLACE_MUSIC.values() + Sound.BOSS_MUSIC.values() + ["the_parting", "lost_time", "clash_defiant"]:
		if not ResourceLoader.exists(Sound.MUSIC + n + ".ogg"): bad += 1; print("MISSING TUNE ", n)
	for n: String in Sound.BEDS.values():
		if not ResourceLoader.exists(Sound.EFFECTS + n + ".ogg"): bad += 1; print("MISSING BED ", n)
	GameManager.start_place = &"drowned"
	add_child(load("res://scenes/main/main.tscn").instantiate())
	await get_tree().create_timer(4.0).timeout
	print("tune %s playing %s at %.0f dB, bed %s playing %s at %.0f dB, peak %.0f dB" % [Sound._tune, Sound._tunes[0].playing, Sound._tunes[0].volume_db, Sound._bed_named, Sound._bed.playing, Sound._bed.volume_db, AudioServer.get_bus_peak_volume_left_db(0, 0)])
	print("SOUND: %s" % ("ok" if bad == 0 and Sound._tunes[0].playing and Sound._bed.playing else "FAIL"))
	get_tree().quit(bad)
