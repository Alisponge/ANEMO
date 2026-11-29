extends ColorRect

@onready var radar_mat: ShaderMaterial = material
@onready var van_icon: Control = $VanIcon

func _process(_delta: float) -> void:
	var map_size: float = GameManager.map_max
	if map_size <= 0.0:
		return
		
	var aspect: float = size.x / size.y
	radar_mat.set_shader_parameter("aspect_ratio", aspect)
	
	# Tornado UV (0.0 to 1.0)
	var t_pos: Vector3 = GameManager.tornado_pos
	var uv_x: float = (t_pos.x / map_size) + 0.5
	var uv_y: float = (t_pos.z / map_size) + 0.5
	radar_mat.set_shader_parameter("tornado_uv", Vector2(uv_x, uv_y))
	
	# Van Icon Position (using X and Z)
	var v_pos: Vector3 = GameManager.van_pos
	var percent_x: float = (v_pos.x / map_size) + 0.5
	var percent_y: float = (v_pos.z / map_size) + 0.5
	
	var target_x: float = percent_x * size.x
	var target_y: float = percent_y * size.y
	
	van_icon.position = Vector2(target_x, target_y) - (van_icon.size / 2.0)

func _on_sweep_timer_timeout() -> void:
	var random_shift: float = randf_range(0.0, 100.0)
	radar_mat.set_shader_parameter("time_offset", random_shift)
