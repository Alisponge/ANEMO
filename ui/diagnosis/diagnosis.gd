extends Control

@export var data_label: Label
@export var money_label: Label

var pay: float

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var player_rating_diagnosis = GameManager.diagnosis
	var actual_rating = GameManager.current_tornado["level"]
	var actual_wind_speed = GameManager.current_tornado["centre_wind_speed"]
	var base_pay = GameManager.current_mission_information["base_pay"]
	var accuracy_pay = 0
	var danger_pay = 0
	
	# Money Logic
	
	var pay = base_pay + accuracy_pay + danger_pay
	
	GameManager.money_balance += pay
	
	data_label.text = "PLAYER DIAGNOSIS: " + str(player_rating_diagnosis) + "\n ACTUAL LEVEL: " + str(actual_rating) + "\n CENTRE WIND SPEED: " + str(actual_wind_speed)
	money_label.text = "BASE PAY: $" + str(base_pay) + "\n ACCURACY PAY: $" + str(accuracy_pay) + "\n DANGER PAY: $" + str(danger_pay) + "\n TOTAL: $" + str(pay)
	


func _on_continue_button_pressed() -> void:
	FadeTransition.transition_to_scene("environment/garage/garage.tscn", true)
