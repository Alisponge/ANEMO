extends Node3D

@onready var drag_component = $CircularDragComponent

func _process(_delta: float) -> void:
	if not drag_component: return
	
	rotation_degrees.z = drag_component.total_rotation_degrees
	
	var current_cycles = drag_component.get_cycles()
