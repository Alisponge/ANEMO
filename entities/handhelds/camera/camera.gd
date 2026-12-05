extends Node3D

@export var viewport: SubViewport
@export var screen_mesh: MeshInstance3D
@export var screen_fps = 12.0

var currently_recording: bool = false
var frames: Array = []
var timer: float = 0.0
@export var time_label: Label3D

func _ready() -> void:
	var mat := screen_mesh.get_active_material(0) as StandardMaterial3D
	mat.albedo_texture = viewport.get_texture()
	
	viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	
	var timer := Timer.new()
	timer.wait_time = 1.0 / screen_fps
	timer.autostart = true
	timer.timeout.connect(_on_refresh_timer_timeout)
	add_child(timer)

func _on_refresh_timer_timeout() -> void:
	viewport.render_target_update_mode = SubViewport.UPDATE_ONCE

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		toggle_recording()

func toggle_recording():
	if currently_recording == true:
		currently_recording = false
		stop_recording()
	elif currently_recording == false:
		currently_recording = true
		start_recording()

func stop_recording() -> void:
	return

func start_recording() -> void:
	GameManager.toggle_task_state.emit(true, "TAKE VIDEO")

func _process(delta: float) -> void:
	if currently_recording:
		timer += delta
		var t_m = str(floori(timer / 60))
		
		var t_s = str(floori(timer) % 60)
		if t_s.length() == 1:
			t_s = "0" +t_s
		
		time_label.text = t_m + ":" + t_s
		
		var img := viewport.get_texture().get_image()
		if img != null:
			frames.append(img)
	
	else:
		timer = 0.0
		time_label.text = "0:00"
