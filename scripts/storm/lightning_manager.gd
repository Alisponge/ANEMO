extends Node3D

@export var lightning_scene: PackedScene
var height_lower_bound: float = 400.0
var height_upper_bound: float = 800.0

func _ready() -> void:
	for x in range(10):
		instantiate_lightning()
		print("Called instantiate_lightning")
	
func instantiate_lightning() -> void:
	var height = randf_range(height_lower_bound, height_upper_bound)
	var offset_x = randf_range(-50, 50)
	var offset_z = randf_range(-50, 50)
	
	var lightning_node = lightning_scene.instantiate()
	add_child(lightning_node)
	lightning_node.position = Vector3(offset_x, height, offset_z)
	print("Lightning node spawned at " + str(lightning_node.position) + " relative to the tornado")
