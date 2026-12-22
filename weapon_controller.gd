class_name WeaponController
extends Node

var _equippedWeapon:Weapon
var _player:PlayerController
var weapon_entered_enemy:=false
var hit_enemy:NPC

@export var _weaponAttachment:BoneAttachment3D
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_player = get_parent() as PlayerController
	_equippedWeapon = _weaponAttachment.get_child(0)
	G_Events.weapon_entered.connect(on_weapon_entered)
	G_Events.weapon_exited.connect(on_weapon_exited)
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func on_weapon_entered(weapon:Weapon, node:Node3D):
	if node is NPC:
		weapon_entered_enemy = true
		hit_enemy = node

func on_weapon_exited(weapon:Weapon, node:Node3D):
	if node is NPC:
		weapon_entered_enemy = false
		hit_enemy = null
		
func weapon_damage():
	return _player._stat_controller.physical_damage(_equippedWeapon.get_damage())

func apply_damage():
	var damage = weapon_damage()
	hit_enemy.drain_health(damage)
