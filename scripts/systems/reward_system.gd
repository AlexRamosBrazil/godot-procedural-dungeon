extends Node
class_name RewardSystem

@export var reward_pool: Array[RunModifierData] = []

func roll_choices(amount: int = 3) -> Array[RunModifierData]:
	var choices: Array[RunModifierData] = []
	var shuffled: Array[RunModifierData] = reward_pool.duplicate()
	shuffled.shuffle()
	for i in min(amount, shuffled.size()):
		choices.append(shuffled[i])
	return choices
