extends Area3D

@export_category("General")
@export var van_area3d: Area3D
@export var pos_node: Node3D

var player_node: CharacterBody3D
var enter_pos

func _ready() -> void:
	player_node = get_tree().get_first_node_in_group("player")
	can_interact()

func interact(player: CharacterBody3D) -> void:
	player_node = player
	if not van_area3d.overlaps_body(player_node): jump_into_van()
		
func jump_into_van() -> void:
	print("VAN: Enter van")
	enter_pos = pos_node.global_position
	
	var tween = create_tween()
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.set_trans(Tween.TRANS_CUBIC)
	
	var drift_time: float = 1.0
	tween.tween_property(player_node, "global_position", enter_pos, drift_time)
	
	await tween.finished

func can_interact() -> bool:
	if not player_node: return true
	
	if van_area3d.overlaps_body(player_node): 
		return false
		
	else:
		return true

func _physics_process(delta: float) -> void:
	if not player_node: return
	
	if van_area3d.overlaps_body(player_node): 
		set_collision_layer_value(5, false)
	else:
		set_collision_layer_value(5, true)
