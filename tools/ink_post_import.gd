@tool
extends EditorScenePostImport
## Gives every imported model the PARADOX ink materials, chosen by its Blender material name.

const MATERIALS := {
	"Ink": "res://shaders/materials/ink.tres",
	"Cloth": "res://shaders/materials/cloth.tres",
	"Hull": "res://shaders/materials/hull_ink.tres",
	"Glow": "res://shaders/materials/glow.tres",
	"Water": "res://shaders/materials/water.tres",
	"SunWater": "res://shaders/materials/sunwater.tres",
	"Molten": "res://shaders/materials/molten.tres",
	"Core": "res://shaders/materials/core.tres",
}

func _post_import(scene: Node) -> Object:
	_walk(scene)
	return scene

func _walk(node: Node) -> void:
	var inst := node as MeshInstance3D
	if inst and inst.mesh:
		for i in inst.mesh.get_surface_count():
			var mat := inst.mesh.surface_get_material(i)
			var key := mat.resource_name if mat else "Ink"
			if MATERIALS.has(key):
				inst.mesh.surface_set_material(i, load(MATERIALS[key]))
			if key in ["Glow", "Core", "Water", "SunWater", "Molten"]:
				inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for child in node.get_children():
		_walk(child)
