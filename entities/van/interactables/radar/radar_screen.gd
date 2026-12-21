extends ColorRect

@export var map_tex_node: TextureRect

@onready var radar_mat: ShaderMaterial = material
@onready var van_icon: Control = $VanIcon
@onready var elevator_icon: Control = $ElevatorIcon
@onready var noise_tex := radar_mat.get_shader_parameter("noise_tex") as NoiseTexture2D

var timer: float = 0.0
var radar_time: float = 0.0

func _ready() -> void:
	GameManager.map_created.connect(set_map)
	if GameManager.current_map != null:
		set_map(GameManager.current_map)
	
	if get_tree().current_scene.name == "player_hub": # destroying itself is easier than unsettings erverything
		map_tex_node.queue_free()
		queue_free()

func set_map(image: ImageTexture) -> void:
	print("Reached texture node")
	map_tex_node.texture = image

func _process(delta: float) -> void:
	var refresh_timer: float = GameManager.radar_refresh_timer
	var map_size: float = GameManager.map_max
	if map_size <= 0.0:
		return
		
	var aspect: float = size.x / size.y
	radar_mat.set_shader_parameter("aspect_ratio", aspect)
	
	# Icon positioning
	
	timer += delta
	if timer > refresh_timer: # Time between resets
		refresh()
		timer = 0.0
	

func refresh() -> void:
	var map_size: float = GameManager.map_max
	
	var t_pos: Vector3 = GameManager.tornado_pos
	var uv_x: float = (t_pos.x / map_size) + 0.5
	var uv_y: float = (t_pos.z / map_size) + 0.5
	radar_mat.set_shader_parameter("tornado_uv", Vector2(uv_x, uv_y))
	radar_time += 0.05
	radar_mat.set_shader_parameter("time_offset", radar_time)
	
	var pos: Vector3 = GameManager.van_pos
	var percent_x: float = (pos.x / map_size) + 0.5
	var percent_y: float = (pos.z / map_size) + 0.5
	
	var target_x: float = percent_x * size.x
	var target_y: float = percent_y * size.y
	
	van_icon.position = Vector2(target_x, target_y) - (van_icon.size / 2.0)
	van_icon.rotation = GameManager.van_rot
	
	pos = GameManager.van_spawn_pos
	percent_x = (pos.x / map_size) + 0.5
	percent_y  = (pos.z / map_size) + 0.5
	
	target_x = percent_x * size.x
	target_y = percent_y * size.y
	
	elevator_icon.position = Vector2(target_x, target_y) - (elevator_icon.size / 2.0)
	
func _on_sweep_timer_timeout() -> void:
	var random_shift: float = randf_range(0.0, 100.0)
	radar_mat.set_shader_parameter("time_offset", random_shift)
