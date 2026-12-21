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
