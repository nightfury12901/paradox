extends Node
## For filming: upright picture, a camera that never jumps, only the fight's own marks on screen, and a list of when things happened.
## Used by the tests and by film.gd when run with --cinema and Godot's --write-movie.

var frames := 0
var rig: CameraRig
## --view=x,y,z,lookx,looky,lookz,fov: one fixed place to film from.
var view: PackedFloat64Array = []


static func wanted() -> bool:
	return "--cinema" in OS.get_cmdline_user_args()


static func begin(main: World, near := 3.5, fov := 56.0) -> Node:
	var c: Node = load("res://tests/cinema.gd").new()
	c.rig = main.camera
	c.rig.soft = 3.2
	c.rig.distance = near
	c.rig.camera.keep_aspect = Camera3D.KEEP_WIDTH
	c.rig.camera.fov = fov
	for part in main.hud.get_children():
		if part is CanvasItem and part.name != "Marks" and part.name != "Veil":
			part.visible = false
			(part as CanvasItem).self_modulate.a = 0.0
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--view="): c.view = arg.trim_prefix("--view=").split_floats(",")
	main.add_child(c)
	return c


func _process(_delta: float) -> void:
	frames += 1
	if view.size() == 7:
		rig.camera.fov = view[6]
		rig.camera.global_transform = Transform3D(Basis.IDENTITY, Vector3(view[0], view[1], view[2])).looking_at(Vector3(view[3], view[4], view[5]), Vector3.UP)
	var hud := GameManager.world.hud
	for n: String in ["Dial", "Hint", "Controls", "Prompt", "Words", "Title", "End"]:
		hud.get_node(n).visible = false


func mark(what: String) -> void:
	print("MARK %.2f %s" % [frames / 30.0, what])
