extends Control

@export_category("UI Elements")
@export var canvas: CanvasLayer
@export var shader_colour_rect: ColorRect
@export var button_containers: Array[VBoxContainer] = []
@export var player_ui: CanvasLayer
@export var settings_panel: ColorRect

@export_category("Audio")
@export var button_hover_stream: AudioStreamPlayer

var settings_open: bool = false
var is_paused: bool = false
var ingame_mouse_mode

func _ready() -> void:
	settings_panel.hide()
	canvas.hide()
	shader_colour_rect.hide()
	
	for container in button_containers:
		for child in container.get_children():
			if child is Button:
				child.mouse_entered.connect(_play_hover_sound)
				

			

func _play_hover_sound():
	button_hover_stream.pitch_scale = 1.0 + randf_range(-0.05, 0.05)
	button_hover_stream.play()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		toggle_pause_menu()

func toggle_pause_menu() -> void:
	if is_paused:
		is_paused = !is_paused
		print("MENU: Unpause")
		unpause()
	elif !is_paused:
		is_paused = !is_paused
		ingame_mouse_mode = Input.mouse_mode
		print("MENU: Paused")
		pause()

func unpause() -> void:
	shader_colour_rect.hide()
	canvas.hide()
	get_tree().paused = false
	Input.set_mouse_mode(ingame_mouse_mode)
	player_ui.show()

func pause() -> void:
	shader_colour_rect.show()
	canvas.show()
	get_tree().paused = true
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	player_ui.hide()

func _on_resume_button_pressed() -> void:
	unpause()

func _on_settings_button_pressed() -> void:
	settings_open = !settings_open
	if settings_open == true:
		settings_panel.show()
	elif settings_open == false:
		settings_panel.hide()


func _on_exit_to_main_menu_pressed() -> void:
	unpause()
	FadeTransition.transition_to_scene("res://ui/menu/main_menu/main_menu.tscn", true)
