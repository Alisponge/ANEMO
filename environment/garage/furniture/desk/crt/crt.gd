# This script flickers the material of the screen between emitting and not emitting

extends Node3D

@export_category("Settings and Meshes")
@export var does_flicker: bool = false
@export var flicker_time_period: float = 1.0
@export var mesh: MeshInstance3D
@export var light: SpotLight3D

var screen_mat
var timer: float = 0.0
var rand_time: float = 1.0
var is_flickering: bool = false

func _ready() -> void:
	screen_mat = mesh.get_active_material(1).duplicate()
	mesh.set_surface_override_material(1, screen_mat)
	
	screen_mat.emission_enabled = true
	
	screen_mat.emission_energy_multiplier = 2.5
	screen_mat.emission = Color(0.1, 0.1, 0.1)

func _process(delta: float) -> void:
	
	if does_flicker and not is_flickering:
		timer += delta
		
		if timer >= rand_time:
			
			is_flickering = true
			
			for i in range(randi_range(1, 5)):
				
				light.hide()
				
				screen_mat.emission_energy_multiplier = 0.0
				screen_mat.emission = Color(0, 0, 0)
				
				await get_tree().create_timer(0.04).timeout
				
				light.show()
				
				screen_mat.emission_energy_multiplier = 2.5
				screen_mat.emission = Color(0.1, 0.1, 0.1)
			
			timer = 0.0
			rand_time = flicker_time_period + randf_range(-0.5, 1)
			is_flickering = false
