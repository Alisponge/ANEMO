extends Node3D

@export var travel_distance: float = 1.8

@onready var drag_component = $LinearDragComponent

@export_category("Velocities / Accelerations")
@export var initial_drop_speed: float = 0.4
@export var drop_acceleration: float = 6.5

@export_category("Audio")
@export var door_thud: AudioStreamPlayer3D
@export var door_falling: AudioStreamPlayer3D
@export var num_door_slide_noises: float # The amount of times the door can make the shutter noise whilst falling from 1.0 to 0.0

var initial_y: float = 0.0
var is_open: bool = false
var current_speed: float = 0.0
var last_played_notch: int = 0

func _ready() -> void:
	initial_y = position.y
	if drag_component:
		drag_component.progress = 0.0
	is_open = false
	
	await get_tree().process_frame
	print(name, " -> Emitting door_closed")
	AudioManager.door_closed.emit()

func _process(delta: float) -> void:
	if not drag_component: return # Null safety
	
	# Drop checker
	
	if not drag_component.is_dragging and drag_component.progress > 0.0 and drag_component.progress < 1.0: # If falling
		current_speed *= exp(drop_acceleration * delta) # Acceleration
		drag_component.progress = move_toward(drag_component.progress, 0.0, current_speed * delta)
	else:
		current_speed = initial_drop_speed
	
	var current_notch: int = floori(drag_component.progress * num_door_slide_noises)
	
	if current_notch != last_played_notch:
		door_falling.play()
		last_played_notch = current_notch
		
		if current_notch == 0:
			door_thud.volume_linear = clamp(remap(current_speed, 0.0, 5.5, 0.0, 1.0), 0.0, 1.0)
			print(door_thud.volume_linear)
			door_thud.play()
			GameManager.camera_shake_pulse.emit(current_speed / 20)
			
	
	# Position changer
	
	position.y = lerp(initial_y, initial_y + travel_distance, drag_component.progress)
	
	check_door_state()

func check_door_state() -> void:
	if drag_component.progress > 0.015 and not is_open:
		is_open = true
		AudioManager.door_opened.emit()
		
	elif drag_component.progress <= 0.015 and is_open:
		is_open = false
		AudioManager.door_closed.emit()
