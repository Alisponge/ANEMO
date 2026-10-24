extends Control

@export var shader_colour_rect: ColorRect

var is_paused: bool = false
var ingame_mouse_mode

func _ready() -> void:
	visible = false
	shader_colour_rect.hide()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		toggle_pause_menu()

func toggle_pause_menu() -> void:
	if is_paused:
		is_paused = !is_paused
		print("MENU: Unpause")
		unpause()
	elif !is_paused:
		is_paused = !is_paused
		ingame_mouse_mode = Input.mouse_mode
		print("MENU: Paused")
		pause()

func unpause() -> void:
	shader_colour_rect.hide()
	visible = false
	get_tree().paused = false
	Input.set_mouse_mode(ingame_mouse_mode)

func pause() -> void:
	shader_colour_rect.show()
	visible = true
	get_tree().paused = true
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
