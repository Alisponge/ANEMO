extends Node3D

@export_group("Debris Config")
@export var h_debris: Array[DebrisType] = []
@export var h_debris_amount: int = 15
@export var l_debris: Array[DebrisType] = []
@export var l_debris_amount: int = 1000

@export_group("Tornado Foces")
@export var upward_strength: float = 40.0
@export var inward_strength: float = 125.0
@export var orbit_strength: float = 50.0
@export var wind_power_multiplier: float = 500.0
@export var max_suction_radius: float = 200.0
@export var max_lift_height: float = 100.0

var active_debris: Array[Area3D] = []

func set_editor_owner(node: Node) -> void:
	if Engine.is_editor_hint() and is_inside_tree():
		var root = get_tree().edited_scene_root
		if root:
			node.owner = root

func _ready() -> void:
	var parent = Node3D.new()
	parent.name = "PhysicalDebris"
	add_child(parent)
	set_editor_owner(parent)
	
	if GameManager.current_mission_information["biome"] == "Great Plains":
		for x in range(h_debris_amount):
			var size = GameManager.map_max/2
			var random_pos: Vector2 = Vector2(randf_range(-size, size), randf_range(-size, size))
			var chosen_debris: DebrisType
			
			for debris_type in h_debris:
				if debris_type.chance >= randi_range(0, 100):
					chosen_debris = debris_type
					break
			
			if chosen_debris == null:
				chosen_debris = h_debris[0]
			
			var instance = chosen_debris.scene.instantiate()
			instance.position = Vector3(random_pos.x, 10, random_pos.y)
			instance.mass = chosen_debris.mass
			instance.area_mult = chosen_debris.area_mult
			
			parent.add_child(instance)
			set_editor_owner(instance)
			active_debris.append(instance)
			
		for x in range(l_debris_amount):
			var size = GameManager.map_max/2
			var random_pos: Vector2 = Vector2(randf_range(-size, size), randf_range(-size, size))
			var chosen_debris: DebrisType
			
			for debris_type in l_debris:
				if debris_type.chance >= randi_range(0, 100):
					chosen_debris = debris_type
					break
			
			if chosen_debris == null:
				chosen_debris = l_debris[0]
			
			var instance = chosen_debris.scene.instantiate()
			instance.position = Vector3(random_pos.x, 10, random_pos.y)
			instance.mass = chosen_debris.mass
			instance.area_mult = chosen_debris.area_mult
			
			parent.add_child(instance)
			set_editor_owner(instance)
			active_debris.append(instance)
		
func _physics_process(delta: float) -> void:
	if GameManager.tornado_pos == Vector3(0, 0, 0):
		return
	
	var tornado_pos = GameManager.tornado_pos
	
	for i in range(active_debris.size() -1, -1, -1):
		var obj = active_debris[i]
		
		if not is_instance_valid(obj):
			active_debris.remove_at(i)
			continue
		
		var body_pos = obj.global_position
		var vector_to_centre = tornado_pos - body_pos
		vector_to_centre.y = 0.0
		
		var distance = vector_to_centre.length()
		var acceleration = Vector3.ZERO
		
		if distance < 0.1:
			continue
		
		if distance < max_suction_radius:
			var dir_to_centre = vector_to_centre.normalized()
			var orbit_dir = Vector3.UP.cross(dir_to_centre).normalized()
			
			var height_factor = clamp(body_pos.y / max_lift_height, 0.0, 1.0)
			var distance_factor = clamp(1.0 - (distance / max_suction_radius), 0.0, 1.0)
			
			var pull_factor = clamp(25.0 / distance, 0.1, 1.0)
			
			var current_upward = upward_strength * distance_factor
			var current_inward = inward_strength * pull_factor
			
			current_inward -= (inward_strength * 1.5 * height_factor)
			
			var wind_force = (Vector3.UP * current_upward) + (dir_to_centre * current_inward) + (orbit_dir * orbit_strength)
			acceleration = (wind_force * wind_power_multiplier * obj.area_mult) / obj.mass

		acceleration += Vector3.DOWN * 9.81
		
		obj.velocity += acceleration * delta
		
		obj.velocity = obj.velocity.lerp(Vector3.ZERO, 0.2 * delta)
		obj.global_position += obj.velocity * delta
		
		var space_state = get_world_3d().direct_space_state
		
		var ray_start = obj.global_position + Vector3(0.0, 1.0, 0.0)
		var ray_end = obj.global_position + Vector3(0.0, -1.0, 0.0)
		
		var query = PhysicsRayQueryParameters3D.create(ray_start, ray_end, 2)
		var ground_hit = space_state.intersect_ray(query)
		
		if ground_hit and obj.global_position.y <= ground_hit.position.y:
			obj.global_position.y = ground_hit.position.y
			obj.velocity.y = max(obj.velocity.y, 0.0)
			
			obj.velocity.x = lerp(obj.velocity.x, 0.0, 5.0 * delta)
			obj.velocity.z = lerp(obj.velocity.z, 0.0, 5.0 * delta)
			
		elif obj.global_position.y < -10.0:
			obj.queue_free()
			active_debris.remove_at(i)
			continue
		
		var speed = obj.velocity.length()
		if speed > 2.0 and obj.global_position.y > 0.1:
			obj.rotate_x(speed * delta * 0.05)
			obj.rotate_y(speed * delta * 0.05)
