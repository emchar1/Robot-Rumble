extends Node

# PROPERTIES

@export var seed_num: int

var rng: RandomNumberGenerator
var turn_count: int = 0


# FUNCTIONS

func _ready() -> void:
	rng = RandomNumberGenerator.new()
	rng.seed = seed_num
	
	print("seed num: ", seed_num)
	for i in range(5):
		print("   ", rng.randf(), ", ", rng.randi())


func simulate_battle(bot_a: Robot, bot_b: Robot) -> void:
	print("== SIMULATING BATTLE: ", bot_a.name, " VS. ", bot_b.name, " ==")
	pass


func simulate_turn(bot_a: Robot, bot_b: Robot) -> void:
	turn_count += 1
	print("== TURN ", turn_count, " ==")
	
	# Update Cooldowns
	bot_a.update_cooldowns()
	bot_b.update_cooldowns()
	
	# Issue Actions
	bot_a.activate_abilities(bot_b, rng)
	bot_b.activate_abilities(bot_a, rng)
	
	# Check Status
