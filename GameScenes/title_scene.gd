extends Node

@export var _main_menu_area:Area3D

@onready var _logo:=$Logo
@onready var _logo_alpha_tex = preload("res://assets/TitleScreen/TItle Screen_alpha.png")
@onready var _logo_selected_tex = preload("res://assets/TitleScreen/TItle Screen_logo_selected.png")
@onready var _logo_normal_tex = preload("res://assets/TitleScreen/TItle Screen_logo.png")
@onready var _logo_bounds: Area3D = $Logo/LogoBounds

var logo_selected := false
var logo_clicked := false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_logo.texture = _logo_normal_tex
	G_InputManager.object_selected.connect(object_selected)
	G_InputManager.object_deselected.connect(object_deselected)
	G_InputManager.object_clicked.connect(object_clicked)


func object_selected(collider:Node, hit_pos:Vector3):
	if _main_menu_area != null and logo_clicked:
		return
	if collider == _logo_bounds:
		_logo.texture = _logo_selected_tex
		logo_selected = true

func object_deselected(collider:Node):
	if collider == _logo_bounds and logo_selected:
		_logo.texture = _logo_normal_tex
		logo_selected = false
		
func object_clicked(collider:Node, hit_pos:Vector2):
	if collider == _logo_bounds and logo_selected:
		logo_clicked = true
		if _main_menu_area != null:
			_main_menu_area.fade_in_menu()
