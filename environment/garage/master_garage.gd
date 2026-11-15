extends Node3D

@export_category("Player Objects")
@export var menu_camera: Camera3D
@export var player: CharacterBody3D
@export var van: Node3D

@export_category("Garage Objects")
@export var garage_door: MeshInstance3D

@export_category("Audio")
@export var fade_time: float = 1.5
@export_group("Natural")
@export var low_wind_audio: AudioStreamPlayer
@export var mid_wind_audio: AudioStreamPlayer
@export var gust_wind_audio: AudioStreamPlayer3D

var base_low_wind_audio: float
var base_mid_wind_audio: float
var base_gust_wind_audio: float
var player_camera: Camera3D


func _ready() -> void:
	
	GameManager.open_garage_door.connect(open_garage_door)
	
	# Audio
	
	base_low_wind_audio = low_wind_audio.volume_db
	base_mid_wind_audio = mid_wind_audio.volume_db
	base_gust_wind_audio = gust_wind_audio.volume_db

	van.brake = 1.0
	
	player_camera = player.get_node("Camera3D")
	
	player.set_process_unhandled_input(false)
	player.set_physics_process(false)
	
	player.hide_ui()
	
	_start_pullback()
	

func open_garage_door() -> void:
	
	print("Open door")
	
	var tween = create_tween()
	
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN_OUT)
	
	var drift_time: float = 4
	
	tween.tween_property(garage_door, "global_position:y", garage_door.global_position.y + 4, drift_time)
	
func _start_pullback() -> void:
	
	menu_camera.make_current()
	
	await get_tree().create_timer(1.5).timeout
	
	var tween = create_tween()
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.set_trans(Tween.TRANS_CUBIC)
	
	var drift_time: float = 4
	
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.set_trans(Tween.TRANS_CUBIC)
	
	tween.tween_property(menu_camera, "global_position", player_camera.global_position, drift_time)
	tween.parallel().tween_property(menu_camera, "global_rotation", player_camera.global_rotation, drift_time)
	tween.parallel().tween_property(menu_camera, "fov", 85.0, drift_time)
	
	tween.tween_callback(give_player_control)
	
func give_player_control() -> void:
	player_camera.make_current()
	
	player.set_process_unhandled_input(true)
	player.set_physics_process(true)
	
	player.show_ui()
	
	menu_camera.queue_free()
	
	GameManager.give_player.emit("flashlight")


func _on_tunnel_zone_body_entered(body: Node3D) -> void:
	print(body)
	if body is VehicleBody3D:
		FadeTransition.transition_to_scene("res://environment/main_room.tscn", true)

# Entering / Leaving the inside and balcony

func _on_inside_area_3d_body_entered(body: Node3D) -> void: # When entering the inside
	if body.name != "Player": 
		return 

	var tween = create_tween().set_parallel(true)
	tween.tween_property(low_wind_audio, "volume_db", -10.0, fade_time)
	tween.tween_property(mid_wind_audio, "volume_db", -15.0, fade_time)
	tween.tween_property(gust_wind_audio, "volume_db", -20.0, fade_time)


func _on_inside_area_3d_body_exited(body: Node3D) -> void: # When entering the outside
	if body.name != "Player": 
		return

	var tween = create_tween().set_parallel(true)
	tween.tween_property(low_wind_audio, "volume_db", base_low_wind_audio, fade_time)
	tween.tween_property(mid_wind_audio, "volume_db", base_mid_wind_audio, fade_time)
	tween.tween_property(gust_wind_audio, "volume_db", base_gust_wind_audio, fade_time)
