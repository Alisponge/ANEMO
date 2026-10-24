extends Node3D

@export var lightning_strike: PackedScene
@export var button_hover_stream: AudioStreamPlayer
@export var button_container: VBoxContainer

var settings_open: bool = false

@export_category("Panel References")

@export var settings_panel: ColorRect
@export var video_panel: VBoxContainer
@export var audio_panel: VBoxContainer
@export var controls_panel: VBoxContainer

var timer: float = 0
var random_time_period: float = 3.0

# UI

func _ready() -> void:
	
	settings_panel.hide()
	
	for child in button_container.get_children():
		if child is Button:
			child.mouse_entered.connect(_play_hover_sound)
			
	
	# Video
	
	# Display
	
	var current_mode = DisplayServer.window_get_mode()
	
	if current_mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN or current_mode == DisplayServer.WINDOW_MODE_FULLSCREEN:
		fullscreen.button_pressed = true
	elif current_mode == DisplayServer.WINDOW_MODE_WINDOWED:
		if DisplayServer.window_get_flag(DisplayServer.WINDOW_FLAG_BORDERLESS):
			borderless_windowed.button_pressed = true
		else:
			windowed.button_pressed = true
	
	# FPS
	
	match Engine.max_fps:
		60: sixty_fps.button_pressed = true
		90: ninety_fps.button_pressed = true
		120: one_twenty_fps.button_pressed = true
		
	# Controls
	
	# Sensitivity
	
	sensitivity.value = SettingsManager.sensitivity_mult
	
	# Invert Y
	
	if SettingsManager.invert_y:
		invert_y_on.button_pressed = true
	if SettingsManager.invert_y == false:
		invert_y_off.button_pressed = true

func _play_hover_sound():
	button_hover_stream.pitch_scale = 1.0 + randf_range(-0.05, 0.05)
	button_hover_stream.play()

func _on_start_button_pressed() -> void:
	print("Start pressed")
	FadeTransition.transition_to_scene("res://environment/garage/garage.tscn")

func _on_exit_button_pressed() -> void:
	get_tree().quit()

func _on_settings_button_pressed() -> void:
	settings_open = !settings_open
	if settings_open == true:
		settings_panel.show()
	elif settings_open == false:
		settings_panel.hide()
	
# Lightning

func _process(delta: float) -> void:
	timer += delta
	
	if timer > random_time_period:
		lightning()
		timer = 0.0
		random_time_period = randf_range(1, 6)

func lightning() -> void:
	var parent = Node3D.new()
	parent.name = "Lightning"
	add_child(parent)
	
	var random_z: float = randf_range(200, 800)
	var random_x: float = randf_range(-100, 100)
	
	var random_pos: Vector3 = Vector3(random_x, -225, random_z)
	
	var instance = lightning_strike.instantiate()
	parent.add_child(instance)
	instance.position = random_pos

# Video Settings

@export_category("Video Button References")

@export_group("Display Mode")
@export var fullscreen: CheckBox
@export var borderless_windowed: CheckBox
@export var windowed: CheckBox

@export_group("Max Framerate")
@export var sixty_fps: CheckBox
@export var ninety_fps: CheckBox
@export var one_twenty_fps: CheckBox

@export_category("Controls Button References")

@export_group("Sensitivity")
@export var sensitivity: Slider

@export_group("Invert Y")
@export var invert_y_off: CheckBox
@export var invert_y_on: CheckBox

# Video - Display Mode

func _on_fullscreen_checkbox_pressed() -> void:
	var current_screen = DisplayServer.window_get_current_screen()
	DisplayServer.window_set_current_screen(current_screen)
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
	
	SettingsManager.save_settings()

func _on_wb_checkbox_pressed() -> void:
	var current_screen = DisplayServer.window_get_current_screen()
	var screen_size = DisplayServer.screen_get_size(current_screen)
	var screen_position = DisplayServer.screen_get_position(current_screen)
	
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, true)
	DisplayServer.window_set_position(screen_position)
	DisplayServer.window_set_size(screen_size)
	
	SettingsManager.save_settings()

func _on_windowed_checkbox_pressed() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, false)
	
	SettingsManager.save_settings()

# Video - Max Framerate

func _on_sixty_checkbox_pressed() -> void:
	Engine.max_fps = 60
	
	SettingsManager.save_settings()

func _on_ninety_checkbox_pressed() -> void:
	Engine.max_fps = 90
	
	SettingsManager.save_settings()

func _on_one_twenty_checkbox_pressed() -> void:
	Engine.max_fps = 120
	
	SettingsManager.save_settings()

# Settings Category Buttons

func _on_video_button_pressed() -> void:
	audio_panel.hide()
	controls_panel.hide()
	
	video_panel.show()

func _on_audio_button_pressed() -> void:
	video_panel.hide()
	controls_panel.hide()
	
	audio_panel.show()

func _on_controls_button_pressed() -> void:
	video_panel.hide()
	audio_panel.hide()
	
	controls_panel.show()

# Controls - Inverse Mouse Y

func _on_imy_off_checkbox_pressed() -> void:
	SettingsManager.invert_y = false
	
	SettingsManager.save_settings()

func _on_imy_on_checkbox_pressed() -> void:
	SettingsManager.invert_y = true
	
	SettingsManager.save_settings()

# Controls - Sensitivity

func _on_sensitivity_slider_value_changed(value: float) -> void:
	SettingsManager.sensitivity_mult = value
	
	SettingsManager.save_settings()
