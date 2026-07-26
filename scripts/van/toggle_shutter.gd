extends CSGBox3D

@export var windshield_light: Light3D
@export var y_offset: float = -2.2 # Distance the shutter falls
@export var move_time: float = 0.5 # Seconds it takes for the shutter to fall

var is_closed: bool = false
@onready var open_y: float = position.y

func _unhandled_input(event):
	if event.is_action_pressed("interact"):
		toggle_shutter()

func toggle_shutter():
	is_closed = !is_closed
	windshield_light.visible = !is_closed
	
	var target_y = open_y + y_offset if is_closed else open_y
	
	var tween = create_tween()
	tween.tween_property(self, "position:y", target_y, move_time).set_trans(Tween.TRANS_QUAD)
