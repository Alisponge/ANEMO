extends Area3D

@export_category("General")
@export var van_area3d: Area3D

var player_node

func _ready() -> void:
	player_node = get_tree().get_first_node_in_group("player")

func interact(player: CharacterBody3D) -> void:
	player.toggle_drive()

func can_interact() -> bool:
	if not player_node:
		return true
		
	if player_node.is_driving: 
		return false
	else:
		return true
