extends Node3D

@export var drag_component: Node3D

@export var mist: GPUParticles3D
@export var lights: Array[MeshInstance3D]

@export_category("Light Materials")
@export var green: StandardMaterial3D
@export var red: StandardMaterial3D
@export var off: StandardMaterial3D

func _ready() -> void:
	lights_off()

func _process(delta: float) -> void:
	var cycles = drag_component.get_cycles()
	if cycles < 0.5:
		mist.emitting = false
		
		if lights[0].material_override != off:
			lights_off()
	elif cycles > 2.75:
		get_pressure(true)
		discharge(3)
	else:
		discharge(cycles)
	
	GameManager.pressure = get_pressure(false)

func discharge(level: float): # Shoots air out of the vents
	var amount: float = 100 * level
	mist.emitting = true
	mist.amount = amount

func get_pressure(display: bool): # CHANGE THIS FOR A BETTER SYSTEM LATER, RIGHT NOW UST PROPORTIONAL TO WIND SPEED, also prolly restructure because display bool is dumb and shit and stupid but easy
	var anemometer := get_tree().get_first_node_in_group("anemometer")
	var pressure: float = anemometer.current_wind_speed
	
	# between 50 (max pressure) to 150 (lowest pressure)
	
	if display == false:
		return pressure
	
	var weight = clampf(inverse_lerp(150.0, 50.0, pressure), 0.0, 1.0)
	var num_lights = snappedf(weight, 0.125) * 8
	var mat: StandardMaterial3D
	
	lights_off()
	
	if num_lights == 0: num_lights = 1
	
	if num_lights < 3:
		mat = red
	elif num_lights < 6:
		mat = green
	elif num_lights < 9:
		mat = green
	
	for x in range(num_lights):
		lights[x].material_override = mat
	
func lights_off():
	for l in lights:
		l.material_override = off
