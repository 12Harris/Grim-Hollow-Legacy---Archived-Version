extends VBoxContainer

@onready var _buttons:={"StartButton":$StartButton, 
						"LoadButton":$LoadButton,
						"SettingsButton":$SettingsButton,
						"CreditsButton":$CreditsButton,
						"ExitButton":$ExitButton}


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_buttons["StartButton"].pressed.connect(on_start_button_pressed)
	_buttons["LoadButton"].pressed.connect(on_load_button_pressed)
	_buttons["SettingsButton"].pressed.connect(on_settings_button_pressed)
	_buttons["CreditsButton"].pressed.connect(on_credits_button_pressed)
	_buttons["ExitButton"].pressed.connect(on_exit_button_pressed)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _unhandled_input(event: InputEvent) -> void:
	print("event: ", event)

func on_start_button_pressed():
	if menu_ready():
		G_UI.fade_into_game()

func on_load_button_pressed():
	pass

func menu_ready():
	return get_parent().get_parent().menu_ready
	
func on_settings_button_pressed():
	pass
	
func on_credits_button_pressed():
	pass
	
func on_exit_button_pressed():
	pass

func fade_in_buttons():
	pass
