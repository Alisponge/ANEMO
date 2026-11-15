extends Node

var tornado_pos: Vector3
var van_pos: Vector3

func _process(delta: float) -> void:
	tornado_pos = GameManager.tornado_pos
	van_pos = GameManager.van_pos
