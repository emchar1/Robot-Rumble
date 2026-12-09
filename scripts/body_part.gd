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
@export var ability1: Ability
@export var ability2: Ability
@export var ability3: Ability

var health_status: Status = Status.HEALTHY
var stats: Stat = Stat.new()
var hp: float = 100.0

var lvl: int:
	get:
		return _get_lvl(stats.pwr) + _get_lvl(stats.def) + _get_lvl(stats.spd)

var ready_abilities: Array[Ability] = []


# FUNCTIONS

func setup(pwr: int, def: int, spd: int) -> void:
	stats = Stat.new(pwr, def, spd)
	
	if ability1 != null:
		if not ability1.readiness_changed.is_connected(_add_ability):
			ability1.readiness_changed.connect(_add_ability.bind(ability1))
	
	if ability2 != null:
		if not ability2.readiness_changed.is_connected(_add_ability):
			ability2.readiness_changed.connect(_add_ability.bind(ability2))
	
	if ability3 != null:
		if not ability3.readiness_changed.is_connected(_add_ability):
			ability3.readiness_changed.connect(_add_ability.bind(ability3))


func update_ability_cooldowns() -> void:
	if ability1 != null:
		ability1.increment_cooldown()
	
	if ability2 != null:
		ability2.increment_cooldown()
	
	if ability3 != null:
		ability3.increment_cooldown()


func reset_ability_cooldowns() -> void:
	if ability1 != null:
		ability1.reset_cooldown()
	
	if ability2 != null:
		ability2.reset_cooldown()
	
	if ability3 != null:
		ability3.reset_cooldown()


func update_hp(amount: float) -> void:
	hp = max(min(100.0, hp + amount), 0.0)
	
	hp_did_update.emit(hp)
	_update_status()


# ABILITY FUNCTIONS

func activate_ability(
	user: Robot,
	target: Robot,
	rng: RandomNumberGenerator
) -> void:
	if ready_abilities.is_empty():
		return
	
	if user.is_dead or target.is_dead:
		return
	
	print(user.robot_name, "'s available abilities: ", ready_abilities.size())
	for ready_ability in ready_abilities:
		print("   ", ready_ability.type_dict.description)
	
	var ability = ready_abilities.pop_front()
	ability.activate(self, user, target, rng)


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


# OUTPUT FUNCTIONS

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


# SIGNAL CONNECTION FUNCTIONS

func _add_ability(ready: bool, ability: Ability) -> void:
	if not ready:
		return
	
	ready_abilities.append(ability)
