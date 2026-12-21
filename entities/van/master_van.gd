extends VehicleBody3D

@export_category("Vehicle Settings")
@export var max_engine_force: float = 300.0
@export var max_steering_angle: float = 0.4
@export var interior_exit_point: Node3D 
@export var steering_speed: float = 2.5
@export var steer_target_l: Node3D
@export var steer_target_r: Node3D

@export_category("Gadgets")
@export var left_headlight: SpotLight3D
@export var right_headlight: SpotLight3D
@export var electronics: Array[Node]
@export var steering_wheel_mesh: MeshInstance3D
@export var radar: Node2D
@onready var driver_camera: Camera3D = $driver_camera

@export_category("Audio")
@export var listener: AudioListener3D
@export var engine_hum_audio: AudioStreamPlayer3D
@export var roof_rain_audio: AudioStreamPlayer3D

@export_category("Other")
@export var hand_manager: Node3D

# Wheel Properties

@export_category("Tire Audio")
@export var full_volume_speed: float = 14.0
@export var min_audible_speed: float = 0.8
@export var audio_fade_speed: float = 5.0
@export var base_tire_db: float = -6.0

@onready var tire_asphalt: AudioStreamPlayer = $TireAudio/Asphalt
@onready var tire_dirt: AudioStreamPlayer = $TireAudio/Dirt
@onready var tire_grass: AudioStreamPlayer = $TireAudio/Grass
@onready var tire_mud: AudioStreamPlayer = $TireAudio/Mud

var _tire_players: Dictionary = {}
var _tire_levels: Dictionary = {}

@export var base_friction_slip: float = 3.5
@export var friction_blend_speed: float = 6.0

const SURFACE_TUNING := {
	TerrainGenerator.Surface.ASPHALT:       {"grip": 1.00, "drag": 0.00},
	TerrainGenerator.Surface.METAL:         {"grip": 0.95, "drag": 0.00},
	TerrainGenerator.Surface.DIRT:          {"grip": 0.72, "drag": 0.20},
	TerrainGenerator.Surface.COASTLINE:     {"grip": 0.65, "drag": 0.30},
	TerrainGenerator.Surface.GRASS:         {"grip": 0.58, "drag": 0.25},
	TerrainGenerator.Surface.VERGE:         {"grip": 0.45, "drag": 0.35},
	TerrainGenerator.Surface.FARM_MUD:      {"grip": 0.32, "drag": 0.5},
	TerrainGenerator.Surface.SHALLOW_WATER: {"grip": 0.40, "drag": 1.40},
}

@onready var wheels: Array[VehicleWheel3D] = [$FLWheel, $FRWheel, $BLWheel, $BRWheel]
@onready var wheel_rays: Array[RayCast3D] = [
	$WheelRays/FLRay,
	$WheelRays/FRRay,
	$WheelRays/BLRay,
	$WheelRays/BRRay,
]

var terrain: TerrainGenerator
var current_surfaces: Array[TerrainGenerator.Surface] = [
	TerrainGenerator.Surface.ASPHALT,
	TerrainGenerator.Surface.ASPHALT,
	TerrainGenerator.Surface.ASPHALT,
	TerrainGenerator.Surface.ASPHALT,
]

var current_gear: String = "Park"
var is_being_driven: bool = false
var current_driver: Node3D = null

var previous_velocity: Vector3 = Vector3.ZERO
var fatal_crash_threshold: float = 20.0
var pitch: float

var anemometer
var tornado

var van_upgrades: Dictionary = {
	"headlights": 1,
	"engine": 1,
	"armour": 1,
	"radar": 1,
}

