extends CSGBox3D

@onready var gauge_label = $Label3D
@onready var button_mesh = $Button
@export var storm_radius: float = 50.0
@export var max_wind_speed: float = 150.0
@export var ambient_wind_speed: float = 10.0

var current_wind_speed: float = 0.0

func _process(_delta):
	var tornado = get_tree().get_nodes_in_group("tornado")
	
	if tornado.size() > 0:
		var active_tornado = tornado[0]
		# Find the distance between the van and a tornado
		var distance = global_position.distance_to(active_tornado.global_position)
		
		# Convert the distance to a number between 0 and 1, where 1 is on top of the van
		var proximity_factor = 1.0 - clamp(distance / storm_radius, 0.0, 1.0)
		
		# Calculate wind speed at the van
		var wind_speed = lerp(ambient_wind_speed, max_wind_speed, proximity_factor)
		
		# Add noise
		var noise = randf_range(-5.0, 5.0) * proximity_factor
		current_wind_speed = wind_speed + noise
	else:
		current_wind_speed = ambient_wind_speed
		
	gauge_label.text = str(round(current_wind_speed)) + " MPH"

func on_interact():
	print("Anemometer Button: Interact")
	
	var tween = create_tween()
	tween.tween_property(button_mesh, "position:z", button_mesh.position.z - 0.05, 0.1)
	tween.tween_property(button_mesh, "position:z", button_mesh.position.z, 0.1)
	
	var anemometer = get_tree().get_first_node_in_group("anemometer")
	if anemometer != null:
		append_packet("wind_speed", str(snapped(anemometer.current_wind_speed, 0.01)))
		print(GameManager.collected_packets)

func append_packet(data_type: String, value: String):
	var new_packet: Dictionary = {
		"data_type": data_type,
		"value": value
	}
	GameManager.collected_packets.append(new_packet)
