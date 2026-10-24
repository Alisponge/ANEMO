extends Control

func _on_begin_button_pressed() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	GameManager.accepted_mission.emit()
