extends ColorRect

@onready var radar_mat: ShaderMaterial = material
@onready var van_icon = $VanIcon

func _process(delta: float) -> void:
	var map_size: float = GameManager.map_max
	var aspect = size.x / size.y
	radar_mat.set_shader_parameter("aspect_ratio", aspect)
	
	var t_pos = GameManager.tornado_pos
	
	var uv_x = (t_pos.x / map_size) + 0.5
	var uv_y = (t_pos.z / map_size) + 0.5
	
	radar_mat.set_shader_parameter("tornado_uv", Vector2(uv_x, uv_y))
	
	var v_pos = GameManager.van_pos
	
	var percent_x = (v_pos.x / map_size) + 0.5
	var percent_y = (v_pos.y / map_size) + 0.5
	
	var target_x = percent_x * size.x
	var target_y = percent_y * size.y
	
	print(Vector2(target_x, target_y) - (van_icon.size / 2.0))
	
	van_icon.position = Vector2(target_x, target_y) - (van_icon.size / 2.0)

func _on_sweep_timer_timeout() -> void:
	var random_shift = randf_range(0.0, 100.0)
	radar_mat.set_shader_parameter("time_offset", random_shift)
  
