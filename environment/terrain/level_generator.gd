@tool 
extends MeshInstance3D 
class_name TerrainGenerator

@export_category("Map Sizing")
@export var map_size: int = 750
@export var spacing: float = 2.0
@export var height_scale: float = 20.0
@export var noise: FastNoiseLite = FastNoiseLite.new() 

@export_category("Great Plains Properties")
@export var road_width: float = 8.0
@export var verge_width: float = 6.0
@export_group("Transmission Towers")
@export var transmission_tower_scene: PackedScene
@export var transmission_tower_distance: int = 15
@export_group("Trees")
@export var tree_scene: PackedScene
@export var number_of_trees: int = 20
@export_group("Corn")
@export var corn_scene: PackedScene
@export var corn_spacing: float = 2.0 
@export_group("Light Poles")
@export var light_pole_scene: PackedScene
@export var light_pole_spacing: float = 45.0
@export var light_pole_offset: float = 1.2 # Distance past the edge of the road
@export var light_pole_rotation_offset: float = 0.0
@export var alternate_pole_sides: bool = true # Poles appear at only one side of the road or both sides
@export_group("Billboards")
@export var billboard_scene: PackedScene

@export_category("Coastline Properties")
@export var sea_mesh_scene: PackedScene

@export_category("General Properties")
@export var terrain_material: Material
@export var environment: WorldEnvironment
@export var elevator: PackedScene
@export var play_zone: Node3D
@export var death_camera: PackedScene

@export_enum("Great Plains", "Coastline") var preview_biome: String = "Great Plains"
@export var generate_new_map: bool = false:
	set(value):
		generate_new_map = false
		if is_inside_tree():
			generate_terrain(preview_biome)

enum Surface {
	GRASS = 0,
	FARM_MUD = 1,
	DIRT = 2,
	ASPHALT = 3,
	COASTLINE = 4,
	VERGE = 5,
	SHALLOW_WATER = 6,
	METAL = 7,
}

const SEA_LEVEL_Y: float = -3.0

var extraction_zones: Array[Rect2]
var extraction_elevator_rest_height: float

# Great Plains Zones
var farm_zones: Array[Rect2]
var road_zones: Array[Rect2]
var dirt_path_zones: Array[Rect2]
# Coastline Zones
var sea_zones: Array[Rect2]

var biome
var ns_center_x: float
var ew_center_z: float
var half_road: float
var road_and_verge: float
var half_physical_size: float

# Radar map generator

func create_map_image(res: int = 512) -> ImageTexture:
	var image: Image = Image.create_empty(res, res, false, Image.FORMAT_RGB8)
	var physical_size: float = float(map_size) * float(spacing)
	var pixel_scale: float = physical_size / float(res)
	
	var surface_colors := {
		Surface.GRASS: Color("1c261d"),
		Surface.FARM_MUD: Color("2d2a1e"),
		Surface.DIRT: Color("5c4e3c"),
		Surface.ASPHALT: Color("4e4e47ff"),
		Surface.VERGE: Color("253326"),
		Surface.COASTLINE: Color("4a483a"),
	}
	
	for y in range(res):
		var vz: float = float(y) * pixel_scale
		for x in range(res):
			var vx: float = float(x) * pixel_scale
			var surface: Surface = get_surface_local(vx, vz, 0.0)
			image.set_pixel(x, y, surface_colors.get(surface, Color.BLACK))
	
	print("TYPE " + str(ImageTexture.create_from_image(image).get_class()))
	return ImageTexture.create_from_image(image)


# Death

func end_chase(reason: String) -> void:
	var instance = death_camera.instantiate()
	get_tree().current_scene.add_child(instance)
	instance.make_current()

