extends Area3D

var van: VehicleBody3D = null
@export var lift_strength: float = 5000
var in_zone: bool = false

func _on_body_entered(body: Node3D) -> void:
	if body is VehicleBody3D:
		van = body
		print("Entering updraft region")
		in_zone = true

func _on_body_exited(body: Node3D) -> void:
	if body is VehicleBody3D:
		van = body
		print("Exiting updraft region")
		in_zone = false

func _physics_process(delta: float) -> void:
	if in_zone:
		van.apply_force(Vector3.UP * lift_strength)
		van.apply_force(Vector3.UP * lift_strength * 0.5)
