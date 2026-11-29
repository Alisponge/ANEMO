extends Node

signal door_opened
signal door_closed

var is_door_open: bool = false
var was_muffled: bool = false

func _ready() -> void:
	door_opened.connect(func(): is_door_open = true)
	door_closed.connect(func(): is_door_open = false)

func _process(_delta: float) -> void:
	var should_muffle: bool = GameManager.is_inside_van and not is_door_open
	if should_muffle != was_muffled:
		was_muffled = should_muffle
		
		var tornado_bus_idx = AudioServer.get_bus_index("Tornado")
		AudioServer.set_bus_effect_enabled(tornado_bus_idx, 1, should_muffle)
		AudioServer.set_bus_effect_enabled(tornado_bus_idx, 2, should_muffle)
		
		var weather_bus_idx = AudioServer.get_bus_index("Weather")
		AudioServer.set_bus_effect_enabled(weather_bus_idx, 1, should_muffle)
		AudioServer.set_bus_effect_enabled(weather_bus_idx, 2, should_muffle)
