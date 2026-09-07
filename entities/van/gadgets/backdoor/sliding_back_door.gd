extends Node3D

@export var travel_distance: float = 1.8 
@export var drag_speed: float = 1.1
var initial_y: float = 0.0

var drag_progress: float = 0.0
var is_dragging: bool = false
var is_open: bool = false

func _ready() -> void:
	initial_y = position.y

func start_interact() -> void:
	is_dragging = true

func stop_interact() -> void:
	is_dragging = false

func process_drag(mouse_y_delta: float) -> void:
	
	var physical_movement: float = mouse_y_delta * GameManager.sensitivity * drag_speed
	drag_progress -= physical_movement / travel_distance
	drag_progress = clamp(drag_progress, 0.0, 1.0)
	
	position.y = initial_y + (travel_distance * drag_progress)
	
	if drag_progress >= 1.0 and not is_open:
		is_open = true
		print("Van: Backdoor open")
	elif drag_progress <= 0.0 and is_open:
		is_open = false
		print("Van: Backdoor closed")

func _process(delta: float) -> void:
	if not is_dragging and drag_progress > 0.0 and drag_progress < 1.0:
		drag_progress = move_toward(drag_progress, 0.0, delta * 2.0)
		position.y = initial_y + (travel_distance * drag_progress)
	if drag_progress > 0:
		AudioManager.door_opened.emit()
	elif drag_progress == 0:
		AudioManager.door_closed.emit()
