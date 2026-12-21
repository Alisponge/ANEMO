extends Node3D

@export var spin_speed: float = 0.2
@export var mesh_instance: MeshInstance3D
@export var collision_shape: CollisionShape3D

func _ready() -> void:
	resize()

func resize() -> void:
	var new_radius: float = 0.5 * float(GameManager.map_max) + 10
	
	if mesh_instance and mesh_instance.mesh is SphereMesh:
		var sphere := mesh_instance.mesh as SphereMesh
		sphere.radius = new_radius
		sphere.height = new_radius * 2.0
		
		if collision_shape:
			var trimesh: ConcavePolygonShape3D = sphere.create_trimesh_shape()
			trimesh.backface_collision = true
			collision_shape.shape = trimesh

func _process(delta: float) -> void:
	if mesh_instance:
		mesh_instance.rotation.y += spin_speed * delta
