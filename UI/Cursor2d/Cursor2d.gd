extends TextureRect

## Display texture for the mouse cursor

@export var gamepad_speed := 900.0       ## Pixel per secods at full Ausschlag
@export var hotspot := Vector2.ZERO

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN  # hide the OS cursor, we're drawing our own
	mouse_filter = Control.MOUSE_FILTER_IGNORE   # so this node doesn't block clicks to what's under it
	top_level = true                              # ignore parent transforms, position in raw screen space
	get_viewport().size_changed.connect(_update_position)
	_update_position()
	global_position = Vector2.ZERO
	# No mouse cursor when using a gamepad: hide the custom cursor, and show it again when using a mouse.
	G_InputManager.input_device_changed.connect(_on_input_device_changed)
	#visible = not G_InputManager.is_using_gamepad()

func set_active(active: bool) -> void:
	set_process(active)
	set_process_unhandled_input(active)
	
func _on_input_device_changed(_device: int) -> void:
	if not G_InputManager.is_using_gamepad():
		get_viewport().warp_mouse(global_position + hotspot)
	#visible = not G_InputManager.is_using_gamepad()

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		#print("update cursor: ", global_position)
		_update_position()

func _process(delta: float) -> void:
	if not G_InputManager.is_using_gamepad():
		return
		
	if G_UI._any_menu_open():
		return

	var scene = G_SceneManager.current_scene
	if not is_instance_valid(scene) or scene.scene_file_path != G_GameManager.TITLE_SCENE_PATH:
		return

	var move = G_InputManager.get_move_vector()
	if move == Vector2.ZERO:
		return

	var rect := get_viewport().get_visible_rect()
	var point = (global_position + hotspot + move * gamepad_speed * delta).clamp(
		rect.position, Vector2(rect.end.x - 40, rect.end.y - 50))
	global_position = point - hotspot

func _update_position() -> void:
	#global_position = get_viewport().get_mouse_position() - size / 2  # center the texture on the cursor
	if not G_InputManager.is_using_gamepad():
		global_position = get_viewport().get_mouse_position()  # center the texture on the cursor
		G_InputManager._joy_pad_cursor = global_position
