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

signal readiness_changed(ready: bool)

const BASE_DMG = 20
const BASE_HEAL = 5
const BASE_DEF = 5

@export var type: Type

var is_ready: bool = false
var cooldown: int = 0

var type_dict: Dictionary:
	get:
		var cooldown_max := 1
		var description := "UNKNOWN"
		
		match type:
			Type.BASIC_ATTACK:
				cooldown_max = 1
				description = "BASIC ATTACK"
			Type.CHEST_CANNON:
				cooldown_max = 3
				description = "CHEST CANNON"
			Type.MISSLE_BARRAGE:
				cooldown_max = 4
				description = "MISSLE BARRAGE"
			Type.HEALTH_PACK:
				cooldown_max = 3
				description = "HEALTH PACK"
			Type.REBOOT:
				cooldown_max = 5
				description = "REBOOT"
		
		return {"cooldown_max": cooldown_max, "description": description}


# FUNCTIONS

func increment_cooldown(step: int = 1) -> void:
	cooldown = min(type_dict.cooldown_max, cooldown + step)
	
	if cooldown == type_dict.cooldown_max and not is_ready:
		is_ready = true
		readiness_changed.emit(is_ready)


func reset_cooldown() -> void:
	if is_ready:
		is_ready = false
		readiness_changed.emit(is_ready)
	
	cooldown = 0


func activate(
	user_body_part: BodyPart,
	user: Robot,
	target: Robot,
	rng: RandomNumberGenerator
) -> void:
	if not is_ready:
		return
	
	var dmg := 0
	
	reset_cooldown()
	
	# TODO: - Make ROBUST!!!
	match type:
		Type.BASIC_ATTACK:
			var target_rand_part := target.get_random_part(rng, true)
			var dmg_dealt := user.deal_damage(BASE_DMG, user_body_part)
			
			dmg = target.receive_damage(dmg_dealt, BASE_DEF, target_rand_part)
			
			_print_ability(user, target, "attacks", target_rand_part, dmg)
		Type.CHEST_CANNON:
			var target_rand_part := target.get_random_part(rng, true)
			var dmg_dealt := user.deal_damage(BASE_DMG * 1.0, user_body_part)
			
			dmg = target.receive_damage(dmg_dealt, BASE_DEF, target_rand_part)
			target.reset_cooldowns()
			
			_print_ability(user, target, "fires Chest Cannon at",
			target_rand_part, dmg)
		Type.MISSLE_BARRAGE:
			var dmg_dealt := user.deal_damage(
				float(BASE_DMG) / 4,
				user_body_part
			)
			
			for part in target.body_parts:
				target.receive_damage(dmg_dealt, float(BASE_DEF) / 4, part)
			
			print(
				user.robot_name,
				" deploys Missle Barrage at ",
				target.robot_name,
				" for ",
				dmg_dealt,
				" damage to all parts!"
			)
		Type.HEALTH_PACK:
			var user_rand_part := user.get_random_part(rng, true, true)
			var heal_amt := user.heal(BASE_HEAL, user_rand_part)
			
			_print_ability(user, user, "heals", user_rand_part, heal_amt)
	
	user.print_stats()
	target.print_stats()
	print()


func _print_ability(
	user: Robot,
	target: Robot,
	action: String,
	part: BodyPart,
	amount: int
) -> void:
	print(
		"<<<",
		user.robot_name,
		" ", action, " ",
		target.robot_name,
		"'s ",
		part.get_type_description(),
		" for ",
		amount,
		" HP!>>>"
	)
