extends Node # This script contains all of the functions relating to the arcade mode saves

var active_run: Dictionary = {
	"money": 1,
	"level": 1,
	"headlights_level": 1
}

var active_slot: int = -1

# Helper fucntions

func get_slot_path(slot: int) -> String:
	return "user://arcade_slot_" + str(slot) + ".json"

func make_new_run(slot: int) -> void:
	var run: Dictionary = {
		"money": 1,
		"level": 1,
		"headlights_level": 1
	}
	
	active_run = run
	active_slot = slot
	save_run(slot)
	
func save_run(slot: int) -> void:
	var path = get_slot_path(slot)
	var file = FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		print("ARCADE: Failed to open save file for writing")
		return
	
	var json_string = JSON.stringify(active_run, "\t")
	file.store_string(json_string)
	file.close()

func load_run(slot: int):
	var path = get_slot_path(slot)
	if not FileAccess.file_exists(path):
		print("ARCADE: Save file not found")
		return
	
	var file = FileAccess.open(path, FileAccess.READ)
	var text = file.get_as_text()
	file.close()
	
	var parsed_data = JSON.parse_string(text)
	if parsed_data is Dictionary:
		active_run = parsed_data
	else:
		print("ARCADE: Improper data recieved")
	
	active_slot = slot

func delete_run(slot: int):
	var path = get_slot_path(slot)
	if not FileAccess.file_exists(path):
		print("ARCADE: Save file not found")
		return
	DirAccess.remove_absolute(path)
	print("ARCADE: Deleted slot " + str(slot))

func preview_slot(slot: int) -> Dictionary:
	var path = get_slot_path(slot)
	if not FileAccess.file_exists(path):
		print("ARCADE: Save file not found")
		return {}
	
	var file = FileAccess.open(path, FileAccess.READ)
	var text = file.get_as_text()
	file.close()
	
	var parsed_data = JSON.parse_string(text)
	if parsed_data is Dictionary:
		return parsed_data
	else:
		print("ARCADE: Improper data recieved")
		return {}
