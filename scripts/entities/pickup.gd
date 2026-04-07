extends Area2D

@export var loot_data: LootData

func collect() -> void:
	if loot_data == null:
		queue_free()
		return
	RunState.add_coins(loot_data.coins_amount)
	if loot_data.heal_amount > 0:
		RunState.heal(loot_data.heal_amount)
	queue_free()
