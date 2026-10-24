extends Node
# This script is an Autoload which contains the variables, signals, and functions needed across scenes.

func _ready() -> void:
	Engine.max_fps = 90
	game_over.connect(end_chase)

# GLOBAL SAVES!! e.g. MONEY

var money_balance: float

# Diagnosis

var diagnosis: int

# Mission

signal accepted_mission()

# Player

var player_pos: Vector3
var is_inside_van: bool

# # Death

signal game_over(reason: String)

func end_chase(reason: String) -> void:
	print("DEATH: ", reason)
	FadeTransition.transition_to_scene("scenes/garage.tscn")

# Tornado

var tornado_pos: Vector3

var current_mission_information: Dictionary = {
	"objective": "",
	"ef_estimate": "",
	"biome": "",
	"danger_rating": "",
	"base_pay": ""
}

var current_tornado: Dictionary = {
	"shape": "",
	"level": "",
	"centre_wind_speed": "",
	"width": ""
}

var collected_packets: Array = []

# Van

var van_pos: Vector3
var engine_on: bool
signal start_engine
signal stop_engine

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

var map_max: float

# Settings

# Debug

# # Weather

signal spawn_nearby_lightning
