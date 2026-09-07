extends Node

func _process(delta: float) -> void:
	tornado_pos = GameManager.tornado_pos
	van_pos = GameManager.van_pos

var tornado_pos: Vector3
var van_pos: Vector3
