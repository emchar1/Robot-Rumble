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
	# FIXME: - Test values
	head.setup(12, 1, 3)
	torso.setup(5, 6, 8)
	arms.setup(2, 2, 4)
	legs.setup(3, 1, 2)
	
	head.status_did_change.connect(_status_changed.bind(BodyPart.Type.HEAD))
	torso.status_did_change.connect(_status_changed.bind(BodyPart.Type.TORSO))
	arms.status_did_change.connect(_status_changed.bind(BodyPart.Type.ARMS))
	legs.status_did_change.connect(_status_changed.bind(BodyPart.Type.LEGS))
	pass


# GAMEPLAY FUNCTIONS

func update_cooldowns() -> void:
	head.update_ability_cooldowns()
	torso.update_ability_cooldowns()
	arms.update_ability_cooldowns()
	legs.update_ability_cooldowns()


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
