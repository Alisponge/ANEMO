extends Area3D

var van: VehicleBody3D = null
@export var lift_strength: float = 5000
var in_zone: bool = false
var object

func _on_body_entered(body: Node3D) -> void:
	if body is VehicleBody3D:
		object = body
		print("Tornado Manager: Van entering updraft region")
		in_zone = true
	if body is RigidBody3D and body.is_in_group("terrain_object"):
		object = body
		in_zone = true
		return

func _on_body_exited(body: Node3D) -> void:
	if body is VehicleBody3D:
		object = body
		print("Exiting updraft region")
		in_zone = false

func _physics_process(delta: float) -> void:
	if in_zone:
		print(object)
		object.apply_force(Vector3.UP * lift_strength)
		object.apply_force(Vector3.UP * lift_strength * 0.5)
