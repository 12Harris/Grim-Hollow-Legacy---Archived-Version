class_name AbilityData
extends Resource

@export var minLevel:int
@export var maxLevel:int
@export var id:String
@export var requires_id=""
@export var rank:=0
@export var base_multiplier := 1.0
@export var multiplier_per_rank := 0.1
@export var cooldown := 0.0
## Secondary stat scaling only, e.g. {DEXTERITY: 0.3}.
## STRENGTH is ignored here: it is applied once, globally, in physical_damage().
@export var scaling: Dictionary[Enums.BaseStats, float]

const MAX_RANK:=5
## Each point of STR adds 1% weapon damage.
const STR_DAMAGE_PER_POINT := 0.01
var unlocked:=false
var visible_in_ui:=false
## INTELLIGENCE shortens cooldowns: 0.5% per point, at most 40%
const COOLDOWN_REDUCTION_PER_INT := 0.005
const MAX_COOLDOWN_REDUCTION := 0.4

## Cooldown after INT reduction
func cooldown_with(attributes: Dictionary) -> float:
	var reduction := minf(attributes.get(Enums.BaseStats.INTELLIGENCE, 0) * COOLDOWN_REDUCTION_PER_INT, MAX_COOLDOWN_REDUCTION)
	return cooldown * (1.0 - reduction)

## Global rule: Physical Damage = weapon * (1 + STR * 0.01)
static func physical_damage(weapon_damage: int, strength: float) -> float:
	return weapon_damage * (1.0 + strength * STR_DAMAGE_PER_POINT)

func multiplier(r: int = rank) -> float:
	return base_multiplier + multiplier_per_rank * (r - 1)

func ability_power(weapon_damage: int, attributes: Dictionary) -> float:
	var power := physical_damage(weapon_damage, attributes.get(Enums.BaseStats.STRENGTH, 0))
	for stat in scaling:
		if stat == Enums.BaseStats.STRENGTH:
			continue # already counted in physical_damage()
		power += scaling[stat] * attributes.get(stat, 0)
	return power

func raw_damage(weapon_damage: int, attributes: Dictionary, r: int = rank) -> int:
	return roundi(ability_power(weapon_damage, attributes) * multiplier(r))
	
func _init(reset:bool=false) -> void:
	if reset:
		minLevel=0
		maxLevel=0
		id=""
	unlocked=false
		
func increaseRank():
	if rank < MAX_RANK:
		rank += 1
	
func _to_string() -> String:
	return id
