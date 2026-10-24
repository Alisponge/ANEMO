extends Node3D
class_name CircularDragComponent

@export var spin_sensitivity: float = 1.0
@export var invert_drag: bool = false
@export var max_cycles: int = 5

@export var van_base: Node3D 

var total_rotation_degrees: float = 0.0
var is_dragging: bool = false

var previous_angle: float = 0.0
var has_started_moving: bool = false

var local_transform: Transform3D
var local_plane: Plane

func _ready() -> void:
	if not van_base:
		van_base = get_parent().get_parent()
		
	if van_base:
		# 1. Store the crank's transform relative to the van
		local_transform = van_base.global_transform.affine_inverse() * global_transform
		# 2. Build the math plane completely in local space
		local_plane = Plane(local_transform.basis.z, local_transform.origin)

func start_interact() -> void:
	is_dragging = true
	has_started_moving = false

func stop_interact() -> void:
	is_dragging = false

func process_drag(_mouse_delta: Vector2) -> void:
	if not is_dragging: return
	
	var camera = get_viewport().get_camera_3d()
	if not camera or not van_base: return
	
	var screen_center = get_viewport().get_visible_rect().size / 2.0
	var ray_origin = camera.project_ray_origin(screen_center)
	var ray_dir = camera.project_ray_normal(screen_center)
	
	var local_ray_origin = van_base.to_local(ray_origin)
	var local_ray_dir = (van_base.global_transform.basis.inverse() * ray_dir).normalized()
	
	var local_hit = local_plane.intersects_ray(local_ray_origin, local_ray_dir)
	
	if local_hit != null:
		var crank_hit = local_transform.affine_inverse() * local_hit
		
		var current_angle = Vector2(crank_hit.x, crank_hit.y).angle()
		
		if not has_started_moving:
			previous_angle = current_angle
			has_started_moving = true
			return
			
		var delta_angle = angle_difference(previous_angle, current_angle)
		var degrees_moved = rad_to_deg(delta_angle) * spin_sensitivity
		
		if invert_drag:
			degrees_moved = -degrees_moved
			
		total_rotation_degrees += degrees_moved
		total_rotation_degrees = clamp(total_rotation_degrees, 0.0, max_cycles * 360.0)
		
		previous_angle = current_angle

func get_cycles() -> float:
	return total_rotation_degrees / 360.0
