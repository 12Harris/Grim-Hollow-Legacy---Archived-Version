class_name Item
extends Node

## Represents an item that can be stored in the player inventory

@export var _maxAmount:=1
@export var _itemType:Enums.ItemType
@export var quest_id: String
@export var objective_id: String

var _amount:=0

func _init(itemType: Enums.ItemType=Enums.ItemType.values()[0] , amount:int=0) -> void:
	_itemType = itemType
	_amount = amount
	
func _ready() -> void:
	if G_GameState.is_removed(self):
		queue_free()

func collect() -> void:
	G_Events.item_collected.emit(_itemType, self)
	G_GameState.mark_removed(self)
	queue_free()
		
func increaseAmount(newAmount:int):
	var currentAmount := _amount
	while  _amount < _maxAmount && _amount < currentAmount + newAmount:
		_amount+=1

func decreaseAmount(newAmount:int):
	var currentAmount := _amount
	while  _amount < _maxAmount && _amount > currentAmount - newAmount:
		_amount-=1
		
func getAmount():
	return _amount

static func create(itemType: Enums.ItemType , amount:int) -> Item:
	var item:=Item.new(itemType, amount)
	return item
	
