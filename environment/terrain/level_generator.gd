@tool 
extends MeshInstance3D 

@export var map_size: int = 64
@export var spacing: float = 1.0 
@export var height_scale: float = 12.0 
@export var noise: FastNoiseLite = FastNoiseLite.new() 

@export var road_width: float = 8.0
@export var verge_width: float = 6.0

@export var transmission_tower_scene: PackedScene
@export var transmission_tower_distance: int = 15

@export var tree_scene: PackedScene
@export var number_of_trees: int = 20

@export var corn_scene: PackedScene
@export var corn_spacing: float = 2.0 

@export var terrain_material: Material

@export var elevator: PackedScene
@export var play_zone: Node3D

@export var generate_new_map: bool = false:
	set(value):
		generate_new_map = false
		if is_inside_tree():
			generate_terrain()

var extraction_zones: Array[Rect2]
var extraction_elevator_rest_height: int

var farm_zones: Array[Rect2]
var road_zones: Array[Rect2]
var dirt_path_zones: Array[Rect2]

func _ready() -> void:
	if not Engine.is_editor_hint():
		generate_terrain()

func set_editor_owner(node: Node) -> void:
	if Engine.is_editor_hint() and is_inside_tree():
		var root = get_tree().edited_scene_root
		if root:
			node.owner = root

func get_height(vx: float, vz: float) -> float:
	if noise == null:
		return 0.0
		
	var original_vy: float = float(noise.get_noise_2d(vx, vz)) * float(height_scale)
	var vy: float = original_vy
	
	# Road zone
	if road_zones.size() >= 2:
		var ns_center_x: float = road_zones[0].get_center().x
		var ew_center_z: float = road_zones[1].get_center().y
		
		var dist_to_ns_road: float = abs(vx - ns_center_x)
		var dist_to_ew_road: float = abs(vz - ew_center_z)
		
		var dist_to_closest_road: float = min(dist_to_ns_road, dist_to_ew_road)
		var half_road: float = road_width / 2.0
		
		if dist_to_closest_road <= half_road:
			vy = 0.0
		elif dist_to_closest_road <= (half_road + verge_width):
			var verge_dist: float = dist_to_closest_road - half_road
			var blend_factor: float = verge_dist / verge_width
			
			blend_factor = blend_factor * blend_factor * (3.0 - 2.0 * blend_factor)
			vy = lerp(0.0, original_vy, blend_factor)
	
	# Other zones
	if zone_check(vx, vz, farm_zones) == true:
		vy *= 0.4
	if zone_check(vx, vz, dirt_path_zones) == true:
		vy *= 0.2
	if zone_check(vx, vz, extraction_zones) == true:
		extraction_elevator_rest_height = original_vy
		vy = -20
		
	return vy

func zone_check(x: float, z: float, zones: Array[Rect2]) -> bool:
	var point = Vector2(x, z)
	for zone in zones:
		if zone.has_point(point):
			return true
	return false

func generate_terrain() -> void:
	
	if not Engine.is_editor_hint():
		GameManager.map_max = float(map_size) * float(spacing)
	
	for child in get_children():
		child.queue_free()
		
	# Zone generation
	
	road_zones.clear()
	road_zones = road_generation(8)
	
	farm_zones.clear()
	farm_zones = farmland_generation()
	
	dirt_path_zones.clear()
	dirt_path_zones = generate_dirt_paths()
	
	extraction_zones.clear()
	extraction_zones = extraction_generation()

	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES) 
	st.set_custom_format(0, SurfaceTool.CUSTOM_RGBA_FLOAT)
	
	if terrain_material:
		st.set_material(terrain_material)
	
	if noise == null:
		noise = FastNoiseLite.new()
		
	noise.seed = randi()
	var height_data = PackedFloat32Array()
	
	var center_pos: float = float(map_size) * float(spacing) / 2.0 
	
	for z in range(map_size + 1):
		for x in range(map_size + 1):
			var vx: float = float(x) * float(spacing)
			var vz: float = float(z) * float(spacing)
			
			var vy: float = get_height(vx, vz)

			var u: float = float(x)
			var v: float = float(z)
			st.set_uv(Vector2(u, v))
			
			var color_noise: float = noise.get_noise_2d((vx + 500.0) * 10, (vz - 500.0) * 10)
			var noise_normalized: float = (color_noise + 1.0) / 2.0
			var brightness: float = lerp(0.3, 1.0, noise_normalized)
			
			var texture_id: float = 0.0
			
			if zone_check(vx, vz, farm_zones) == true:
				texture_id = 1.0
			elif zone_check(vx, vz, dirt_path_zones) == true:
				texture_id = 2.0
			
			st.set_custom(0, Color(texture_id, 0.0, 0.0, 0.0))
			st.set_color(Color(brightness, brightness, brightness, 1.0))
			
			st.add_vertex(Vector3(vx, vy, vz))
			height_data.append(vy)
	
	for z in range(map_size):
		for x in range(map_size):
			var tl: int = z * (map_size + 1) + x
			var tr: int = tl + 1
			var bl: int = (z + 1) * (map_size + 1) + x
			var br: int = bl + 1
			
			st.add_index(tl)
			st.add_index(tr)
			st.add_index(bl)
			
			st.add_index(tr)
			st.add_index(br)
			st.add_index(bl)
	
	st.generate_normals()
	st.generate_tangents()
	
	mesh = st.commit()
	
	generate_collision(height_data)
	generate_road_meshes(8, road_zones)
	random_walk(transmission_tower_scene, transmission_tower_distance, "TransmissionTowers")
	random_placement(tree_scene, number_of_trees, "Trees")
	generate_farm_objects(farm_zones, corn_spacing)
	elevator_generation(extraction_zones)
	
	setup_player_van()

