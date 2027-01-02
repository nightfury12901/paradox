class_name Person
extends Node3D
## Somebody who stands and does one thing, and turns to you when you speak to him.

@export var clip: StringName = &"post"
@export var talking: StringName = &"talk"
## One short movement before the first word.
@export var before: StringName
## Made of light: somebody who was recorded, not somebody who is here.
@export var light_only := false
@export var talk: Talk
@export var turns := true

var anim: AnimationPlayer
var _yaw := 0.0


func _ready() -> void:
	anim = find_child("AnimationPlayer", true, false)
	for c: StringName in [clip, talking]:
		if anim.has_animation(c):
			anim.get_animation(c).loop_mode = Animation.LOOP_LINEAR
	anim.playback_default_blend_time = 0.3
	anim.play(clip)
	anim.seek(randf() * 1.5)
	_yaw = rotation.y
	if light_only:
		for mesh: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = preload("res://shaders/materials/echo.tres")
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _process(delta: float) -> void:
	if not talk:
		return
	var want := clip
	if talk.speaking:
		want = talking if anim.has_animation(talking) else clip
	if anim.current_animation != want:
		anim.play(want)
	if turns:
		var goal := _yaw
		if talk.speaking:
			var to := GameManager.player.global_position - global_position
			goal = atan2(-to.x, -to.z) - get_parent_node_3d().global_rotation.y
		rotation.y = lerp_angle(rotation.y, goal, 1.0 - exp(-3.0 * delta))
