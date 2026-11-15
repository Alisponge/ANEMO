extends MeshInstance3D

@export var radar_viewport: SubViewport

func _ready() -> void:
	radar_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	
	#await get_tree().process_frame
	#await get_tree().process_frame
	
	var screen_mat = StandardMaterial3D.new()
	screen_mat.albedo_texture = radar_viewport.get_texture()
	
	screen_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	
	set_surface_override_material(0, screen_mat)
