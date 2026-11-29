extends Node3D

@export_category("Page")
@export var page_scene: PackedScene

var page_pos: Vector3 = Vector3(0, 0, 0.7) # Local
var rotation_deg_y: float = 90.0 # Local

func _ready() -> void:
	GameManager.print_mission_results.connect(print_mission_results)

func print_mission_results() -> void:
	# Wind Speed
	var packets = GameManager.collected_packets

	var sum: float = 0.0
	var smallest_p: float = INF
	var largest_p: float = -INF
	
	for p in packets:
		var val := float(p["value"])
		sum += val
		smallest_p = min(smallest_p, val)
		largest_p = max(largest_p, val)
		
	var average_p = sum / packets.size()
	
	# Instantiate wind speed page
	var instance = page_scene.instantiate()
	instance.position = page_pos
	instance.rotation_degrees.y = rotation_deg_y
	add_child(instance)
	var label = instance.get_node("Label3D") as Label3D
	label.text = "WIND SPEED ANALYSIS \n AVERAGE WIND SPEED: %.2f\n LOWEST WIND SPEED: %.2f\n LARGEST WIND SPEED: %.2f" % [average_p, smallest_p, largest_p]
