extends Control

## The inventory UI Control Node

const MAX_ITEMS_PER_PAGE := 9
var _inventoryTextures:Dictionary[Enums.ItemType,Texture2D]= {}
var _currentPage=1

@onready var _gridContainer:GridContainer=get_node("PanelContainer/GridContainer")

func _ready() -> void:
	_inventoryTextures[Enums.ItemType.HAMMER] = preload("res://assets/hammer-100.png")
	
func _process(delta: float) -> void:
	pass

func show_inventory(inventorySet:BitSet):
	if visible:
		displayInventoryItems(inventorySet)

func displayInventoryItems(inventorySet:BitSet):
	var startBit = (_currentPage-1)*Config.SET_BITS_PER_ENTRY
	var endBit = startBit+Config.SET_BITS_PER_ENTRY-1
	for bit in range(startBit, endBit+1):
		if inventorySet.contains(bit):
			(_gridContainer.get_child(bit%MAX_ITEMS_PER_PAGE) as TextureRect).texture = _inventoryTextures[bit]
		else:
			(_gridContainer.get_child(bit%MAX_ITEMS_PER_PAGE) as TextureRect).texture = null
