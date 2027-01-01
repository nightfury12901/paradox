extends Place
## The Clockmaker's Workshop. The loft was his own room, shut off then and out of reach now;
## the only way up is a cupboard somebody moves, a long time ago.

const LOFT := 4.1
const EDGE := -2.6

@export var cupboard: MovedThing
@export var drawing: Interactable
@export var door: Interactable

var _shown := false


func _ready() -> void:
	cupboard.left_at.connect(_on_left)
	drawing.used.connect(_on_drawing)
	door.used.connect(func(_by: Player) -> void: GameManager.world.go_to(&"square", &"shop"))
	TimelineManager.shift_finished.connect(_on_shifted)


func arrive(_player: Player, first: bool) -> void:
	TimelineManager.set_fact(&"workshop_entered")
	if first and not TimelineManager.has_fact(&"drawing_read"):
		await get_tree().create_timer(1.4, false).timeout
		if is_inside_tree():
			GameManager.camera().look_at_point(Vector3(-4.0, LOFT + 0.9, 0.4), 1.8)
			GameManager.say("SOMEBODY HAS LEFT A LAMP ON, UP WHERE THE STAIR USED TO GO.", 5.0)


## Then, the stair fills that corner, and the shutters stand along the loft's edge.
func may_shift(to: int, at: Vector3) -> bool:
	if to != TimelineManager.Era.PAST:
		return true
	if at.y > LOFT - 0.3:
		return at.x < EDGE - 0.45
	return not (at.z < -3.05 and at.x < 2.1)


func reaches_the_loft(spot: Vector3) -> bool:
	return spot.x - 0.70 - EDGE < 0.45


func _on_left(spot: Vector3) -> void:
	if reaches_the_loft(spot):
		if not TimelineManager.has_fact(&"cupboard_moved"):
			GameManager.say("THERE. NOBODY MOVE THAT FOR THREE HUNDRED YEARS.", 4.5)
		TimelineManager.set_fact(&"cupboard_moved")
	else:
		TimelineManager.clear_fact(&"cupboard_moved")


func _on_shifted(era: int) -> void:
	if era == TimelineManager.Era.PRESENT and TimelineManager.has_fact(&"cupboard_moved") and not _shown:
		_shown = true
		GameManager.camera().step_aside = 5.0
		GameManager.camera().look_at_point(cupboard.now.global_position + Vector3.UP * 1.9, 1.4)
		GameManager.say("IT HAS LOST ITS DOORS. IT HAS KEPT ITS PLACE.", 4.5)


## As far as the game goes for now.
func _on_drawing(_by: Player) -> void:
	SaveManager.reached(id, GameManager.player.global_transform)
	await get_tree().create_timer(8.0, false).timeout
	if is_inside_tree():
		GameManager.scene_held = true
		GameManager.player.busy = true
		GameManager.world.hud.ending = true
		GameManager.world.hud.show_end()
