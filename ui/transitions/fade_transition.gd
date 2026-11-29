extends CanvasLayer
@onready var color_rect = $ColorRect

func transition_to_scene(scene_path: String, fade: bool) -> void:
	
	if fade:
		var tween = create_tween()
		
		tween.tween_property(color_rect, "modulate:a", 1.0, 1.0)
		
		tween.tween_interval(1.0)
		
		tween.tween_callback(func(): get_tree().change_scene_to_file(scene_path))
		
		tween.tween_property(color_rect, "modulate:a", 0.0, 1.0)
	else:
		get_tree().change_scene_to_file(scene_path)

func fade_in(time: float) -> void:
	
	color_rect.color = Color8(0, 0, 0, 255)
	color_rect.modulate.a = 1.0
	
	var tween = create_tween()
	
	tween.tween_property(color_rect, "modulate:a", 0.0, time)
	
