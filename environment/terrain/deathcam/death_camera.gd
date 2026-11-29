extends Camera3D

@export_category("Camera Settings")
@export var distance: float = 250.0 # From the tornado
@export var time_alive: float = 15.0 # Amount of time before returning to the garage

@export_category("UI References")
@export var reason_label: Label

@export_category("Audio")
@export var listener: AudioListener3D

func _ready() -> void:
	
	await get_tree().create_timer(0.2).timeout
	
	top_level = true
	await get_tree().process_frame
	make_current()
	listener.make_current()
	
	var tornado_pos: Vector3 = GameManager.tornado_pos
	var van_pos: Vector3 = GameManager.van_pos
	
	var dir_from_tornado := Vector3(van_pos.x - tornado_pos.x, 0.0, van_pos.z - tornado_pos.z)
	if dir_from_tornado.length() < 1.0:
		dir_from_tornado = Vector3.BACK
	else:
		dir_from_tornado = dir_from_tornado.normalized()
	
	global_position = Vector3(tornado_pos.x, 40.0, tornado_pos.z) + (dir_from_tornado * distance)
	look_at(Vector3(tornado_pos.x, global_position.y, tornado_pos.z))
	
	if GameManager.death_reason: reason_label.text = "Death by " + GameManager.death_reason
	
	await get_tree().create_timer(time_alive).timeout
	
	FadeTransition.transition_to_scene("res://environment/garage/garage.tscn", true)
