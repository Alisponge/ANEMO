extends Node3D

@export var rain: GPUParticles3D
@export var mist: GPUParticles3D
@export var leaves: GPUParticles3D

func _process(delta):
	global_position.x = GameManager.player_pos.x
	global_position.z = GameManager.player_pos.z
	rain.global_position.y = GameManager.player_pos.y + 15
	
	# Debris/Mist moves towards the tornado
	
	var mist_mat = mist.process_material as ParticleProcessMaterial
	var leaves_mat = leaves.process_material as ParticleProcessMaterial
	
	if mist_mat:
		var local_tornado_pos = mist.to_local(GameManager.tornado_pos)
		var dir_to_tornado = Vector3.ZERO.direction_to(local_tornado_pos)
		
		mist_mat.direction = dir_to_tornado
		leaves_mat.direction = dir_to_tornado
