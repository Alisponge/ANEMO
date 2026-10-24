extends Node

const SETTINGS_PATH = "user://settings.cfg"
var config = ConfigFile.new()

# Controls

var invert_y: bool
var base_sensitivity: float = 0.003
var sensitivity_mult: float = 1.0
var sensitivity: float

func _process(delta: float) -> void:
	sensitivity = base_sensitivity * sensitivity_mult

func _ready() -> void:
	load_settings()

func save_settings() -> void:
	# Video
	
	config.set_value("video", "display_mode", DisplayServer.window_get_mode())
	config.set_value("video", "borderless", DisplayServer.window_get_flag(DisplayServer.WINDOW_FLAG_BORDERLESS))
	
	config.set_value("video", "max_framerate", Engine.max_fps)
	
	# Controls
	
	config.set_value("controls", "sensitivity_mult", sensitivity_mult)
	config.set_value("controls", "invert_y", invert_y)
	
	config.save(SETTINGS_PATH)

func load_settings() -> void:
	if config.load(SETTINGS_PATH) == OK:
		# Video
		
		# Window Mode
		
		var display_mode = config.get_value("video", "display_mode", DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
		var is_borderless = config.get_value("video", "borderless", false)
		
		if display_mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN or display_mode == DisplayServer.WINDOW_MODE_FULLSCREEN:
			var current_screen = DisplayServer.window_get_current_screen()
			DisplayServer.window_set_current_screen(current_screen)
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
			
		elif display_mode == DisplayServer.WINDOW_MODE_WINDOWED:
			var current_screen = DisplayServer.window_get_current_screen()
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
			DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, is_borderless)
			
			if is_borderless:
				var screen_size = DisplayServer.screen_get_size(current_screen)
				var screen_position = DisplayServer.screen_get_position(current_screen)
				DisplayServer.window_set_position(screen_position)
				DisplayServer.window_set_size(screen_size)

		# Max FPS
		
		Engine.max_fps = config.get_value("video", "max_framerate", "60")
			
		# Controls
			
		sensitivity_mult = config.get_value("controls", "sensitivity_mult", 1.0)
		invert_y = config.get_value("controls", "invert_y", false)
