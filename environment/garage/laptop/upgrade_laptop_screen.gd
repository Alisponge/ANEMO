extends Control

@export_category("Labels")
@export var stats_label: Label
@export var money_label: Label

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
	
func update_text() -> void: # not very optimal for now need to fix it edit: this is genuinely buns i ahte this shit
	var current_money: float = ArcadeSaveManager.active_run["money"]
	
	money_label.text = "CURRENT MONEY: $" + str(floori(current_money))
	headlights_button.text = "UPGRADE HEADLIGHTS TO LEVEL " + str(int(ArcadeSaveManager.active_run["headlights_level"]) + 1) + " (COSTS $" + str(int(get_upgrade_price("headlights"))) + ")"
	engine_button.text = "UPGRADE ENGINE TO LEVEL " + str(int(ArcadeSaveManager.active_run["engine_level"]) + 1) + " (COSTS $" + str(int(get_upgrade_price("engine"))) + ")"
	radar_button.text = "UPGRADE RADAR TO LEVEL " + str(int(ArcadeSaveManager.active_run["radar_level"]) + 1) + " (COSTS $" + str(int(get_upgrade_price("radar"))) + ")"
	
	if int(ArcadeSaveManager.active_run["headlights_level"]) == 5:
		headlights_button.text = "HEADLIGHTS MAX LEVEL"
		headlights_button.disabled = true
	if int(ArcadeSaveManager.active_run["engine_level"]) == 5:
		engine_button.text = "ENGINE MAX LEVEL"
		engine_button.disabled = true
	if int(ArcadeSaveManager.active_run["radar_level"]) == 5:
		radar_button.text = "RADAR MAX LEVEL"
		radar_button.disabled = true
	
func _on_headlights_upgrade_button_pressed() -> void:
	var current_money: float = ArcadeSaveManager.active_run["money"]
	if current_money >= get_upgrade_price("headlights"):
		ArcadeSaveManager.active_run["money"] -= get_upgrade_price("headlights")
		ArcadeSaveManager.upgrade("headlights")
		update_text()
	else:
		print("VAN: Not enough money to upgrade headlights")

func get_upgrade_price(upgrade: String) -> float:
	match upgrade:
		"headlights": return (ArcadeSaveManager.active_run["headlights_level"] + 3) * 10
		"engine": return (ArcadeSaveManager.active_run["engine_level"] + 5) * 10
		"radar": return (ArcadeSaveManager.active_run["radar_level"] + 2) * 10
	return 0.0

func _on_engine_upgrade_button_pressed() -> void:
	var current_money: float = ArcadeSaveManager.active_run["money"]
	if current_money >= get_upgrade_price("engine"):
		ArcadeSaveManager.active_run["money"] -= get_upgrade_price("engine")
		ArcadeSaveManager.upgrade("engine")
		update_text()
	else:
		print("VAN: Not enough money to upgrade engine")

func _on_radar_upgrade_button_pressed() -> void:
	var current_money: float = ArcadeSaveManager.active_run["money"]
	if current_money >= get_upgrade_price("radar"):
		ArcadeSaveManager.active_run["money"] -= get_upgrade_price("radar")
		ArcadeSaveManager.upgrade("radar")
		update_text()
	else:
		print("VAN: Not enough money to upgrade radar")
