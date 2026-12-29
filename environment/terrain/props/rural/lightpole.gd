extends Area3D

@export var broken_pole_scene: PackedScene
@export var pole_mesh: MeshInstance3D
@export var light: Light3D
@export var static_collider: CollisionShape3D
@export var light_sparks: GPUParticles3D

var is_uprooted: bool = false

func detach_from_terrain() -> void:
	if is_uprooted:
		return
	
	# Flicker rapidly
	
	if light:
		light.light_color = Color(0.2, 0.85, 1.0)
		light.light_energy = 15.0 #
		var tween := light.create_tween()
		tween.tween_property(light, "light_energy", 0.0, 0.18)
		tween.tween_callback(light.hide)
	
	# Sparks
	
	if light_sparks:
		light_sparks.restart()
	
	is_uprooted = true

	var broken := broken_pole_scene.instantiate() as RigidBody3D
	get_tree().current_scene.add_child(broken)
	broken.global_transform = pole_mesh.global_transform

	pole_mesh.queue_free()

	if static_collider:
		static_collider.set_deferred("disabled", true)

	queue_free()
