extends Node3D

@export var stick_node: MeshInstance3D
@export var van: VehicleBody3D

@export var park_pos: float = -0.2
@export var reverse_pos: float = 0.0
@export var drive_pos: float = 0.2

@onready var drag_component = $Stick/LinearDragComponent 

var current_gear: String = "Park"

func _ready() -> void:
	if stick_node:
		stick_node.position.z = park_pos
		check_gear_state()

func _process(delta: float) -> void:
	if not stick_node or not drag_component: return
	
	if drag_component.is_dragging:
		var target_z = lerp(park_pos, drive_pos, drag_component.progress)
		stick_node.position.z = target_z
	else:
		drag_component.progress = snapped(drag_component.progress, 0.5)
		
		var snapped_z = lerp(park_pos, drive_pos, drag_component.progress)
		stick_node.position.z = lerp(stick_node.position.z, snapped_z, delta * 15.0)
		
		check_gear_state()

func check_gear_state() -> void:
	var new_gear = ""
	
	if drag_component.progress == 0.0:
		new_gear = "Park"
	elif drag_component.progress == 0.5:
		new_gear = "Reverse"
	elif drag_component.progress == 1.0:
		new_gear = "Drive"
		
	if new_gear != "" and new_gear != current_gear:
		current_gear = new_gear
		print("Gears: Shifted into ", current_gear)
		if van:
			van.current_gear = current_gear