func _ready() -> void:
	
	_tire_players = {
		"asphalt": tire_asphalt,
		"dirt": tire_dirt,
		"grass": tire_grass,
		"mud": tire_mud,
	}
	
	for key in _tire_players:
		_tire_levels[key] = 0.0
		var player: AudioStreamPlayer = _tire_players[key]
		if player and player.stream:
			player.volume_db = -80.0
			player.play()
			
	terrain = get_tree().get_first_node_in_group("terrain") as TerrainGenerator
	for ray in wheel_rays:
		ray.enabled = true
		ray.add_exception(self)
		
	van_upgrades = ArcadeSaveManager.active_run # includes other things, maybe add a new thing later
	
	if get_tree().current_scene.name != "MainRoom":
		roof_rain_audio.queue_free() # Delete the rain
	else:
		roof_rain_audio.play()
	
	GameManager.death_reason = ""
	
	GameManager.disable_electronics.connect(disable_electronics)
	GameManager.accepted_mission.connect(accepted_mission)
	
	GameManager.start_engine.connect(start_engine)
	GameManager.stop_engine.connect(stop_engine)
	GameManager.engine_on = false
	
	ArcadeSaveManager.refresh_van.connect(set_upgrades)
	
	anemometer = get_tree().get_first_node_in_group("anemometer")
	tornado = get_tree().get_first_node_in_group("tornado")
	
	if get_tree().current_scene.name == "MainRoom":
		GameManager.van_initial_ignition_state = true
	elif GameManager.garage_entry_state != "default":
		match GameManager.garage_entry_state:
			"from_menu":
				GameManager.van_initial_ignition_state = false
			"from_mission_failure":
				GameManager.van_initial_ignition_state = true
			"from_mission_success":
				GameManager.van_initial_ignition_state = true
			_:
				print("VAN: No entry state set")
		
		print(GameManager.garage_entry_state)
	
	if GameManager.van_initial_ignition_state:
		start_engine()
	else:
		disable_electronics(false)
	
	set_upgrades()
	raise_elevator()

# Upgrades

func set_upgrades() -> void:
	# Headlights
	var brightness: float
	match int(van_upgrades["headlights_level"]):
		1: brightness = 4
		2: brightness = 7
		3: brightness = 10
		4: brightness = 14
		5: brightness = 16
		_: print("VAN: Headlights upgrade out of range (" + str(van_upgrades["headlights_level"]) + ")")
	print("VAN: Headlight level: " + str(int(van_upgrades["headlights_level"])))
	
	right_headlight.light_energy = brightness
	left_headlight.light_energy = brightness
	
	# Engine
	
	match int(van_upgrades["engine_level"]):
		1: max_engine_force = 3500
		2: max_engine_force = 4000
		3: max_engine_force = 4500
		4: max_engine_force = 5000
		5: max_engine_force = 6000
		_: print("VAN: Engine upgrade out of range (" + str(van_upgrades["headlights_level"]) + ")")
	
	# Radar
	
	
	match int(van_upgrades["radar_level"]):
		1: GameManager.radar_refresh_timer = 5.0
		2: GameManager.radar_refresh_timer = 4.0
		3: GameManager.radar_refresh_timer = 3.0
		4: GameManager.radar_refresh_timer = 2.0
		5: GameManager.radar_refresh_timer = 1.0
	
# Delayed Elevator Raising

func raise_elevator() -> void:
	await get_tree().create_timer(5.0).timeout
	GameManager.raise_elevator.emit()

func start_engine():
	GameManager.engine_on = true
	enable_electronics()

func stop_engine():
	GameManager.engine_on = false
	disable_electronics()

func accepted_mission() -> void:
	brake = 0.0
	sleeping = false

func enable_electronics(is_flickering: bool = true) -> void:
	if is_flickering:
		await get_tree().create_timer(randf_range(1, 2)).timeout
		for light in electronics:
			await get_tree().create_timer(randf_range(0.1, 0.2)).timeout
			light.visible = true
	else:
		for light in electronics:
			light.visible = true

func disable_electronics(is_flickering: bool = true) -> void:
	if is_flickering:
		for light in electronics:
			light.visible = false
			await get_tree().create_timer(randf_range(0.1, 0.2)).timeout
			light.visible = true
			await get_tree().create_timer(randf_range(0.1, 0.2)).timeout
			light.visible = false
	else:
		for light in electronics:
			light.visible = false
		
func play_engine_hum() -> void:
	await get_tree().create_timer(randf_range(0.7, 1)).timeout
	engine_hum_audio.play()

