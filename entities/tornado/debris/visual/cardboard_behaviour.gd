extends Node3D

@onready var body: RigidBody3D = $RigidBody3D

@export var max_wind_distance: float = 1500.0 
@export var max_wind_force: float = 50.0 

func reset_near_van() -> void:
	body.linear_velocity = Vector3.ZERO
	body.angular_velocity = Vector3.ZERO
	
	var current_van_pos = GameManager.van_pos 
	
	body.angular_velocity = Vector3(
		randf_range(-15.0, 15.0),
		randf_range(-15.0, 15.0),
		randf_range(-15.0, 15.0)
	)
	
	var random_direction = Vector3(randf_range(-1.0, 1.0), 0.0, randf_range(-1.0, 1.0)).normalized()

	var safe_distance = randf_range(20.0, 35.0)

	var spawn_offset = random_direction * safe_distance

	body.global_position = Vector3(
		current_van_pos.x + spawn_offset.x, 
		current_van_pos.y + 3.0,
		current_van_pos.z + spawn_offset.z
	)
	
func _on_visible_on_screen_notifier_3d_screen_exited() -> void:
	reset_near_van()
	
func _physics_process(delta: float) -> void:
	var distance_to_van = body.global_position.distance_to(GameManager.van_pos)
	if distance_to_van > 40.0:
		reset_near_van()
	
	var tornado_pos = GameManager.tornado_pos
	
	var distance = body.global_position.distance_to(tornado_pos)
	
	if distance < max_wind_distance:
		var strength_percentage = 1.0 - (distance / max_wind_distance)
		var actual_force = pow(strength_percentage, 2) * max_wind_force
		
		var dir_to_tornado = body.global_position.direction_to(tornado_pos)
		var swirl_dir = Vector3.UP.cross(dir_to_tornado).normalized()
		var wind_direction = (dir_to_tornado * 0.4 + swirl_dir * 1.0 + Vector3.UP * 0.3).normalized()
		
		body.apply_central_force(wind_direction * actual_force)
		body.apply_torque(Vector3(randf_range(-5, 5), randf_range(-5, 5), randf_range(-5, 5)))
