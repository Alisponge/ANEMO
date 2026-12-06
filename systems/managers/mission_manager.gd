extends Node

@export var map_texture: Texture2D
@export var map_display: Control
@export var h_container: HBoxContainer
@export var info_panel: PanelContainer
@export var time_label: Label

@export_category("Biome Colours")
@export var great_plains_colour: Color =Color("#3a761e")
@export var coastline_colour: Color =Color("#c8a533")

@export_category("Labels")
@export var csml: Label # Curret selected mission label / Map info
@export var mil: Label # Map info label

var current_missions: Array
var time_h: int = 1
var time_m: int =  15
var time_s: float = 10.0

func _ready() -> void:
	
	# Four completely random missions
	
	var image = map_texture.get_image()
	var width = image.get_width()
	var height = image.get_height()
	
	var missions: Array = make_missions("r", 4)
	
	mil.text = "CURRENT ACTIVE MISSIONS: " + str(len(missions))
	
	for mission in missions:
		
		# Flat button

		var found = false
		var spawn_pos = Vector2.ZERO
		var attempts = 0
		var biome = mission["biome"]
		var biome_colour
		
		match biome:
			"Great Plains": biome_colour = great_plains_colour
			"Coastline": biome_colour = coastline_colour
			
			
		print("biome: " + str(biome))
		
		while not found and attempts < 1000:
			var rand_x = randi_range(0, width - 1)
			var rand_y = randi_range(0, height - 1)
			var pixel = image.get_pixel(rand_x, rand_y)
			
			if Vector3(pixel.r, pixel.g, pixel.b).distance_to(Vector3(biome_colour.r, biome_colour.g, biome_colour.b)) < 0.05:
				spawn_pos = Vector2(rand_x, rand_y)
				found = true
			
			attempts += 1
			
		if found:
			var t_node = Button.new() 
			var style = StyleBoxFlat.new()
			
			style.bg_color = Color.BLACK
			style.corner_radius_top_left = 10
			style.corner_radius_top_right = 10
			style.corner_radius_bottom_right = 10
			style.corner_radius_bottom_left = 10
			style.anti_aliasing = false
			
			t_node.add_theme_stylebox_override("normal", style)
			t_node.add_theme_stylebox_override("hover", style)
			t_node.add_theme_stylebox_override("pressed", style)
			t_node.custom_minimum_size = Vector2(16, 16)
			t_node.size = Vector2(16, 16)
			
			t_node.pressed.connect(_on_mission_button_pressed.bind(mission))
			
			t_node.mouse_entered.connect(_on_tornado_hover.bind(mission, t_node))
			t_node.mouse_exited.connect(_on_tornado_unhover)
			
			var scale_x = map_display.size.x / float(width)
			var scale_y = map_display.size.y / float(height)
			var scaled_pos = Vector2(spawn_pos.x * scale_x, spawn_pos.y * scale_y)
			
			map_display.add_child(t_node)
			t_node.position = scaled_pos - (t_node.custom_minimum_size / 2.0)
		else:
			print("Could not find place to put it")

func make_tasks(biome: String, amount: int) -> Array[Dictionary]: # amount = the number of tasks
	var tasks: Array[Dictionary] = []
	
	# is_w and is_v etc are for checking if a task of that type has been generated yet.
	var is_w: bool = false
	var is_v: bool = false
	
	for n in amount:
		
		var task
		var found: bool = false
		var attempts: int = 0
		
		if biome == "Great Plains":
			while found == false and attempts < 100: # needs work because it doesnt do anything if the number of attemps is over 100
				task = great_plains_tasks[randi_range(0, len(great_plains_tasks) - 1)]
				
				match task["type"]:
					"w": 
						if is_w:
							attempts += 1
							continue
						else:
							is_w = true
							found = true
					"v": 
						if is_v:
							attempts += 1
							continue
						else:
							is_v = true
							found = true
				
			tasks.append(task)
		else:
			print("MISSION TASK GENERATION: Unrecognised biome")
			return []
	return tasks

var new_task = {
			"name": "",
			"value": 0,
			"type": "",
			"number": 1, # The amount of times that the requirement must be complete
			"current_number": 0,
			"completed": false
		}

func create_task(t_name: String, t_value: float, t_type: String, t_num: int) -> Dictionary: # for type, w = wind speed, v = video
	var task: Dictionary = new_task.duplicate()
	task["name"] = t_name
	task["value"] = t_value
	task["type"] = t_type
	task["number"] = t_num
	return task

