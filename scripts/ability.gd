extends Resource
class_name Ability

# PROPERTIES

enum Type {
	# Offensive
	BASIC_ATTACK,
	
	# Special
	CHEST_CANNON, MISSLE_BARRAGE,
	
	# Support
	HEALTH_PACK, REBOOT
}

signal readiness_changed(ability_is_ready: bool)

@export var type: Type

var is_ready: bool = false
var cooldown: int = 0

var cooldown_max: int:
	get:
		var max_cooldown := 1
		
		match type:
			Type.BASIC_ATTACK:
				max_cooldown = 1
			Type.CHEST_CANNON:
				max_cooldown = 3
			Type.MISSLE_BARRAGE:
				max_cooldown = 4
			Type.HEALTH_PACK:
				max_cooldown = 3
			Type.REBOOT:
				max_cooldown = 5
		
		return max_cooldown


# FUNCTIONS

func increment_cooldown(step: int = 1) -> void:
	cooldown = min(cooldown_max, cooldown + step)
	
	if cooldown == cooldown_max and not is_ready:
		is_ready = true
		readiness_changed.emit(is_ready)


func reset_cooldown() -> void:
	if is_ready:
		is_ready = false
		readiness_changed.emit(is_ready)
	
	cooldown = 0


func activate(user: Robot, target: Robot) -> void:
	if not is_ready:
		return
	
	reset_cooldown()
	
	# TODO: - Requires further implementation.
	match type:
		Type.BASIC_ATTACK:
			var dmg := int(user.arms.stats.pwr + float(user.head.stats.pwr) / 3)
			
			target.head.update_hp(-dmg)
			
			print(user.robot_name, " attacks ", target.robot_name, " for ", \
			dmg, " damage! ", target.robot_name, "'s HP: ", target.head.hp)
		Type.CHEST_CANNON:
			var dmg := int(user.arms.stats.pwr \
			+ float(user.head.stats.pwr) / 3) * 3
			
			target.head.update_hp(-dmg)
			
			print(user.robot_name, " fires Chest Cannon at ", \
			target.robot_name, " for ", dmg, " dmg! It's SUPER effective! ", \
			target.robot_name, "'s HP: ", target.head.hp)
		Type.MISSLE_BARRAGE:
			var dmg := int((user.arms.stats.pwr \
			+ float(user.head.stats.pwr) / 3) / 4)
			
			target.head.update_hp(-dmg)
			target.torso.update_hp(-dmg)
			target.arms.update_hp(-dmg)
			target.legs.update_hp(-dmg)
			
			print(user.robot_name, " deploys Missle Barrage at ", \
		 	target.robot_name, " for ", dmg, " damage! ", target.robot_name, \
			"'s HP: ", target.head.hp)
		Type.HEALTH_PACK:
			var heal := int(user.torso.stats.pwr \
			* float(user.head.stats.pwr) / 3)
			
			user.head.update_hp(heal)
			
			print(user.robot_name, " heals for ", heal, " HP! ", \
			user.robot_name, "'s HP: ", user.head.hp)