func _ready() -> void:
	
	add_to_group("terrain")
	GameManager.game_over.connect(end_chase)
	
	if not Engine.is_editor_hint():
		biome = GameManager.current_mission_information["biome"]
		match biome:
			"Great Plains":
				environment.environment.volumetric_fog_density = 0.008
				map_size = 750
				spacing = 2.0
				height_scale = 20.0
			"Coastline":
				environment.environment.volumetric_fog_density = 0.004
				map_size = 500
				spacing = 2.0
				height_scale = 5.0
				
		generate_terrain(biome)

func set_editor_owner(node: Node) -> void:
	if Engine.is_editor_hint() and is_inside_tree():
		var root = get_tree().edited_scene_root
		if root:
			node.owner = root

func get_height(vx: float, vz: float, precalc_ns_x: float = NAN, precalc_ew_z: float = NAN) -> float:
	if noise == null:
		return 0.0
	
	if zone_check(vx, vz, extraction_zones):
		return -100.0
		
	var original_vy: float = float(noise.get_noise_2d(vx, vz)) * float(height_scale)
	var vy: float = original_vy
	
	# Road zone
	var ns_road_x: float
	var ew_road_z: float
	var dist_to_ns: float
	var dist_to_ew: float
	var dist_to_closest_road: float = 99999.0
	
	if road_zones.size() >= 2:
		ns_road_x = precalc_ns_x if not is_nan(precalc_ns_x) else (ns_center_x + sin(vz * 0.02) * 15.0)
		ew_road_z = precalc_ew_z if not is_nan(precalc_ew_z) else (ew_center_z + sin(vx * 0.02) * 15.0)
		dist_to_ns = abs(vx - ns_road_x)
		dist_to_ew = abs(vz - ew_road_z)
		dist_to_closest_road = minf(dist_to_ns, dist_to_ew)
	
	if dist_to_closest_road <= road_and_verge:
		var road_center_height: float = 0.0
		
		if dist_to_ns < dist_to_ew:
			road_center_height = float(noise.get_noise_2d(ns_road_x, vz)) * float(height_scale)
		else:
			road_center_height = float(noise.get_noise_2d(vx, ew_road_z)) * float(height_scale)
			
		if dist_to_closest_road <= half_road:
			vy = road_center_height
		else:
			var verge_dist: float = dist_to_closest_road - half_road
			var t: float = verge_dist / verge_width
			
			var smooth_t: float = t * t * (3.0 - 2.0 * t)
			var base_vy: float = lerp(road_center_height, original_vy, smooth_t)
			
			var ditch_depth: float = 0.8 # Depth
			var ditch_profile: float = sin(t * PI) * ditch_depth
			
			vy = base_vy - ditch_profile
	elif zone_check(vx, vz, dirt_path_zones):
		vy = original_vy - 0.5
	elif zone_check(vx, vz, sea_zones):
		vy = original_vy - ((vz - half_physical_size) * 0.08)
		
	return vy

func zone_check(x: float, z: float, zones: Array[Rect2]) -> bool:
	for zone in zones:
		if x >= zone.position.x and x <= zone.end.x and z >= zone.position.y and z <= zone.end.y:
			return true
	return false

func get_curved_road_distance(vx: float, vz: float) -> float:
	if road_zones.size() < 2:
		return 99999.0
	
	var ns_curve = sin(vz * 0.02) * 15.0
	var ew_curve = sin(vx * 0.02) * 15.0 
	
	var dist_to_ns_road: float = abs(vx - (ns_center_x + ns_curve))
	var dist_to_ew_road: float = abs(vz - (ew_center_z + ew_curve))
	
	return min(dist_to_ns_road, dist_to_ew_road)

func get_surface_at_world(world_pos: Vector3) -> Surface:
	var local_pos: Vector3 = to_local(world_pos)
	return get_surface_local(local_pos.x, local_pos.z, world_pos.y)

