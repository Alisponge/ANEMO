extends CanvasLayer

@onready var objective_label = $ui_container/objective_label
@onready var estimated_ef_label = $ui_container/estimated_ef_label
@onready var biome_label = $ui_container/biome_label
@onready var danger_rating_label = $ui_container/danger_rating_label
@onready var ui_container = $ui_container

func _ready() -> void:
	await get_tree().process_frame
	
	# temp current tornado stuff
	
	GameManager.current_tornado["type"] = "V-Shaped"
	GameManager.current_tornado["ef_rating"] = "3"
	GameManager.current_tornado["centre_wind_speed"] = "40"
	GameManager.current_tornado["width"] = "100"
	
	GameManager.current_mission_information["biome"] = "Great Plains"
	
	#
	
	GameManager.current_mission_information["objective"] = "Observe and Diagnose"
	
	var min_estimate = clamp(int(GameManager.current_tornado["ef_rating"]) - randi_range(0, 1), 0, 5)
	var max_estimate = clamp(min_estimate + randi_range(1, 2), 0, 5)
	
	GameManager.current_mission_information["ef_estimate"] = str(min_estimate) + " - " + str(max_estimate)
	
	var current_objective = GameManager.current_mission_information["objective"]
	var current_estimated_ef = GameManager.current_mission_information["ef_estimate"]
	var current_biome = GameManager.current_mission_information["biome"]
	var danger_rating = "30/100"
	
	objective_label.text = "OBJECTIVE: " +current_objective
	estimated_ef_label.text = "ESTIMATED EF RATING: " + current_estimated_ef
	biome_label.text = "CURRENT BIOME: " + current_biome
	danger_rating_label.text = "DANGER RATING: " + danger_rating
	
	flash_information()

func flash_information() -> void:
	ui_container.modulate.a = 1.0
	ui_container.show()
	
	var tween = create_tween()
	
	tween.tween_interval(5.0)
	
	tween.tween_property(ui_container, "modulate:a", 0.0, 1.5)
	
	tween.tween_callback(ui_container.hide)