func generate_collision(height_data: PackedFloat32Array) -> void:
	var static_body = StaticBody3D.new()
	add_child(static_body)
	set_editor_owner(static_body)
	
	var shape = HeightMapShape3D.new()
	shape.map_width = map_size + 1
	shape.map_depth = map_size + 1
	shape.map_data = height_data
	
	var collision_shape = CollisionShape3D.new()
	collision_shape.shape = shape
	static_body.add_child(collision_shape)
	set_editor_owner(collision_shape)
	
	collision_shape.scale = Vector3(float(spacing), 1.0, float(spacing))
	var offset: float = (float(map_size) * float(spacing)) / 2.0
	collision_shape.position = Vector3(offset, 0.0, offset)
	
	var particle_collider = GPUParticlesCollisionHeightField3D.new()
	add_child(particle_collider)
	set_editor_owner(particle_collider)
	
	var map_physical_size: float = float(map_size) * float(spacing)
	particle_collider.size = Vector3(map_physical_size, height_scale * 2.0, map_physical_size)
	particle_collider.position = Vector3(offset, height_scale, offset)

# GENERATION ALGORITHMS

func random_walk(object: PackedScene, distance: int, parent_name: String) -> void:
	var parent = Node3D.new()
	parent.name = parent_name
	add_child(parent)
	set_editor_owner(parent)
	
	var map_max: float = float(map_size) * float(spacing)
	var starting_x: float = 0.0
	var starting_z: float = randf_range(0.0, map_max)
	var starting_y: float = get_height(starting_x, starting_z)
	var current_pos: Vector3 = Vector3(starting_x, starting_y, starting_z)
	var current_rotation: float = 0.0
	
	for i in range(50):
		if object:
			if not (current_pos.x < 0.0 or current_pos.x > map_max or current_pos.z < 0.0 or current_pos.z > map_max):
				var instance = object.instantiate()
				parent.add_child(instance)
				instance.position = current_pos + Vector3(0, 21.0, 0)
				instance.rotation.y = current_rotation + deg_to_rad(90.0)
				set_editor_owner(instance)
			
		var random_angle = deg_to_rad(randf_range(-20.0, 20.0))
		current_rotation += random_angle
		
		var direction = Vector3(1, 0, 0).rotated(Vector3.UP, current_rotation)
		current_pos += direction * distance
		current_pos.y = get_height(current_pos.x, current_pos.z)

func random_placement(object: PackedScene, number: int, parent_name: String) -> void:
	var parent = Node3D.new()
	parent.name = parent_name
	add_child(parent)
	set_editor_owner(parent)
	
	var map_max: float = float(map_size) * float(spacing)
	
	for i in range(number):
		if object:
			var random_pos = Vector3(randf_range(0.0, map_max), 0.0, randf_range(0.0, map_max))
			random_pos.y = get_height(random_pos.x, random_pos.z)
			
			if zone_check(random_pos.x, random_pos.y, road_zones) == true:
				continue
			
			var instance = object.instantiate()
			parent.add_child(instance)
			instance.position = random_pos
			set_editor_owner(instance)

