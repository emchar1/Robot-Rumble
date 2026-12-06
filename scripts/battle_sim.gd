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


func _process(delta: float) -> void:
	pass
