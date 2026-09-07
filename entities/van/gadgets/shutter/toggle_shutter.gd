extends Node3D

@export var side_y_offset: float = -2.2 # Distance the shutter falls
@export var fall_time: float = 0.5 # Seconds it takes for the  shutters to fall
@export var raise_time : float = 2 # Seconds it takes for the  shutters to raise up and hide
@export var is_front: bool 

var is_closed: bool = false
var current_tween: Tween

var front_open_pos := Vector3(-1.908, 3.819, 0)
var front_closed_pos := Vector3(-2.8, 2.583, 0)

@onready var open_y: float = position.y
@onready var shutter_thud_sound: AudioStreamPlayer3D = $shutter_thud_sound
@onready var shutter_slide_sound: AudioStreamPlayer3D = $shutter_slide_sound

func _ready() -> void:
	self.hide()

func _unhandled_input(event):
	var player = get_tree().get_first_node_in_group("player")
	if event.is_action_pressed("interact") and player.is_driving:
		toggle_shutter()

func toggle_shutter():
	
	if current_tween and current_tween.is_valid():
		current_tween.kill()
	
	if !is_closed:
		self.show()
	
	current_tween = create_tween()
	is_closed = !is_closed
	var target_y = open_y + side_y_offset if is_closed else open_y
	
	if !is_closed and !is_front:
		current_tween.tween_property(self, "position:y", target_y, raise_time).set_trans(Tween.TRANS_QUAD)
		current_tween.tween_callback(self.hide)
	elif is_closed and !is_front:
		current_tween.tween_property(self, "position:y", target_y, fall_time).set_trans(Tween.TRANS_QUAD)
	
	if !is_closed and is_front:
		current_tween.tween_property(self, "position", front_open_pos, raise_time).set_trans(Tween.TRANS_QUAD)
		current_tween.tween_callback(self.hide)
		if shutter_slide_sound:
			shutter_slide_sound.pitch_scale = randf_range(0.5, 0.7)
			shutter_slide_sound.play()
	elif is_closed and is_front:
		current_tween.tween_property(self, "position", front_closed_pos, fall_time).set_trans(Tween.TRANS_QUAD)
		if shutter_slide_sound:
			shutter_slide_sound.pitch_scale = randf_range(0.9, 1.1)
			shutter_slide_sound.play()
		if shutter_thud_sound:
			shutter_thud_sound.pitch_scale = randf_range(0.9, 1.1)
			current_tween.tween_callback(shutter_thud_sound.play)
