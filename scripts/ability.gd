extends Resource
class_name Ability

# PROPERTIES

enum Type {
	# Offensive
	BASIC_ATTACK,
	
	# Special
	CHEST_CANNON, MISSLE_BARRAGE,
	
	# Defensive
	HEALTH_PACK, REBOOT
}

@export var type: Type
@export var cooldown_max: int = 1

var cooldown: int = 0
var is_ready: bool = false


# FUNCTIONS

func increment_cooldown(step: int = 1) -> void:
	cooldown = min(cooldown_max, cooldown + step)
	
	if cooldown == cooldown_max:
		is_ready = true
		_activate_ability()


func _activate_ability() -> void:
	if not is_ready:
		return
	
	# Reset things.
	is_ready = false
	cooldown = 0
	
	# Requires further implementation.
	print("Ability ", type, " activated!!!")