func _physics_process(delta):
	
	# Wheels
	
	if terrain == null:
		terrain = get_tree().get_first_node_in_group("terrain") as TerrainGenerator
	
	var total_drag: float = 0.0
	
	for i in range(wheels.size()):
		var wheel: VehicleWheel3D = wheels[i]
		var ray: RayCast3D = wheel_rays[i]

		if not ray.is_colliding():
			continue
		
		var surface: TerrainGenerator.Surface = _get_surface_from_ray(ray)
			
		current_surfaces[i] = surface

		var tuning: Dictionary = SURFACE_TUNING.get(surface, SURFACE_TUNING[TerrainGenerator.Surface.GRASS])
		var target_slip: float = base_friction_slip * tuning["grip"]
		wheel.wheel_friction_slip = move_toward(wheel.wheel_friction_slip, target_slip, delta * friction_blend_speed)
		total_drag += tuning["drag"]

	# Horizontal drag (wheels)
	
	if total_drag > 0.0:
		var horiz_vel := Vector3(linear_velocity.x, 0.0, linear_velocity.z)
		apply_central_force(-horiz_vel * (total_drag * 0.25) * mass)
		
	_update_tire_audio(delta)
	
	# Death
	
	var current_velocity = linear_velocity
	var velocity_change = (previous_velocity - current_velocity).length()
		
	if velocity_change > fatal_crash_threshold:
		if GameManager.is_inside_van and GameManager.death_reason == "":
			GameManager.death_reason = "severe crash"
			GameManager.game_over.emit("severe crash")
	
	previous_velocity = current_velocity
	
	GameManager.van_pos = global_position
	
	var forward: Vector3 = -global_transform.basis.z
	var dir: Vector2 = Vector2(forward.x, forward.z)
	
	GameManager.van_rot = dir.angle()
	
	# Audio Hum
	
	if GameManager.engine_on and engine_hum_audio.playing == false:
		play_engine_hum()
	if GameManager.engine_on == false and engine_hum_audio.playing == true:
		engine_hum_audio.stop()
	
	# Driving Controls
	
	if GameManager.engine_on and is_being_driven:
		var steer_input = Input.get_axis("move_right", "move_left")
		var target_steering = steer_input * max_steering_angle
		var accel_input = Input.get_axis("move_down", "move_up")
		
		steering = move_toward(steering, target_steering, steering_speed * delta)
		
		# Visual steering wheel spin
		
		var max_visual_rotation: float = deg_to_rad(270.0)
		var visual_spin = remap(steering, max_steering_angle, -max_steering_angle, max_visual_rotation, -max_visual_rotation)
		steering_wheel_mesh.rotation.y = visual_spin
	
		if current_gear == "Park":
			engine_force = 0
			brake = 40.0
		elif current_gear == "Reverse":
			if accel_input < 0:
				engine_force = accel_input * max_engine_force
				brake = 0.0
			elif accel_input > 0:
				engine_force = 0.0
			else:
				engine_force = 0.0
				brake = 0.0
				
		elif current_gear == "Drive":
			if accel_input > 0:
				engine_force = accel_input * max_engine_force
				brake = 0.0
			elif accel_input < 0:
				engine_force = 0.0
				brake = abs(accel_input) * 250
			else:
				engine_force = 0.0
				brake = 0.0
			
		var current_speed = Vector2(linear_velocity.x, linear_velocity.z).length()
		var gear_curve = fmod(current_speed, 10.0)
		
		engine_hum_audio.pitch_scale = remap(gear_curve, 0.0, 10.0, 0.85, 1.3)
	
	else:
		engine_force = 0.0
		
		if current_gear == "Park":
			brake = 40.0
		else:
			brake = 0.0
		
	# Wind Forces
	
	if anemometer != null and tornado != null:
		var wind_direction = (tornado.global_position - global_position).normalized()
		var push_force: float = anemometer.current_wind_speed
		
		if not get_meta("is_anchored", false):
			apply_central_force(wind_direction * push_force)
		

func _get_surface_from_ray(ray: RayCast3D) -> TerrainGenerator.Surface:
	var collider: Object = ray.get_collider()
	if collider is CollisionObject3D and collider.get_collision_layer_value(2) and terrain != null:
		return terrain.get_surface_at_world(ray.get_collision_point())

	if collider != null and collider.has_meta("surface"):
		return collider.get_meta("surface") as TerrainGenerator.Surface

	return TerrainGenerator.Surface.METAL

func extract_to_garage() -> void:
	set_physics_process(false)
	print("ELEVATOR: Extraction")
	FadeTransition.transition_to_scene("res://environment/garage/garage.tscn", true)
 
