extends Area3D

@export var viewport: SubViewport

@onready var col_shape = $CollisionShape3D

var viewport_size: Vector2
var monitor_size: Vector2

func _ready() -> void:
	viewport_size = viewport.size
	monitor_size = Vector2(col_shape.shape.size.x, col_shape.shape.size.y)

func _input_event(_camera: Camera3D, event: InputEvent, event_position: Vector3, _normal: Vector3, _shape_idx: int) -> void:
	if event is InputEventMouse:
		var local_pos = to_local(event_position)
		var percent_x = (local_pos.x / monitor_size.x) + 0.5
		var percent_y = 0.5 - (local_pos.y / monitor_size.y)
		
		var viewport_pos = Vector2(percent_x * viewport_size.x, percent_y * viewport_size.y)
		event.position = viewport_pos
		event.global_position = viewport_pos
		
		viewport.push_input(event)
