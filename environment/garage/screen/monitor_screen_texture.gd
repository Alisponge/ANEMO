extends MeshInstance3D

@export var screen_viewport: SubViewport
@onready var map_ui = $TerminalLogic/SubViewport/MapUI.find_child("MapContainer", true, false)
@onready var screen_scene: Control = $TerminalLogic/SubViewport/MapUI

@export_category("Screens")
@export var map_screen: Control
@export var diagnosis_screen: Control

var is_dragging: bool = false
var active_screen: String

func _ready() -> void:
	
	# Signals
	
	GameManager.change_terminal_screen.connect(change_terminal_screen)
	screen_scene.map_drag_started.connect(_on_map_drag_started)
	
	# Material connection
	await get_tree().process_frame
	
	var mat = get_active_material(0) as StandardMaterial3D
	
	if mat and screen_viewport:
		mat.albedo_texture = screen_viewport.get_texture()
		mat.emission_texture = screen_viewport.get_texture()
	
	print("garage entry state is " + GameManager.garage_entry_state )
	
	match GameManager.garage_entry_state:
		"from_menu":
			set_screen("map")
		"from_mission_failure":
			set_screen("map")
		"from_mission_success":
			set_screen("diagnosis")

func change_terminal_screen(screen: String):
	set_screen(screen)

func set_screen(screen: String) -> void:
	print("SCREEN: Set to " + screen)
	if screen == "map":
		active_screen = "map"
		map_screen.show()
		diagnosis_screen.hide()
	elif screen == "diagnosis":
		active_screen = "diagnosis"
		diagnosis_screen.show()
		map_screen.hide()
	else:
		print("SCREEN: Not recognised inputed screen")

# Map-dragging logic

func _on_map_drag_started() -> void:
	is_dragging = true
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _input(event: InputEvent) -> void:
	
	# Only intercept input if the player is seated
	
	if not GameManager.locked_into_monitor:
		return

	# Handle the infinite drag
	
	if is_dragging and event is InputEventMouseMotion:
		map_ui.position += event.relative
		
		var viewport_size = map_ui.get_viewport_rect().size
		var map_size = map_ui.size
		
		var min_x = viewport_size.x - map_size.x
		var min_y = viewport_size.y - map_size.y
		
		map_ui.position.x = clamp(map_ui.position.x, min_x, 0)
		map_ui.position.y = clamp(map_ui.position.y, min_y, 0)
		
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		is_dragging = false
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	
	if event is InputEventKey:
		screen_viewport.push_input(event)
