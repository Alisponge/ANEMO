extends Area3D

var van: VehicleBody3D = null

func _on_body_entered(body: Node3D) -> void:
	if body is VehicleBody3D:
		print("Lighting Manager: EMP on van")
		GameManager.disable_electronics.emit()
