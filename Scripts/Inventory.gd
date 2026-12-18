class_name Inventory
extends RefCounted

## Represents the player inventory

## Efficient storage of items
var inventorySet:BitSet
var _itemDict:Dictionary[Enums.ItemType,Item]

func _init() -> void:
	inventorySet = BitSet.new()

func insert(itemType:Enums.ItemType, item:Item, amount:int):
	inventorySet.insert(itemType)
	_itemDict[itemType] = Item.new(itemType)
	_itemDict[itemType].increaseAmount(amount)

func getItem(itemSlot:Enums.ItemType, amount:=1):
	var _item = _itemDict[itemSlot]
	if _item != null && _item.getAmount() >= amount:
		return _item
	return null

func to_dict() -> Dictionary:
	var result := {}
	result["itemArray"] = inventorySet.to_array()
	var items := {}
	for itemType:Enums.ItemType in _itemDict:
		items[itemType] = (_itemDict[itemType] as Item).getAmount()
	result["items"] = items
	return result

static func from_dict(d: Dictionary) -> Inventory:
	var inventory := Inventory.new()
	inventory.inventorySet.from_array(d.get("itemArray", []))
	var items: Dictionary = d.get("items", {})
	for key: String in items:
		var type := int(key) as Enums.ItemType
		inventory._itemDict[type] = Item.create(type, int(items[key]))
	return inventory	
