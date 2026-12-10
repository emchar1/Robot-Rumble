extends Resource
class_name BodyPart

# PROPERTIES

enum Type {
	HEAD, TORSO, ARMS, LEGS
}

enum Status {
	HEALTHY, CRITICAL, DEAD
}

signal hp_did_update(current_hp: float)
signal status_did_change(current_status: Status)

const NEXT_LEVEL = 10

@export var type: Type
@export var abilities: Array[Ability]

var health_status: Status = Status.HEALTHY
var stats: Stat = Stat.new()
var hp: float = 100.0

var lvl: int:
	get:
		return _get_lvl(stats.pwr) + _get_lvl(stats.def) + _get_lvl(stats.spd)


# FUNCTIONS

func setup(pwr: int, def: int, spd: int) -> void:
	stats = Stat.new(pwr, def, spd)


func update_ability_cooldowns() -> void:
	for ability in abilities:
		if ability != null:
			ability.increment_cooldown()


func reset_ability_cooldowns() -> void:
	for ability in abilities:
		if ability != null:
			ability.reset_cooldown()


func update_hp(amount: float) -> void:
	hp = max(min(100.0, hp + amount), 0.0)
	
	hp_did_update.emit(hp)
	_update_status()


# OUTPUT FUNCTIONS

func get_type_description() -> String:
	var desc: String = ""
	
	match type:
		BodyPart.Type.HEAD:
			desc = "HEAD"
		BodyPart.Type.TORSO:
			desc = "TRSO"
		BodyPart.Type.ARMS:
			desc = "ARMS"
		BodyPart.Type.LEGS:
			desc = "LEGS"
	
	return desc


func print_stats() -> void:
	var header: String = "   "
	
	header += get_type_description()
	header += " LV" + str(lvl) + ": " + str(int(hp))
	header += ", " + str(stats.pwr)
	header += ", " + str(stats.def)
	header += ", " + str(stats.spd)
	
	print(header)


# HELPER FUNCTIONS

func _get_lvl(stat: int) -> int:
	return floori(float(stat) / float(NEXT_LEVEL))


func _update_status() -> void:
	var new_status: Status
	
	if hp <= 0:
		new_status = Status.DEAD
	elif hp < 25:
		new_status = Status.CRITICAL
	else:
		new_status = Status.HEALTHY
	
	if health_status != new_status:
		health_status = new_status
		status_did_change.emit(new_status)