func enter_seat(player_node: Node3D):
	
	GameManager.is_inside_van = true
	listener.make_current()
	
	# Set driver camera properties
	
	if player_node.camera and driver_camera:
		driver_camera.crosshair_dot = player_node.camera.crosshair_dot
		driver_camera.crosshair_hand = player_node.camera.crosshair_hand
		driver_camera.crosshair_closed_hand = player_node.camera.crosshair_closed_hand
		driver_camera.interaction_label = player_node.camera.interaction_label
	
	sleeping = false
	
	current_driver = player_node
	is_being_driven = true
	
	if hand_manager.has_method("set_driving_mode"):
		hand_manager.set_driving_mode(true, steer_target_l, steer_target_r)
	
	if driver_camera.has_method("reset_view"):
		driver_camera.reset_view()
	
	player_node.set_physics_process(false)
	player_node.hide()
	
	if "standing_shape" in player_node or "crouching_shape" in player_node:
		player_node.standing_shape.set_deferred("disabled", true)
		player_node.crouching_shape.set_deferred("disabled", true)
		
	driver_camera.make_current()
	driver_camera.get_node("AudioListener3D").make_current()
	

func exit_seat():
	if not current_driver:
		return
	
	is_being_driven = false
	
	if hand_manager.has_method("set_driving_mode"):
		hand_manager.set_driving_mode(false)
	
	if interior_exit_point:
		current_driver.global_transform = interior_exit_point.global_transform
	else:
		current_driver.global_position = global_position + Vector3(0.0, 0.3, 0.0)
	
	current_driver.show()
	
	if "is_driving" in current_driver:
		current_driver.is_driving = false
	
	#driver_camera.get_node("AudioListener3D").clear_current()
	
	var player_listener = current_driver.find_child("*AudioListener3D*", true, false)
	if player_listener:
		player_listener.make_current()
		
	var player_cam = current_driver.find_child("*Camera3D*", true, false) as Camera3D
	if player_cam:
		player_cam.make_current()
	
	if "standing_shape" in current_driver or "crouching_shape" in current_driver:
		current_driver.standing_shape.set_deferred("disabled", false)
		current_driver.crouching_shape.set_deferred("disabled", false)
		
	current_driver.set_physics_process(true)
	current_driver = null


func _on_interior_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		GameManager.is_inside_van = true
		print("PLAYER: Entered van")

func _on_interior_body_exited(body: Node3D) -> void:
	if body is CharacterBody3D:
		if is_being_driven and body == current_driver:
			return
		GameManager.is_inside_van = false
		print("PLAYER: Exited van")

func _surface_to_audio_key(surface: TerrainGenerator.Surface) -> String:
	match surface:
		TerrainGenerator.Surface.ASPHALT, TerrainGenerator.Surface.METAL:
			return "asphalt"
		TerrainGenerator.Surface.DIRT, TerrainGenerator.Surface.COASTLINE:
			return "dirt"
		TerrainGenerator.Surface.GRASS, TerrainGenerator.Surface.VERGE:
			return "grass"
		TerrainGenerator.Surface.FARM_MUD, TerrainGenerator.Surface.SHALLOW_WATER:
			return "mud"
		_:
			return "grass"

func _update_tire_audio(delta: float) -> void:
	var speed: float = Vector3(linear_velocity.x, 0.0, linear_velocity.z).length()
	var speed_factor: float = 0.0
	if speed > min_audible_speed:
		speed_factor = clampf(speed / full_volume_speed, 0.0, 1.0)

	var counts := {"asphalt": 0, "dirt": 0, "grass": 0, "mud": 0}
	for i in range(wheels.size()):
		if wheel_rays[i].is_colliding():
			var key: String = _surface_to_audio_key(current_surfaces[i])
			counts[key] += 1

	var target_pitch: float = lerpf(0.8, 1.25, clampf(speed / (full_volume_speed * 1.5), 0.0, 1.0))

	for key in _tire_players:
		var player: AudioStreamPlayer = _tire_players[key]
		if player == null or player.stream == null:
			continue

		var wheel_share: float = float(counts[key]) / float(wheels.size())
		var target_level: float = wheel_share * speed_factor
		var current_level: float = move_toward(_tire_levels[key], target_level, delta * audio_fade_speed)
		_tire_levels[key] = current_level

		if current_level <= 0.001:
			player.volume_db = -80.0
		else:
			player.volume_db = base_tire_db + linear_to_db(current_level)
		player.pitch_scale = target_pitch
