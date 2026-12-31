extends Camera3D

@export_category("Camera Shake")
@export var max_shake_distance: float = 500
@export var max_shake_intensity: float = 1.5

@export_category("Camera / Raycast")
@export var is_driver_camera: bool = false
@export var raycast: RayCast3D

@export_category("UI")
@export_group("Crosshair")
@export var crosshair_dot: ColorRect
@export var crosshair_hand: TextureRect
@export var crosshair_closed_hand: TextureRect
@export_group("Interact Labels")
@export var interaction_label: Label


var noise: FastNoiseLite = FastNoiseLite.new()
var time: float = 0.0
var tornado: Node3D

func _ready() -> void:
	GameManager.camera_shake_pulse.connect(camera_shake)
	GameManager.lightning.connect(lightning)
	
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	noise.frequency = 0.5

func _process(delta: float) -> void:
	
	if not current: return
	
	# Interaction UI
	
	var is_hovering_interactive = false
	
	if raycast and raycast.is_colliding():
		var collider = raycast.get_collider()
		
		if collider and collider.is_in_group("interactive_objects"):
			if collider.has_method("can_interact"):
				if collider.can_interact():
					is_hovering_interactive = true
			else:
				is_hovering_interactive = true
				
	if interaction_label:
		interaction_label.visible = is_hovering_interactive
	
	# Crosshair hand
	
	var is_hovering_pickupable = false
	var is_hovering_grippable = false
	
	if raycast and raycast.is_colliding():
		var p_collider = raycast.get_collider()
		
		if p_collider and p_collider.is_in_group("pickupable_objects"):
			is_hovering_pickupable = true
		elif p_collider and p_collider.is_in_group("grippable_objects"):
			is_hovering_grippable = true
		else:
			is_hovering_pickupable = false
			is_hovering_grippable = false
	
	if crosshair_dot and crosshair_hand and crosshair_closed_hand:
		crosshair_dot.visible = not (is_hovering_pickupable or is_hovering_grippable)
		crosshair_hand.visible = is_hovering_pickupable
		crosshair_closed_hand.visible = is_hovering_grippable
		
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
		
		if GameManager.locked_into_monitor:
			return
		
		var input_y = event.relative.y
		if SettingsManager.invert_y: input_y *= -1.0
		if is_driver_camera:

			rotation.y -= event.relative.x * SettingsManager.sensitivity
			rotation.x -= input_y * SettingsManager.sensitivity
			
			rotation.x = clamp(rotation.x, deg_to_rad(-60), deg_to_rad(60))
			rotation.y = clamp(rotation.y, deg_to_rad(-90), deg_to_rad(180))
			
		else:
			rotation.x -= input_y * SettingsManager.sensitivity
			rotation.x = clamp(rotation.x, deg_to_rad(-80), deg_to_rad(80))
			
			var player_body = get_parent()
			
			rotation.y = 0.0
			
			if player_body:
				player_body.rotate_y(-event.relative.x * SettingsManager.sensitivity)
				
		
	# "E" Interaction
	
	if event.is_action_pressed("interact"):
		
		# If driving, ignore
		
		var player = get_tree().get_first_node_in_group("player")
		
		if player and player.is_driving:
			player.toggle_drive()
			get_viewport().set_input_as_handled()
			return
			
		if raycast and raycast.is_colliding():
			
			print("RAYCAST: Interacted with 'e' ")
			var collider = raycast.get_collider()
			
			if collider and collider.is_in_group("interactive_objects"):
				collider.interact(owner)

func reset_view() -> void:
	rotation = Vector3(0.0, deg_to_rad(90.0), 0.0)

func point_towards(target_pos: Vector3) -> void:
	if global_position.distance_to(target_pos) < 0.01:
		return
	
	look_at(target_pos)
	
	if is_driver_camera:
		rotation.x = clamp(rotation.x, deg_to_rad(-60), deg_to_rad(60))
		rotation.y = clamp(rotation.y, deg_to_rad(-90), deg_to_rad(180))
		rotation.z = 0.0
	else:
		
		var player_body = get_parent()
		if player_body and player_body is Node3D:
			var global_y_rotation = global_transform.basis.get_euler().y
			
			player_body.global_rotation.y = global_y_rotation
			
		rotation.x = clamp(rotation.x, deg_to_rad(-80), deg_to_rad(80))
		rotation.y = 0.0
		rotation.z = 0.0

# Door Thud Shake

var shake_tween: Tween

func camera_shake(strength: float) -> void:
	if shake_tween and shake_tween.is_valid():
		shake_tween.kill()

	shake_tween = create_tween()
	var steps := 6 # Amount of shakes
	var duration: float = 0.3
	var step_time := duration / steps
	
	for i in steps:
		var decay := 1.0 - (float(i) / steps)
		var target_h := randf_range(-strength, strength) * decay
		var target_v := randf_range(-strength, strength) * decay
		
		shake_tween.tween_property(self, "h_offset", target_h, step_time)
		shake_tween.parallel().tween_property(self, "v_offset", target_v, step_time)
		
	shake_tween.tween_property(self, "h_offset", 0.0, step_time)
	shake_tween.parallel().tween_property(self, "v_offset", 0.0, step_time)
	
# Lightning Shake

func lightning(pos: Vector3) -> void:
	var dist: float = global_position.distance_to(pos)
	if dist < 400:
		var weight: float = pow(1 - clampf(dist / 400.0, 0, 1.0), 2)
		var strength: float = lerpf(0, 0.12, weight)
		camera_shake(weight)
