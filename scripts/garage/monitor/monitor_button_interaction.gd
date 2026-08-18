extends Control

func _on_begin_button_pressed() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	FadeTransition.transition_to_scene("res://scenes/main_room.tscn")
