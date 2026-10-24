extends Area3D
class_name InteractableItem

@export var item_id: String

func pickup_item() -> String:
	get_parent().queue_free()
	return item_id
