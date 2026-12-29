extends Node3D

@export_category("Factors")
@export var tornado_speed: float = 3
@export var tornado_speed_variance: float = 2
@export var radius: int = 500

var timer: float = 0
var targetPosition: Vector3

var is_frozen: bool = false

var standard_environment: Environment
@export var tornado_environment: Environment

@export_category("Audio")
@export var main_audio_node: Node3D

@export_category("Pickups")
@export var rigidbody_corn_scene: PackedScene
@export var pickup_radius: float = 50

func _ready() -> void:
	
	if get_tree().current_scene.name == "player_hub":
		main_audio_node.queue_free()
	
	add_to_group("tornado")
	targetPosition = _get_target_position()
	
	var active_camera = get_viewport().get_camera_3d()
	
	if active_camera:
		standard_environment = active_camera.environment
	

func _get_target_position():
	
	return Vector3(
		randf_range(-radius, radius),
		0,
		randf_range(-radius, radius)
	)

func _process(delta):
	GameManager.tornado_pos = global_position
	
	if is_frozen: return # DEBUG SCREENSHOT LINE
	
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

func _unhandled_input(event: InputEvent) -> void:
	# DEBUG! Screenshot tools (for capturing shots)
	
	if event.is_action_pressed("ui_page_down"): # Freeze tornado
		is_frozen = !is_frozen
		print("TORNADO: Frozen: " + str(is_frozen))
		
	if event.is_action_pressed("tornado_here"): # Freeze tornado
		print("TORNADO: Approaching current player position")
		targetPosition = Vector3(GameManager.player_pos.x, global_position.y, GameManager.player_pos.z)
	
# Debris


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

func _on_updraft_body_exited(_body: Node3D) -> void:
	pass


func _on_inner_wind_wall_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D or body is VehicleBody3D:
		var active_camera = get_viewport().get_camera_3d()
	
		if active_camera:
			active_camera.environment = tornado_environment


func _on_inner_wind_wall_body_exited(body: Node3D) -> void:
	if body is CharacterBody3D or body is VehicleBody3D:
		var active_camera = get_viewport().get_camera_3d()
	
		if active_camera:
			active_camera.environment = standard_environment
