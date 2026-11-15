extends MeshInstance3D

@export var screen_viewport: SubViewport


func _ready() -> void:
	await get_tree().process_frame
	
	var mat = get_active_material(0) as StandardMaterial3D
	
	if mat and screen_viewport:
		mat.albedo_texture = screen_viewport.get_texture()
		mat.emission_texture = screen_viewport.get_texture()
