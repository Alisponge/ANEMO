extends MeshInstance3D

@export_category("Components")
@export var pivot: MeshInstance3D
@export var spindle: MeshInstance3D
@export var platter: MeshInstance3D
@export var audio_player: AudioStreamPlayer3D

var playing: bool = false

var current_vinyl: ItemData
var length: float = 0.0
var current_time: float = 0.0

func _ready() -> void:
	set_meta("right_hand", true)

func on_interact():
	print("Vinyl Player: 'Play' button pressed")
	
	if playing:
		stop_vinyl()
	elif !playing and platter.current_vinyl != null:
		play_vinyl()

func change_vinyl() -> void:
	current_vinyl = platter.current_vinyl
	
	if current_vinyl:
		match current_vinyl.display_name:
			"Vinyl (Reggae)":
				audio_player.stream = preload("res://environment/garage/furniture/vinylshelf/vinylplayer/songs/reggae.mp3")
				return
			"Vinyl (Indie)":
				audio_player.stream = preload("res://environment/garage/furniture/vinylshelf/vinylplayer/songs/indie.wav")
				return
	
func _physics_process(delta: float) -> void:
	
	if playing:
		
		if platter.current_vinyl == null: stop_vinyl()
		
		current_time += delta
		var ratio = current_time / length
		pivot.rotation_degrees.y = lerp(-20.0, -45.0, ratio)
		
		if current_time >= length:
			stop_vinyl()

func play_vinyl() -> void:
	
	# Tilt upwards
	
	var tilt_up_tween = get_tree().create_tween()
	tilt_up_tween.tween_property(pivot, "rotation_degrees:z", 2.0, 1.0)
	
	await tilt_up_tween.finished
	
	# Move to the stating position
	
	var shift_to_start_tween = get_tree().create_tween()
	shift_to_start_tween.tween_property(pivot, "rotation_degrees:y", -20.0, 2.0)
	
	await shift_to_start_tween.finished
	
	# Tilt downwards into the vinyl
	
	var tilt_down_tween = get_tree().create_tween()
	tilt_down_tween.tween_property(pivot, "rotation_degrees:z", -2, 1.0)
	
	await tilt_down_tween.finished
	
	# Determine current song length
	
	var current_song
	
	if audio_player.stream:
		current_song = audio_player.stream
	else:
		current_song = null
		return
	
	length = current_song.get_length()
	
	current_time = 0.0
	playing = true
	
	audio_player.play()

func stop_vinyl() -> void:
	
	audio_player.stop()
	
	playing = false
	current_time = 0.0
	
	# Tilt upwards
	
	var tilt_up_tween = get_tree().create_tween()
	tilt_up_tween.tween_property(pivot, "rotation_degrees:z", 2.0, 1.0)
	
	await tilt_up_tween.finished
	
	# Shift to original resting position
	
	var shift_to_rest_tween = get_tree().create_tween()
	shift_to_rest_tween.tween_property(pivot, "rotation_degrees:y", 0.0, 2.0)
	
	await shift_to_rest_tween.finished
	
	# Level out
	
	var tilt_down_tween = get_tree().create_tween()
	tilt_down_tween.tween_property(pivot, "rotation_degrees:z", 0.0, 1.0)
	
	await tilt_down_tween.finished
