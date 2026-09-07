extends Area3D

var upward_strength: float = 40.0
var inward_strength: float = 125.0
var orbit_strength: float = 50.0

var trapped_bodies: Array[Node3D] = []
var timer: float = 0.0

func _on_body_entered(body: Node3D) -> void:
	if body is RigidBody3D:
		if body is VehicleBody3D or body.is_in_group("terrain_object"):
			if body.is_in_group("terrain_object") and body.has_method("detach_from_terrain"):
				body.detach_from_terrain()
			if not trapped_bodies.has(body):
				trapped_bodies.append(body)
				body.linear_damp = 3.0
	elif body is CharacterBody3D:
		if not trapped_bodies.has(body):
			trapped_bodies.append(body)
			body.set_physics_process(false)
			

func _on_body_exited(body: Node3D) -> void:
	if body is RigidBody3D and trapped_bodies.has(body):
		trapped_bodies.erase(body)
		body.linear_damp = 0.0

func _physics_process(delta: float) -> void:
	var tornado_pos = GameManager.tornado_pos
	
	for obj in trapped_bodies:
		if not is_instance_valid(obj):
			continue
			
		var body_pos = obj.global_position
		var vector_to_centre = tornado_pos - body_pos
		vector_to_centre.y = 0.0
		
		if vector_to_centre.length() < 0.1:
			return
		
		var dir_to_centre = vector_to_centre.normalized()
		var orbit_dir = Vector3.UP.cross(dir_to_centre).normalized()
		var pull_factor = clamp(25.0 / vector_to_centre.length(), 0.1, 1.0)
		
		var current_inward_strength = inward_strength * pull_factor
		
		if obj is RigidBody3D:
			var mass = obj.mass
			
			var final_force = (Vector3.UP * upward_strength * mass) + (dir_to_centre * current_inward_strength * mass) + (orbit_dir * orbit_strength * mass)
			obj.apply_central_force(final_force)
			
			var random_axis = Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1))
			var twist_strength: float = 30.0
			
			obj.apply_torque(random_axis * twist_strength * mass)
		
		elif obj is CharacterBody3D and GameManager.is_inside_van == false:
			timer += delta
			var mult = 0.8
			var final_wind_vel = (Vector3.UP * upward_strength * mult) + (dir_to_centre * current_inward_strength * mult) + (orbit_dir * orbit_strength * mult)
			obj.global_position += final_wind_vel * delta
			if timer >= 3:
				GameManager.game_over.emit("Swept away")
				
