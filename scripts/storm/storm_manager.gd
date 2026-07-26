extends Node3D

@export var tornado_scene: PackedScene

func _unhandled_input(event):
	if event.is_action_pressed("spawn tornado"):
		spawn_tornado() # "r" key

func spawn_tornado() -> void:
	var eye = tornado_scene.instantiate()
	add_child(eye)
	print("spawn_tornado executed")
