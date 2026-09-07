extends MeshInstance3D

@export var spin_speed: float = 0.2

func _process(delta: float) -> void:
	self.rotation.y += spin_speed * delta