func get_surface_local(vx: float, vz: float, wy: float, dist_to_road: float = NAN) -> Surface:
	match biome:
		"Great Plains":
			var road_dist: float = dist_to_road if not is_nan(dist_to_road) else get_curved_road_distance(vx, vz)
			if road_dist <= half_road:
				return Surface.ASPHALT
			if zone_check(vx, vz, dirt_path_zones):
				return Surface.DIRT
			if zone_check(vx, vz, farm_zones):
				return Surface.FARM_MUD
			if road_dist <= road_and_verge:
				return Surface.VERGE
			return Surface.GRASS
		"Coastline":
			if zone_check(vx, vz, sea_zones) and wy <= SEA_LEVEL_Y:
				return Surface.SHALLOW_WATER
			return Surface.COASTLINE
		_:
			return Surface.GRASS

func surface_to_texture_id(surface: Surface) -> float:
	match surface:
		Surface.VERGE:
			return float(Surface.GRASS) # verge text ure here
		Surface.SHALLOW_WATER:
			return float(Surface.COASTLINE) # Keeps the seabed textured as coastline ground
		_:
			return float(surface)

func generate_terrain(target_biome: String) -> void:
	
	biome = target_biome
	
	if not Engine.is_editor_hint():
		GameManager.map_max = float(map_size) * float(spacing)
	
	for child in get_children():
		child.queue_free()
	
	var physical_size: float = float(map_size) * float(spacing)
	self.position = Vector3(-physical_size / 2.0, 0, -physical_size / 2.0)
	
	half_road = road_width * 0.5
	road_and_verge = half_road + verge_width
	half_physical_size = physical_size * 0.5
	
	road_zones.clear()
	farm_zones.clear()
	dirt_path_zones.clear()
	sea_zones.clear()
	extraction_zones.clear()
	
	# Zone generation
	
	match biome:
		"Great Plains":
			road_zones = road_generation(8)
			
			ns_center_x = road_zones[0].get_center().x
			ew_center_z = road_zones[1].get_center().y
			
			farm_zones = farmland_generation()
			
			dirt_path_zones = generate_dirt_paths()
			
		"Coastline":
			sea_zones = sea_generation()
		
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
	
	var ew_road_z_table := PackedFloat32Array()
	ew_road_z_table.resize(map_size + 1)
	for x in range(map_size + 1):
		ew_road_z_table[x] = ew_center_z + sin((float(x) * float(spacing)) * 0.02) * 15.0
	
	for z in range(map_size + 1):
		var vz: float = float(z) * float(spacing)
		var v: float = float(z)
		var ns_road_x: float = ns_center_x + sin(vz * 0.02) * 15.0
		var color_noise_z: float = (vz - 500.0) * 10.0
		
		for x in range(map_size + 1):
			var vx: float = float(x) * float(spacing)
			
			var vy: float = get_height(vx, vz, ns_road_x, ew_road_z_table[x])

			var u: float = float(x)
			st.set_uv(Vector2(u, v))
			
			var color_noise: float = noise.get_noise_2d((vx + 500.0) * 10.0, color_noise_z)
			var noise_normalized: float = (color_noise + 1.0) * 0.5
			var brightness: float = lerp(0.3, 1.0, noise_normalized)
			
			var dist_to_road: float = 99999.0
			
			if road_zones.size() >= 2:
				dist_to_road = minf(abs(vx - ns_road_x), abs(vz - ew_road_z_table[x]))
				
			var surface: Surface = get_surface_local(vx, vz, vy, dist_to_road)
			var texture_id: float = surface_to_texture_id(surface)
			
			if dist_to_road <= half_road:
				texture_id = 3.0
			elif zone_check(vx, vz, farm_zones):
				texture_id = 1.0
			elif zone_check(vx, vz, dirt_path_zones):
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
	#st.generate_tangents() Removed for optimisation
	
	mesh = st.commit()
	
	generate_collision(height_data)
	
	match biome:
		"Great Plains":
			random_walk(transmission_tower_scene, transmission_tower_distance, "TransmissionTowers")
			generate_roadside_objects(light_pole_scene, light_pole_offset, light_pole_spacing, light_pole_rotation_offset, true, "LightPoles")
			generate_roadside_objects(billboard_scene, verge_width + 8.0, 140.0, 210.0, false, "Billboards")
			
			random_placement(tree_scene, number_of_trees, "Dotted Trees")
			random_cluster_placement(tree_scene, 6, "Clustered Trees", 120)
			
			generate_farm_objects(farm_zones, corn_spacing)
		"Coastline":
			water_generation()
	
	elevator_generation(extraction_zones)
	
	var img = create_map_image(512)
	GameManager.set_map_texture(img)
	
	setup_player_van()
	
	print("LEVEL GENERATOR: Map created")

