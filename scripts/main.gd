extends Node3D

# PROPERTIES

@onready var player = $PlayerRobot
@onready var enemy = $EnemyRobot
@onready var battle_sim = $BattleSim


# FUNCTIONS

func _ready() -> void:
	var player_stats: Array[Stat] = [
		Stat.new(1, 1, 9), #HEAD
		Stat.new(50, 1, 1), #TORSO
		Stat.new(1, 1, 1), #ARMS
		Stat.new(1, 1, 1) #LEGS
	]
	
	var enemy_stats: Array[Stat] = [
		Stat.new(1, 1, 9), #HEAD
		Stat.new(1, 1, 25), #TORSO
		Stat.new(1, 1, 25), #ARMS
		Stat.new(1, 1, 25) #LEGS
	]
	
	player.setup(player_stats)
	enemy.setup(enemy_stats)
	
	player.died.connect(_announce_winner.bind(enemy))
	enemy.died.connect(_announce_winner.bind(player))
	
	# Output
	player.print_stats()
	enemy.print_stats()
	print()
	
	play_battles(50)


func play_battles(count: int) -> void:
	for i in range(count):
		print("\n\t\tBattle #", i + 1)
		battle_sim.simulate_battle(player, enemy)


func _announce_winner(winner: Robot) -> void:
	print("   ", winner.robot_name, " IS THE WINNER!!!")
