class_name MainMenuArea
extends Area3D

@onready var viewport:=$MenuViewport
@export var menu_sprite:Sprite3D  # size of the quad/sprite in world units
var selected:=false
var _mouse_inside := false
var menu_ready:= false

const MENU_DESTINATION := Vector3(6.92,-2.52,5.261)
func _ready() -> void:
	G_InputManager.object_selected.connect(on_object_selected)
	G_InputManager.object_deselected.connect(on_object_deselected)
	
		
func on_object_selected(node:Node, pos:Vector3):
	if node == self:
		print("main menu selected")
		selected = true

func on_object_deselected(node:Node):
	if node == self:
		print("main menu deselected")
		selected = false
		
func _unhandled_input(event: InputEvent) -> void:

	if not event is InputEventMouse:
		return
	var hit := G_InputManager.raycast_from_mouse(event.position)
	if hit.is_empty() or hit.collider != self:
		_on_mouse_left()
		return
	_mouse_inside = true
	var local := menu_sprite.to_local(hit.position)
	var uv := Vector2(local.x, -local.y) / sprite_local_size(menu_sprite) + Vector2(0.5, 0.5)
	var pixel := uv * Vector2(viewport.size)

	var e := event.duplicate() 
	e.position = pixel
	e.global_position = pixel
	if menu_ready:
		viewport.push_input(e)
		get_viewport().set_input_as_handled()   # don't also click the 3D world
	
func sprite_local_size(s: Sprite3D) -> Vector2:
	var px: Vector2
	if s.region_enabled:
		px = s.region_rect.size
	else:
		px = s.texture.get_size() / Vector2(s.hframes, s.vframes)
	return px * s.pixel_size

func _on_mouse_left() -> void:
	if not _mouse_inside:
		return
	_mouse_inside = false
	# Push the virtual mouse far away so buttons drop their hover state.
	var e := InputEventMouseMotion.new()
	e.position = Vector2(-1000, -1000)
	e.global_position = e.position
	viewport.push_input(e)

func fade_in_menu() -> void:
	if menu_ready:
		return
	var t := create_tween()
	t.tween_property(menu_sprite, "modulate:a", 1.0, 1)
	t.parallel().tween_property(menu_sprite, "global_position",MENU_DESTINATION,1)
	await t.finished
	menu_ready = true
