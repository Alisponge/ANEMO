extends Node3D

@export var tornado_scene: PackedScene
@export var lightning_strike: PackedScene

var tornado: Node3D
var material: ParticleProcessMaterial
var debris_material: ParticleProcessMaterial
var cloud_filler: MeshInstance3D

var lightning_timer: float = 0.0
var lightning_timer_2: float = 0.0

func _ready() -> void:
	GameManager.spawn_nearby_lightning.connect(spawn_nearby_lightning)
	
	await get_tree().process_frame
	spawn_tornado()

func spawn_tornado() -> void:
	tornado = tornado_scene.instantiate()
	
	var vortex_particles = tornado.get_node("VortexParticles/vortex_particles")
	var debris_particles = tornado.get_node("VortexParticles/debris")
	
	material = vortex_particles.process_material as ParticleProcessMaterial
	debris_material = debris_particles.process_material as ParticleProcessMaterial
	cloud_filler = tornado.get_node("WallCloudFiller")
	
	shape_tornado("stovepipe")
	
	add_child(tornado)
	
	var biome = GameManager.current_mission_information["biome"]
	match biome:
		"Great Plains":
			tornado.global_position = Vector3(0, 0, 0)
		"Coastline":
			var half_map = GameManager.map_max * 0.5
			tornado.global_position = Vector3(
				randf_range(-half_map, half_map),
				0.0,
				randf_range(half_map * 0.5, half_map)
			)

func shape_tornado(_type: String) -> void:
	if GameManager.current_tornado["shape"] == "stovepipe":
		var scale: float = float(GameManager.current_tornado["width"])
		var updraft: Area3D = tornado.get_node("Updraft")
		var updraft_col: CollisionShape3D = tornado.get_node("Updraft/CollisionShape3D")
		
		material.emission_ring_radius = scale
		material.emission_ring_inner_radius = scale
		debris_material.emission_ring_radius = scale + 100 
		updraft_col.shape.radius = scale + 50
		updraft.max_suction_radius = updraft_col.shape.radius
		
		print("RADIUS: " + str(updraft_col.shape.radius))
		
		cloud_filler.mesh.top_radius = scale * 4
		
		print("STORM MANAGER: Storm shaped with emission size: ", scale)

func _process(delta: float) -> void:
	lightning_timer -= delta
	lightning_timer_2 -= delta
	
	if lightning_timer <= 0.0:
		lightning()
		lightning_timer = randf_range(0.2, 6.0)
	if lightning_timer_2 <= 0.0:
		lightning()
		lightning_timer_2 = randf_range(0.2, 6.0)

func lightning() -> void:
	var map_max = GameManager.map_max

	var parent = Node3D.new()
	parent.name = "Lightning"
	add_child(parent)
	
	var random_pos: Vector3
	
	if randf() < 0.75:
		var distance = randf_range(100.0, 300.0)
		var angle = randf_range(0, TAU)
		
		var offset = Vector3(cos(angle), 0, sin(angle)) * distance
		random_pos = GameManager.tornado_pos + offset
	else:
		random_pos = Vector3(randf_range(-map_max/2, map_max/2), 0.0, randf_range(-map_max/2, map_max/2))
	
	var instance = lightning_strike.instantiate()
	parent.add_child(instance)
	instance.position = random_pos

# Debug functions

func _unhandled_input(event: InputEvent) -> void:
	# DEBUG! Screenshot tools (for capturing shots)
	
	if event.is_action_pressed("ui_home"): # Spawn lightning
		lightning()
		print("STORM MANAGER: Spawned lightning")
	

func spawn_nearby_lightning() -> void:
	var van_pos = GameManager.van_pos

	var parent = Node3D.new()
	parent.name = "Lightning"
	add_child(parent)
	
	var random_pos = Vector3(van_pos.x + randf_range(-25, 25), 0.0, van_pos.z + randf_range(-25, 25))
	
	var instance = lightning_strike.instantiate()
	parent.add_child(instance)
	instance.position = random_pos
