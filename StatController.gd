class_name StatController
extends Node

@export var _chracterClass:Enums.CharacterClass
@export var _chaacterLoadOut:CharacterLoadout
@export var _stat_groth_rate: Dictionary[Enums.BaseStats, float]
var _stats:Dictionary[Enums.BaseStats, float]
## Every stat starts here at level 1
const BASE_STAT := 10.0
## VITALITY -> max health
const BASE_HEALTH := 100.0
const HEALTH_PER_VIT := 10.0
## DEXTERITY -> crit chance
const CRIT_CHANCE_PER_DEX := 0.005   # 0.5% per point
const MAX_CRIT_CHANCE := 0.5         # never above 50%
const CRIT_MULTIPLIER := 1.5         # crits deal 150%
const BASE_XP := 100

var _player_controller:PlayerController
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_stats[Enums.BaseStats.STRENGTH]=BASE_STAT
	_stats[Enums.BaseStats.DEXTERITY]=BASE_STAT
	_stats[Enums.BaseStats.VITALITY]=BASE_STAT
	_stats[Enums.BaseStats.INTELLIGENCE]=BASE_STAT
	_player_controller = get_parent() as PlayerController
	G_Events.character_leveled_up.connect(on_character_leveled_up)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func on_character_leveled_up(level:int):
	increase_stats(level)
	
## stat(L) = floor(base + growth * (L - 1))
func increase_stats(level:int):
	for stat in _stats:
		_stats[stat] = floor(BASE_STAT + _stat_groth_rate.get(stat, 0.0) * (level - 1))

func get_stat(stat:Enums.BaseStats) -> float:
	return _stats.get(stat, 0.0)

## VITALITY: Max Health = 100 + VIT * 10
func max_health() -> float:
	return BASE_HEALTH + get_stat(Enums.BaseStats.VITALITY) * HEALTH_PER_VIT

## DEXTERITY: Crit Chance = DEX * 0.5% (max 50%)
func crit_chance() -> float:
	return minf(get_stat(Enums.BaseStats.DEXTERITY) * CRIT_CHANCE_PER_DEX, MAX_CRIT_CHANCE)

## Rolls for a crit and applies it
func _apply_crit(damage:float) -> float:
	if randf() < crit_chance():
		return damage * CRIT_MULTIPLIER
	return damage

## STRENGTH: plain attack (no ability). Physical Damage = weapon * (1 + STR * 0.01), can crit
func physical_damage(weapon_damage:int) -> int:
	return roundi(_apply_crit(AbilityData.physical_damage(weapon_damage, get_stat(Enums.BaseStats.STRENGTH))))

## Ability attack: feeds this character's stats into the ability's formula, can crit
func ability_damage(ability:AbilityData, weapon_damage:int) -> int:
	return roundi(_apply_crit(ability.raw_damage(weapon_damage, _stats)))

## INTELLIGENCE: the ability's cooldown after INT reduction
func ability_cooldown(ability:AbilityData) -> float:
	return ability.cooldown_with(_stats)

## xp required to reach next level
func xp_required(level:int)->float:
	return BASE_XP*pow(level,1.5)
