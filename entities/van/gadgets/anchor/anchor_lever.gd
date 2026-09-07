extends Node3D

@export var van: VehicleBody3D
@export var min_angle_deg: float = -30.0 # Unanchored
@export var max_angle_deg: float = 45.0 # Anchored
@export var default_mass: float = 1000.0
@export var anchor_mass: float = 100000.0

var lever_progress: float = 0.0
var is_dragging: bool = false
var is_anchored: bool = false
var drag_sensitivity: float = 0.005

func start_interact() -> void:
	is_dragging = true

func stop_interact() -> void:
	is_dragging = false

func process_drag(mouse_y_delta: float) -> void:
	if not van: return
	
	var van_speed: float = van.linear_velocity.length()
	var speed_clamped: float = clamp(van_speed, 0.0, 2.0)
	var resistance: float = remap(speed_clamped, 0.0, 2.0, 1.0, 0.05)
	
	# Apply resistance only when pulling down (positive Y)
	if mouse_y_delta > 0:
		lever_progress += mouse_y_delta * drag_sensitivity * resistance
	else:
		lever_progress += mouse_y_delta * drag_sensitivity
	
	lever_progress = clamp(lever_progress, 0.0, 1.0)
	rotation_degrees.x = lerp(min_angle_deg, max_angle_deg, lever_progress)
	
	# Toggle Anchors
	if lever_progress >= 1.0 and not is_anchored:
		is_anchored = true
		van.mass = anchor_mass
		van.linear_damp = 20.0
		van.angular_damp = 20.0
		print("ANCHOR: Anchored")
	elif lever_progress <= 0.0 and is_anchored:
		is_anchored = false
		van.mass = default_mass
		van.linear_damp = 0.0
		van.angular_damp = 0.0
		print("ANCHOR: Unanchored")

func _process(delta: float) -> void:
	if not is_dragging and lever_progress > 0.0 and lever_progress < 1.0:
		lever_progress = move_toward(lever_progress, 0.0, delta * 2.0)
		rotation_degrees.x = lerp(min_angle_deg, max_angle_deg, lever_progress)
