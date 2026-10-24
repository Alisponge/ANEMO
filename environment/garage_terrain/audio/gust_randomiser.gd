extends AudioStreamPlayer3D

var timer: float = 0.0
var z_pos_offset: float = 0.0
var y_pos_offset: float = 0.0
var random_time: float = randf_range(0.5, 2)
var rest_pos = global_position

func _process(delta: float) -> void:
	timer += delta
	if timer >= random_time:
		z_pos_offset = randf_range(-4, 4)
		y_pos_offset = randf_range(-2, 2)
		position = rest_pos + Vector3(0, z_pos_offset, y_pos_offset)
		
		play()
		random_time = randf_range(4, 10)
		timer = 0.0
		await finished
		
		position = rest_pos
