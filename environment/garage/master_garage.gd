extends Node3D

@export var menu_camera: Camera3D
@export var player: CharacterBody3D
@export var van: Node3D

var player_camera: Camera3D

func _ready() -> void:
	
	van.brake = 1.0
	
	player_camera = player.get_node("Camera3D")
	
	player.set_physics_process(false)
	player.set_process_unhandled_input(false)
	
	await get_tree().create_timer(1.5).timeout
	
	_start_pullback()
	
func _start_pullback() -> void:
	var tween = create_tween()
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.set_trans(Tween.TRANS_CUBIC)
	
	var drift_time: float = 2.0
	
	tween.tween_property(menu_camera, "global_position", player_camera.global_rotation, drift_time)
	tween.tween_callback(_give_player_control)
	
func _give_player_control() -> void:
	player_camera.make_current()
	
	player.set_physics_process(true)
	player.set_process_unhandled_input(true)
	
	menu_camera.queue_free()


func _on_tunnel_zone_body_entered(body: Node3D) -> void:
	print(body)
	if body is VehicleBody3D:
		FadeTransition.transition_to_scene("res://environment/main_room.tscn")
