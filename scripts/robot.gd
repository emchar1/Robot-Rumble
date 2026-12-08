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
		part.update_ability_cooldowns()


func reset_cooldowns() -> void:
	for part in body_parts:
		part.reset_ability_cooldowns()


func activate_abilities(target: Robot, rng: RandomNumberGenerator) -> void:
	for part in body_parts:
		part.activate_ability(self, target, rng)


# GET BODY PART FUNCTIONS

func get_head() -> BodyPart:
	return get_body_part(BodyPart.Type.HEAD)


func get_torso() -> BodyPart:
	return get_body_part(BodyPart.Type.TORSO)


func get_arms() -> BodyPart:
	return get_body_part(BodyPart.Type.ARMS)


func get_legs() -> BodyPart:
	return get_body_part(BodyPart.Type.LEGS)


func get_random_part(rng: RandomNumberGenerator) -> BodyPart:
	return get_body_part(rng.randi_range(0, BodyPart.Type.size() - 1))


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
