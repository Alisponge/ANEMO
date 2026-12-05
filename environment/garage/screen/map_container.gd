extends Control

@onready var regions_container: Control = $Regions
@onready var labels_container: Control = $Labels

var unlocked_regions: Array[String] = ["GreatPlains", "Coastline", "TheHills"]

func _ready() -> void:
	refresh_region_locks()

func refresh_region_locks() -> void:
	for button in regions_container.get_children():
		if button is TextureButton:
			var is_unlocked: bool = unlocked_regions.has(button.name)
			button.modulate = Color.WHITE if is_unlocked else Color(0.25, 0.25, 0.25, 1.0)
	for label in labels_container.get_children():
		if label is Label:
			var is_unlocked: bool = unlocked_regions.has(label.name)
			if not is_unlocked:
				label.text = "LOCKED"

func _on_region_hovered(button: TextureButton, hovering: bool) -> void:
	if button.disabled:
		return
	button.modulate = Color(1.2, 1.2, 1.2, 1.0) if hovering else Color.WHITE
