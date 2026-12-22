class_name Weapon
extends Node3D

@export var _weaponData:WeaponData
@onready var _hitBox:=$HitBox

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_hitBox.body_entered.connect(on_weapon_entered)
	_hitBox.body_exited.connect(on_weapon_exited)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func on_weapon_entered(body:Node):
	if body is PlayerController:
		return
	print("weapon hit: ", body)
	G_Events.weapon_entered.emit(self,body)

func on_weapon_exited(body:Node):
	G_Events.weapon_exited.emit(self,body)
	
func get_damage():
	return _weaponData._damage
