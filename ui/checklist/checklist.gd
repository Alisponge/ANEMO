extends Control

@export var tasks_label: Label
@export var minimised_label: Label
@export var vbox: VBoxContainer

var tasks: Array[Dictionary] = []
var visible_state: bool = true

func _ready() -> void:
	
	GameManager.toggle_task_state.connect(toggle_task_state)
	
	tasks.append({"name": "RECORD WIND SPEEDS", "completed": false})
	tasks.append({"name": "TAKE VIDEO", "completed": false})
	set_label()

func set_label() -> void:
	var text: String
	for t in tasks:
		var x: String = " "
		if t["completed"] == true:
			x = "X"
		text = text + " [" + x + "] " + t["name"] + "\n"
	text = text + str("Extract at the Elevator")
	tasks_label.text = text

func toggle_task_state(state: bool, task: String) -> void:
	if state and task:
		for t in tasks:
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
