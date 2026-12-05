extends Control

signal map_drag_started
var debug_cursor: ColorRect

func _ready() -> void:
	debug_cursor = ColorRect.new()
	debug_cursor.size = Vector2(6, 6)
	debug_cursor.color = Color.RED
	debug_cursor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(debug_cursor)

func _on_begin_button_pressed() -> void: # Old
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	GameManager.accepted_mission.emit()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		map_drag_started.emit()

func _process(_delta: float) -> void:
	debug_cursor.global_position = get_global_mouse_position() - Vector2(3, 3)
