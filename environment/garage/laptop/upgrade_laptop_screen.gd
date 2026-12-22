extends Control

@export_category("Labels")
@export var stats_label: Label
@export var money_label: Label
@export var desc_label: Label

@export_category("Buttons")
@export var headlights_button: Button
@export var engine_button: Button
@export var radar_button: Button

var timer: float = 0.0
func _ready() -> void:
	update_text()

func _process(delta: float) -> void:
	timer += delta
	if timer > 4.0:
		update_text()
		timer = 0.0
	
func _on_headlights_upgrade_button_pressed() -> void:
	var current_money: float = ArcadeSaveManager.active_run["money"]
	if current_money >= get_upgrade_price("headlights"):
		ArcadeSaveManager.active_run["money"] -= get_upgrade_price("headlights")
		ArcadeSaveManager.upgrade("headlights")
		update_text()
		_on_headlights_upgrade_button_mouse_entered()
	else:
		print("VAN: Not enough money to upgrade headlights")

func get_upgrade_price(upgrade: String) -> float:
	var next_level: int = int(ArcadeSaveManager.active_run[upgrade + "_level"]) + 1
	return float(GameManager.UPGRADES[upgrade]["costs"].get(next_level, -1.0))

func update_text() -> void:
	var current_money: float = ArcadeSaveManager.active_run["money"]
	money_label.text = "CURRENT MONEY: $" + str(floori(current_money))
	
	_update_button(headlights_button, "headlights")
	_update_button(engine_button, "engine")
	_update_button(radar_button, "radar")

func _update_button(button: Button, upgrade: String) -> void:
	var level: int = int(ArcadeSaveManager.active_run[upgrade + "_level"])
	var price: float = get_upgrade_price(upgrade)
	var label_name: String = upgrade.to_upper()
	
	if price < 0.0:
		button.text = label_name + " MAX LEVEL"
		button.disabled = true
	else:
		button.text = "UPGRADE %s TO LEVEL %d (COSTS $%d)" % [label_name, level + 1, int(price)]
		button.disabled = false

func _on_engine_upgrade_button_pressed() -> void:
	var current_money: float = ArcadeSaveManager.active_run["money"]
	if current_money >= get_upgrade_price("engine"):
		ArcadeSaveManager.active_run["money"] -= get_upgrade_price("engine")
		ArcadeSaveManager.upgrade("engine")
		update_text()
		_on_engine_upgrade_button_mouse_entered()
	else:
		print("VAN: Not enough money to upgrade engine")

func _on_radar_upgrade_button_pressed() -> void:
	var current_money: float = ArcadeSaveManager.active_run["money"]
	if current_money >= get_upgrade_price("radar"):
		ArcadeSaveManager.active_run["money"] -= get_upgrade_price("radar")
		ArcadeSaveManager.upgrade("radar")
		update_text()
		_on_radar_upgrade_button_mouse_entered()
	else:
		print("VAN: Not enough money to upgrade radar")

# Description managing

func _on_headlights_upgrade_button_mouse_entered() -> void:
	desc_label.text = GameManager.get_upgrade_preview("headlights", ArcadeSaveManager.active_run["headlights_level"])

func _on_headlights_upgrade_button_mouse_exited() -> void:
	desc_label.text = ""

func _on_engine_upgrade_button_mouse_entered() -> void:
	desc_label.text = GameManager.get_upgrade_preview("engine", ArcadeSaveManager.active_run["engine_level"])
	
func _on_engine_upgrade_button_mouse_exited() -> void:
	desc_label.text = ""

func _on_radar_upgrade_button_mouse_entered() -> void:
	desc_label.text = GameManager.get_upgrade_preview("radar", ArcadeSaveManager.active_run["radar_level"])

func _on_radar_upgrade_button_mouse_exited() -> void:
	desc_label.text = ""