# Zone Generation

# Road
func road_generation(width: int) -> Array:
	var max_size = float(map_size * float(spacing))
	
	var random_x: float = float(randf_range(max_size * 0.25, max_size * 0.75))
	var ns_top_left: Vector2 = Vector2(random_x - (width / 2.0), 0)
	var ns_road_rect: Rect2 = Rect2(ns_top_left, Vector2(width, max_size))
	road_zones.append(ns_road_rect)
	
	var random_y: float = float(randf_range(max_size * 0.25, max_size * 0.75))
	var ew_top_left: Vector2 = Vector2(0, random_y - (width / 2.0))
	var ew_road_rect: Rect2 = Rect2(ew_top_left, Vector2(max_size, width))
	road_zones.append(ew_road_rect)
	
	return road_zones

func generate_road_meshes(r_width: float, road_zones: Array[Rect2]) -> void:
	var road_parent = Node3D.new()
	road_parent.name = "ProceduralRoads"
	add_child(road_parent)
	set_editor_owner(road_parent)
	
	var map_physical_size: float = float(map_size) * float(spacing)
	var map_center: float = map_physical_size / 2.0
	
	var road_mat = StandardMaterial3D.new()
	road_mat.albedo_color = Color(0.34, 0.34, 0.34, 1.0) 
	
	var ns_rect = road_zones[0]
	var ns_mesh = MeshInstance3D.new()
	ns_mesh.mesh = BoxMesh.new()
	ns_mesh.mesh.size = Vector3(r_width, 0.1, map_physical_size)
	ns_mesh.position = Vector3(ns_rect.get_center().x, 0.05, map_center)
	ns_mesh.set_surface_override_material(0, road_mat)
	road_parent.add_child(ns_mesh)
	set_editor_owner(ns_mesh)
	
	var ew_rect = road_zones[1]
	var ew_mesh = MeshInstance3D.new()
	ew_mesh.mesh = BoxMesh.new()
	ew_mesh.mesh.size = Vector3(map_physical_size, 0.1, r_width)
	ew_mesh.position = Vector3(map_center, 0.05, ew_rect.get_center().y)
	ew_mesh.set_surface_override_material(0, road_mat)
	road_parent.add_child(ew_mesh)
	set_editor_owner(ew_mesh)

# Farm
func farmland_generation() -> Array[Rect2]:
	var valid_farms: int = 0
	var attempts: int = 0
	var max_size = float(map_size * float(spacing))
	
	while valid_farms < 5 and attempts < 500:
		attempts += 1
		
		var random_corner_1: Vector2 = Vector2(randf_range(0, max_size), randf_range(0, max_size))
		var random_corner_2: Vector2 = Vector2(randf_range(0, max_size), randf_range(0, max_size))
		
		var top_left_corner: Vector2 = Vector2(min(random_corner_1.x, random_corner_2.x), min(random_corner_1.y, random_corner_2.y))
		var size: Vector2 = Vector2(abs(random_corner_1.x - random_corner_2.x), abs(random_corner_1.y - random_corner_2.y))
		
		var farm_rect: Rect2 = Rect2(top_left_corner, size)
		
		if farm_rect.size.x < 125.0 or farm_rect.size.y < 125.0:
			continue
		
		var does_intersect: bool = false
		for road in road_zones:
			if farm_rect.intersects(road):
				does_intersect = true
				continue
		for existing_farm in farm_zones:
				if farm_rect.intersects(existing_farm):
					does_intersect = true
					break
					
		if does_intersect:
			continue
		
		farm_zones.append(farm_rect)
		valid_farms += 1
		
	return farm_zones

func generate_dirt_paths() -> Array[Rect2]:
	dirt_path_zones.clear()
	
	for farm in farm_zones:
		var farm_center = farm.get_center()
		var path_rect: Rect2

		var ns_road = road_zones[0]
		var ew_road = road_zones[1]

		var dist_to_ns = abs(farm_center.x - ns_road.get_center().x)
		var dist_to_ew = abs(farm_center.y - ew_road.get_center().y)
		
		if dist_to_ns < dist_to_ew:
			var road_x = ns_road.get_center().x
			if farm_center.x < road_x:
				var path_width = ns_road.position.x - farm.end.x
				path_rect = Rect2(Vector2(farm.end.x, farm_center.y - 4), Vector2(path_width, 8))
			else:
				var path_width = farm.position.x - ns_road.end.x
				path_rect = Rect2(Vector2(ns_road.end.x, farm_center.y - 4), Vector2(path_width, 8))
		else:
			var road_y = ew_road.get_center().y
			if farm_center.y < road_y:
				var path_height = ew_road.position.y - farm.end.y
				path_rect = Rect2(Vector2(farm_center.x - 4, farm.end.y), Vector2(8, path_height))
			else:
				var path_height = farm.position.y - ew_road.end.y
				path_rect = Rect2(Vector2(farm_center.x - 4, ew_road.end.y), Vector2(8, path_height))
				
		dirt_path_zones.append(path_rect)
			
	return dirt_path_zones
	
