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
	var first_bot: Robot
	var second_bot: Robot
	
	turn_count += 1
	
	if GameState.show_printout_detail:
		print("== TURN ", turn_count, " ==")
	
	# Determine attack order
	if bot_a.combined_stats.spd >= bot_b.combined_stats.spd:
		first_bot = bot_a
		second_bot = bot_b
	else:
		first_bot = bot_b
		second_bot = bot_a
	
	# Update cooldowns
	first_bot.update_cooldowns()
	second_bot.update_cooldowns()
	
	# Issue actions
	first_bot.activate_abilities(second_bot, rng)
	second_bot.activate_abilities(first_bot, rng)


# OUTPUT FUNCTIONS

func print_seed(loop_count: int) -> void:
	print("seed num: ", seed_num)
	
	for i in range(loop_count):
		print("   ", rng.randf(), ", ", rng.randi())
