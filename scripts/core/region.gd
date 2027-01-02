class_name Region
extends Place
## A place whose small events are data: what is said on coming in, what each fact makes him say, where he looks.

## Shown large on the first visit.
@export var chapter := ""
@export var chapter_under := ""
@export var arrival_line := ""
@export var arrival_look := Vector3.ZERO
@export var entered_fact: StringName
## fact -> what he says when it comes true.
@export var lines: Dictionary[StringName, String] = {}
## fact -> where the camera turns when it comes true.
@export var looks_at: Dictionary[StringName, Vector3] = {}
## Coming here with a save from before the time powers must not leave him without them.
@export var abilities: Array[StringName] = []
## Water he cannot stand in lies at this height, until the fact.
@export var water_at := -99.0
@export var dry_after: StringName


func _ready() -> void:
	TimelineManager.history_changed.connect(_on_fact)


func _physics_process(_delta: float) -> void:
	if water_at > -90.0 and GameManager.player:
		GameManager.player.fall_limit = water_at if not TimelineManager.has_fact(dry_after) else fall_limit


func _on_fact(fact: StringName) -> void:
	if not GameManager.player or not is_inside_tree():
		return
	if lines.has(fact):
		GameManager.say(lines[fact], 5.5)
	if looks_at.has(fact):
		GameManager.camera().look_at_point(looks_at[fact], 2.4)


func arrive(_player: Player, first: bool) -> void:
	if GameManager.world.hud.ending:		# only a picture in an ending
		return
	for a in abilities:
		ChronosManager.abilities[a] = true
	var new := not TimelineManager.has_fact(entered_fact)
	TimelineManager.set_fact(entered_fact)
	if not first or not new:
		return
	if not chapter.is_empty():
		GameManager.world.hud.show_chapter.call_deferred(chapter, chapter_under)
	await get_tree().create_timer(3.6 if not chapter.is_empty() else 1.2, false).timeout
	if is_inside_tree():
		if arrival_look != Vector3.ZERO:
			GameManager.camera().look_at_point(arrival_look, 2.0)
		if not arrival_line.is_empty():
			GameManager.say(arrival_line, 5.5)


## Something may stand here in the other time. Looks through what exists then and not now.
func may_shift(to: int, at: Vector3) -> bool:
	var him := AABB(at + Vector3(-0.24, 0.35, -0.24), Vector3(0.48, 1.3, 0.48))
	for node in find_children("*", "CollisionShape3D", true, false):
		var shape := node as CollisionShape3D
		var owner_object := _era_of(shape)
		if not owner_object or not owner_object.exists(to) or owner_object.exists(1 - to) or not shape.shape or shape.get_parent() is Area3D:
			continue
		var local := shape.global_transform.affine_inverse() * him
		if shape.shape is BoxShape3D:
			var s := (shape.shape as BoxShape3D).size
			if AABB(-s * 0.5, s).intersects(local):
				return false
		elif shape.shape is ConvexPolygonShape3D and _stands_in(shape, at):
			return false
	return true


## Everything solid here is an outline pulled upward, so its plan and its height are enough.
func _stands_in(shape: CollisionShape3D, at: Vector3) -> bool:
	var plan := PackedVector2Array()
	var low := INF
	var high := -INF
	for p in (shape.shape as ConvexPolygonShape3D).points:
		var w := shape.global_transform * p
		plan.append(Vector2(w.x, w.z))
		low = minf(low, w.y)
		high = maxf(high, w.y)
	if high < at.y + 0.35 or low > at.y + 1.65:
		return false
	var him := PackedVector2Array()
	for i in 8:
		him.append(Vector2(at.x, at.z) + Vector2.from_angle(TAU * i / 8.0) * 0.26)
	return not Geometry2D.intersect_polygons(Geometry2D.convex_hull(plan), him).is_empty()


func _era_of(node: Node) -> TemporalObject:
	while node and node != self:
		if node is TemporalObject:
			return node
		node = node.get_parent()
	return null
