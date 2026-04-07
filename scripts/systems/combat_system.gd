extends Node
class_name CombatSystem

static func calculate_damage(attack_value: int, defense_value: int) -> int:
	return max(1, attack_value - defense_value)
