extends Node
# This script is an Autoload which contains the variables, signals, and functions needed across scenes.

func _ready() -> void:
	game_over.connect(end_chase)

func _process(delta: float) -> void:
	current_fps = Engine.get_frames_per_second()

# Garage

var garage_entry_state: String = "from_menu"
signal open_garage_door()

# Inventory

signal place_item_and_remove()
signal pickup_item_and_remove(item: ItemData)
signal give_player(item: String)

var currently_held_item: ItemData

# GLOBAL SAVES!! e.g. MONEY

var money_balance: float

# Diagnosis

var diagnosis: int

# Mission

signal accepted_mission()

# Tasks

signal toggle_task_state(state: bool, task: String)
signal update_task_number()

# Player

var player_pos: Vector3
var is_inside_van: bool
signal camera_shake_pulse(strength: float)
var right_hand_out: bool
var left_hand_out: bool

# # Death

signal game_over(reason: String)
var death_reason: String

func end_chase(reason: String) -> void:
	print("DEATH: ", reason)
	GameManager.garage_entry_state = "from_mission_failure"

# Tornado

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

# Van

var van_pos: Vector3
var engine_on: bool
signal start_engine
signal stop_engine
var van_initial_ignition_state: bool = false

# # Extraction

signal raise_elevator
signal lower_elevator
var van_spawn_pos: Vector3

# # Radio

signal send_radio_message(message: String, sender: String)
signal display_message(message: String, sender: String)
signal message_end()

# Weather

signal disable_electronics()

# Map size

signal map_created
var map_max: float

# Monitor

var locked_into_monitor: bool = false

# Settings

# Debug

var current_fps: float

# # Weather

signal spawn_nearby_lightning
