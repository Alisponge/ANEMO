extends Node
# This script is an Autoload which contains the variables, signals, and functions needed across scenes.

func _ready() -> void:
	game_over.connect(end_chase)
	
	# Discord Rich Presence
	
	presence.app_id = "1579509002784608289" # ANEMO Application ID (discord developer shit)
	add_child(presence)

func _process(delta: float) -> void:
	current_fps = Engine.get_frames_per_second()

# GARAGE

signal open_garage_door()
var garage_entry_state: String = "from_menu"
var diagnosis: int

# INVENTORY

signal place_item_and_remove()
signal pickup_item_and_remove(item: ItemData)
signal give_player(item: String)

var currently_held_item: ItemData
var money_balance: float

# PLAYER AND VAN INFORMATION

signal camera_shake_pulse(strength: float)
var player_pos: Vector3
var is_inside_van: bool
var right_hand_out: bool
var left_hand_out: bool

signal start_engine
signal stop_engine
var van_pos: Vector3
var van_rot: float # coderot? (DEGREES)
var engine_on: bool
var van_initial_ignition_state: bool = false

signal send_radio_message(message: String, sender: String)
signal display_message(message: String, sender: String)
signal message_end()

signal disable_electronics()

# UPGRADES

const UPGRADES: Dictionary = {
	"headlights": {
		"name": "Headlights",
		"save_key": "headlights_level",
		"unit": "lx",
		"explainer": "Increase headlight luminosity:",
		"levels": {
			1: 4.0,
			2: 7.0,
			3: 10.0,
			4: 14.0,
			5: 16.0,
		},
		"costs": {
			2: 50,
			3: 75,
			4: 100,
			5: 150
		},
	},
	"engine": {
		"name": "Engine",
		"save_key": "engine_level",
		"unit": "N",
		"explainer": "Increase engine force:",
		"levels": {
			1: 3500.0,
			2: 4000.0,
			3: 4500.0,
			4: 5000.0,
			5: 6000.0,
		},
		"costs": {
			2: 100,
			3: 200,
			4: 300,
			5: 400
		},
	},
	"radar": {
		"name": "Radar",
		"save_key": "radar_level",
		"unit": "s",
		"explainer": "Decrease radar scan time:",
		"levels": {
			1: 5.0,
			2: 4.0,
			3: 3.0,
			4: 2.0,
			5: 1.0,
		},
		"costs": {
			2: 25,
			3: 50,
			4: 75,
			5: 100
		},
	},
}

func get_upgrade_value(upgrade_id: String, level: int) -> float:
	var data: Dictionary = UPGRADES[upgrade_id]
	var max_level: int = data["levels"].size()
	return data["levels"][clampi(level, 1, max_level)]

func get_upgrade_preview(upgrade_id: String, current_level: int) -> String:
	var data: Dictionary = UPGRADES[upgrade_id]
	var levels: Dictionary = data["levels"]
	var unit: String = data["unit"]
	var current_val = levels[current_level]
	
	if not levels.has(current_level + 1):
		return str(current_val) + " " + unit + " (MAX)"
	
	var next_val = levels[current_level + 1]
	return data["explainer"] + " " + str(current_val) + " " + unit + " -> " + str(next_val) + " " + unit

# MISSION INFORMATION / PROCEDURES

signal toggle_task_state(state: bool, task: String)
signal update_task_number()
signal accepted_mission()
signal game_over(reason: String)

var death_reason: String

func end_chase(reason: String) -> void:
	print("DEATH: ", reason)
	GameManager.garage_entry_state = "from_mission_failure"
	
var current_mission_information: Dictionary = {
	"objective": "",
	"ef_estimate": "",
	"biome": "",
	"danger_rating": "",
	"base_pay": "",
	"tasks": []
}

var current_tornado: Dictionary = {
	"shape": "",
	"level": "",
	"centre_wind_speed": "",
	"width": ""
}

var collected_packets: Array = []
var tornado_pos: Vector3
signal print_mission_results
signal change_terminal_screen(screen: String)

signal raise_elevator
signal lower_elevator
var van_spawn_pos: Vector3

signal map_created(image: ImageTexture)
var current_map: ImageTexture
var radar_refresh_timer: float = 0.0

func set_map_texture(image: ImageTexture) -> void:
	current_map = image
	map_created.emit(image)

var map_max: float

# RICH PRESENCE

var presence := DiscordRichPresence.new()

# OTHER

var locked_into_monitor: bool = false
var current_fps: float
signal spawn_nearby_lightning
signal lightning(pos: Vector3)

var wind_speed: float
var pressure: float

# Van Health

var windscreen_health: float

var breakables = {
	"windshield": {
		"health": 1, # health is expressed as a float inbetween 1 and 0
		"endurance": 1, # endurance divides the damage by its value
		"damage_level": 0, # int between 0 and 3
		"broken": false # if broken, the part cannot be repaired
	},
	"hood": {
		"health": 1, # health is expressed as a float inbetween 1 and 0
		"endurance": 1, # endurance divides the damage by its value
		"damage_level": 0, # int between 0 and 3
		"broken": false # if broken, the part cannot be repaired
	}
}
