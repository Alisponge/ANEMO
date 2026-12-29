extends Area3D

@export_group("Tornado Forces")
@export var upward_strength: float = 40.0
@export var inward_strength: float = 125.0
@export var orbit_strength: float = 50.0
@export var wind_power_multiplier: float = 500.0
@export var max_suction_radius: float = 200.0
@export var max_lift_height: float = 100.0

var trapped_bodies: Array[Node3D] = []
var player_timers: Dictionary = {}

# Terrain props snap the moment they touch the Updraft collider
func _on_area_entered(area: Area3D) -> void:
	if area.is_in_group("terrain_object") and not area.is_uprooted:
		area.call_deferred("detach_from_terrain")

func _on_body_entered(body: Node3D) -> void:
	if trapped_bodies.has(body):
		return

	if body is RigidBody3D:
		trapped_bodies.append(body)
		body.linear_damp = 0.5
		if not body is VehicleBody3D:
			body.angular_damp = 0.2
			body.angular_velocity = Vector3(
				randf_range(-4.0, 4.0),
				randf_range(-2.0, 2.0),
				randf_range(-4.0, 4.0)
		)
	elif body is CharacterBody3D:
		trapped_bodies.append(body)
		player_timers[body] = 0.0
		if not GameManager.is_inside_van:
			body.set_physics_process(false)

func _on_body_exited(body: Node3D) -> void:
	if not trapped_bodies.has(body):
		return

	trapped_bodies.erase(body)

	if body is RigidBody3D:
		body.linear_damp = 0.0
	elif body is CharacterBody3D:
		player_timers.erase(body)
		body.set_physics_process(true)

func _physics_process(delta: float) -> void:
	var tornado_pos := GameManager.tornado_pos

	for i in range(trapped_bodies.size() - 1, -1, -1):
		var obj := trapped_bodies[i]

		if not is_instance_valid(obj):
			trapped_bodies.remove_at(i)
			continue

		if obj is CharacterBody3D and GameManager.is_inside_van:
			if not obj.is_physics_processing():
				obj.set_physics_process(true)
			player_timers[obj] = 0.0
			continue

		var body_pos := obj.global_position
		var vector_to_centre := tornado_pos - body_pos
		vector_to_centre.y = 0.0
		var distance := vector_to_centre.length()

		if distance < 0.1:
			continue

		var wind_force := Vector3.ZERO
		if distance < max_suction_radius:
			var dir_to_centre := vector_to_centre / distance
			var orbit_dir := Vector3.UP.cross(dir_to_centre).normalized()

			var height_factor := clampf(body_pos.y / max_lift_height, 0.0, 1.0)
			var distance_factor := clampf(1.0 - (distance / max_suction_radius), 0.0, 1.0)
			var pull_factor := clampf(25.0 / distance, 0.1, 1.0)

			var current_upward := upward_strength * distance_factor * 1.5
			var current_inward := (inward_strength * pull_factor) - (inward_strength * 1.5 * height_factor)

			wind_force = (Vector3.UP * current_upward) + (dir_to_centre * current_inward) + (orbit_dir * orbit_strength)

		if obj is VehicleBody3D:
			if wind_force != Vector3.ZERO:
				obj.apply_force(wind_force * wind_power_multiplier * 3.0, Vector3(0, 1, 0))
				obj.apply_torque(_random_torque(wind_power_multiplier * 1.5))

		elif obj is RigidBody3D:
			if wind_force != Vector3.ZERO:
				obj.apply_force(wind_force * wind_power_multiplier * (0.0008 * obj.mass), Vector3(0, 1, 0))
				obj.apply_torque(_random_torque(wind_power_multiplier * obj.mass * 0.01))

		elif obj is CharacterBody3D:
			if obj.is_physics_processing():
				obj.set_physics_process(false)

			var mass: float = obj.mass if "mass" in obj else 80.0
			var acceleration := ((wind_force * wind_power_multiplier) / mass) + (Vector3.DOWN * 9.81)

			obj.velocity += acceleration * delta
			obj.velocity = obj.velocity.lerp(Vector3.ZERO, 3.0 * delta).limit_length(150.0)
			obj.move_and_slide()

			player_timers[obj] = player_timers.get(obj, 0.0) + delta
			if player_timers[obj] >= 3.0:
				GameManager.game_over.emit("Swept away")

func _random_torque(strength: float) -> Vector3:
	return Vector3(
		randf_range(-1.0, 1.0),
		randf_range(-1.0, 1.0),
		randf_range(-1.0, 1.0)
	) * strength
