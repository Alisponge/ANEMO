extends VehicleBody3D

@export var max_engine_force: float = 300.0
@export var max_steering_angle: float = 0.4

@onready var driver_camera: Camera3D = $driver_camera

var is_being_driven: bool = false
var current_driver: Node3D = null

func _physics_process(delta):
	if is_being_driven:
		var steer_input = Input.get_axis("ui_right", "ui_left")
		var accel_input = Input.get_axis("ui_down", "ui_up")
		
		steering = steer_input * max_steering_angle
		engine_force = accel_input * max_engine_force
	else:
		engine_force = 0.0
		steering = 0.0
		
	# Wind Forces
	
	var anemometer = get_tree().get_first_node_in_group("anemometer")
	if anemometer != null:
		var wind_direction: Vector3 = Vector3.RIGHT
		var push_force: float = anemometer.current_wind_speed
		
		apply_central_force(wind_direction * push_force)

func enter_seat(player_node: Node3D):
	current_driver = player_node
	is_being_driven = true
	
	player_node.set_physics_process(false)
	player_node.hide()
	
	var player_col = player_node.get_node_or_null("CollisionShape3D")
	if player_col:
		player_col.disabled = true
		
	driver_camera.make_current()

func exit_seat():
	if not current_driver:
		return
	
	is_being_driven = false
	
	current_driver.global_position = global_position + Vector3(0.0, 0.3, 0.0)
	current_driver.show()
	
	if "is_driving" in current_driver:
		current_driver.is_driving = false
	
	var player_col = current_driver.get_node_or_null("CollisionShape3D")
	if player_col:
		player_col.disabled = false
	
	var player_cam = current_driver.get_node_or_null("Camera3D")
	if player_cam:
		player_cam.make_current()
		
	current_driver.set_physics_process(true)
	current_driver = null

func _unhandled_input(event):
	if is_being_driven and event.is_action_pressed("drive"):
		exit_seat()
