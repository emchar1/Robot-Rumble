extends Node3D
class_name Robot

# PROPERTIES

@export var robot_name: String
@export var head: BodyPart
@export var torso: BodyPart
@export var arms: BodyPart
@export var legs: BodyPart

var lvl: int:
	get:
		return head.lvl + torso.lvl + arms.lvl + legs.lvl


# FUNCTIONS

func _ready() -> void:
	# FIXME: - Test values
	head.setup(12, 1, 3)
	torso.setup(5, 6, 8)
	arms.setup(2, 2, 4)
	legs.setup(3, 1, 2)
	pass


func update_cooldowns() -> void:
	head.update_ability_cooldowns()
	torso.update_ability_cooldowns()
	arms.update_ability_cooldowns()
	legs.update_ability_cooldowns()


func print_stats() -> void:
	print(robot_name, " LV", lvl)
	
	head.print_stats()
	torso.print_stats()
	arms.print_stats()
	legs.print_stats()
