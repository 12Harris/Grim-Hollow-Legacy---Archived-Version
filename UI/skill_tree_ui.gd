extends Control
@onready var _skillLevels:=$SkillLevels
@onready var _skillConnections=$SkillConnections
@onready var _pointslabel=$PointsLabel
var skill_levels_dict = {}
var _skill_tree:SkillTree = null
var _build_id := 0   # bumps on every rebuild so older, still-waiting rebuilds stop
# Called when the node enters the scene tree for the first time.

func _ready() -> void:
	_skillConnections.add_theme_constant_override("separation", 20)
	
func init_skill_button(skill_id:String,button:Button) -> void:
	if button:
		button.pressed.connect(func():
			if _skill_tree.extra_points > 0:
				var node := _skill_tree.spend_point(skill_id)
				if node:
					_pointslabel.text = "Points remaining: "+str(_skill_tree.extra_points) 
					button.text = str(node.value.rank)
					if node:
						await get_tree().process_frame
						show_skill_tree(_skill_tree)
				)
			
func show_skill_tree(skill_tree:SkillTree):
	
	var children = _skillLevels.get_children()
	for child in _skillLevels.get_children():
		_skillLevels.remove_child(child)
		child.queue_free()
	for child in _skillConnections.get_children():
		_skillConnections.remove_child(child)
		child.queue_free()
	
	skill_levels_dict.clear()
	var level_order = skill_tree.level_order()
	var nodes: Array = level_order.slice(1)          # without the root
	nodes.sort_custom(func(a, b): return a.value.minLevel < b.value.minLevel)
	var current_level = -1
	var h_box: HBoxContainer = null
	_skill_tree = skill_tree
	_pointslabel.text = "Points remaining: "+str(_skill_tree.extra_points) 
	
	var i:=0
	while i < nodes.size():
		var node = nodes[i]
		if node.value.visible_in_ui:
			if  node.value.minLevel != current_level:
				h_box = HBoxContainer.new()
				h_box.add_theme_constant_override("separation", 20)
				_skillLevels.add_child(h_box)
				var label:=Label.new()
				label.text = "Level: " + str(node.value.minLevel) + "-"+ str(node.value.maxLevel) + "    "
				h_box.add_child(label)
				current_level = node.value.minLevel

			var label := Label.new()
			label.text = node.value.id if node.value.unlocked else "???"
			h_box.add_child(label)
			skill_levels_dict[node.value.id] = Vector2i(_skillLevels.get_child_count() - 1, h_box.get_child_count() - 1)
			var btn:Button = Button.new()
			btn.text = str(node.value.rank)
			h_box.add_child(btn)
			init_skill_button(node.value.id,btn)
		i += 1
			
	# Wait until the containers have finished positioning the labels.
	# A newer rebuild (shortcut + level-up + button) cancels this one.
	_build_id += 1
	var my_build := _build_id
	for _f in 2:   # VBox sorts first, its HBoxes the frame after
		await get_tree().process_frame
	if my_build != _build_id or not is_visible_in_tree():
		return
	for index in range(level_order.size() - 1, 0, -1):
		var node: TreeNode = level_order[index]
		if !node.value.visible_in_ui:
			continue
		var parent := node.get_parent()
		if parent == level_order[0]:
			continue                                         # no requirement -> no arrow
		if not skill_levels_dict.has(parent.value.id):
			continue                                         # parent not shown -> no arrow
		var from: Vector2i = skill_levels_dict[parent.value.id]
		var to: Vector2i = skill_levels_dict[node.value.id]
		var from_label: Control = _skillLevels.get_child(from.x).get_child(from.y)
		var to_label: Control = _skillLevels.get_child(to.x).get_child(to.y)
		var from_pos := from_label.global_position + from_label.size / 2
		var to_pos := to_label.global_position + to_label.size / 2
		_skillConnections.create_connection(from_pos,to_pos)
		
		print("fp: ", from_pos)
