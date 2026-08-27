extends Node3D

@export var tornado_speed: float = 5
@export var tornado_speed_variance: float = 2
@export var radius: int = 500

var timer: float = 0
var targetPosition: Vector3

func _ready() -> void:
	
	add_to_group("tornado")
	targetPosition = _get_target_position()
	
	$Freight.play()

func _get_target_position():
	
	return Vector3(
		randf_range(-radius, radius),
		0,
		randf_range(-radius, radius)
	)

func _process(delta):
	GameManager.tornado_pos = self.global_position
	var direction = targetPosition - global_position
	
	if direction.length() < 0.5:
		targetPosition = _get_target_position()
		return
	
	direction = direction.normalized()
	global_position += direction * tornado_speed * delta

func _physics_process(delta: float) -> void:
	timer += delta
	if timer > 0.5:
		pickup_corn()
		timer = 0

# Debris

@export var rigidbody_corn_scene: PackedScene
@export var pickup_radius: float = 50

func pickup_corn() -> void:
	var crop_nodes = get_tree().get_nodes_in_group("crops")
	if crop_nodes.size() == 0:
		return
	
	var multimesh_instance: MultiMeshInstance3D = crop_nodes[0]
	var mmesh: MultiMesh = multimesh_instance.multimesh
	var local_tornado_pos: Vector3 = multimesh_instance.to_local(global_position)
	var radius_squared: float = pickup_radius * pickup_radius
	
	for i in range(mmesh.instance_count):
		var stalk_transform: Transform3D = mmesh.get_instance_transform(i)
		
		if stalk_transform.basis.get_scale().y < 0.1:
			continue
		
		if stalk_transform.origin.distance_squared_to(local_tornado_pos) < radius_squared:
			var hidden_transform = stalk_transform.scaled_local(Vector3(0.001, 0.001, 0.001))
			mmesh.set_instance_transform(i, hidden_transform)
