extends Control

@export var tasks_label: Label
@export var minimised_label: Label
@export var vbox: VBoxContainer

var visible_state: bool = true
var mission_tasks: Array 

func _ready() -> void:
	
	GameManager.toggle_task_state.connect(toggle_task_state)
	GameManager.update_task_number.connect(update_task_number)
	
	mission_tasks= GameManager.current_mission_information["tasks"]
	
	set_label()

func set_label() -> void:
	var text: String
	for t in mission_tasks:
		var x: String = " "
		var n: String = ""
		if t["completed"] == true:
			x = "X"
		if int(t["number"]) - int(t["current_number"]) > 1:
			n = " (" + str(t["number"] - t["current_number"]) + ")"
			
		text = text + " [" + x + "]" + n + " " + t["name"] + "\n"
	text = text + str("Extract at the Elevator")
	tasks_label.text = text

func update_task_number():
	set_label()
	
func toggle_task_state(state: bool, task: String) -> void:
	if state and task:
		for t in mission_tasks:
			if t["name"] == task:
				t["completed"] = state
				set_label()
				return
				
	else:
		print("TASK MANAGER: Task not found")

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("tab"):
		toggle_minimised()

func toggle_minimised() -> void:
	if visible_state == true:
		visible_state = false
		minimise()
	elif visible_state == false:
		visible_state = true
		expand()

func minimise() -> void:
	vbox.hide()
	minimised_label.show()

func expand() -> void:
	vbox.show()
	minimised_label.hide()
