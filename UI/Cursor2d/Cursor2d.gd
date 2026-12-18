extends TextureRect

## Display texture for the mouse cursor

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN  # hide the OS cursor, we're drawing our own
	mouse_filter = Control.MOUSE_FILTER_IGNORE   # so this node doesn't block clicks to what's under it
	top_level = true                              # ignore parent transforms, position in raw screen space
	get_viewport().size_changed.connect(_update_position)
	_update_position()
	
	# No mouse cursor when using a gamepad: hide the custom cursor, and show it again when using a mouse.
	G_InputManager.input_device_changed.connect(_on_input_device_changed)
	visible = not G_InputManager.is_using_gamepad()


func _on_input_device_changed(_device: int) -> void:
	visible = not G_InputManager.is_using_gamepad()


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_update_position()


func _update_position() -> void:
	#global_position = get_viewport().get_mouse_position() - size / 2  # center the texture on the cursor
	global_position = get_viewport().get_mouse_position()  # center the texture on the cursor