func generate_collision(height_data: PackedFloat32Array) -> void:
	var static_body = StaticBody3D.new()
	static_body.set_collision_layer_value(2, true)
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
	var current_pos: Vector3 = Vector3(starting_x, 0.0, starting_z)
	var current_rotation: float = 0.0
	
	for i in range(50):
		if object:
			var in_bounds: bool = not (current_pos.x < 0.0 or current_pos.x > map_max or current_pos.z < 0.0 or current_pos.z > map_max)
			var on_road: bool = get_curved_road_distance(current_pos.x, current_pos.z) <= road_and_verge
			var near_extraction: bool = false
			for zone in extraction_zones:
				if zone.grow(6.0).has_point(Vector2(current_pos.x, current_pos.z)):
					near_extraction = true
					break
			
			if in_bounds and not on_road and not near_extraction:
				var instance = object.instantiate()
				parent.add_child(instance)
				var spawn_y: float = get_height(current_pos.x, current_pos.z)
				instance.position = Vector3(current_pos.x, spawn_y + 21.0, current_pos.z)
				instance.rotation.y = current_rotation + deg_to_rad(90.0)
				set_editor_owner(instance)
			
		var random_angle = deg_to_rad(randf_range(-20.0, 20.0))
		current_rotation += random_angle
		
		var direction = Vector3(1, 0, 0).rotated(Vector3.UP, current_rotation)
		current_pos += direction * distance

func random_placement(object: PackedScene, number: int, parent_name: String) -> void:
	var parent = Node3D.new()
	parent.name = parent_name
	add_child(parent)
	set_editor_owner(parent)
	
	var map_max: float = float(map_size) * float(spacing)
	
	for i in range(number):
		if object:
			var random_pos = Vector3(randf_range(0.0, map_max), 0.0, randf_range(0.0, map_max))
			
			if get_curved_road_distance(random_pos.x, random_pos.z) <= (road_width / 2.0) + verge_width:
				continue
			if zone_check(random_pos.x, random_pos.z, farm_zones):
				continue
			if zone_check(random_pos.x, random_pos.z, dirt_path_zones):
				continue
			if zone_check(random_pos.x, random_pos.z, extraction_zones):
				continue
			
			random_pos.y = get_height(random_pos.x, random_pos.z)
			
			var instance = object.instantiate()
			parent.add_child(instance)
			instance.position = random_pos
			set_editor_owner(instance)


func random_cluster_placement(object: PackedScene, number_of_clusters: int, parent_name: String, cluster_size: int) -> void:
	var parent = Node3D.new()
	parent.name = parent_name
	add_child(parent)
	set_editor_owner(parent)
	
	var map_max: float = float(map_size) * float(spacing)
	var size_range: float = sqrt(cluster_size) * 11
	
	for i in range(number_of_clusters):
		if object:
			var cluster_centre = Vector3(randf_range(0.0, map_max), 0.0, randf_range(0.0, map_max))
			for j in range(cluster_size):
				var random_pos = cluster_centre + Vector3(randf_range(-size_range, size_range), 0, randf_range(-size_range, size_range) )
				
				if random_pos.x < 0 or random_pos.x > map_max or random_pos.z < 0 or random_pos.z > map_max:
					continue
				
				if get_curved_road_distance(random_pos.x, random_pos.z) <= (road_width / 2.0) + verge_width:
					continue
				elif zone_check(random_pos.x, random_pos.z, farm_zones):
					continue
				elif zone_check(random_pos.x, random_pos.z, dirt_path_zones):
					continue
				elif zone_check(random_pos.x, random_pos.z, extraction_zones):
					continue
				
				random_pos.y = get_height(random_pos.x, random_pos.z)
				
				var instance = object.instantiate()
				parent.add_child(instance)
				instance.position = random_pos
				set_editor_owner(instance)

