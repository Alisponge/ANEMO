extends Node

var item_database: Dictionary = {
	"flashlight": preload("res://entities/handhelds/flashlight/flashlight.tres"),
	"tracker_pod": preload("res://entities/handhelds/tracker_pod/tracker_pod.tres"),
	"vinyl_reggae": preload("res://entities/handhelds/vinyls/reggae/vinyl_reggae.tres"),
	"vinyl_indie": preload("res://entities/handhelds/vinyls/indie/vinyl_indie.tres"),
	"camera": preload("res://entities/handhelds/camera/camera.tres")
}

func get_item(id: String) -> ItemData:
	if item_database.has(id):
		return item_database[id]
	push_error("Item ID not found: " + id)
	return null
