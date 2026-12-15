extends Node3D

@export var lightning_strike: PackedScene
@export var button_hover_stream: AudioStreamPlayer
@export var button_container: VBoxContainer

var settings_open: bool = false
var arcade_open: bool = false 

@export_category("Panel References")
@export var transition_panel: ColorRect
@export var settings_panel: ColorRect
@export var arcade_panel: ColorRect
@export var shader: ColorRect

@export_category("Audio")
@export var menu_hum: AudioStreamPlayer

var timer: float = 0
var random_time_period: float = 3.0

# Transition

func transition() -> void:
	var screen_center_x: float = get_viewport().get_visible_rect().size.x / 2.0
	var target_x: float = screen_center_x - (transition_panel.size.x / 2.0)
	
	while transition_panel.global_position.x < target_x:
		await get_tree().create_timer(0.05).timeout
		transition_panel.global_position.x = min(transition_panel.global_position.x + 60.0, target_x)
	
func stop_audio() -> void:
	var tween = create_tween()
	tween.tween_property(menu_hum, "volume_db", -100, 3)
	
	await tween.finished
	
# UI

func _ready() -> void:
	
	
	settings_panel.hide()
	arcade_panel.hide()
	
	for child in button_container.get_children():
		if child is Button:
			child.mouse_entered.connect(_play_hover_sound)
			
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	
	GameManager.presence.set_activity({"details": "In the Main Menu"}) # Discord Rich Presence

func _play_hover_sound():
	button_hover_stream.pitch_scale = 1.0 + randf_range(-0.05, 0.05)
	button_hover_stream.play()

func load_arcade_garage() -> void:
	print("MENU: Start button pressed")
	
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	
	transition()
	await stop_audio()
	
	GameManager.garage_entry_state = "from_menu"
	
	FadeTransition.transition_to_scene("res://environment/garage/garage.tscn", false)
	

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


func _on_arcade_button_pressed() -> void:
	arcade_open = !arcade_open
	if arcade_open == true:
		arcade_panel.show()
	elif arcade_open == false:
		arcade_panel.hide()
