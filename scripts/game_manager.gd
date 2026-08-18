extends Node
# This script is an Autoload which contains the variables needed across scenes.

var current_mission_information: Dictionary = {
	"objective": "",
	"ef_estimate": "",
	"biome": "",
}

var current_tornado: Dictionary = {
	"type": "",
	"ef_rating": "",
	"center_wind_speed": "",
	"width": ""
}

var collected_packets: Array = []
