extends Node3D

func _ready() -> void:
	GameManager.presence.set_activity({"details": "Storm chasing in the " + str(GameManager.current_mission_information["biome"])}) # Discord Rich Presence
