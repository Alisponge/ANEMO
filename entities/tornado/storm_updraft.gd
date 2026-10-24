extends Area3D

@export_group("Tornado Foces")
@export var upward_strength: float = 40.0
@export var inward_strength: float = 125.0
@export var orbit_strength: float = 50.0
@export var wind_power_multiplier: float = 500.0
@export var max_suction_radius: float = 200.0
@export var max_lift_height: float = 100.0

var trapped_bodies: Array[Node3D] = []
var timer: float = 0.0

func _on_area_entered(area: Area3D) -> void:
	if area.is_in_group("terrain_object") and not trapped_bodies.has(area):
		trapped_bodies.append(area)

func _on_area_exited(area: Area3D) -> void:
	if area.is_in_group("terrain_object") and trapped_bodies.has(area):
		if not area.is_uprooted:
			trapped_bodies.erase(area)

func _on_body_entered(body: Node3D) -> void:
	if body is VehicleBody3D:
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
		var body_pos = obj.global_position
		var vector_to_centre = tornado_pos - body_pos
		vector_to_centre.y = 0.0
		var distance = vector_to_centre.length()
		
		if distance < 0.1:
			continue
			
		if obj is Area3D and obj.is_in_group("terrain_object"):
			if not obj.is_uprooted and distance < 50.0:
				obj.detach_from_terrain() 
			
			continue 
			
		var wind_force = Vector3.ZERO
		if distance < max_suction_radius:
			var dir_to_centre = vector_to_centre.normalized()
			var orbit_dir = Vector3.UP.cross(dir_to_centre).normalized()
			
			var height_factor = clamp(body_pos.y / max_lift_height, 0.0, 1.0)
			var distance_factor = clamp(1.0 - (distance / max_suction_radius), 0.0, 1.0)
			
			var pull_factor = clamp(25.0 / distance, 0.1, 1.0)
			
			var current_upward = upward_strength * distance_factor
			var current_inward = inward_strength * pull_factor
			
			current_inward -= (inward_strength * 1.5 * height_factor)
			
			wind_force = (Vector3.UP * current_upward) + (dir_to_centre * current_inward) + (orbit_dir * orbit_strength)

		if obj is VehicleBody3D:
			var area_mult = 3
			
			var force = wind_force * wind_power_multiplier * area_mult
			obj.apply_central_force(force)

		elif obj is CharacterBody3D and not GameManager.is_inside_van:
			var mass = obj.mass if "mass" in obj else 80.0
			var acceleration = (wind_force * wind_power_multiplier) / mass
			acceleration += Vector3.DOWN * 9.81
			
			obj.velocity += acceleration * delta
			
			obj.velocity = obj.velocity.lerp(Vector3.ZERO, 3.0 * delta)
			
			if obj.velocity.length() > 150.0:
				obj.velocity = obj.velocity.normalized() * 150.0
				
			#obj.global_position += obj.velocity * delta VANNNNNNNNNNNNNNN STYUUAW*DGA&*Y^WGD*AWDAWO*&YDGHAWIO&U*Y^DGAI&TWGD(&ITYAWGD(&TYAWGD
			
			timer += delta
			if timer >= 3:
				GameManager.game_over.emit("Swept away")
