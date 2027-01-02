class_name HollowMan
extends Node3D
## He follows. He never runs and he never stops. Nothing that is thrown at him arrives.
## To be caught running is to be undone; to stand still is the only way to find out what he wants.

signal understood

@export var anim: AnimationPlayer
@export var fact: StringName = &"hollow_known"
## He only watches from here, and is gone when one comes near.
@export var only_watches := false
@export var wakes_at := 16.0
@export var pace := 1.5

var awake := false
var _still := 0.0
var _home := Transform3D.IDENTITY
var _ending := false


func _ready() -> void:
	add_to_group(&"hollow")
	if not anim:
		anim = find_child("AnimationPlayer", true, false)
	for clip: StringName in [&"post", &"walk"]:
		anim.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
	anim.playback_default_blend_time = 0.4
	anim.play(&"post")
	_home = global_transform
	if TimelineManager.has_fact(fact):
		queue_free()


func _physics_process(delta: float) -> void:
	var player := GameManager.player
	if _ending or not player or GameManager.scene_held or not is_visible_in_tree():
		return
	var to := player.global_position - global_position
	var far := Vector2(to.x, to.z).length()
	if only_watches:
		if far < wakes_at:
			_go()
		return
	if not awake:
		if far < wakes_at:
			awake = true
			TimelineManager.set_fact(&"hollow_met")
			GameManager.camera().look_at_point(global_position + Vector3.UP * 1.9, 2.2)
			GameManager.say("IT IS NOT HUNTING. IT IS ONLY WALKING. IT HAS BEEN WALKING A LONG TIME.", 6.0)
		return
	rotation.y = lerp_angle(rotation.y, atan2(-to.x, -to.z), 1.0 - exp(-3.0 * delta))
	var moving := Vector2(player.velocity.x, player.velocity.z).length() > 0.4
	_still = 0.0 if moving else _still + delta
	if far > 1.9:
		anim.play(&"walk")
		global_position += Vector3(to.x, 0.0, to.z).normalized() * pace * delta
		global_position.y = lerpf(global_position.y, player.global_position.y, 1.0 - exp(-4.0 * delta))
	elif _still > 0.9:
		_understand()
	elif moving:
		_undo(player)
	else:
		anim.play(&"post")


## Touched on the run: the last few seconds come off him, and it starts again from where it stood.
func _undo(player: Player) -> void:
	GameManager.camera().kick(0.8)
	CombatManager.lose(1)
	GameManager.say("COLD. IT TOOK THE LAST MINUTE OFF ME. IT DID NOT SEEM TO MEAN TO.", 5.0)
	_still = 0.0
	global_transform = _home
	awake = false
	player.place_at(player.checkpoint)


func _go() -> void:
	_ending = true
	TimelineManager.set_fact(fact)
	var t := create_tween()
	t.tween_interval(0.5)
	t.tween_callback(func() -> void: Burst.at(get_tree().current_scene, global_position + Vector3.UP, 26, 3.0, 1.0, Color(0.1, 0.08, 0.14)))
	t.tween_callback(queue_free)


func _understand() -> void:
	_ending = true
	GameManager.scene_held = true
	GameManager.player.busy = true
	anim.play(&"reach")
	GameManager.camera().look_at_point(global_position + Vector3.UP * 1.5, 7.5)
	GameManager.say("HE IS HOLDING OUT HIS HAND. THE WAY YOU DO TO SOMEBODY SMALL.", 5.0)
	await get_tree().create_timer(5.2, false).timeout
	GameManager.say("TOO TALL. ARMS TOO LONG. NO FACE. THIS IS HOW I LOOKED TO HER.", 5.5)
	await get_tree().create_timer(5.8, false).timeout
	GameManager.say("YOU ARE NOT FOLLOWING ME. YOU ARE LOOKING FOR HER FATHER.", 5.5)
	await get_tree().create_timer(5.0, false).timeout
	if not is_inside_tree():
		return
	TimelineManager.set_fact(fact)
	GameManager.scene_held = false
	GameManager.player.busy = false
	understood.emit()
	Burst.at(get_tree().current_scene, global_position + Vector3.UP, 40, 3.0, 1.4, Color(1.0, 0.8, 0.4))
	queue_free()
