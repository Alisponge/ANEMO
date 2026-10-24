extends CharacterBody3D

const SPEED = 3.0
@export var van_node: VehicleBody3D
@export var message_label: Label

@onready var camera = $Camera3D
@export var hand_manager: Node3D
@onready var player_raycast: RayCast3D = $Camera3D/RayCast3D


var active_raycast: RayCast3D
var active_left_hand: Node3D
var active_right_hand: Node3D

var active_hand_manager: Node3D

var current_interactable: Node = null
var is_driving: bool = false

var is_noclip: bool = false
@export var noclip_speed: float = 15.0

# Inventory

var inventory: Array[ItemData] = [null, null, null]

var current_slot: int = 1
var current_item_instance

@export var slot_1: ColorRect
@export var slot_2: ColorRect
@export var slot_3: ColorRect

@export var slot_1_img: TextureRect
@export var slot_2_img: TextureRect
@export var slot_3_img: TextureRect

var slots: Array = [slot_1, slot_2, slot_3]

func pickup_item(item_id: String) -> bool:
	var item = ItemRegistry.get_item(item_id)
	if not item: return false
	
	for i in range(inventory.size()):
		if inventory[i] == null:
			inventory[i] = item
			print("INVENTORY: Picked up ", item.display_name, " in slot ", i)
			
			hold_item(i + 1)
			update_hotbar()
			
			return true
	
	print ("INVENTORY: Inventory full")
	return false

func update_hotbar() -> void:
	slot_1_img.texture = inventory[0].icon if inventory[0] != null else null
	slot_2_img.texture = inventory[1].icon if inventory[1] != null else null
	slot_3_img.texture = inventory[2].icon if inventory[2] != null else null

# INV - Hotbar

func hold_item(slot: int) -> void:
	unequip_item()
	
	if inventory[slot - 1] != null:
		current_item_instance = inventory[slot - 1].equip_scene.instantiate()
		camera.add_child(current_item_instance)

func unequip_item() -> void:
	if current_item_instance:
		current_item_instance.queue_free()
		current_item_instance = null

# INV - Dropping

func drop_item(slot: int) -> void:
	var item_data = inventory[slot - 1]
	if item_data == null:
		return
		
	unequip_item()
	
	if item_data.drop_scene:
		var physical_drop = item_data.drop_scene.instantiate()
		
		get_tree().current_scene.add_child(physical_drop)
		
		physical_drop.global_position = camera.global_position - camera.global_transform.basis.z * 1.5
	
	inventory[slot - 1] = null
	update_hotbar()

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
		
	active_raycast = player_raycast
	active_hand_manager = hand_manager
	
	pickup_item("flashlight")

func _unhandled_input(event):
	
	if event.is_action_pressed("drive"):
		if van_node and van_node.has_method("enter_seat"):
			if not van_node.is_being_driven:
				is_driving = true
				van_node.enter_seat(self)
				get_viewport().set_input_as_handled()
				
				active_raycast = van_node.get_node("driver_camera/RayCast3D")
				active_hand_manager = van_node.get_node("driver_camera/HandManager")
				
				active_left_hand = van_node.get_node("driver_camera/left_hand")
				active_right_hand = van_node.get_node("driver_camera/right_hand")
				
				
			elif van_node.is_being_driven:
				is_driving = false
				van_node.exit_seat()
	
				active_raycast = player_raycast
				active_hand_manager = hand_manager
	
	# Inventory
	
	if event.is_action_pressed("inv_1"):
		if current_slot == 1:
			current_slot = 0
			unequip_item()
		else:
			current_slot = 1
			slot_1.color = Color(0, 0, 0, 0.5)
			
			slot_2.color = Color(0, 0, 0, 0.16)
			slot_3.color = Color(0, 0, 0, 0.16)
			
			hold_item(1)
		
	if event.is_action_pressed("inv_2"):
		if current_slot == 2:
			current_slot = 0
			unequip_item()
		else:
			current_slot = 2
			slot_2.color = Color(0, 0, 0, 0.5)
			
			slot_1.color = Color(0, 0, 0, 0.16)
			slot_3.color = Color(0, 0, 0, 0.16)
			
			hold_item(2)
			
	if event.is_action_pressed("inv_3"):
		if current_slot == 3:
			current_slot = 0
			unequip_item()
		else:
			current_slot = 3
			slot_3.color = Color(0, 0, 0, 0.5)
			
			slot_1.color = Color(0, 0, 0, 0.16)
			slot_2.color = Color(0, 0, 0, 0.16)
			
			hold_item(3)
	
	if event.is_action_pressed("drop_item"):
		drop_item(current_slot)
	
	# Noclip
	
	if event.is_action_pressed("noclip"):
		is_noclip = !is_noclip
		if has_node("CollisionShape3D"):
			$CollisionShape3D.set_deferred("disabled", is_noclip)
	
	# Interaction framework
	
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			if active_raycast.is_colliding():
				var target = active_raycast.get_collider()
				var hit_point = active_raycast.get_collision_point()
				
				print("INTERACTION: Raycast hit: ", target.name)
				
				var use_left = target.get_meta("left_hand", false)
				if not use_left and target.get_parent() != null:
					use_left = target.get_parent().get_meta("left_hand", false)
				
				if target.has_method("start_interact"):
					print("INTERACTION: Target has function 'start_interact'")
					current_interactable = target
					current_interactable.start_interact()
					active_hand_manager.reach_out(target, hit_point, use_left)
					
				elif target.has_method("on_interact"):
					print("INTERACTION: Target has function 'on_interact'")
					target.on_interact()
					active_hand_manager.poke_button(target, hit_point, use_left)
					
				elif target.has_method("pickup_item"):
					print("INTERACTION: Target is an item")
					
					var id = target.pickup_item()
					
					var success = pickup_item(id)
					
					
				
		else:
			if current_interactable:
				var use_left = current_interactable.get_meta("left_hand", false)
				if not use_left and current_interactable.get_parent() != null:
					use_left = current_interactable.get_parent().get_meta("left_hand", false)
					
				if current_interactable.has_method("stop_interact"):
					current_interactable.stop_interact()
				current_interactable = null
				active_hand_manager.return_to_rest(use_left)
	
	if event is InputEventMouseMotion and current_interactable:
		if current_interactable.has_method("process_drag"):
			current_interactable.process_drag(event.relative)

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
