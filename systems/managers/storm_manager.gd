extends Node3D

@export var tornado_scene: PackedScene
@export var lightning_strike: PackedScene

var process_material: ParticleProcessMaterial
var tornado
var particle_scene
var vortex_particles
var debris_particles
var material
var debris_material
var cloud_filler
var funnel_filler
var despawn_timer: float
var lightning_timer: float = 0

func _ready() -> void:
	GameManager.spawn_nearby_lightning.connect(spawn_nearby_lightning)
	spawn_tornado()

func spawn_tornado() -> void:
	tornado = tornado_scene.instantiate()
	particle_scene = tornado.get_node("VortexParticles")
	vortex_particles = particle_scene.get_node("vortex_particles")
	debris_particles = particle_scene.get_node("debris")
	material = vortex_particles.process_material as ParticleProcessMaterial
	debris_material = debris_particles.process_material as ParticleProcessMaterial
	cloud_filler = tornado.get_node("WallCloudFiller")
	funnel_filler = tornado.get_node("FunnelFiller")
	
	shape_tornado("stovepipe", 3)
	
	add_child(tornado)

func _process(delta: float) -> void:
	lightning_timer -= delta
	
	if lightning_timer <= 0.0:
		lightning()
		lightning_timer = randf_range(0.5, 5)

func shape_tornado(type: String, level: int) -> void:
	var scale: float
	
	if type == "stovepipe":
		scale = 20 * level if level != 0 else 15
		scale += randf_range(-10, 10) if level != 0 else randf_range(-4, 4)
		
		material.emission_ring_radius = scale
		material.emission_ring_inner_radius = scale
		debris_material.emission_ring_radius = scale + 100
		
		cloud_filler.mesh.top_radius = scale * 4
		funnel_filler.mesh.top_radius = scale
		funnel_filler.mesh.bottom_radius = scale / 4
	
	print("STORM MANAGER: Storm emission size: ", scale)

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

func spawn_nearby_lightning():
	var map_max = GameManager.map_max
	var van_pos = GameManager.van_pos

	var parent = Node3D.new()
	parent.name = "Lightning"
	add_child(parent)
	
	var random_pos = Vector3(van_pos.x + randf_range(-25, 25), 0.0, van_pos.z + randf_range(-25, 25))
	
	var instance = lightning_strike.instantiate()
	parent.add_child(instance)
	instance.position = random_pos
