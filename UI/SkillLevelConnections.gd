extends Control

var _connectionTexture:=preload("res://assets/SkillTree/skill-arrow.png")
const V_OFFSET = 20
func create_connection(from: Vector2, to: Vector2):
	
	var to_local := get_global_transform().affine_inverse()
	var line := Line2D.new()
	var start := to_local * (from + Vector2.DOWN * V_OFFSET)
	var end := to_local * (to + Vector2.UP * V_OFFSET)
	line.add_point(start)
	line.add_point(end)
	line.width = 2
	line.default_color = Color.BLACK
	add_child(line)
	create_arrow_connection(end, end-start)

func create_arrow_connection(pos:Vector2, dir:Vector2):
	
	var arrow := TextureRect.new()
	arrow.texture=_connectionTexture
	arrow.scale=Vector2(0.03,0.05)
	var tex_size := _connectionTexture.get_size()
	arrow.pivot_offset = tex_size / 2
	arrow.position = pos - tex_size / 2
	arrow.rotation = Vector2.DOWN.angle_to(dir)
	add_child(arrow)
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