func generate_roadside_objects(
	object: PackedScene,
	verge_dist: float = 2.0,
	spacing_dist: float = 15.0,
	angle: float = 90.0,
	is_consistent_spacing: bool = true,
	parent_name: String = "RoadsideObjects",
	alternate_sides: bool = true
) -> void:
	if object == null or road_zones.size() < 2 or spacing_dist <= 0.0:
		return
	
	var parent := Node3D.new()
	parent.name = parent_name
	add_child(parent)
	set_editor_owner(parent)
	
	var map_max: float = float(map_size) * float(spacing)
	var offset_from_center: float = half_road + verge_dist
	var crossing_clearance: float = maxf(road_and_verge, offset_from_center)
	
	# North-south road
	var step_index: int = 0
	var vz: float = spacing_dist * 0.5 if is_consistent_spacing else randf_range(spacing_dist * 0.5, spacing_dist * 1.5)
	while vz < map_max:
		var p1 := Vector2(ns_center_x + sin(vz * 0.02) * 15.0, vz)
		var p2 := Vector2(ns_center_x + sin((vz + 1.0) * 0.02) * 15.0, vz + 1.0)
		var road_dir: Vector2 = (p2 - p1).normalized()
		var side_dir := Vector2(road_dir.y, -road_dir.x)
		var side: float = _pick_roadside(step_index, alternate_sides, is_consistent_spacing)
		
		var prop_2d: Vector2 = p1 + side_dir * offset_from_center * side
		var to_road: Vector2 = -side_dir * side
		
		# Skip if this object lands on the crossing E-W road
		var ew_road_z: float = ew_center_z + sin(prop_2d.x * 0.02) * 15.0
		if abs(prop_2d.y - ew_road_z) > crossing_clearance:
			_spawn_roadside_object(parent, object, prop_2d, to_road, angle, map_max)
		
		vz += spacing_dist if is_consistent_spacing else randf_range(spacing_dist * 0.5, spacing_dist * 1.5)
		step_index += 1
	
	# East-west road
	step_index = 0
	var vx: float = spacing_dist * 0.5 if is_consistent_spacing else randf_range(spacing_dist * 0.5, spacing_dist * 1.5)
	while vx < map_max:
		var p1 := Vector2(vx, ew_center_z + sin(vx * 0.02) * 15.0)
		var p2 := Vector2(vx + 1.0, ew_center_z + sin((vx + 1.0) * 0.02) * 15.0)
		var road_dir: Vector2 = (p2 - p1).normalized()
		var side_dir := Vector2(road_dir.y, -road_dir.x)
		var side: float = _pick_roadside(step_index, alternate_sides, is_consistent_spacing)
		
		var prop_2d: Vector2 = p1 + side_dir * offset_from_center * side
		var to_road: Vector2 = -side_dir * side
		
		var ns_road_x: float = ns_center_x + sin(prop_2d.y * 0.02) * 15.0
		if abs(prop_2d.x - ns_road_x) > crossing_clearance:
			_spawn_roadside_object(parent, object, prop_2d, to_road, angle, map_max)
		
		vx += spacing_dist if is_consistent_spacing else randf_range(spacing_dist * 0.5, spacing_dist * 1.5)
		step_index += 1

func _pick_roadside(step_index: int, alternate_sides: bool, is_consistent_spacing: bool) -> float:
	if not alternate_sides:
		return 1.0
	if not is_consistent_spacing:
		return 1.0 if randf() > 0.5 else -1.0
	return 1.0 if step_index % 2 == 0 else -1.0

