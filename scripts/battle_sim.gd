extends Node

# PROPERTIES

@export var seed_num: int

var rng: RandomNumberGenerator
var turn_count: int = 0


# FUNCTIONS

func _ready() -> void:
	rng = RandomNumberGenerator.new()
	rng.seed = seed_num
	
	if GameState.show_printout_detail:
		print_seed(5)


func simulate_battle(bot_a: Robot, bot_b: Robot) -> void:
	if seed_num == 0:
		rng.randomize()
	
	bot_a.full_restore()
	bot_b.full_restore()
	
	print("*** SIMULATING BATTLE: ", bot_a.name, " VS. ", bot_b.name, " ***")
	
	if GameState.show_printout_detail:
		print("   seed #: ", rng.seed)
	
	while not bot_a.is_dead and not bot_b.is_dead:
		simulate_turn(bot_a, bot_b)


func simulate_turn(bot_a: Robot, bot_b: Robot) -> void:
	turn_count += 1
	
	if GameState.show_printout_detail:
		print("== TURN ", turn_count, " ==")
	
	# Update Cooldowns
	bot_a.update_cooldowns()
	bot_b.update_cooldowns()
	
	# Issue Actions
	bot_a.activate_abilities(bot_b, rng)
	bot_b.activate_abilities(bot_a, rng)


# OUTPUT FUNCTIONS

func print_seed(loop_count: int) -> void:
	print("seed num: ", seed_num)
	
	for i in range(loop_count):
		print("   ", rng.randf(), ", ", rng.randi())
