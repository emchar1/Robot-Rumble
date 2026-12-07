extends Node3D

# PROPERTIES

@onready var player = $PlayerRobot
@onready var enemy = $EnemyRobot
@onready var battle_sim = $BattleSim

var game_over: bool = false


# FUNCTIONS

func _ready() -> void:
	player.setup(
		Stat.new(1, 1, 1),
		Stat.new(1, 1, 1),
		Stat.new(2, 1, 1),
		Stat.new(1, 1, 1)
	)
	
	enemy.setup(
		Stat.new(1, 1, 1),
		Stat.new(1, 1, 1),
		Stat.new(1, 1, 1),
		Stat.new(1, 1, 1)
	)

	player.died.connect(_make_game_over.bind(enemy))
	enemy.died.connect(_make_game_over.bind(player))
	
	player.print_stats()
	enemy.print_stats()
	print()


func _process(_delta: float) -> void:
	if game_over:
		return
	
	battle_sim.simulate_turn(player, enemy)


func _make_game_over(winner: Robot) -> void:
	game_over = true
	print(winner.robot_name, " IS THE WINNER!!!")
