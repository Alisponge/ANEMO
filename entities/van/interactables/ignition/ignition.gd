extends MeshInstance3D

@export var button_mesh: MeshInstance3D
@export var audio: AudioStreamPlayer3D

func _ready() -> void:
	#set_meta("left_hand", true)
	set_meta("right_hand", true)

func on_interact():
	print("Ignition: Interact")
	
	GameManager.engine_on = !GameManager.engine_on
	if GameManager.engine_on == true:
		GameManager.start_engine.emit()
		audio.play()
	else:
		GameManager.stop_engine.emit()
