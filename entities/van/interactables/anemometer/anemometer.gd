extends CSGBox3D

@export var gauge_label: Label3D
@export var record_label: Label3D

@export var storm_radius: float = 50.0
@export var max_wind_speed: float = 150.0
@export var ambient_wind_speed: float = 10.0

@export var drag_component: Node3D

@export var l1: OmniLight3D
@export var l2: OmniLight3D
@export var l3: OmniLight3D

@export var l_mesh1: MeshInstance3D
@export var l_mesh2: MeshInstance3D
@export var l_mesh3: MeshInstance3D

@export var beep_sound: AudioStreamPlayer3D

var m1
var m2
var m3

var current_wind_speed: float = 0.0
var height_mode: int

var timer: float

func _ready() -> void:
	m1 = l_mesh1.get_active_material(0).duplicate()
	m2 = l_mesh2.get_active_material(0).duplicate()
	m3 = l_mesh3.get_active_material(0).duplicate()
	
	record_label.hide()

func set_height(mode) -> void:
	height_mode = mode

func set_lights(mode):
	match mode:
		0:
			l1.light_color = Color(47, 47, 47)
			l2.light_color = Color(47, 47, 47)
			l3.light_color = Color(47, 47, 47)
			
			m1.albedo_color = Color(47, 47, 47)
			m1.emission = Color(47, 47, 47)
			m2.albedo_color = Color(47, 47, 47)
			m2.emission = Color(47, 47, 47)
			m3.albedo_color = Color(47, 47, 47)
			m3.emission = Color(47, 47, 47)

			
		1:
			l1.light_color = Color(47, 200, 47)
			l2.light_color = Color(47, 47, 47)
			l3.light_color = Color(47, 47, 47)
			
			m1.albedo_color = Color(47, 200, 47)
			m1.emission = Color(47, 200, 47)
			m2.albedo_color = Color(47, 47, 47)
			m2.emission = Color(47, 47, 47)
			m3.albedo_color = Color(47, 47, 47)
			m3.emission = Color(47, 47, 47)

		2:
			l1.light_color = Color(47, 200, 47)
			l2.light_color = Color(47, 200, 47)
			l3.light_color = Color(47, 47, 47)
			
			m1.albedo_color = Color(47, 200, 47)
			m1.emission = Color(47, 200, 47)
			m2.albedo_color = Color(47, 200, 47)
			m2.emission = Color(47, 200, 47)
			m3.albedo_color = Color(47, 47, 47)
			m3.emission = Color(47, 47, 47)

		3:
			l1.light_color = Color(47, 200, 47)
			l2.light_color = Color(47, 200, 47)
			l3.light_color = Color(47, 200, 47)
			
			m1.albedo_color = Color(47, 200, 47)
			m1.emission = Color(47, 200, 47)
			m2.albedo_color = Color(47, 200, 47)
			m2.emission = Color(47, 200, 47)
			m3.albedo_color = Color(47, 200, 47)
			m3.emission = Color(47, 200, 47)


func _process(delta):
	
	current_wind_speed = get_wind_speed() # replace this later
	GameManager.wind_speed = get_wind_speed()
	
	var cycles = drag_component.get_cycles()
	
	if cycles == 0:
		set_lights(0)
		set_height(0)
	elif cycles > 1 and cycles < 2:
		set_lights(1)
		set_height(1)
	elif cycles > 2 and cycles < 2.75:
		set_lights(2)
		set_height(2)
	elif cycles > 2.75:
		set_lights(3)
		set_height(3)
	
	
	# Recording packets dependant on the height level
	
	var time_between_records = 12.0 / height_mode
	
	if time_between_records != null:
		timer += delta
	
		if timer > time_between_records:
			record_packet()
			timer = 0.0
	else:
		timer = 0.0

func on_interact():
	return

func flash_record_label():
	record_label.show()
	await get_tree().create_timer(0.5).timeout
	record_label.hide()

func task_check() -> void:
	GameManager.toggle_task_state.emit(true, "RECORD WIND SPEEDS") #  old
	var v_pos = GameManager.van_pos
	var t_pos = GameManager.tornado_pos
	var dist = v_pos.distance_to(t_pos)
	
	for task in GameManager.current_mission_information["tasks"]:
		if task["type"] != "w":
			continue
			
		match task["name"]:
			"MEASURE AMBIENT WIND SPEED":
				if dist > 500:
					task["current_number"] += 1
			"MEASURE WIND SPEED AT 250M":
				if dist > 200 and dist < 300:
					task["current_number"] += 1
			"MEASURE WIND SPEED AT 100M":
				if dist < 125:
					task["current_number"] += 1
		
		if task["current_number"] >= task["number"]:
			print("current number: " + str(task["current_number"]))
			GameManager.toggle_task_state.emit(true, task["name"])
		
		GameManager.update_task_number.emit()

func get_wind_speed() -> float:
	var tornado = get_tree().get_nodes_in_group("tornado")
	
	if tornado.size() > 0:
		var active_tornado = tornado[0]
		var distance = global_position.distance_to(active_tornado.global_position)
		
		var proximity_factor = 1.0 - clamp(distance / storm_radius, 0.0, 1.0)
		
		var wind_speed = lerp(ambient_wind_speed, max_wind_speed, proximity_factor)
		
		var noise = randf_range(-5.0, 5.0) * proximity_factor
		current_wind_speed = wind_speed + noise
	else:
		current_wind_speed = ambient_wind_speed
	
	return current_wind_speed
	

func record_packet():
	
	gauge_label.text = "RECORDING \n" + str(round(current_wind_speed)) + " MPH"
	
	task_check()
	
	beep_sound.play()
	
	var anemometer = get_tree().get_first_node_in_group("anemometer")
	
	if anemometer != null:
		append_packet("wind_speed", str(snapped(get_wind_speed(), 0.01)))
		
	flash_record_label()

func append_packet(data_type: String, value: String):
	var new_packet: Dictionary = {
		"data_type": data_type,
		"value": value
	}
	GameManager.collected_packets.append(new_packet)
