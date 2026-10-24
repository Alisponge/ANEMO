extends Node3D

var tornado_pos: Vector3
var orbit_distance: float
var current_angle: float = 0.0

func _ready() -> void:
	tornado_pos = GameManager.tornado_pos
	orbit_distance = randf_range(15, 100)

func _physics_process(delta: float) -> void:
	current_angle += 150 * delta
	
	var offset_x = cos(current_angle) * orbit_distance
	var offset_z = sin(current_angle) * orbit_distance

	global_position = tornado_pos + Vector3(offset_x, 0, offset_z)
