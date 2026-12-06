extends Node3D

# PROPERTIES

@onready var player = $PlayerRobot
@onready var enemy = $EnemyRobot

var rng: RandomNumberGenerator
var seed_num: int


# FUNCTIONS

func _ready() -> void:
	seed_num = randi()
	
	rng = RandomNumberGenerator.new()
	rng.seed = seed_num
	
	player.print_stats()
	print()
	enemy.print_stats()
