extends Area3D

func on_interact():
	var parent = get_parent()
	if parent.has_method("on_interact"):
		parent.on_interact()
		print("INTERACTION: Interacted with button")
