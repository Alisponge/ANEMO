extends MeshInstance3D

@export_category("Components")
@export var play_button: MeshInstance3D
@export var vinyl_mesh: MeshInstance3D

var current_vinyl: ItemData = null
var playing: bool

func _ready() -> void:
	playing = play_button.playing

func on_interact():
	print("Vinyl Player: Attempting to place item into vinyl player")
	
	if GameManager.currently_held_item and current_vinyl == null:
		if GameManager.currently_held_item.display_name == "Vinyl (Reggae)":
			print("Vinyl Player: Platter recognised reggae vinyl")
			current_vinyl = GameManager.currently_held_item
			GameManager.place_item_and_remove.emit()
			
			# Physical mesh addition
			var temp_vinyl = current_vinyl.drop_scene.instantiate()
			
			var visual_model = temp_vinyl.get_node("vinyl_reggae").duplicate() 
			
			$VinylMesh.add_child(visual_model)
			temp_vinyl.queue_free()
			
			play_button.change_vinyl()
		elif GameManager.currently_held_item.display_name == "Vinyl (Indie)":
			print("Vinyl Player: Platter recognised indie vinyl")
			current_vinyl = GameManager.currently_held_item
			GameManager.place_item_and_remove.emit()
			
			# Physical mesh addition
			var temp_vinyl = current_vinyl.drop_scene.instantiate()
			
			var visual_model = temp_vinyl.get_node("vinyl_indie").duplicate() 
			
			$VinylMesh.add_child(visual_model)
			temp_vinyl.queue_free()
			
			play_button.change_vinyl()
			
		else:
			print("Vinyl Player: Item not a vinyl record")
			
	elif current_vinyl:
		GameManager.pickup_item_and_remove.emit(current_vinyl)
		current_vinyl = null
		
		for child in $VinylMesh.get_children():
			child.queue_free()
