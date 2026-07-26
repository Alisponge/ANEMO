extends CharacterBody3D

const SPEED = 3.0
@export var van_node: VehicleBody3D

@export var mouse_sensitivity: float = 0.003
@onready var camera = $Camera3D

# Add a state flag to track driving status
var is_driving: bool = false

func _physics_process(delta: float) -> void:
	# Ignore player movement completely if currently driving
	if is_driving:
		return

	if not is_on_floor():
		velocity += get_gravity() * delta

	var input_dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)

	move_and_slide()

func _ready():
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if camera:
		camera.make_current()

func _unhandled_input(event):
	# Ignore mouse movement if currently driving
	if is_driving:
		return

	if event is InputEventMouseMotion:
		rotate_y(-event.relative.x * mouse_sensitivity)
		camera.rotate_x(-event.relative.y * mouse_sensitivity)
		camera.rotation.x = clamp(camera.rotation.x, deg_to_rad(-80), deg_to_rad(80))
		
	if event.is_action_pressed("drive"):
		if van_node and van_node.has_method("enter_seat"):
			if not van_node.is_being_driven:
				is_driving = true
				van_node.enter_seat(self)
				get_viewport().set_input_as_handled()
