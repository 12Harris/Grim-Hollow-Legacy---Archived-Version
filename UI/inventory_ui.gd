extends Control

## The inventory UI Control Node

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
	for itemType in _inventoryTextures:
		var index:= inventorySet.getSubArrayIndex(itemType)
		if _currentPage == index+1 && inventorySet.contains(itemType):
			(_gridContainer.get_child(itemType) as TextureRect).texture = _inventoryTextures[itemType]