func _spawn_roadside_object(parent: Node3D, object: PackedScene, prop_2d: Vector2, to_road: Vector2, angle: float, map_max: float) -> void:
	if prop_2d.x < 0.0 or prop_2d.x > map_max or prop_2d.y < 0.0 or prop_2d.y > map_max:
		return
	if zone_check(prop_2d.x, prop_2d.y, dirt_path_zones):
		return
	if zone_check(prop_2d.x, prop_2d.y, extraction_zones):
		return
	
	var instance := object.instantiate() as Node3D
	parent.add_child(instance)
	
	var ground_y: float = get_height(prop_2d.x, prop_2d.y)
	instance.position = Vector3(prop_2d.x, ground_y, prop_2d.y)
	instance.rotation.y = atan2(-to_road.x, -to_road.y) + deg_to_rad(angle)
	set_editor_owner(instance)



# Zone Generation

# Road
func road_generation(original_width: int) -> Array:
	var max_size = float(map_size * float(spacing))
	var width = original_width + 35.0
	
	var random_x: float = float(randf_range(max_size * 0.25, max_size * 0.75))
	var ns_top_left: Vector2 = Vector2(random_x - (width / 2.0), 0)
	var ns_road_rect: Rect2 = Rect2(ns_top_left, Vector2(width, max_size))
	road_zones.append(ns_road_rect)
	
	var random_y: float = float(randf_range(max_size * 0.25, max_size * 0.75))
	var ew_top_left: Vector2 = Vector2(0, random_y - (width / 2.0))
	var ew_road_rect: Rect2 = Rect2(ew_top_left, Vector2(max_size, width))
	road_zones.append(ew_road_rect)
	
	return road_zones

# Great Plains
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
		var farm_center: Vector2 = farm.get_center()
		var path_rect: Rect2
		
		var dist_to_ns: float = abs(farm_center.x - ns_center_x)
		var dist_to_ew: float = abs(farm_center.y - ew_center_z)
		
		if dist_to_ns < dist_to_ew:
			var exact_road_x: float = ns_center_x + sin(farm_center.y * 0.02) * 15.0
			if farm_center.x < ns_center_x:
				var path_width: float = exact_road_x - farm.end.x
				path_rect = Rect2(Vector2(farm.end.x, farm_center.y - 4.0), Vector2(path_width, 8.0))
			else:
				var path_width: float = farm.position.x - exact_road_x
				path_rect = Rect2(Vector2(exact_road_x, farm_center.y - 4.0), Vector2(path_width, 8.0))
		else:
			var exact_road_z: float = ew_center_z + sin(farm_center.x * 0.02) * 15.0
			if farm_center.y < ew_center_z:
				var path_height: float = exact_road_z - farm.end.y
				path_rect = Rect2(Vector2(farm_center.x - 4.0, farm.end.y), Vector2(8.0, path_height))
			else:
				var path_height: float = farm.position.y - exact_road_z
				path_rect = Rect2(Vector2(farm_center.x - 4.0, exact_road_z), Vector2(8.0, path_height))
		
		if path_rect.size.x > 0.0 and path_rect.size.y > 0.0:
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
				
				if get_curved_road_distance(point_x, point_y)<= (road_width / 2.0) + verge_width:
					continue
				
				var pos = Vector3(point_x, get_height(point_x, point_y) + 1.0, point_y)
				var stalk_basis = Basis()
				stalk_basis = stalk_basis.rotated(Vector3.RIGHT, deg_to_rad(90))
				stalk_basis = stalk_basis.rotated(Vector3.UP, randf_range(0.0, TAU))
				
				transforms.append(Transform3D(stalk_basis, pos))
				
	multimesh.instance_count = transforms.size()
	for i in range(transforms.size()):
		multimesh.set_instance_transform(i, transforms[i])

