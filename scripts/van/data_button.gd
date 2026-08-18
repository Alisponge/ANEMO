extends Area3D

@onready var button_mesh = $".."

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
