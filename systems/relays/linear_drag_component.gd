extends Node3D
class_name LinearDragComponent

@export var drag_sensitivity: float = 0.005
@export var is_vertical: bool = true
@export var invert_drag: bool

var progress: float = 0.0
var is_dragging: bool = false

func start_interact() -> void:
	is_dragging = true

func stop_interact() -> void:
	is_dragging = false

func process_drag(mouse_delta: Vector2) -> void:
	if not is_dragging: return
	
	var movement = mouse_delta.y if is_vertical else mouse_delta.x
	
	if invert_drag:
		movement = -movement
	
	progress = clamp(progress + (movement * drag_sensitivity), 0.0, 1.0)
