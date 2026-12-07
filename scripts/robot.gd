extends Node3D
class_name Robot

# PROPERTIES

signal died

@export var robot_name: String
@export var head: BodyPart
@export var torso: BodyPart
@export var arms: BodyPart
@export var legs: BodyPart

var lvl: int:
	get:
		return head.lvl + torso.lvl + arms.lvl + legs.lvl

var is_dead: bool:
	get:
		return head.health_status == BodyPart.Status.DEAD


# FUNCTIONS

func _ready() -> void:
	head.status_did_change.connect(_status_changed.bind(BodyPart.Type.HEAD))
	torso.status_did_change.connect(_status_changed.bind(BodyPart.Type.TORSO))
	arms.status_did_change.connect(_status_changed.bind(BodyPart.Type.ARMS))
	legs.status_did_change.connect(_status_changed.bind(BodyPart.Type.LEGS))


func setup(stats_h: Stat, stats_t: Stat, stats_a: Stat, stats_l: Stat) -> void:
	head.setup(stats_h.pwr, stats_h.def, stats_h.spd)
	torso.setup(stats_t.pwr, stats_t.def, stats_t.spd)
	arms.setup(stats_a.pwr, stats_a.def, stats_a.spd)
	legs.setup(stats_l.pwr, stats_l.def, stats_l.spd)


# GAMEPLAY FUNCTIONS

func update_cooldowns() -> void:
	head.update_ability_cooldowns()
	torso.update_ability_cooldowns()
	arms.update_ability_cooldowns()
	legs.update_ability_cooldowns()


func reset_cooldowns() -> void:
	head.reset_ability_cooldowns()
	torso.reset_ability_cooldowns()
	arms.reset_ability_cooldowns()
	legs.reset_ability_cooldowns()


func execute_abilities(target: Robot) -> void:
	head.execute_ability(self, target)
	torso.execute_ability(self, target)
	arms.execute_ability(self, target)
	legs.execute_ability(self, target)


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
	
	head.print_stats()
	torso.print_stats()
	arms.print_stats()
	legs.print_stats()
