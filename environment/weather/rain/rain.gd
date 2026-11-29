extends MeshInstance3D

@export var spin_speed: float = 0.2
var variation_timer: float = 0.0
var random_time: float = 1.0

func _process(delta: float) -> void:
	variation_timer += delta
	
	if variation_timer >= random_time:
		var random_speed: float = randf_range(1.5, 3)
		transition_speed(random_speed)
		random_time = randf_range(5, 10)
		variation_timer = 0.0
		
	rotation.y += spin_speed * delta

func transition_speed(new_spin_speed: float) -> void:
	var tween = create_tween()
	tween.tween_property(self, "spin_speed", new_spin_speed, 3)
