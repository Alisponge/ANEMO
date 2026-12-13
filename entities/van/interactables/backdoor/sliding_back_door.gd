@tool
extends Node3D

enum CoilDirection { NEG_X, POS_X, NEG_Z, POS_Z }

@export_category("Shutter Layout")
@export var coil_direction: CoilDirection = CoilDirection.NEG_X:
	set(v):
		coil_direction = v
		_rebuild_door()

@export var coil_radius: float = 0.18:
	set(v):
		coil_radius = maxf(0.06, v)
		_rebuild_door()

@export var coil_y_offset: float = 0.0:
	set(v):
		coil_y_offset = v
		_rebuild_door()

@export var slat_gap_adjust: float = 0.0: # Negative pulls slats tighter, positive spreads them
	set(v):
		slat_gap_adjust = v
		_rebuild_door()

@export var bottom_hang_offset: float = 0.25 # How far DoorBottom hangs down when fully open

@export_range(0.0, 1.0, 0.01) var editor_preview_progress: float = 0.0:
	set(v):
		editor_preview_progress = v
		if is_node_ready() and Engine.is_editor_hint():
			update_slats(editor_preview_progress)

@export_category("Velocities / Accelerations")
@export var initial_drop_speed: float = 0.4
@export var drop_acceleration: float = 6.5

@export_category("Audio")
@export var door_thud: AudioStreamPlayer3D
@export var door_falling: AudioStreamPlayer3D
@export var num_door_slide_noises: float = 12.0

@onready var drag_component = get_node_or_null("LinearDragComponent")
@onready var door_path: Path3D = get_node_or_null("DoorPath")
@onready var click_area: Area3D = get_node_or_null("LinearDragComponent/ClickArea")
@onready var body_collider: CollisionShape3D = get_node_or_null("StaticBody3D/CollisionShape3D")

var slat_followers: Array[PathFollow3D] = []
var slat_centers: Array[float] = []
var total_door_height: float = 1.0
var initial_collider_height: float = 1.0
var initial_collider_y: float = 0.0
var is_open: bool = false
var current_speed: float = 0.0
var last_played_notch: int = 0

func _ready() -> void:
	_rebuild_door()
	
	if Engine.is_editor_hint():
		update_slats(editor_preview_progress)
		return
	
	if body_collider and body_collider.shape is BoxShape3D:
		initial_collider_height = body_collider.shape.size.y
		initial_collider_y = body_collider.position.y
	
	if drag_component:
		drag_component.progress = 0.0
	is_open = false
	update_slats(0.0)
	
	print("BackSlidingDoor built -> ", slat_followers.size(), " slats | measured height: ", snappedf(total_door_height, 0.001), "m")
	
	await get_tree().process_frame
	AudioManager.door_closed.emit()

func _rebuild_door() -> void:
	if not is_node_ready():
		return
	if not door_path:
		door_path = get_node_or_null("DoorPath")
	if not door_path:
		return
	
	_collect_and_measure_slats()
	_build_curve()
	update_slats(editor_preview_progress if Engine.is_editor_hint() else 0.0)

func _collect_and_measure_slats() -> void:
	slat_followers.clear()
	slat_centers.clear()
	
	var running_height: float = 0.0
	for child in door_path.get_children():
		if child is PathFollow3D:
			child.loop = false
			child.rotation_mode = PathFollow3D.ROTATION_NONE
			slat_followers.append(child)
			
			var h: float = 0.2
			for sub in child.get_children():
				if sub is MeshInstance3D and sub.mesh:
					# Measure true rendered bounds in DoorPath space (includes both follower and mesh scale/rotation)
					var basis_in_path: Basis = Basis.from_scale(child.scale) * sub.transform.basis
					var bounds: AABB = Transform3D(basis_in_path, Vector3.ZERO) * sub.mesh.get_aabb()
					h = maxf(0.01, bounds.size.y + slat_gap_adjust)
					
					# Center mesh geometry vertically on its PathFollow3D pivot
					if not is_zero_approx(child.scale.y):
						sub.position = Vector3(0.0, -bounds.get_center().y / child.scale.y, 0.0)
					break
			
			slat_centers.append(running_height + (h * 0.5))
			running_height += h
	
	if running_height > 0.0:
		total_door_height = running_height

