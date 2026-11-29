extends Node3D

@export_group("Hand Sprites")
@export var right_hand: Sprite3D
@export var left_hand: Sprite3D
@export var r_open: Texture
@export var l_open: Texture
@export var r_closed: Texture
@export var l_closed: Texture

@export_group("Other")
@export var standing_pos_right: Vector3 = Vector3(0.4, -0.8, -0.35)
@export var standing_pos_left: Vector3 = Vector3(0.4, -0.8, 0.35)
@export var is_van_cam: bool = false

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
var is_transitioning: bool = false
var r_drive_target: Node3D = null
var l_drive_target: Node3D = null

var current_tween: Tween = null

func _ready() -> void:
	if is_van_cam:
		toggle_hands(false)
	
	current_base_right = standing_pos_right
	current_base_left = standing_pos_left
	
	if right_hand: right_hand.position = current_base_right
	if left_hand: left_hand.position = current_base_left

func _process(_delta: float) -> void:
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

func _reset_tween() -> Tween:
	if current_tween and current_tween.is_valid():
		current_tween.kill()
	current_tween = create_tween()
	return current_tween

func set_driving_mode(driving: bool, target_l: Node3D = null, target_r: Node3D = null) -> void:
	var tween = _reset_tween().set_parallel(true)
	
	on_return_finished(true)
	on_return_finished(false)
	GameManager.left_hand_out = false
	GameManager.right_hand_out = false
	
	is_driving = driving
	l_drive_target = target_l
	r_drive_target = target_r
	is_transitioning = true
	
	if is_driving:
		toggle_hands(true)
		if right_hand and target_r:
			tween.tween_property(right_hand, "global_position", target_r.global_position, 0.3).set_trans(Tween.TRANS_SINE)
			tween.tween_callback(clench.bind("r"))
		if left_hand and target_l:
			tween.tween_property(left_hand, "global_position", target_l.global_position, 0.3).set_trans(Tween.TRANS_SINE)
			tween.tween_callback(clench.bind("l"))
		tween.chain().tween_callback(func(): is_transitioning = false)
	else:
		if right_hand:
			tween.tween_property(right_hand, "position", standing_pos_right, 0.3).set_trans(Tween.TRANS_SINE)
			tween.tween_callback(clench.bind("r"))
		if left_hand:
			tween.tween_property(left_hand, "position", standing_pos_left, 0.3).set_trans(Tween.TRANS_SINE)
			tween.tween_callback(clench.bind("l"))
		
		tween.chain().tween_callback(func():
			toggle_hands(false)
			is_transitioning = false
		)

func toggle_hands(state: bool) -> void:
	if right_hand: right_hand.visible = state
	if left_hand: left_hand.visible = state

# Animations

func reach_out(target_node: Node3D, hit_point: Vector3, use_left_hand: bool = false) -> void:
	if GameManager.currently_held_item: use_left_hand = true
	
	var tween = _reset_tween()
	
	if use_left_hand:
		GameManager.left_hand_out = true
		open("l")
		
		l_interacting = true
		l_tracked_object = target_node
		l_local_offset = l_tracked_object.to_local(hit_point)
		tween.tween_property(self, "l_reach_weight", 1.0, 0.15).set_trans(Tween.TRANS_SINE)
		tween.tween_callback(clench.bind("l"))
	else:
		GameManager.right_hand_out = true
		open("r")
		
		r_interacting = true
		r_tracked_object = target_node
		r_local_offset = r_tracked_object.to_local(hit_point)
		tween.tween_property(self, "r_reach_weight", 1.0, 0.15).set_trans(Tween.TRANS_SINE)
		tween.tween_callback(clench.bind("r"))

func poke_button(target_node: Node3D, hit_point: Vector3, use_left_hand: bool = false) -> void:
	if GameManager.currently_held_item: use_left_hand = true
	
	var tween = _reset_tween()
	
	if use_left_hand:
		open("l")
		l_interacting = true
		l_tracked_object = target_node
		l_local_offset = l_tracked_object.to_local(hit_point)
		tween.tween_property(self, "l_reach_weight", 1.0, 0.1).set_trans(Tween.TRANS_SINE)
		tween.tween_property(self, "l_reach_weight", 0.0, 0.2).set_trans(Tween.TRANS_SINE)
		tween.tween_callback(func(): on_return_finished(true))
		tween.tween_callback(clench.bind("l"))
	else:
		open("r")
		r_interacting = true
		r_tracked_object = target_node
		r_local_offset = r_tracked_object.to_local(hit_point)
		tween.tween_property(self, "r_reach_weight", 1.0, 0.1).set_trans(Tween.TRANS_SINE)
		tween.tween_property(self, "r_reach_weight", 0.0, 0.2).set_trans(Tween.TRANS_SINE)
		tween.tween_callback(func(): on_return_finished(false))
		tween.tween_callback(clench.bind("r"))

func return_to_rest(use_left_hand: bool = false) -> void:
	if GameManager.left_hand_out: use_left_hand = true
	if GameManager.right_hand_out: use_left_hand = false
	
	var tween = _reset_tween()
	
	if use_left_hand:
		open("l")
		GameManager.left_hand_out = false
		
		tween.tween_property(self, "l_reach_weight", 0.0, 0.2).set_trans(Tween.TRANS_SINE)
		tween.tween_callback(func(): on_return_finished(true))
		tween.tween_callback(clench.bind("l"))
	else:
		open("r")
		GameManager.right_hand_out = false
		
		tween.tween_property(self, "r_reach_weight", 0.0, 0.2).set_trans(Tween.TRANS_SINE)
		tween.tween_callback(func(): on_return_finished(false))
		tween.tween_callback(clench.bind("r"))

func on_return_finished(is_left: bool) -> void:
	if is_left:
		l_interacting = false
		l_tracked_object = null
		l_reach_weight = 0.0
	else:
		r_interacting = false
		r_tracked_object = null
		r_reach_weight = 0.0

func clench(hand: String) -> void:
	if hand == "r" and right_hand:
		right_hand.texture = r_closed
	elif hand == "l" and left_hand:
		left_hand.texture = l_closed

func open(hand: String) -> void:
	if hand == "r" and right_hand:
		right_hand.texture = r_open
	elif hand == "l" and left_hand:
		left_hand.texture = l_open
