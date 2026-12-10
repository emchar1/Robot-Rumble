extends Node3D
class_name Robot

# PROPERTIES

signal died

@export var robot_name: String
@export var body_parts: Array[BodyPart]

var lvl: int:
	get:
		var level := 0
		
		for part in body_parts:
			level += part.lvl
		
		return level

var combined_stats: Stat:
	get:
		var pwr: int = 0
		var def: int = 0
		var spd: int = 0
		
		for part in body_parts:
			pwr += get_total_pwr(part.type)
			def += get_total_def(part.type)
			spd += get_total_spd(part.type)
		
		return Stat.new(pwr, def, spd)

var is_dead: bool:
	get:
		var head = get_head()
		
		if head:
			return head.health_status == BodyPart.Status.DEAD
		else:
			return true

var ready_abilities: Array[Dictionary] = []


# FUNCTIONS

func _ready() -> void:
	for part in body_parts:
		part.status_did_change.connect(_status_changed.bind(part.type))


func setup(stats: Array[Stat]) -> void:
	if body_parts.size() != stats.size():
		return
	
	for i in range(body_parts.size()):
		body_parts[i].setup(stats[i].pwr, stats[i].def, stats[i].spd)
		
		for ability in body_parts[i].abilities:
			if ability \
			and not ability.readiness_changed.is_connected(_add_ability):
				ability.readiness_changed.connect(
					_add_ability.bind(ability, body_parts[i])
				)


# GAMEPLAY FUNCTIONS

func update_cooldowns() -> void:
	for part in body_parts:
		if part.health_status != BodyPart.Status.DEAD:
			part.update_ability_cooldowns(get_total_spd(part.type))


func reset_cooldowns() -> void:
	for part in body_parts:
		part.reset_ability_cooldowns()
	
	ready_abilities.clear()


func activate_abilities(target: Robot, rng: RandomNumberGenerator) -> void:
	if ready_abilities.is_empty():
		return
	
	if is_dead or target.is_dead:
		return
	
	print(robot_name, " available abilities: ", ready_abilities.size())
	for i in range(ready_abilities.size()):
		var _ability = ready_abilities[i]["ability"] as Ability
		var _body_part = ready_abilities[i]["body_part"] as BodyPart
		
		print(
			"   ",
			i,
			": ",
			_body_part.get_type_description(),
			" -> ",
			_ability.type_dict.description,
			" (",
			_ability.cooldown,
			"/",
			_ability.type_dict["cooldown_max"],
			")"
		)
	
	var attempts_left := ready_abilities.size()
	
	while attempts_left > 0:
		var ability_dict = ready_abilities.pop_front()
		var ability = ability_dict["ability"] as Ability
		var body_part = ability_dict["body_part"] as BodyPart
		
		attempts_left -= 1
		
		if not ability or not body_part:
			continue
		
		if ability.activate(body_part, self, target, rng):
			return


# DAMAGE/HEAL FUNCTIONS

func deal_damage(base_dmg: float, user_part: BodyPart) -> int:
	var dmg_dealt := base_dmg * get_total_pwr(user_part.type)
	
	#print("   ...dealing damage - base_dmg: ", base_dmg, ", dmg_dealt: ",
	#dmg_dealt, ", user_part: ", user_part.get_type_description())
	
	return int(dmg_dealt)


func receive_damage(dmg: float, base_def: float, target_part: BodyPart) -> int:
	var dmg_rcvd := base_def * get_total_def(target_part.type)
	var dmg_dealt := int(max(1, dmg - dmg_rcvd))
	
	target_part.update_hp(-dmg_dealt)
	
	#print("   ...receiving damage - dmg: ", dmg, ", base_def: ",
	#base_def, ", target_part: ", target_part.get_type_description(), 
	#", dmg_rcvd: ", dmg_rcvd, ", dmg_dealt: ", dmg_dealt)
	
	return dmg_dealt


