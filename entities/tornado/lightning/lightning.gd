@tool

extends Node3D

@export var generate_new_strike: bool = false:
	set(value):
		if value:
			generate_new_strike = false
			if is_inside_tree():
				draw_lightning(generate_strike())
			
@export var mesh_instance: MeshInstance3D
@export var lightning_material: StandardMaterial3D
@export var audio: AudioStreamPlayer3D
@export var height: int = 300
@export var light: OmniLight3D

var starting_point

func _ready() -> void:
	
	if Engine.is_editor_hint():
		return
	
	await get_tree().process_frame
	
	
	starting_point = Vector3(0, height, 0)
	
	draw_lightning(generate_strike())
	
	var cam = get_viewport().get_camera_3d()
	var listener_pos = cam.global_position if cam else GameManager.player_pos
	
	var flat_dist = Vector2(listener_pos.x, listener_pos.z).distance_to(Vector2(global_position.x, global_position.z))
	
	var travel_time = clamp(flat_dist / 850.0, 0.0, 1.5) # Clamps max sound delay at 1.5 seconds
	
	get_tree().create_timer(travel_time).timeout.connect(play_thunder)
	GameManager.lightning.emit(Vector3(global_position.x, 0, global_position.z))
	
	for i in range(randi_range(2, 6)):
		mesh_instance.visible = true
		light.visible = true
		await get_tree().create_timer(randf_range(0.01, 0.03)).timeout
		
		mesh_instance.visible = false
		light.visible = false
		await get_tree().create_timer(randf_range(0.01, 0.02)).timeout
	
	mesh_instance.visible = false
	light.visible = false
	

func play_thunder() -> void:
	audio.play()
	await audio.finished
	queue_free()
	
func draw_lightning(segments: Array) -> void:
	var immediate_mesh = ImmediateMesh.new()
	mesh_instance.mesh = immediate_mesh
	
	immediate_mesh.surface_begin(Mesh.PRIMITIVE_LINES, lightning_material)
	
	for segment in segments:
			var brightness: float
			
			if segment.distance == 0:
				brightness = 1.0
				var line_color = Color(1.0, 1.0, 1.0, brightness)
				
				immediate_mesh.surface_set_color(line_color)
				immediate_mesh.surface_add_vertex(segment.start_point)
				immediate_mesh.surface_set_color(line_color)
				immediate_mesh.surface_add_vertex(segment.end_point)
				
				for j in range(3):
					var offset = Vector3(randf_range(-0.5, 0.5), 0, randf_range(-0.5, 0.5))
					
					immediate_mesh.surface_set_color(line_color)
					immediate_mesh.surface_add_vertex(segment.start_point + offset)
					immediate_mesh.surface_set_color(line_color)
					immediate_mesh.surface_add_vertex(segment.end_point + offset)
					
			else:
				brightness = 0.05 
				var line_color = Color(1.0, 1.0, 1.0, brightness)
				
				immediate_mesh.surface_set_color(line_color)
				immediate_mesh.surface_add_vertex(segment.start_point)
				immediate_mesh.surface_set_color(line_color)
				immediate_mesh.surface_add_vertex(segment.end_point)
	
	immediate_mesh.surface_end()
	
func generate_strike():
	var strike_segments: Array = []
	
	var active_points: Array = [{"point": starting_point, "distance": 0}]
	
	while active_points.size() > 0:
		var next_active_points: Array = []
		
		for data in active_points:
			var new_branches = branch(data.point, data.distance)
			
			for b in new_branches:
				strike_segments.append(b)
				
				if not b.final_branch:
					next_active_points.append({"point": b.end_point, "distance": b.distance})
					
		active_points = next_active_points
	
	return strike_segments

func branch(current_point: Vector3, current_distance: int) -> Array:
	var new_branches: Array = []
	var branch_num: int
	
	if current_point.y > float((height/2)):
		
		# 50% chance for no branch in the top half
		# 40% chance for two branches in the top half
		# 10% chance for three branches in the top half
		
		var r_int = randi_range(0, 10)
		if r_int < 5:
			branch_num = 1
		elif r_int < 9:
			branch_num = 2
		else:
			branch_num = 3
	
	else:
		
		# 58% chance for no branch in the bottom half
		# 40% chance for two branches in the bottom half
		# 2% chance for three branches in the bottom half
		
		var r_int = randi_range(0, 100)
		if r_int < 58:
			branch_num = 1
		elif r_int < 98:
			branch_num = 2
		else:
			branch_num = 3
			
	
	for i in range(branch_num):
		
		# When branching, the max angle is 90 degrees
		# 80% chance to be less than 45 degrees
		# 18% chance to be less than 60 degrees
		# 1.8% chance to be less than 75 degrees
		# 0.2% chance to be less than 90 degrees
	
		var r_int = randi_range(0, 1000)
		var angle: float
		if r_int < 800:
			angle = randf_range(0, 45) * [1, -1].pick_random()
		elif r_int < 980:
			angle = randf_range(45, 60) * [1, -1].pick_random()
		elif r_int < 998:
			angle = randf_range(60, 75) * [1, -1].pick_random()
		else:
			angle = randf_range(75, 90) * [1, -1].pick_random()
		
		# Steps are 25 - 50 metres (very important to be randomized for each branch)
		
		var step_length = randf_range(25, 50)
		
		var direction = Vector3.DOWN.rotated(Vector3.FORWARD, deg_to_rad(angle))
		var random_spin = randf_range(0.0, TAU)
		direction = direction.rotated(Vector3.UP, random_spin)
		
		var end_point = current_point + (direction * step_length)
		
		var final_branch = true if end_point.y <= 75 else false
		
		var branch_distance = current_distance
		if i > 0:
			branch_distance += 1
		if branch_distance >= 4:
			continue
			
		if final_branch and branch_distance == 0:
			end_point.y = 0.0
		
		if branch_distance > 0 and not final_branch:
			if randi_range(0, 100) < 25:
				final_branch = true
		
		var new_branch = {
			"start_point": current_point,
			"end_point": end_point,
			"final_branch": final_branch,
			"distance": branch_distance
		}
		
		new_branches.append(new_branch)
	
	return new_branches
	
	# Steps are 25 - 50 metres (very important to be randomized for each branch)
	# At 50 metres, stop stepping and the closest bolt to the ground
	
