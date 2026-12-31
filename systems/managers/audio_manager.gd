extends Node

signal door_opened
signal door_closed
signal windshield_broken
signal windshield_repaired

const MUFFLED_BUSES := ["Tornado", "Weather"]

var is_door_open: bool = false
var is_windshield_broken: bool = false
var was_muffled: bool = false

func _ready() -> void:
	door_opened.connect(func(): is_door_open = true)
	door_closed.connect(func(): is_door_open = false)
	windshield_broken.connect(func(): is_windshield_broken = true)
	windshield_repaired.connect(func(): is_windshield_broken = false)
	_apply_muffle(false)

func _process(_delta: float) -> void:
	var is_cab_sealed: bool = not is_door_open and not is_windshield_broken
	var should_muffle: bool = GameManager.is_inside_van and is_cab_sealed

	if should_muffle != was_muffled:
		was_muffled = should_muffle
		_apply_muffle(should_muffle)

func _apply_muffle(enabled: bool) -> void:
	for bus_name in MUFFLED_BUSES:
		var bus_idx := AudioServer.get_bus_index(bus_name)
		if bus_idx != -1:
			AudioServer.set_bus_effect_enabled(bus_idx, 1, enabled)
			AudioServer.set_bus_effect_enabled(bus_idx, 2, enabled)
