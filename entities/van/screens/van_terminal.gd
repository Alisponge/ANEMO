extends Node3D

@onready var line_edit = $ScreenFace/SubViewport/van_screen/MarginContainer/VBoxContainer/LineEdit
@onready var sub_viewport = $ScreenFace/SubViewport

@onready var scroll_container = $ScreenFace/SubViewport/van_screen/MarginContainer/VBoxContainer/ScrollContainer
@onready var rich_text_label = $ScreenFace/SubViewport/van_screen/MarginContainer/VBoxContainer/ScrollContainer/RichTextLabel
@onready var v_scroll = scroll_container.get_v_scroll_bar()

var player_node: CharacterBody3D

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("ui_accept") and line_edit.has_focus():
		submit_data()
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func submit_data() -> void:
	var player_input = line_edit.text
	GameManager.diagnosis = int(player_input)

func on_interact():
	#player_node.set_physics_process(false)
	print_packets()
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	line_edit.grab_focus()

func _input(event: InputEvent) -> void:
	if event is InputEventKey and line_edit.has_focus():
		sub_viewport.push_input(event)

func print_packets() -> void:
	rich_text_label.text = "> INITIATING DATA TRANSFER...\n"
	await get_tree().create_timer(1.0).timeout
	
	var total_speed: int = 0
	var count: int = GameManager.collected_packets.size()
	
	for i in range(count):
		var packet = GameManager.collected_packets[i]
		var speed_value = int(packet["value"])
		total_speed += speed_value
		
		rich_text_label.text += "> PACKET " + str(i + 1) + ": " + str(speed_value) + " MPH\n"
		
		await get_tree().process_frame
		scroll_container.scroll_vertical = int(v_scroll.max_value)
		
		await get_tree().create_timer(0.05).timeout
	
	var average: float = 0
	if count > 0:
		average = float(total_speed / count)
	
	rich_text_label.append_text("\n --- TRANSFER COMPLETE ---\n")
	rich_text_label.append_text("> TOTAL PACKETS: " + str(count) + "\n")
	rich_text_label.append_text("> AVG WIND SPEED: " + str(average) + " MPH\n")
	rich_text_label.append_text("> AWAITING CLASSIFICATION: \n")
	
	await get_tree().process_frame
	scroll_container.scroll_vertical = int(v_scroll.max_value)
