extends Control

@export_category("Inputs")
@export var average_speed: LineEdit
@export var core_speed: LineEdit
@export var shape: OptionButton
@export var verdict: OptionButton
@export var submit: Button

@export_category("Labels")
@export var submit_label: Label

var debug_cursor: ColorRect

func _ready() -> void:
	debug_cursor = ColorRect.new()
	debug_cursor.size = Vector2(6, 6)
	debug_cursor.color = Color.RED
	debug_cursor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(debug_cursor)

func _on_submit_button_pressed() -> void:
	if shape.selected == -1 or verdict.selected == -1:
		return

	var core_speed_value: float = core_speed.text.strip_edges().to_float()
	var shape_text: String = shape.get_item_text(shape.selected)
	var verdict_text: String = verdict.get_item_text(verdict.selected)
	
	var actual: float = float(GameManager.current_tornado["centre_wind_speed"])
	var core_ws_acc: float = clampf(1.0 - absf(core_speed_value - actual) / maxf(actual, 30.0), 0.0, 1.0)
	
	var shape_acc: float = 0.0
	if str(GameManager.current_tornado["shape"]).to_lower() == shape_text.to_lower():
		shape_acc = 1.0
	
	var level_acc: float = 0.0
	var actual_level: String = ("l" + str(GameManager.current_tornado["level"])).to_lower()
	if actual_level == verdict_text.to_lower():
		level_acc = 1.0
	
	var overall_multiplier: float = core_ws_acc + shape_acc + level_acc
	var final_pay: int = roundi(float(GameManager.current_mission_information["base_pay"]) * overall_multiplier)
	
	submit_label.text = ("FINAL PAY - $" + str(final_pay) + "\n MONEY ADDED TO ACCOUNT")
	
	ArcadeSaveManager.active_run["money"] += final_pay
	
	ArcadeSaveManager.save_run(ArcadeSaveManager.active_slot)
	
	await get_tree().create_timer(5).timeout
	
	GameManager.change_terminal_screen.emit("map")
