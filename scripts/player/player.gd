extends CharacterBody3D

const SPEED = 3.0
@export var van_node: VehicleBody3D
@export var mouse_sensitivity: float = 0.003

@onready var camera = $Camera3D
@onready var raycast: RayCast3D = $Camera3D/RayCast3D
@onready var left_hand = $Camera3D/left_hand
@onready var right_hand = $Camera3D/right_hand
@onready var message_label = $CanvasLayer/MarginContainer/MessageLabel

var current_interactable: Node = null
var is_driving: bool = false

var is_noclip: bool = false
@export var noclip_speed: float = 15.0

func _physics_process(delta: float) -> void:
	if is_driving:
		return
	if not is_on_floor():
		velocity += get_gravity() * delta
	if is_noclip:
		handle_noclip(delta)
		return
	var input_dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)
	move_and_slide()

func _ready():
	message_label.hide()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	GameManager.display_message.connect(display_message)
	if camera:
		camera.make_current()

func _unhandled_input(event):
	
	if event.is_action_pressed("drive"):
		if van_node and van_node.has_method("enter_seat"):
			if not van_node.is_being_driven:
				is_driving = true
				van_node.enter_seat(self)
				get_viewport().set_input_as_handled()
				
				left_hand.set_driving_mode(true)
				right_hand.set_driving_mode(true)
			elif van_node.is_being_driven:
				is_driving = false
				van_node.exit_seat()
				
				left_hand.set_driving_mode(false)
				right_hand.set_driving_mode(false)
	
	# Noclip
	
	if event.is_action_pressed("noclip"):
		is_noclip = !is_noclip
		if has_node("CollisionShape3D"):
			$CollisionShape3D.set_deferred("disabled", is_noclip)
	
	# Interaction framework
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			if raycast.is_colliding():
				var target = raycast.get_collider()
				var hit_point = raycast.get_collision_point()
				
				print("INTERACTION: Raycast hit: ", target.name)
				
				if target.has_method("start_interact"):
					print("INTERACTION: Target has function 'start_interact'")
					current_interactable = target
					current_interactable.start_interact()
					right_hand.reach_out(target, hit_point)
					
				elif target.has_method("on_interact"):
					print("INTERACTION: Target has function 'on_interact'")
					target.on_interact()
					right_hand.poke_button(target, hit_point)
		else:
			if current_interactable:
				if current_interactable.has_method("stop_interact"):
					current_interactable.stop_interact()
				current_interactable = null
				right_hand.return_to_rest()
	
	if event is InputEventMouseMotion and current_interactable:
		if current_interactable.has_method("process_drag"):
			current_interactable.process_drag(event.relative.y)

func handle_noclip(delta: float) -> void:
	var input_dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	
	var direction: Vector3 = (camera.global_transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	var vertical_move: float = 0.0
	if Input.is_physical_key_pressed(KEY_SPACE):
		vertical_move += 1.0
	if Input.is_physical_key_pressed(KEY_CTRL):
		vertical_move -= 1.0
		
	velocity = (direction * noclip_speed) + Vector3(0, vertical_move * noclip_speed, 0)
	
	global_position += velocity * delta
	
func display_message(message: String):
	message_label.show()
	message_label.text = message
	print("PLAYER: Message started")
	await get_tree().create_timer(4).timeout
	message_label.hide()
	message_label.text = ""
	GameManager.message_end.emit()
	print("PLAYER: Message ended")

func _process(delta: float) -> void:
	if is_driving:
		GameManager.player_pos = van_node.global_position
	else:
		GameManager.player_pos = self.global_position
