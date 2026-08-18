extends Area3D

var player_in_range: bool = false
var is_seated: bool = false
var player_node: CharacterBody3D

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	
func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		player_in_range = true
		player_node = body
		
func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player"):
		player_in_range = false
		player_node = null

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		if is_seated:
			stand_up()
		elif player_in_range:
			sit_down()

func sit_down() -> void:
	is_seated = true
	player_node.set_physics_process(false)
	
	player_node.global_position = Vector3(global_position.x, global_position.y + 0.6, global_position.z)
	
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	
func stand_up() -> void:
	is_seated = false
	player_node.set_physics_process(true)
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
