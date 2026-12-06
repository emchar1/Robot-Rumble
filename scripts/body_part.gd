extends Resource
class_name BodyPart

# PROPERTIES

enum Type { 
	HEAD, TORSO, ARMS, LEGS
}

const NEXT_LEVEL = 10

@export var type: Type
@export var stats: Stat
@export var ability1: Ability
@export var ability2: Ability
@export var ability3: Ability

var hp: float = 100.0
var lvl: int:
	get:
		return get_lvl(stats.pwr) + get_lvl(stats.def) + get_lvl(stats.spd)


# FUNCTIONS

func get_lvl(stat: int) -> int:
	return floori(float(stat) / float(NEXT_LEVEL))


func update_ability_cooldowns() -> void:
	if ability1 != null:
		ability1.increment_cooldown()
	
	if ability2 != null:
		ability2.increment_cooldown()
	
	if ability3 != null:
		ability3.increment_cooldown()


func print_stats() -> void:
	var header: String = "   "
	
	match type:
		BodyPart.Type.HEAD:
			header += "HEAD"
		BodyPart.Type.TORSO:
			header += "TRSO"
		BodyPart.Type.ARMS:
			header += "ARMS"
		BodyPart.Type.LEGS:
			header += "LEGS"
	
	header += " LV" + str(lvl) + ": " + str(int(hp))
	header += ", " + str(stats.pwr)
	header += ", " + str(stats.def)
	header += ", " + str(stats.spd)
	
	print(header)
