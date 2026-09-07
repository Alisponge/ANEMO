extends MeshInstance3D

@export var standing_position: Vector3 = Vector3(0.3, -0.8, -0.5)
@export var driving_position: Vector3 = Vector3(0.3, -0.3, -0.5)

var current_base_position: Vector3

var is_interacting: bool = false
var tracked_object: Node3D = null
var local_hit_offset: Vector3
var reach_weight: float = 0.0 # where 0.0 is at the camera position, and 1.0 means touching the object

func _ready():
	current_base_position = standing_position
	position = standing_position
	hide()

func _process(_delta):
	if is_interacting and tracked_object != null:
		
		var current_global_base = get_parent().to_global(current_base_position)
		var current_global_target = tracked_object.to_global(local_hit_offset)
		
		global_position = current_global_base.lerp(current_global_target, reach_weight)

func set_driving_mode(is_driving: bool):
	var tween = create_tween()
	
	if is_driving:
		show()
		current_base_position = driving_position
		tween.tween_property(self, "position", current_base_position, 0.2).set_trans(Tween.TRANS_SINE)
	else:
		current_base_position = standing_position
		tween.tween_property(self, "position", current_base_position, 0.2).set_trans(Tween.TRANS_SINE)
		tween.tween_callback(hide)

# Animations

func reach_out(target_node: Node3D, hit_point: Vector3):
	show()
	is_interacting = true
	tracked_object = target_node
	local_hit_offset = tracked_object.to_local(hit_point)
	
	var tween = create_tween()
	tween.tween_property(self, "reach_weight", 1.0, 0.15).set_trans(Tween.TRANS_SINE)
	
func poke_button(target_node: Node3D, hit_point: Vector3):
	show()
	is_interacting = true
	tracked_object = target_node
	local_hit_offset = tracked_object.to_local(hit_point)

	var tween = create_tween()
	tween.tween_property(self, "reach_weight", 1.0, 0.1).set_trans(Tween.TRANS_SINE)
	tween.tween_property(self, "reach_weight", 0.0, 0.2).set_trans(Tween.TRANS_SINE)
	tween.tween_callback(on_return_finished)

func return_to_rest():
	var tween = create_tween()
	tween.tween_property(self, "reach_weight", 0.0, 0.2).set_trans(Tween.TRANS_SINE)
	tween.tween_callback(on_return_finished)

func on_return_finished():
	is_interacting = false
	tracked_object = null
	position = current_base_position
	if current_base_position == standing_position:
		hide()
