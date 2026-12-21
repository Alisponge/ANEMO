extends ColorRect

@export_category("Slots")
@export var slot_1: PanelContainer
@export var slot_2: PanelContainer
@export var slot_3: PanelContainer

var slots: Array = []
@onready var menu = get_tree().current_scene

func _ready() -> void:
	slots = [slot_1, slot_2, slot_3]
	
	for i in range(slots.size()):
		var slot_num: int = i + 1
		var card: PanelContainer = slots[i]
		
		var new_button: Button = card.find_child("NewSave", true, false)
		var continue_button: Button = card.find_child("ContinueSave", true, false)
		var delete_button: Button = card.find_child("DeleteSave", true, false)
		
		new_button.pressed.connect(_on_new_save_pressed.bind(slot_num))
		continue_button.pressed.connect(_on_continue_save_pressed.bind(slot_num))
		delete_button.pressed.connect(_on_delete_save_pressed.bind(slot_num))
		
		set_slot_states(slot_num)

func set_slot_states(slot: int) -> void:
	var name_and_state_label = slots[slot - 1].find_child("NameAndStateLabel", true, false)
	var new_button = slots[slot - 1].find_child("NewSave", true, false)
	var continue_button = slots[slot - 1].find_child("ContinueSave", true, false)
	var delete_button = slots[slot - 1].find_child("DeleteSave", true, false)
	
	
	var data = ArcadeSaveManager.preview_slot(slot)
	if data.is_empty():
		# Allow user to create new file
		name_and_state_label.text = "SLOT " +str(slot) + " - EMPTY"
		new_button.show()
		continue_button.hide()
		delete_button.hide()
	else:
		name_and_state_label.text = "SLOT " +str(slot) + " - LEVEL " + str(int(data["level"])) + "\n$" + str(floori(data["money"])) # this may cahnge
		continue_button.show()
		delete_button.show()
		new_button.hide()

func _on_new_save_pressed(slot: int) -> void:
	ArcadeSaveManager.make_new_run(slot)
	
	menu.load_arcade_garage()
	
func _on_continue_save_pressed(slot: int) -> void:
	ArcadeSaveManager.load_run(slot)
	
	menu.load_arcade_garage()

	
func _on_delete_save_pressed(slot: int) -> void:
	ArcadeSaveManager.delete_run(slot)
	set_slot_states(slot)
