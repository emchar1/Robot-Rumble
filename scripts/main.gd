extends Node3D

# PROPERTIES

@onready var player = $PlayerRobot
@onready var enemy = $EnemyRobot
@onready var battle_sim = $BattleSim


# FUNCTIONS

func _ready() -> void:
	print()
	player.print_stats()
	print()
	enemy.print_stats()


func _process(delta: float) -> void:
	battle_sim.simulate_turn(player, enemy)
