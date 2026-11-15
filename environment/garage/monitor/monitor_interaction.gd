extends Area3D

@export var viewport: SubViewport
@export var screen_mesh: MeshInstance3D

@onready var col_shape = $CollisionShape3D

var viewport_size: Vector2
var monitor_size: Vector2

func _ready() -> void:
	viewport_size = viewport.size
	monitor_size = Vector2(col_shape.shape.size.x, col_shape.shape.size.z)

func _input_event(_camera: Camera3D, event: InputEvent, event_position: Vector3, _normal: Vector3, _shape_idx: int) -> void:
	if event is InputEventMouse:
		var local_pos = screen_mesh.to_local(event_position)
		var aabb = screen_mesh.get_aabb()
		
		var percent_x = (local_pos.x - aabb.position.x) / aabb.size.x
		var percent_y = (local_pos.z - aabb.position.z) / aabb.size.z
		
		var viewport_pos = Vector2(percent_x * viewport_size.x, percent_y * viewport_size.y)
		event.position = viewport_pos
		event.global_position = viewport_pos
		
		viewport.push_input(event)
