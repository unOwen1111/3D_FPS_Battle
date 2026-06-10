extends CanvasLayer

@onready var main = $".."

func _on_room_pressed() -> void:
	#Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	hide()
	main.start_host()

func _on_join_pressed() -> void:
	#Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	hide()
	main.start_client()
