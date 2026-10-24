extends Node

var item_database: Dictionary = {
	"flashlight": preload("res://entities/handhelds/flashlight/flashlight.tres"),
	"tracker_pod": preload("res://entities/handhelds/tracker_pod/tracker_pod.tres")
}

func get_item(id: String) -> ItemData:
	if item_database.has(id):
		return item_database[id]
	push_error("Item ID not found: " + id)
	return null
