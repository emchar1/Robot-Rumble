extends Node3D

# PROPERTIES

@onready var player = $PlayerRobot
@onready var enemy = $EnemyRobot
@onready var battle_sim = $BattleSim

var game_over: bool = false

const TIME_PER_TURN = 0.02
var turn_time: float = 0.0


# FUNCTIONS

func _ready() -> void:
	var player_stats: Array[Stat] = [
		Stat.new(4, 7, 12),
		Stat.new(3, 3, 5),
		Stat.new(10, 8, 2),
		Stat.new(10, 10, 10)
	]
	
	var enemy_stats: Array[Stat] = [
		Stat.new(1, 1, 1),
		Stat.new(1, 1, 1),
		Stat.new(1, 1, 1),
		Stat.new(1, 1, 1)
	]
	
	player.setup(player_stats)
	enemy.setup(enemy_stats)
	
	player.died.connect(_make_game_over.bind(enemy))
	enemy.died.connect(_make_game_over.bind(player))
	
	player.print_stats()
	enemy.print_stats()
	print()


func _process(delta: float) -> void:
	if game_over:
		return
	
	turn_time += delta
	
	if turn_time >= TIME_PER_TURN:
		turn_time = 0.0
		battle_sim.simulate_turn(player, enemy)


func _make_game_over(winner: Robot) -> void:
	game_over = true
	print(winner.robot_name, " IS THE WINNER!!!")
