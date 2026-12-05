extends Node3D

@export var body: AnimatableBody3D
@export var audio: AudioStreamPlayer3D

var rest_pos: Vector3

func _ready() -> void:
	GameManager.raise_elevator.connect(raise_elevator)
	GameManager.lower_elevator.connect(lower_elevator)
	
	rest_pos = Vector3(body.global_position.x, body.global_position.y + 12, body.global_position.z)
	GameManager.van_spawn_pos = global_position - Vector3(0, 10, 0)

func raise_elevator() -> void:
	print("ELEVATOR: Raise Elevator")
	
	audio.play()	
	await get_tree().create_timer(1).timeout
	
	var tween = get_tree().create_tween()
	tween.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_property(body, "global_position", rest_pos, 10.0)

func lower_elevator() -> void:
	print("ELEVATOR: Lower Elevator")
	
	audio.play()
	await get_tree().create_timer(1).timeout
	
	var tween = get_tree().create_tween()
	tween.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	
	var target_pos = rest_pos - Vector3(0, 11, 0)
	tween.tween_property(body, "global_position", target_pos, 7.0)
	
	tween.tween_callback(func():
		GameManager.garage_entry_state = "from_mission_success"
		FadeTransition.transition_to_scene("res://environment/garage/garage.tscn", true)
	)