func generate_farm_objects(farm_zones: Array[Rect2], step_size: float):
	if step_size <= 0.0:
		return
		
	if corn_scene == null:
		return
		
	var temp_crop = corn_scene.instantiate()
	if not temp_crop is MeshInstance3D:
		temp_crop.free()
		return
		
	var extracted_mesh: Mesh = temp_crop.mesh 
	
	temp_crop.free() 
	
	var multi_mesh_instance = MultiMeshInstance3D.new()
	multi_mesh_instance.name = "CropMultiMesh"
	multi_mesh_instance.add_to_group("crops")
	add_child(multi_mesh_instance)
	set_editor_owner(multi_mesh_instance)
	
	var multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = extracted_mesh
	multi_mesh_instance.multimesh = multimesh
	
	var transforms: Array[Transform3D] = []
	
	for farm in farm_zones:
		var steps_x: int = int(farm.size.x / step_size)
		var steps_y: int = int(farm.size.y / step_size)
		
		for x_index in range(steps_x + 1):
			for y_index in range(steps_y + 1):
				var point_x = farm.position.x + (x_index * step_size) + randf_range(-0.3, 0.3)
				var point_y = farm.position.y + (y_index * step_size) + randf_range(-0.3, 0.3)
				
				if zone_check(point_x, point_y, road_zones) == true:
					continue
				
				var pos = Vector3(point_x, get_height(point_x, point_y) + 1.0, point_y)
				var stalk_basis = Basis()
				stalk_basis = stalk_basis.rotated(Vector3.RIGHT, deg_to_rad(90))
				stalk_basis = stalk_basis.rotated(Vector3.UP, randf_range(0.0, TAU))
				
				transforms.append(Transform3D(stalk_basis, pos))
				
	multimesh.instance_count = transforms.size()
	for i in range(transforms.size()):
		multimesh.set_instance_transform(i, transforms[i])

# Extraction

func extraction_generation() -> Array[Rect2]:
	var valid_extraction = false
	var attempts: int = 0
	var max_size = float(map_size * float(spacing))
	
	while attempts < 500 and valid_extraction == false:
		attempts += 1
		
		var random_corner: Vector2 = Vector2(randf_range(0, max_size), randf_range(0, max_size))

		var size: Vector2 = Vector2(10, 12)
		
		var extraction_rect: Rect2 = Rect2(random_corner, size)
		
		var margin = max_size * 0.25
		var centre_exclusion_zone = Rect2(margin, margin, max_size - (margin * 2), max_size - (margin * 2))
		
		var does_intersect: bool = false
		if extraction_rect.intersects(centre_exclusion_zone):
			does_intersect = true

		for road in road_zones:
			if extraction_rect.intersects(road):
				does_intersect = true
				break
		for farm in farm_zones:
			if extraction_rect.intersects(farm):
				does_intersect = true
				break
		
		if does_intersect:
			continue
		
		extraction_zones.append(extraction_rect)
		valid_extraction = true
		
	return extraction_zones

func elevator_generation(extraction_zones: Array[Rect2]):
	var parent = Node3D.new()
	parent.name = "Elevator"
	add_child(parent)
	set_editor_owner(parent)
	
	if elevator == null:
		return 
	
	for zone in extraction_zones:
		var centre = zone.get_center()
		var instance = elevator.instantiate()
		
		instance.position = Vector3(centre.x, extraction_elevator_rest_height, centre.y)
		
		parent.add_child(instance)

		set_editor_owner(instance)
		
# Player and Van

func setup_player_van() -> void:
	if Engine.is_editor_hint():
		return
		
	await get_tree().physics_frame
	
	play_zone.global_position = GameManager.van_spawn_pos
