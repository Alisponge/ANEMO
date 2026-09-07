extends Node

signal door_opened
signal door_closed

func _ready() -> void:
	door_opened.connect(on_door_opened)
	door_closed.connect(on_door_closed)

func on_door_opened() -> void:
	var bus_idx = AudioServer.get_bus_index("Tornado")
	AudioServer.set_bus_effect_enabled(bus_idx, 1, false)
	AudioServer.set_bus_effect_enabled(bus_idx, 2, false)

func on_door_closed() -> void:
	if GameManager.is_inside_van == true:
		var bus_idx = AudioServer.get_bus_index("Tornado")
		AudioServer.set_bus_effect_enabled(bus_idx, 1, true)
		AudioServer.set_bus_effect_enabled(bus_idx, 2, true)
