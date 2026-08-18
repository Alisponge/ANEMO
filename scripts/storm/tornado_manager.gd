extends Node3D

@export var tornado_speed: float = 5
@export var tornado_speed_variance: float = 2
@export var radius: int = 500

var targetPosition: Vector3

func _ready() -> void:
	add_to_group("tornado")
	targetPosition = _get_target_position()
	print("tornado.tscn instanciated")
	$Freight.play()

func _get_target_position():
	
	return Vector3(
		randf_range(-radius, radius),
		0,
		randf_range(-radius, radius)
	)

func _process(delta):
	var direction = targetPosition - global_position
	
	if direction.length() < 0.5:
		targetPosition = _get_target_position()
		return
	
	direction = direction.normalized()
	global_position += direction * tornado_speed * delta
