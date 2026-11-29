extends Node3D

@export var van: VehicleBody3D
@export var min_angle_deg: float = 0 # Unanchored
@export var max_angle_deg: float = 80.0 # Anchored
@export var default_mass: float = 1000.0
@export var anchor_mass: float = 100000.0

@onready var drag_component = $Pivot/LinearDragComponent
@onready var pivot: Node3D = $Pivot

var lever_progress: float = 0.0
var is_anchored: bool = false

func _process(delta: float) -> void:
	if not van or not drag_component: return
	
	if drag_component.is_dragging:
		

		var van_speed: float = van.linear_velocity.length()
		var speed_clamped: float = clamp(van_speed, 0.0, 2.0)
		var resistance: float = remap(speed_clamped, 0.0, 2.0, 1.0, 0.05)
		
		if drag_component.progress > lever_progress:
			lever_progress = move_toward(lever_progress, drag_component.progress, delta * 3.0 * resistance)
		else:
			lever_progress = move_toward(lever_progress, drag_component.progress, delta * 5.0)
			
		update_lever_rotation()
		check_anchor_state()
		
	elif not drag_component.is_dragging:
		
		if is_anchored and lever_progress < 1.0:
			lever_progress = move_toward(lever_progress, 1.0, delta * 2.0)

		elif not is_anchored and lever_progress > 0.0:
			lever_progress = move_toward(lever_progress, 0.0, delta * 2.0)
			
		drag_component.progress = lever_progress 
		update_lever_rotation()
		check_anchor_state()

func update_lever_rotation() -> void:
	pivot.rotation_degrees.x = lerp(min_angle_deg, max_angle_deg, lever_progress)

func check_anchor_state() -> void:
	if lever_progress >= 0.95 and not is_anchored:
		is_anchored = true
		van.linear_damp = 20.0
		van.angular_damp = 20.0
		van.set_meta("is_anchored", true)
		print("ANCHOR: Anchored")
	elif lever_progress < 0.95 and is_anchored:
		is_anchored = false
		van.linear_damp = 0.0
		van.angular_damp = 0.0
		van.set_meta("is_anchored", false)
		print("ANCHOR: Unanchored")
