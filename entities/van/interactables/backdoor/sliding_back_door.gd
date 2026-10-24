extends Node3D

@export var travel_distance: float = 1.8 

@onready var drag_component = $LinearDragComponent

var initial_y: float = 0.0
var is_open: bool = false

func _ready() -> void:
	initial_y = position.y

func _process(delta: float) -> void:
	if not drag_component: return
	
	if not drag_component.is_dragging and drag_component.progress > 0.0 and drag_component.progress < 1.0:
		drag_component.progress = move_toward(drag_component.progress, 0.0, delta * 2.0)
	
	position.y = lerp(initial_y, initial_y + travel_distance, drag_component.progress)
	
	check_door_state()

func check_door_state() -> void:
	if drag_component.progress != 0 and not is_open:
		is_open = true
		print("Van: Backdoor open")
		AudioManager.door_opened.emit()
		
	elif drag_component.progress <= 0.05 and is_open:
		is_open = false
		print("Van: Backdoor closed")
		AudioManager.door_closed.emit()
