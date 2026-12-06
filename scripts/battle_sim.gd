extends Node

# PROPERTIES

@export var seed_num: int
var rng: RandomNumberGenerator


# FUNCTIONS

func _ready() -> void:
	rng = RandomNumberGenerator.new()
	rng.seed = seed_num
	
	print("seed num: ", seed_num)
	
	for i in range(5):
		print("   ", rng.randf(), ", ", rng.randi())


func simulate_battle(bot_a: Robot, bot_b: Robot) -> void:
	pass


func simulate_turn(bot_a: Robot, bot_b: Robot) -> void:
	#print("== TURN ==")
	bot_a.update_cooldowns()
	bot_b.update_cooldowns()
