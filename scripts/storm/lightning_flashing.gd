extends OmniLight3D

@export var max_energy: float = 100
@export var time_lower_bound: float = 2
@export var time_upper_bound: float = 7

var timer: float = 0.0
var flash_time: float = 2.0

func _ready() -> void:
	light_energy = 0.0
	schedule_flash()
	
func _process(delta: float) -> void:
	timer += delta
	if timer >= flash_time:
		lightning_burst()
		schedule_flash()

func schedule_flash() -> void:
	timer = 0.0
	flash_time = randf_range(time_lower_bound, time_upper_bound)

func lightning_burst() -> void:
	print("Lightning flash")
	var tween = create_tween()
	
	tween.tween_property(self, "light_energy", max_energy, 0.05)
	tween.tween_property(self, "light_energy", max_energy * 0.2, 0.05)
	
	tween.tween_property(self, "light_energy", max_energy * 1.2, 0.08)
	
	tween.tween_property(self, "light_energy", 0.0, randf_range(0.3, 0.6))
