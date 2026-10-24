extends Node3D

@export var rain: GPUParticles3D
@export var mist: GPUParticles3D
@export var leaves: GPUParticles3D

func _process(_delta):
	global_position = GameManager.van_pos
	rain.global_position.y = GameManager.van_pos.y + 20
	mist.global_position.y = 2 if GameManager.van_pos.y > -1 else GameManager.van_pos.y
	leaves.global_position.y = GameManager.van_pos.y + 5.0
	
	# Debris/Mist moves towards the tornado
	
	var mist_mat = mist.process_material as ParticleProcessMaterial
	var leaves_mat = leaves.process_material as ParticleProcessMaterial
	
	if mist_mat:
		var local_tornado_pos = mist.to_local(GameManager.tornado_pos)
		var dir_to_tornado = Vector3.ZERO.direction_to(local_tornado_pos)
		
		mist_mat.direction = dir_to_tornado
		leaves_mat.direction = dir_to_tornado
