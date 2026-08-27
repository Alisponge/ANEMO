extends RigidBody3D

var timer: float = 0

func _physics_process(delta: float) -> void:
	if freeze:
		return
		
	if linear_velocity.length() < 0.3:
		timer += delta
		
		if timer >= 3.0:
			freeze = true
	
	else:
		timer = 0
