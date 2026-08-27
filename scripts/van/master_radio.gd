extends Node3D

@onready var label: Label3D = $text_background/Label3D
var awaiting_press: bool = false
var message_queue: Array = []
var is_playing: bool = false

func _ready():
	label.hide()
	label.text = ""
	GameManager.send_radio_message.connect(await_button)

func await_button(message: String, sender: String):
	message_queue.append(sender + ": " + message)
	print("RADIO: Awaiting player input")
	
	if not is_playing:
		label.show()
		label.text = "> MESSAGE RECIEVED >"
		awaiting_press = true

func on_interact() -> void:
	if awaiting_press and not is_playing:
		var counter = 0
		is_playing = true
		awaiting_press = false
		
		while message_queue.size() > 0:
			counter += 1
			var displayed_message = message_queue.pop_front() 
			
			label.text = "> PLAYING MESSAGE " + str(counter)
			
			GameManager.display_message.emit(displayed_message)
			await GameManager.message_end
		
		is_playing = false
		counter = 0
		label.hide()
		
		if message_queue.size() > 0:
			label.show()
			label.text = "> MESSAGE RECEIVED >"
			awaiting_press = true
