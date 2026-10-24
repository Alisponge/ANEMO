extends Area3D

func get_interactable_parent():
	var current = get_parent()
	while current != null:
		if current.has_method("process_drag") or current.has_method("on_interact"):
			return current
		current = current.get_parent()
	return null

func on_interact() -> void:
	var target = get_interactable_parent()
	if target and target.has_method("on_interact"):
		target.on_interact()

func start_interact() -> void:
	var target = get_interactable_parent()
	if target:
		if target.has_method("start_interact"):
			target.start_interact()
		elif target.has_method("on_interact"):
			target.on_interact()

func stop_interact() -> void:
	var target = get_interactable_parent()
	if target and target.has_method("stop_interact"):
		target.stop_interact()

func process_drag(mouse_delta: Vector2) -> void:
	var target = get_interactable_parent()
	if target and target.has_method("process_drag"):
		target.process_drag(mouse_delta)
