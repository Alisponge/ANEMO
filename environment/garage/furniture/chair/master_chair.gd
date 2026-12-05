# kinda bad code i need to fix all this

extends Area3D

@export var terminal_screen: MeshInstance3D
@export var terminal_camera: Camera3D

var is_seated: bool = false
var player_node: CharacterBody3D
var is_transitioning: bool = false
var saved_player_pos: Vector3

func _unhandled_input(event: InputEvent) -> void:
	if is_seated and not is_transitioning and event.is_action_pressed("interact"):
		stand_up()
		get_viewport().set_input_as_handled()

func interact(player: CharacterBody3D) -> void:
	if not is_seated and not is_transitioning:
		player_node = player
		sit_down()
		get_viewport().set_input_as_handled()

func sit_down() -> void:
	
	player_node.can_use_inventory = false
	
	player_node.unequip_item()
	
	is_transitioning = true
	is_seated = true
	GameManager.locked_into_monitor = true
	
	saved_player_pos = player_node.global_position
	player_node.hide_ui()
	player_node.set_physics_process(false)
	
	var camera = player_node.find_child("Camera3D", true, false)
	if camera:
		await transition_to_cam(camera, terminal_camera)
		
	player_node.global_position = global_position + Vector3(0, 0.6, 0)
	
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	
	is_transitioning = false
	
func stand_up() -> void:
	
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	is_transitioning = true
	is_seated = false
	
	player_node.global_position = saved_player_pos
	
	var camera = player_node.find_child("Camera3D", true, false)
	if camera and terminal_screen:
		var flat_target = Vector3(terminal_screen.global_position.x, player_node.global_position.y, terminal_screen.global_position.z)
		player_node.look_at(flat_target)
		
		camera.look_at(terminal_screen.global_position - Vector3(0, 0.5, 0))
		
		await transition_to_cam(terminal_camera, camera)
		
	player_node.set_physics_process(true)
	player_node.show_ui()
	GameManager.locked_into_monitor = false
	
	player_node.can_use_inventory = true
	
	is_transitioning = false
	
func transition_to_cam(start_cam: Camera3D, end_cam: Camera3D) -> void:
	var original_transform: Transform3D = start_cam.global_transform
	
	var tween = create_tween()
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.set_trans(Tween.TRANS_CUBIC)
	
	var drift_time: float = 1.0
	tween.tween_property(start_cam, "global_transform", end_cam.global_transform, drift_time)
	tween.tween_callback(end_cam.make_current)
	
	await tween.finished
	
	start_cam.global_transform = original_transform
	
