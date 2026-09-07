extends Control

func _on_start_button_pressed() -> void:
	print("Start pressed")
	FadeTransition.transition_to_scene("res://environment/garage/garage.tscn")

func _on_exit_button_pressed() -> void:
	get_tree().quit
