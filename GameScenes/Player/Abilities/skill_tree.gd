class_name SkillTree
extends Node

@export var _category:String=""
@export var _skillData:Array[AbilityData]
var _tree:TreeNode
var extra_points:=0
var minLevel=0
var auto_show:=false

func _ready():
	_tree = TreeNode.new(AbilityData.new(true))
	for data in _skillData:
		if not insert(_tree, data):
			_tree.add(data)         
	reorder_nodes()  
	for child in _tree.children:
		if child.value.requires_id != "":
			push_error("Skill '%s' requires unknown '%s'" % [child.value.id, child.value.requires_id])
	
	update_tree()
	print(_tree.pretty_print())
	G_UI.set_skilltree(self)   # lets the shortcut open the tree at any level
	G_Events.character_leveled_up.connect(on_character_leveled_up)
	minLevel = 1
	extra_points = 1
	_unlock_reached_children()

## ensures tree nodes are in correct order
func reorder_nodes():
	# iterate over a copy: add_child() removes the node from _tree.children
	for child in _tree.children.duplicate():
		if child.value.requires_id == "":
			continue                 
		var parent := _tree.find(func(n: TreeNode) -> bool:
			return n.value.id == child.value.requires_id)
		if parent != null and parent != child and not child.is_ancestor_of(parent):
			parent.add_child(child)

## inserts a new node under root if the ability requires root ability
func insert(root:TreeNode,data:AbilityData):
		if data.requires_id==root.value.id:
			root.add(data)
			return true
		else:
			var found:=false
			var i:=0
			while not found and i < root.children.size():
				found=insert(root.children[i],data)
				i+=1
			return found

func find(ability_id:String) -> TreeNode:
	return _tree.find(func(n: TreeNode) -> bool:
			return n.value.id ==ability_id)
			
func level_order() -> Array[TreeNode]:
	return _tree.level_order()

func spend_point(ability_id:String) -> TreeNode:
	var found = _tree.find(func(n: TreeNode) -> bool:
		return n.value.id == ability_id)
	if found and found.value.unlocked == true:
		found.value.rank+=1
		extra_points-=1
		for child in found.children:
			child.value.visible_in_ui = true
			print("child with ", child.value.minLevel, " unlocked: ",child.value.unlocked, "min level: ", minLevel)
			if child.value.minLevel <= minLevel:
				child.value.unlocked = true
			#minLevel = child.value.minLevel
		return found
	return null
		
func update_tree() -> void:
	var ordered:=_tree.level_order()
	for index in range(ordered.size() - 1, 0, -1):
		var node: TreeNode = ordered[index]
		var parent := node.get_parent()
		if node.value.rank > 0 || parent.value.rank > 0 || parent.is_root():
			node.value.unlocked = true
			node.value.visible_in_ui = true
		else:
			node.value.unlocked = false

func on_character_leveled_up(level:int) -> void:
	minLevel = level                 # highest level reached so far
	extra_points += 1
	_unlock_reached_children()
	G_UI.show_skilltree(self)

## Unlocks every skill whose parent has a rank and whose level is reached.
func _unlock_reached_children() -> void:
	for node in _tree.level_order().slice(1):
		var parent = node.get_parent()
		if (parent.is_root() or parent.value.rank > 0) and node.value.minLevel <= minLevel:
			node.value.unlocked = true
