extends Node3D
## Light, ambience and drifting embers follow whichever era we are in.

@export var sun: DirectionalLight3D
@export var environment: WorldEnvironment
@export var embers: CPUParticles3D

var _ember_mat: ShaderMaterial


func _ready() -> void:
	_ember_mat = embers.mesh.surface_get_material(0)


func _process(_delta: float) -> void:
	var a := TimelineManager.profile(TimelineManager.era)
	var b := TimelineManager.profile(TimelineManager.target)
	var t := TimelineManager.progress() if TimelineManager.shifting else 0.0
	sun.light_energy = lerpf(a.light_energy, b.light_energy, t)
	sun.light_color = a.tint.lerp(b.tint, t).lerp(Color.WHITE, 0.5)
	environment.environment.ambient_light_energy = lerpf(a.ambient_energy, b.ambient_energy, t) * (GameManager.world.place.ambient if GameManager.world and GameManager.world.place else 1.0)
	_ember_mat.set_shader_parameter("own_colour", a.ember.lerp(b.ember, t))
	var cam := get_viewport().get_camera_3d()
	if cam:
		embers.global_position = cam.global_position - cam.global_basis.z * 7.0
