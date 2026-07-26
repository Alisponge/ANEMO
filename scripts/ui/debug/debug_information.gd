extends Control

@export var van_speed_label: Label
@export var wind_speed_label: Label
@export var van_position_label: Label

var van: VehicleBody3D
var anemometer: CSGBox3D

func _ready() -> void:
	van = get_tree().get_first_node_in_group("van")
	anemometer = get_tree().get_first_node_in_group("anemometer")

func _process(delta: float) -> void:
	if van != null:
		van_speed_label.text = "Van Speed: " + str(snapped(van.linear_velocity.length(), 0.1)) + " m/s"
		van_position_label.text = "Van Position: " + str(van.global_position.round())
	if anemometer != null:
		wind_speed_label.text = "Wind Speed: " + str(anemometer.current_wind_speed) + " m/s"
