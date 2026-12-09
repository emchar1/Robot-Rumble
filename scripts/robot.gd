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

var is_dead: bool:
	get:
		var head = get_head()
		
		if head != null:
			return head.health_status == BodyPart.Status.DEAD
		else:
			return true


# FUNCTIONS

func _ready() -> void:
	for part in body_parts:
		part.status_did_change.connect(_status_changed.bind(part.type))


func setup(stats: Array[Stat]) -> void:
	if body_parts.size() != stats.size():
		return
	
	for i in range(body_parts.size()):
		body_parts[i].setup(stats[i].pwr, stats[i].def, stats[i].spd)


# GAMEPLAY FUNCTIONS

func update_cooldowns() -> void:
	for part in body_parts:
		if part.health_status != BodyPart.Status.DEAD:
			part.update_ability_cooldowns()


func reset_cooldowns() -> void:
	for part in body_parts:
		part.reset_ability_cooldowns()


func activate_abilities(target: Robot, rng: RandomNumberGenerator) -> void:
	for part in body_parts:
		if part.health_status != BodyPart.Status.DEAD:
			part.activate_ability(self, target, rng)


# DAMAGE/HEAL FUNCTIONS

func deal_damage(base_dmg: float, user_part: BodyPart) -> int:
	var dmg_dealt := base_dmg * get_total_pwr(user_part.type)
	
	print("   ...dealing damage - base_dmg: ", base_dmg, ", dmg_dealt: ",
	dmg_dealt, ", user_part: ", user_part.get_type_description())
	
	return int(dmg_dealt)


func receive_damage(dmg: float, base_def: float, target_part: BodyPart) -> int:
	var dmg_rcvd := base_def * get_total_def(target_part.type)
	var dmg_dealt := int(max(1, dmg - dmg_rcvd))
	
	target_part.update_hp(-dmg_dealt)
	
	print("   ...receiving damage - dmg: ", dmg, ", base_def: ",
	base_def, ", target_part: ", target_part.get_type_description(), 
	", dmg_rcvd: ", dmg_rcvd, ", dmg_dealt: ", dmg_dealt)
	
	return dmg_dealt


func heal(base_heal: float, user_part: BodyPart) -> int:
	var heal_amt := base_heal * get_total_pwr(user_part.type)
	
	user_part.update_hp(heal_amt)
	
	print("   ...healing - base_heal: ", base_heal, ", heal_amt: ", heal_amt,
	", user_part: ", user_part.get_type_description())
	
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
		return null
	
	return candidates[rng.randi_range(0, candidates.size() - 1)]


func get_body_part(type: BodyPart.Type) -> BodyPart:
	for part in body_parts:
		if part.type == type:
			return part
	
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
	
	if part == null or head == null:
		return 0
	
	var part_stat := part.stats.get_stat(stat_type)
	var head_stat := head.stats.get_stat(stat_type)
	
	return int(float(part_stat) + float(head_stat) / 3.0)


# SIGNAL CONNECTION FUNCTIONS

func _status_changed(status: BodyPart.Status, type: BodyPart.Type) -> void:
	if type == BodyPart.Type.HEAD and status == BodyPart.Status.DEAD:
		died.emit()
		return
	
	#if status == BodyPart.Status.CRITICAL:
		#torso.ability3.activate(self, self)


# OUTPUT FUNCTIONS

func print_stats() -> void:
	print(robot_name, " LV", lvl)
	
	for part in body_parts:
		part.print_stats()
