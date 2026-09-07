extends Node3D

var extract_conditions_met: bool = true

func on_interact():
	if extract_conditions_met:
		GameManager.lower_elevator.emit()
