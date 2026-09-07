extends VehicleBody3D

@export var max_engine_force: float = 300.0
@export var max_steering_angle: float = 0.4
@export var interior_exit_point: Node3D 
@export var steering_speed: float = 2.5

@export var electronics: Array[Node]

@onready var driver_camera: Camera3D = $driver_camera

var is_being_driven: bool = false
var current_driver: Node3D = null

var previous_velocity: Vector3 = Vector3.ZERO
var fatal_crash_threshold: float = 20.0

func _ready() -> void:
	GameManager.disable_electronics.connect(disable_electronics)
	GameManager.raise_elevator.emit()

func disable_electronics() -> void:
	for light in electronics:
		light.visible = false
		await get_tree().create_timer(randf_range(0.1, 0.2)).timeout
		light.visible = true
		await get_tree().create_timer(randf_range(0.1, 0.2)).timeout
		light.visible = false

func _physics_process(_delta):
	
	var current_velocity = linear_velocity
	var velocity_change = (previous_velocity - current_velocity).length()
	
	if velocity_change > fatal_crash_threshold:
		if GameManager.is_inside_van:
			GameManager.game_over.emit("Severe crash")
	
	previous_velocity = current_velocity
	
	GameManager.van_pos = self.global_position
	if is_being_driven:
		var steer_input = Input.get_axis("move_right", "move_left")
		var target_steering = steer_input * max_steering_angle
		
		var accel_input = Input.get_axis("move_down", "move_up")
		
		steering = move_toward(steering, target_steering, steering_speed * _delta)
		engine_force = accel_input * max_engine_force
	else:
		engine_force = 0.0
		steering = 0.0
		
		
	# Wind Forces
	var anemometer = get_tree().get_first_node_in_group("anemometer")
	var tornado = get_tree().get_first_node_in_group("tornado")
	
	if anemometer != null and tornado != null:
		var wind_direction = (tornado.global_position - global_position).normalized()
		var push_force: float = anemometer.current_wind_speed
		
		apply_central_force(wind_direction * push_force)
		
	# Extraction Logic
	
	if abs(global_position.x) > GameManager.map_max or abs(global_position.z) > GameManager.map_max:
		extract_to_garage()

func extract_to_garage() -> void:
	set_physics_process(false)
	print("ELEVATOR: Extraction")
	FadeTransition.transition_to_scene("res://environment/garage/garage.tscn")
 
func enter_seat(player_node: Node3D):
	
	GameManager.send_radio_message.emit("Message 1", "Test Sender")
	
	GameManager.send_radio_message.emit("Message 2", "Test Sender")
	
	current_driver = player_node
	is_being_driven = true
	
	if driver_camera.has_method("reset_view"):
		driver_camera.reset_view()
	
	player_node.set_physics_process(false)
	player_node.hide()
	
	var player_col = player_node.find_child("*CollisionShape3D*", true, false) as CollisionShape3D
	if player_col:
		player_col.disabled = true
		
	driver_camera.make_current()
	driver_camera.get_node("AudioListener3D").make_current()
	
	var player_listener = player_node.find_child("*AudioListener3D*", true, false)
	if player_listener:
		player_listener.clear_current()

func exit_seat():
	if not current_driver:
		return
	
	is_being_driven = false
	
	if interior_exit_point:
		current_driver.global_transform = interior_exit_point.global_transform
	else:
		current_driver.global_position = global_position + Vector3(0.0, 0.3, 0.0)
	
	current_driver.show()
	
	if "is_driving" in current_driver:
		current_driver.is_driving = false
	
	driver_camera.get_node("AudioListener3D").clear_current()
	
	var player_listener = current_driver.find_child("*AudioListener3D*", true, false)
	if player_listener:
		player_listener.make_current()
		
	var player_cam = current_driver.find_child("*Camera3D*", true, false) as Camera3D
	if player_cam:
		player_cam.make_current()
	
	var player_col = current_driver.find_child("*CollisionShape3D*", true, false) as CollisionShape3D
	if player_col:
		player_col.disabled = false
		
	current_driver.set_physics_process(true)
	current_driver = null


func _on_interior_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		GameManager.is_inside_van = true
		print("PLAYER: Entered van")


func _on_interior_body_exited(body: Node3D) -> void:
	if body is CharacterBody3D:
		GameManager.is_inside_van = false
		print("PLAYER: Exited van")