func heal(base_heal: float, user_part: BodyPart) -> int:
	var heal_amt := base_heal * get_total_pwr(user_part.type)
	
	user_part.update_hp(heal_amt)
	
	#print("   ...healing - base_heal: ", base_heal, ", heal_amt: ", heal_amt,
	#", user_part: ", user_part.get_type_description())
	
	return int(heal_amt)


# GET BODY PART FUNCTIONS

func get_head() -> BodyPart:
	return get_body_part(BodyPart.Type.HEAD)


func get_torso() -> BodyPart:
	return get_body_part(BodyPart.Type.TORSO)


func get_arms() -> BodyPart:
	return get_body_part(BodyPart.Type.ARMS)


func get_legs() -> BodyPart:
	return get_body_part(BodyPart.Type.LEGS)


func get_random_part(
	rng: RandomNumberGenerator,
	exclude_dead: bool = false,
	exclude_full_health: bool = false
) -> BodyPart:
	var candidates: Array[BodyPart] = []
	
	for part in body_parts:
		if exclude_dead and part.health_status == BodyPart.Status.DEAD:
			continue
		
		if exclude_full_health and part.hp >= 100:
			continue
		
		candidates.append(part)
	
	if candidates.is_empty():
		print("Robot.get_random_part() returned null.")
		return null
	
	return candidates[rng.randi_range(0, candidates.size() - 1)]


func get_body_part(type: BodyPart.Type) -> BodyPart:
	for part in body_parts:
		if part.type == type:
			return part
	
	print("Robot.get_body_part() returned null.")
	return null


# GET STATS FUNCTIONS

func get_total_pwr(type: BodyPart.Type) -> int:
	return get_total_stat(Stat.Type.PWR, type)


func get_total_def(type: BodyPart.Type) -> int:
	return get_total_stat(Stat.Type.DEF, type)


func get_total_spd(type: BodyPart.Type) -> int:
	return get_total_stat(Stat.Type.SPD, type)


func get_total_stat(stat_type: Stat.Type, part_type: BodyPart.Type) -> int:
	var part := get_body_part(part_type)
	var head := get_head()
	
	if not part or not head:
		return 0
	
	var part_stat := part.stats.get_stat(stat_type)
	var head_stat := head.stats.get_stat(stat_type)
	var head_stat_bonus := 0.0
	
	if part_type != BodyPart.Type.HEAD:
		head_stat_bonus = float(head_stat) / 3.0
	
	return int(float(part_stat) + head_stat_bonus)


# SIGNAL CONNECTION FUNCTIONS

func _status_changed(status: BodyPart.Status, type: BodyPart.Type) -> void:
	if type == BodyPart.Type.HEAD and status == BodyPart.Status.DEAD:
		died.emit()
		return
	
	#if status == BodyPart.Status.CRITICAL:
		#torso.ability3.activate(self, self)


func _add_ability(is_ready: bool, ability: Ability, part: BodyPart) -> void:
	if not is_ready:
		return
	
	ready_abilities.append({"ability": ability, "body_part": part})


# OUTPUT FUNCTIONS

func print_stats() -> void:
	print(robot_name.to_upper())
	print(
		"   LV: ", lvl,
		", PWR: ", combined_stats.pwr, 
		", DEF: ", combined_stats.def, 
		", SPD: ", combined_stats.spd
	)
	
	for part in body_parts:
		part.print_stats()
	
	print("     ", robot_name, " available abilities: ", ready_abilities.size())
	for i in range(ready_abilities.size()):
		var _ability = ready_abilities[i]["ability"] as Ability
		var _body_part = ready_abilities[i]["body_part"] as BodyPart
		
		print(
			"        ",
			i,
			": ",
			_body_part.get_type_description(),
			" -> ",
			_ability.type_dict.description,
			" (",
			_ability.cooldown,
			"/",
			_ability.type_dict["cooldown_max"],
			")"
		)
