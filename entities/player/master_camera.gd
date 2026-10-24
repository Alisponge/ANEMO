extends Camera3D

var tornado: Node3D
@export var max_shake_distance: float = 500
@export var max_shake_intensity: float = 1.5
@export var is_driver_camera: bool = false

var noise: FastNoiseLite = FastNoiseLite.new()
var time: float = 0.0

func _ready() -> void:
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	noise.frequency = 0.5

func _process(delta: float) -> void:
	
	# Camera shake
	if not is_instance_valid(tornado):
		tornado = get_tree().get_first_node_in_group("tornado")
		return
	
	time += delta * 50.0
	
	if not tornado:
		return
	
	var distance = global_position.distance_to(tornado.global_position)
	var intensity = clamp(1.0 - (distance / max_shake_distance), 0.0, 1.0)
	var shake = intensity * intensity * 0.05
	
	if shake > 0.0:
		h_offset = noise.get_noise_2d(time, 0.0) * max_shake_intensity * shake
		v_offset = noise.get_noise_2d(0.0, time) * max_shake_intensity * shake
	else:
		h_offset = 0
		v_offset = 0
	
func _unhandled_input(event: InputEvent) -> void:
	if not current:
		return
	
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		
		var input_y = event.relative.y
		if SettingsManager.invert_y: input_y *= -1.0
		if is_driver_camera:

			rotation.y -= event.relative.x * SettingsManager.sensitivity
			rotation.x -= input_y * SettingsManager.sensitivity
			
			rotation.x = clamp(rotation.x, deg_to_rad(-60), deg_to_rad(60))
			rotation.y = clamp(rotation.y, deg_to_rad(-90), deg_to_rad(180))
			rotation.z = 0.0
			
		else:
			rotation.x -= input_y * SettingsManager.sensitivity
			rotation.x = clamp(rotation.x, deg_to_rad(-80), deg_to_rad(80))
			
			var player_body = get_parent()
			
			rotation.y = 0.0
			rotation.z = 0.0
			
			
			if player_body:
				player_body.rotate_y(-event.relative.x * SettingsManager.sensitivity)

func reset_view() -> void:
	rotation = Vector3(0.0, deg_to_rad(90.0), 0.0)
