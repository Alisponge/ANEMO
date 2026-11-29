extends Control

@export var bootup_sound: AudioStreamPlayer

func _ready() -> void:
	
	bootup_sound.play()
	
	FadeTransition.fade_in(1.0)
	
	await get_tree().create_timer(4.5).timeout
	
	FadeTransition.transition_to_scene("res://ui/menu/main_menu/main_menu.tscn", true)
