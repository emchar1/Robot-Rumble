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

func print_stats() -> void:
	print(robot_name + " LV", lvl)
	
	head.print_stats()
	torso.print_stats()
	arms.print_stats()
	legs.print_stats()
