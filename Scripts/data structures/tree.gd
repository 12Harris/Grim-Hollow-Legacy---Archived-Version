class_name TreeNode
extends RefCounted

## Generic tree data structure.
## Every node holds an arbitrary value and an ordered list of children.
## The root node represents the whole tree.

var value: Variant
var children: Array[TreeNode] = []

## Weak reference to the parent: a strong one would create a
## parent <-> child reference cycle and RefCounted would never free the tree.
var _parent_ref: WeakRef = null


func _init(p_value: Variant = null) -> void:
	value = p_value


# ---------------------------------------------------------------------------
# Structure
# ---------------------------------------------------------------------------

func get_parent() -> TreeNode:
	return _parent_ref.get_ref() if _parent_ref != null else null

## Creates a new child holding `p_value` and returns it.
func add(p_value: Variant) -> TreeNode:
	return add_child(TreeNode.new(p_value))

## Adds an existing node (and its subtree) as the last child.
## If it already has a parent, it is moved here.
func add_child(child: TreeNode) -> TreeNode:
	assert(child != self and not child.is_ancestor_of(self),
		"add_child would create a cycle")
	child.detach()
	child._parent_ref = weakref(self)
	children.append(child)
	return child

func remove_child(child: TreeNode) -> bool:
	var i := children.find(child)
	if i == -1:
		return false
	children.remove_at(i)
	child._parent_ref = null
	return true

## Removes this node (with its subtree) from its parent.
func detach() -> void:
	var parent := get_parent()
	if parent != null:
		parent.remove_child(self)

func clear_children() -> void:
	for child in children:
		child._parent_ref = null
	children.clear()


# ---------------------------------------------------------------------------
# Queries
# ---------------------------------------------------------------------------

func is_root() -> bool:
	return get_parent() == null

func is_leaf() -> bool:
	return children.is_empty()

func get_root() -> TreeNode:
	var node := self
	while node.get_parent() != null:
		node = node.get_parent()
	return node

## Number of edges from the root to this node (root = 0).
func depth() -> int:
	var d := 0
	var node := get_parent()
	while node != null:
		d += 1
		node = node.get_parent()
	return d

## Number of edges on the longest path from this node down to a leaf (leaf = 0).
func height() -> int:
	var h := 0
	for child in children:
		h = maxi(h, child.height() + 1)
	return h

## Number of nodes in this subtree, including this node.
func size() -> int:
	var count := 1
	for child in children:
		count += child.size()
	return count

## True if `node` is somewhere below this node.
func is_ancestor_of(node: TreeNode) -> bool:
	var current := node.get_parent()
	while current != null:
		if current == self:
			return true
		current = current.get_parent()
	return false

## Nodes from the root down to this node (both included).
func path_from_root() -> Array[TreeNode]:
	var path: Array[TreeNode] = []
	var node := self
	while node != null:
		path.push_front(node)
		node = node.get_parent()
	return path

func get_leaves() -> Array[TreeNode]:
	var result: Array[TreeNode] = []
	for node in preorder():
		if node.is_leaf():
			result.append(node)
	return result


# ---------------------------------------------------------------------------
# Traversal
# ---------------------------------------------------------------------------

## Depth-first, parent before children: root, A, A1, A2, B, ...
func preorder() -> Array[TreeNode]:
	var result: Array[TreeNode] = []
	var stack: Array[TreeNode] = [self]
	while not stack.is_empty():
		var node: TreeNode = stack.pop_back()
		result.append(node)
		# push in reverse so the first child is processed first
		for i in range(node.children.size() - 1, -1, -1):
			stack.append(node.children[i])
	return result

## Depth-first, children before parent: A1, A2, A, B, root
func postorder() -> Array[TreeNode]:
	var result: Array[TreeNode] = []
	_postorder(self, result)
	return result

func _postorder(node: TreeNode, result: Array[TreeNode]) -> void:
	for child in node.children:
		_postorder(child, result)
	result.append(node)

## Breadth-first, level by level: root, A, B, A1, A2, ...
func level_order() -> Array[TreeNode]:
	var result: Array[TreeNode] = [self]
	var i := 0
	while i < result.size():
		result.append_array(result[i].children)
		i += 1
	return result


# ---------------------------------------------------------------------------
# Search
# ---------------------------------------------------------------------------

## First node (preorder) for which `predicate.call(node)` returns true, or null.
func find(predicate: Callable) -> TreeNode:
	for node in preorder():
		if predicate.call(node):
			return node
	return null

func find_all(predicate: Callable) -> Array[TreeNode]:
	var result: Array[TreeNode] = []
	for node in preorder():
		if predicate.call(node):
			result.append(node)
	return result

func find_value(p_value: Variant) -> TreeNode:
	return find(func(n: TreeNode) -> bool: return n.value == p_value)


# ---------------------------------------------------------------------------
# Serialization / Debug
# ---------------------------------------------------------------------------

## Only works if all values are serializable (numbers, strings, arrays, dictionaries...).
func to_dict() -> Dictionary:
	var child_dicts: Array = []
	for child in children:
		child_dicts.append(child.to_dict())
	return {"value": value, "children": child_dicts}

static func from_dict(data: Dictionary) -> TreeNode:
	var node := TreeNode.new(data.get("value"))
	for child_data: Dictionary in data.get("children", []):
		node.add_child(TreeNode.from_dict(child_data))
	return node

## Indented text view of the subtree, e.g. for print().
func pretty_print(indent := "") -> String:
	var text := indent + str(value) + "\n"
	for child in children:
		text += child.pretty_print(indent + "    ")
	return text

func _to_string() -> String:
	return "TreeNode(%s)" % str(value)
