extends Node3D

# PROPERTIES

@onready var player = $PlayerRobot
@onready var enemy = $EnemyRobot
@onready var battle_sim = $BattleSim

var game_over: bool = false


# FUNCTIONS

func _ready() -> void:
	player.head.setup(2, 2, 2)
	player.torso.setup(3, 3, 3)
	player.arms.setup(44, 4, 4)
	player.legs.setup(5, 5, 5)
	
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
