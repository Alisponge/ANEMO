extends Area3D

func start_interact():
	# Drag clicks
	var parent = get_parent()
	if parent.has_method("start_interact"):
		parent.start_interact()

func stop_interact():
	var parent = get_parent()
	if parent.has_method("stop_interact"):
		parent.stop_interact()

func process_drag(mouse_y_delta: float):
	var parent = get_parent()
	if parent.has_method("process_drag"):
		parent.process_drag(mouse_y_delta)
