extends Control

@export var van_speed_label: Label
@export var wind_speed_label: Label
@export var van_position_label: Label
@export var fps_label: Label
@export var line_edit: LineEdit

var console_active: bool = false
var debug_active: bool = false
var van: VehicleBody3D
var anemometer: CSGBox3D

func _ready() -> void:
	van = get_tree().get_first_node_in_group("van")
	van_speed_label.hide()
	wind_speed_label.hide()
	van_position_label.hide()
	fps_label.hide()
	line_edit.hide()

func _process(_delta: float) -> void:
	if van != null:
		van_speed_label.text = "Van Speed: " + str(snapped(van.linear_velocity.length(), 0.1)) + " m/s"
		van_position_label.text = "Van Position: " + str(van.global_position.round())
	if anemometer != null:
		wind_speed_label.text = "Wind Speed: " + str(anemometer.current_wind_speed) + " m/s"
	
	fps_label.text = "FPS: " + str(GameManager.current_fps)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("open_console"):
		console_active = !console_active
		if console_active:
			line_edit.show()
			line_edit.grab_focus()
		elif console_active == false:
			line_edit.hide()
	if event.is_action_pressed("toggle_debug_information"):
		debug_active = !debug_active
		if debug_active:
			van_speed_label.show()
			wind_speed_label.show()
			van_position_label.show()
			fps_label.show()
		elif debug_active == false:
			van_speed_label.hide()
			wind_speed_label.hide()
			van_position_label.hide()
			fps_label.hide()

func _on_line_edit_text_submitted(new_text: String) -> void:
	var parts = new_text.split(" ")
	var command = parts[0].to_lower()

	var wait = parts[1].to_lower
	
	 
	if GameManager.has_signal(command):
		if wait:
			await get_tree().create_timer(3).timeout
			GameManager.emit_signal(command)
		else:
			GameManager.emit_signal(command)
		print("DEBUG: Emitted signal ", command)
	else:
		print("DEBUG: Command not recognised")
	
	line_edit.clear()
	
