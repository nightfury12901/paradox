class_name Endings
extends Node
## What he does at the Heart, and what comes of it. Each ending is a few pictures of places we know, with words over them.

const CREDITS: Array[String] = [
	"PARADOX", "THE FORTY-FIRST CYCLE",
	"DRAWN, BUILT AND PLAYED BY|NIGHTFURY12901",
	"ENGINE|GODOT 4.8", "MODELS|DRAWN IN BLENDER",
	"MOVEMENT OF SOME FIGURES|QUATERNIUS, UNIVERSAL ANIMATION LIBRARY (CC0)",
	"MUSIC BY|KEVIN MACLEOD\nINCOMPETECH.COM, CC BY 4.0",
	"PIECES|LOST TIME, AT REST, NIGHT VIGIL, LONG ROAD AHEAD,\nOPPRESSIVE GLOOM, VIRTUTES VOCIS, VIRTUTES INSTRUMENTI,\nMERMAID, LOST FRONTIER, CORRUPTION, THE PARTING",
	"IN THE FIGHTS|CLASH DEFIANT, CRUSADE HEAVY INDUSTRY,\nFIVE ARMIES, FINAL COUNT",
	"SOUND RECORDINGS|SONNISS GDC 2026 BUNDLE\nKENNEY IMPACT SOUNDS (CC0)",
	"THANK YOU FOR THE TIME",
]
# place, spawn, era, yaw, pitch, then the words said over it
const ENDINGS := {
	&"loop": {"title": "THE LOOP", "scenes": [
		[&"square", &"view", 1, 0.25, 0.16, ["HE PUT THE CORE BACK IN ITS CRADLE, AND STARTED THE CLOCK.", "EIGHT MINUTES TO MIDNIGHT. SEVEN. SIX."]],
		[&"chamber", &"start", 1, 0.2, 0.1, ["IN A SMALL ROOM, A MAN IN A MASK OPENS HIS EYES.", "THERE ARE FORTY-ONE MARKS ON THE WALL.", "HE WONDERS WHO MADE THEM."]]]},
	&"sacrifice": {"title": "THE SACRIFICE", "scenes": [
		[&"drowned", &"start", 1, 0.0, 0.12, ["HE BROKE IT. ALL THE HOURS WENT OUT, LIKE LAMPS ALONG A STREET.", "SERAPHINE'S MINUTE CAME TO ITS END. THEY HAD EIGHT MORE TOGETHER.", "HE SPENT THEM LISTENING."]],
		[&"square", &"view", 0, 0.25, 0.16, ["THEN IT WAS MORNING. AN ORDINARY ONE.", "NOBODY HAD BEEN SURE IT WOULD COME."]]]},
	&"beginning": {"title": "THE BEGINNING", "scenes": [
		[&"square", &"view", 0, 0.25, 0.16, ["HE DID NOT REACH FOR HER. HE PUT THE GEAR BACK, AND LEFT.", "THAT EVENING THE BRIDGE HELD.", "A GIRL RAN OVER IT, WITH A COVERED BOWL IN BOTH HANDS."]],
		[&"square", &"start", 0, 0.1, 0.14, ["A MAN IN A BLUE HOOD WATCHED HER GO BY. NOBODY KNEW HIM.", "ON THE TOWER, ONE CLOCK WENT BACKWARDS. ONE TICK. THEN ON."]]]},
	&"paradox": {"title": "THE PARADOX", "scenes": [
		[&"morrow", &"start", 1, 0.0, 0.12, ["ONE OF THEM KNEW HOW TO HOLD A LOOP OPEN. ONE KNEW WHAT IT WAS FOR.", "THEY BUILT IT TOGETHER, AND ARGUED ABOUT EVERY SCREW."]],
		[&"forgotten", &"start", 0, 0.0, 0.1, ["IMOGEN DID NOT COME BACK. SHE WAS REMEMBERED, BY EVERYONE.", "THERE WAS NO HOLE LEFT FOR ANYTHING TO FALL INTO."]],
		[&"square", &"view", 0, 0.25, 0.16, ["SERAPHINE STEPPED OUT OF HER MINUTE, WITH THREE HUNDRED YEARS OF QUESTIONS.", "THERE IS ONE DOOR IN THE TOWER THAT NOBODY CAN ACCOUNT FOR."]]]},
}


## The Paradox wants everything: who the Hollow Man is, and every memory.
static func whole_truth() -> bool:
	return TimelineManager.has_fact(&"hollow_known") and Memory.count() == Memory.ALL.size()


static func begin(which: StringName) -> void:
	var it := Endings.new()
	GameManager.world.add_child(it)
	it._play(which)


func _play(which: StringName) -> void:
	var world := GameManager.world
	var hud: Node = world.hud
	var player := GameManager.player
	SaveManager.save()
	SaveManager.enabled = false		# what follows is not a place to come back to; the save stays before the choice
	GameManager.scene_held = true
	player.busy = true
	hud.ending = true
	await hud.fade(1.0, 1.8)
	player.visible = false
	world.camera.drift = 0.02
	for scene: Array in ENDINGS[which].scenes:
		world.open(scene[0], scene[1])
		TimelineManager.settle_in(scene[2])
		world.camera.yaw = scene[3]
		world.camera.pitch = scene[4]
		GameManager.scene_held = true
		player.busy = true
		await get_tree().create_timer(0.6).timeout
		await hud.fade(0.0, 1.6)
		for line: String in scene[5]:
			GameManager.say(line, 5.2)
			await get_tree().create_timer(5.9).timeout
		await hud.fade(1.0, 1.4)
	await hud.roll([String(ENDINGS[which].title)] + CREDITS)
	GameManager.restart(true)
