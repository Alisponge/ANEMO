extends Node3D

@export var right_hand: MeshInstance3D
@export var left_hand: MeshInstance3D

@export var standing_pos_right: Vector3 = Vector3(0.3, -0.8, -0.5)
@export var standing_pos_left: Vector3 = Vector3(-0.3, -0.8, -0.5)

var current_base_right: Vector3
var current_base_left: Vector3

var r_interacting: bool = false
var r_tracked_object: Node3D = null
var r_local_offset: Vector3
var r_reach_weight: float = 0.0

var l_interacting: bool = false
var l_tracked_object: Node3D = null
var l_local_offset: Vector3
var l_reach_weight: float = 0.0

var is_driving: bool = false
var is_transitioning: bool = false # Added to prevent instant teleporting
var r_drive_target: Node3D = null
var l_drive_target: Node3D = null

func _ready() -> void:
	current_base_right = standing_pos_right
	current_base_left = standing_pos_left
	
	if right_hand: right_hand.position = current_base_right
	if left_hand: left_hand.position = current_base_left

func _process(_delta: float) -> void:
	# Do not override positions if we are in the middle of sitting down/standing up
	if is_transitioning:
		return
		
	if right_hand:
		var r_base_pos: Vector3
		if is_driving and r_drive_target != null:
			r_base_pos = r_drive_target.global_position
		else:
			r_base_pos = to_global(current_base_right)
			
		if r_interacting and r_tracked_object != null:
			var r_target_pos = r_tracked_object.to_global(r_local_offset)
			right_hand.global_position = r_base_pos.lerp(r_target_pos, r_reach_weight)
		else:
			right_hand.global_position = r_base_pos

	if left_hand:
		var l_base_pos: Vector3
		if is_driving and l_drive_target != null:
			l_base_pos = l_drive_target.global_position
		else:
			l_base_pos = to_global(current_base_left)
			
		if l_interacting and l_tracked_object != null:
			var l_target_pos = l_tracked_object.to_global(l_local_offset)
			left_hand.global_position = l_base_pos.lerp(l_target_pos, l_reach_weight)
		else:
			left_hand.global_position = l_base_pos
		
func set_driving_mode(driving: bool, target_l: Node3D = null, target_r: Node3D = null) -> void:
	is_driving = driving
	l_drive_target = target_l
	r_drive_target = target_r
	is_transitioning = true 
	
	var tween = create_tween().set_parallel(true)
	
	if is_driving:
		if right_hand and target_r:
			tween.tween_property(right_hand, "global_position", target_r.global_position, 0.3).set_trans(Tween.TRANS_SINE)
		if left_hand and target_l:
			tween.tween_property(left_hand, "global_position", target_l.global_position, 0.3).set_trans(Tween.TRANS_SINE)
	else:
		if right_hand:
			tween.tween_property(right_hand, "position", standing_pos_right, 0.3).set_trans(Tween.TRANS_SINE)
		if left_hand:
			tween.tween_property(left_hand, "position", standing_pos_left, 0.3).set_trans(Tween.TRANS_SINE)
			
	tween.chain().tween_callback(func(): is_transitioning = false)

# Animations

func reach_out(target_node: Node3D, hit_point: Vector3, use_left_hand: bool = false) -> void:
	var tween = create_tween()
	
	if use_left_hand:
		l_interacting = true
		l_tracked_object = target_node
		l_local_offset = l_tracked_object.to_local(hit_point)
		tween.tween_property(self, "l_reach_weight", 1.0, 0.15).set_trans(Tween.TRANS_SINE)
	else:
		r_interacting = true
		r_tracked_object = target_node
		r_local_offset = r_tracked_object.to_local(hit_point)
		tween.tween_property(self, "r_reach_weight", 1.0, 0.15).set_trans(Tween.TRANS_SINE)
	
func poke_button(target_node: Node3D, hit_point: Vector3, use_left_hand: bool = false) -> void:
	var tween = create_tween()
	
	if use_left_hand:
		l_interacting = true
		l_tracked_object = target_node
		l_local_offset = l_tracked_object.to_local(hit_point)
		tween.tween_property(self, "l_reach_weight", 1.0, 0.1).set_trans(Tween.TRANS_SINE)
		tween.tween_property(self, "l_reach_weight", 0.0, 0.2).set_trans(Tween.TRANS_SINE)
		tween.tween_callback(func(): on_return_finished(true))
	else:
		r_interacting = true
		r_tracked_object = target_node
		r_local_offset = r_tracked_object.to_local(hit_point)
		tween.tween_property(self, "r_reach_weight", 1.0, 0.1).set_trans(Tween.TRANS_SINE)
		tween.tween_property(self, "r_reach_weight", 0.0, 0.2).set_trans(Tween.TRANS_SINE)
		tween.tween_callback(func(): on_return_finished(false))

func return_to_rest(use_left_hand: bool = false) -> void:
	var tween = create_tween()
	
	if use_left_hand:
		tween.tween_property(self, "l_reach_weight", 0.0, 0.2).set_trans(Tween.TRANS_SINE)
		tween.tween_callback(func(): on_return_finished(true))
	else:
		tween.tween_property(self, "r_reach_weight", 0.0, 0.2).set_trans(Tween.TRANS_SINE)
		tween.tween_callback(func(): on_return_finished(false))

func on_return_finished(is_left: bool) -> void:
	if is_left:
		l_interacting = false
		l_tracked_object = null
		l_reach_weight = 0.0 # Force reset just in case
	else:
		r_interacting = false
		r_tracked_object = null
		r_reach_weight = 0.0
