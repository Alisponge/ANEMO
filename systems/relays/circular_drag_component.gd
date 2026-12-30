extends Node3D
class_name CircularDragComponent

enum SpinAxis { X, Y, Z }

@export var spin_axis: SpinAxis = SpinAxis.Z
@export var max_cycles: float = 5.0
@export var spin_sensitivity: float = 1.0
@export var invert_drag: bool = false  # Flips whether clockwise opens or closes
@export var flip_visual: bool = false  # Flips which way the 3D pivot spins

const WHEEL_RADIUS_PX := 60.0
const DEADZONE_PX := 15.0

var total_rotation_degrees: float = 0.0
var is_dragging: bool = false

var _pivot: Node3D
var _start_basis: Basis
var _start_scale: Vector3

var _mouse_dot: Vector2 = Vector2.ZERO
var _last_angle: float = 0.0
var _has_angle: bool = false

func _ready() -> void:
	_pivot = get_parent() as Node3D
	if _pivot:
		_start_basis = _pivot.transform.basis.orthonormalized()
		_start_scale = _pivot.scale

func start_interact() -> void:
	is_dragging = true
	_mouse_dot = Vector2.ZERO
	_has_angle = false

func stop_interact() -> void:
	is_dragging = false
	_has_angle = false

func process_drag(mouse_delta: Vector2) -> void:
	if not is_dragging:
		return

	# 1. Move the invisible dot with the mouse, keeping it riding the circle rim
	_mouse_dot += mouse_delta
	var dist := _mouse_dot.length()

	if dist < DEADZONE_PX:
		_has_angle = false
		return

	if dist > WHEEL_RADIUS_PX:
		_mouse_dot = _mouse_dot.normalized() * WHEEL_RADIUS_PX

	# 2. Measure how many degrees the dot moved around the circle
	var current_angle := _mouse_dot.angle()
	if not _has_angle:
		_last_angle = current_angle
		_has_angle = true
		return

	var delta_angle := angle_difference(_last_angle, current_angle)
	_last_angle = current_angle

	# Ignore sudden 180-degree jumps if the mouse slashes across the middle
	if absf(delta_angle) > PI * 0.45:
		return

	var degrees_moved := rad_to_deg(delta_angle) * spin_sensitivity
	if invert_drag:
		degrees_moved = -degrees_moved

	total_rotation_degrees = clampf(total_rotation_degrees + degrees_moved, 0.0, max_cycles * 360.0)

	# 3. Rotate the parent Pivot node directly
	_rotate_pivot()

func _rotate_pivot() -> void:
	if not _pivot:
		return

	var angle_rad := deg_to_rad(-total_rotation_degrees if flip_visual else total_rotation_degrees)
	var axis := Vector3.BACK
	match spin_axis:
		SpinAxis.X: axis = Vector3.RIGHT
		SpinAxis.Y: axis = Vector3.UP
		SpinAxis.Z: axis = Vector3.BACK

	_pivot.transform.basis = (_start_basis * Basis(axis, angle_rad)).scaled_local(_start_scale)

func get_cycles() -> float:
	return total_rotation_degrees / 360.0

func get_progress() -> float:
	if max_cycles <= 0.0:
		return 0.0
	return total_rotation_degrees / (max_cycles * 360.0)