var great_plains_tasks: Array = [create_task("MEASURE AMBIENT WIND SPEED", 10, "w", 10), create_task("MEASURE WIND SPEED AT 250M", 20, "w", 5), create_task("MEASURE WIND SPEED AT 100M", 50, "w", 3), create_task("TAKE VIDEO OF DAMAGE", 20, "v", 1), create_task("TAKE VIDEO OF FUNNEL FROM UP CLOSE", 30, "v", 1)]

func _on_mission_button_pressed(mission) -> void:
	GameManager.current_tornado["shape"] = mission.shape
	GameManager.current_tornado["level"] = mission.level
	GameManager.current_tornado["centre_wind_speed"] = mission.centre_wind_speed
	GameManager.current_tornado["width"] = mission.width
	GameManager.current_mission_information["objective"] = mission.mission_objective
	GameManager.current_mission_information["biome"] = mission.biome
	GameManager.current_mission_information["danger_rating"] = mission.danger_rating
	GameManager.current_mission_information["base_pay"] = mission.base_pay
	GameManager.current_mission_information["tasks"] = mission.tasks
	
	GameManager.open_garage_door.emit()
	
	update_current_mission_label()

func update_current_mission_label() -> void:
	var b = GameManager.current_mission_information["biome"]
	var dr = GameManager.current_mission_information["danger_rating"]
	var bp = GameManager.current_mission_information["base_pay"]
	csml.text = ("CURRENT MISSION:\n" + "BIOME: " + str(b) + "\n DANGER RATING: " + str(dr) + "\n BASE PAY: " + str(bp))

func make_missions(type: String, amount: int): # type = random or not , amount = the number of missions
	current_missions.clear()
	
	# Defining mission qualities
	# # Tornado
	var shape: String
	var shape_int: int
	
	var level: int
	
	var centre_wind_speed: int
	
	var width: float
	
	# # Biome
	
	var biome: String
	var biome_int: int
	
	# # Danger Level
	
	var danger_rating: int = 0
	
	# # Money
	
	var base_pay: float
	
	if type == "r": # Random
		for mission in range(amount):
			# Shape
			shape_int = randi_range(0,0)
			if shape_int == 0:
				shape = "stovepipe"
			
			# Level (1-5)
			level = randi_range(1,5)
			
			# Centre wind speed
			centre_wind_speed = (level * 50) + randi_range(-25, 25)
			
			# Width
			width = 20 * level if level != 0 else 15
			width += randf_range(-10, 10) if level != 0 else randf_range(-4, 4)
			
			# Biome
			biome_int = randi_range(0, 1)
			match biome_int:
				0: biome = "Great Plains"
				1: biome = "Coastline"
			
			# Danger Level
			
			danger_rating = 0
			danger_rating += level * 15
			danger_rating += roundi(centre_wind_speed / 15)
			danger_rating += 5 if biome == "Great Plains" else 10
			
			# Base Pay
			
			var mult = randf_range(0.4, 0.5)
			base_pay = roundi(danger_rating * mult)
			
			var new_mission: Dictionary = {
				"shape": shape,
				"level": level,
				"centre_wind_speed": centre_wind_speed,
				"width": width,
				"biome": biome,
				"mission_objective": "Observe and Diagnose",
				"danger_rating": danger_rating,
				"base_pay": base_pay,
				"tasks": make_tasks(biome, 2)
			}
			
			current_missions.append(new_mission)
	
	return current_missions

func _on_tornado_hover(mission, button_node) -> void:
	info_panel.get_node("Label").text = " --- New Mission --- \n Biome: " + str(mission.biome) + "\n Danger Rating: " + str(mission.danger_rating) + "\n Base Pay: $" + str(mission.base_pay)
	info_panel.global_position = button_node.global_position + Vector2(24, -24)
	info_panel.visible = true
	
func _on_tornado_unhover() -> void:
	info_panel.visible = false

func _process(delta: float) -> void:
	time_s += delta
	
	if time_s > 60:
		time_m += 1
		time_s = 0
		if time_m == 60:
			time_h += 1 
			time_m = 0
	
	time_label.text = "11-JAN-64 0" + str(time_h) + ":" + str(time_m) + ":" + str(floori(time_s))
