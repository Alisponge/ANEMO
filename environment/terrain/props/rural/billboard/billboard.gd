extends Node3D

@export_category("Model Parts")
@export var face: MeshInstance3D

@export_category("Textures")
@export var textures: Array[Texture2D] = []

var face_mat: StandardMaterial3D

func _ready() -> void:
	if textures.is_empty():
		return
	set_texture(textures.pick_random())

func set_texture(tex: Texture2D) -> void:
	var base_mat: Material = face.get_active_material(0)
	var mat: StandardMaterial3D
	
	if base_mat is StandardMaterial3D:
		mat = base_mat.duplicate() as StandardMaterial3D
	else:
		mat = StandardMaterial3D.new()
	
	mat.albedo_texture = tex
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	face.set_surface_override_material(0, mat)