# Coastline

func sea_generation():
	var valid_sea: bool = false
	var attempts: int = 0
	var max_size = float(map_size * float(spacing))
	
	while valid_sea == false and attempts < 500:
		attempts += 1
		
		var corner_1: Vector2 = Vector2(-20.0, (0.5 * max_size))
		
		var sea_zone: Rect2 = Rect2(corner_1, Vector2(max_size + 40, max_size))
		
		
		sea_zones.append(sea_zone)
		valid_sea = true
		
	return sea_zones

func water_generation():
	var sea = sea_mesh_scene.instantiate()
	sea.name = "SeaMesh"
	add_child(sea)
	set_editor_owner(sea)
	
	var sea_mesh: MeshInstance3D = sea
	sea_mesh.scale.x = map_size * spacing
	sea_mesh.scale.z = 1000
	sea_mesh.global_position = Vector3(0, -3, 0)
	
# Extraction Elevator

func extraction_generation() -> Array[Rect2]:
	
	var valid_extraction = false
	var attempts: int = 0
	var max_size = float(map_size * float(spacing))
	var map_center: Vector2 = Vector2(max_size * 0.5, max_size * 0.5)
	var max_radius: float = (max_size * 0.5) - 20.0
	var extraction_rect: Rect2
	
	var margin: float = max_size * 0.25
	var centre_exclusion_zone: Rect2 = Rect2(margin, margin, max_size - (margin * 2.0), max_size - (margin * 2.0))
	var size: Vector2 = Vector2(10, 12)
	
	match biome:
		"Great Plains":
			while attempts < 500 and valid_extraction == false:
				attempts += 1
				
				var random_corner: Vector2 = Vector2(randf_range(0, max_size), randf_range(0, max_size))
				extraction_rect = Rect2(random_corner, size)
				
				if extraction_rect.get_center().distance_to(map_center) > max_radius:
					print("LEVEL GENERATOR: Extraction generated outside of circle")
					continue
				if extraction_rect.intersects(centre_exclusion_zone):
					continue
				var does_intersect: bool = false
				for road in road_zones:
					if extraction_rect.intersects(road):
						does_intersect = true
						break
				for farm in farm_zones:
					if extraction_rect.intersects(farm):
						does_intersect = true
						break
				for path in dirt_path_zones:
					if extraction_rect.intersects(path):
						does_intersect = true
						break
				if does_intersect:
					continue
				
				
				extraction_zones.append(extraction_rect)
				valid_extraction = true
		"Coastline":
			while attempts < 500 and valid_extraction == false:
				attempts += 1
				
				var random_corner: Vector2 = Vector2(randf_range(0, max_size), randf_range(0, (max_size * 0.5) - 12))
				extraction_rect = Rect2(random_corner, size)
				
				if extraction_rect.get_center().distance_to(map_center) > max_radius:
					print("LEVEL GENERATOR: Extraction generated outside of circle")
					continue
				
				if extraction_rect.intersects(centre_exclusion_zone):
					continue
				
				extraction_zones.append(extraction_rect)
				valid_extraction = true
				
	if not valid_extraction:
		var fallback_pos: Vector2 = Vector2(map_center.x - (size.x * 0.5), map_center.y - (max_radius * 0.7))
		extraction_zones.append(Rect2(fallback_pos, size))
		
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
		var rest_height: float = 0.0
		if noise != null:
			rest_height = float(noise.get_noise_2d(centre.x, centre.y)) * float(height_scale)
		
		extraction_elevator_rest_height = rest_height
		
		var instance = elevator.instantiate()
		instance.position = Vector3(centre.x, rest_height, centre.y)
		
		parent.add_child(instance)
		set_editor_owner(instance)
		
# Player and Van

func setup_player_van() -> void:
	if Engine.is_editor_hint():
		return
		
	await get_tree().physics_frame
	
	play_zone.global_position = GameManager.van_spawn_pos