func _build_curve() -> void:
	var curve := Curve3D.new()
	curve.closed = false
	curve.up_vector_enabled = false
	curve.bake_interval = 0.02
	
	var dir_vec: Vector3
	match coil_direction:
		CoilDirection.NEG_X: dir_vec = Vector3(-1.0, 0.0, 0.0)
		CoilDirection.POS_X: dir_vec = Vector3(1.0, 0.0, 0.0)
		CoilDirection.NEG_Z: dir_vec = Vector3(0.0, 0.0, -1.0)
		CoilDirection.POS_Z: dir_vec = Vector3(0.0, 0.0, 1.0)
	
	var half_h: float = total_door_height * 0.5
	var top_y: float = half_h + coil_y_offset
	
	# Vertical doorway track
	curve.add_point(Vector3(0.0, -half_h, 0.0))
	curve.add_point(Vector3(0.0, top_y, 0.0))
	
	# Automatic spiral coil behind the top header
	var min_r: float = maxf(coil_radius * 0.35, 0.04)
	var spacing_per_turn: float = maxf(coil_radius * 0.25, 0.03)
	var target_spiral_len: float = total_door_height * 1.35
	var spiral_len: float = 0.0
	var angle: float = 0.0
	var step_angle: float = PI / 12.0
	var prev_pt := Vector3(0.0, top_y, 0.0)
	var safety: int = 0
	
	while spiral_len < target_spiral_len and safety < 240:
		angle += step_angle
		safety += 1
		var r: float = maxf(min_r, coil_radius - (angle / TAU) * spacing_per_turn)
		var inward: float = coil_radius - (r * cos(angle))
		var y: float = top_y + (r * sin(angle))
		var pt: Vector3 = (dir_vec * inward) + Vector3(0.0, y, 0.0)
		spiral_len += prev_pt.distance_to(pt)
		curve.add_point(pt)
		prev_pt = pt
	
	door_path.curve = curve

func _process(delta: float) -> void:
	if Engine.is_editor_hint() or not drag_component:
		return
	
	# Gravity drop when released partway up
	if not drag_component.is_dragging and drag_component.progress > 0.0 and drag_component.progress < 1.0:
		current_speed *= exp(drop_acceleration * delta)
		drag_component.progress = move_toward(drag_component.progress, 0.0, current_speed * delta)
	else:
		current_speed = initial_drop_speed
	
	# Shutter notch audio & slam impact
	var current_notch: int = floori(drag_component.progress * num_door_slide_noises)
	if current_notch != last_played_notch:
		if door_falling:
			door_falling.play()
		last_played_notch = current_notch
		
		if current_notch == 0:
			if door_thud:
				door_thud.volume_linear = clamp(remap(current_speed, 0.0, 5.5, 0.0, 1.0), 0.0, 1.0)
				door_thud.play()
			GameManager.camera_shake_pulse.emit(current_speed / 20.0)
	
	update_slats(drag_component.progress)
	check_door_state()

func update_slats(progress: float) -> void:
	if slat_followers.is_empty() or not door_path or not door_path.curve:
		return
	
	var max_roll: float = maxf(0.0, total_door_height - bottom_hang_offset)
	var roll_offset: float = progress * max_roll
	var curve: Curve3D = door_path.curve
	var max_len: float = curve.get_baked_length()
	var pitch_around_z: bool = (coil_direction == CoilDirection.NEG_X or coil_direction == CoilDirection.POS_X)
	
	for i in range(slat_followers.size()):
		var dist: float = clampf(slat_centers[i] + roll_offset, 0.0, max_len)
		slat_followers[i].progress = dist
		
		var p_back: Vector3 = curve.sample_baked(clampf(dist - 0.01, 0.0, max_len))
		var p_ahead: Vector3 = curve.sample_baked(clampf(dist + 0.01, 0.0, max_len))
		var tangent: Vector3 = (p_ahead - p_back).normalized()
		if tangent.length_squared() > 0.0001:
			if pitch_around_z:
				slat_followers[i].rotation = Vector3(0.0, 0.0, atan2(-tangent.x, tangent.y))
			else:
				slat_followers[i].rotation = Vector3(atan2(tangent.z, tangent.y), 0.0, 0.0)
	
	if Engine.is_editor_hint():
		return
	
	if click_area:
		click_area.global_position = slat_followers[0].global_position
	
	if body_collider and body_collider.shape is BoxShape3D:
		var remaining_ratio: float = clampf(1.0 - (roll_offset / total_door_height), 0.05, 1.0)
		var new_height: float = initial_collider_height * remaining_ratio
		body_collider.shape.size.y = new_height
		body_collider.position.y = initial_collider_y + (initial_collider_height - new_height) * 0.5

func check_door_state() -> void:
	if drag_component.progress > 0.015 and not is_open:
		is_open = true
		AudioManager.door_opened.emit()
	elif drag_component.progress <= 0.015 and is_open:
		is_open = false
		AudioManager.door_closed.emit()
