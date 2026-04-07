extends Node

signal run_started
signal stats_changed
signal floor_changed(floor_index: int)
signal run_reset
signal reward_choices_changed(choices: Array[RunModifierData])

var seed: int = 0
var floor_index: int = 1
var coins: int = 0
var current_hp: int = 25
var max_hp: int = 25
var attack: int = 2
var defense: int = 0
var pending_reward_choices: Array[RunModifierData] = []

func start_run(new_seed: int) -> void:
	seed = new_seed
	floor_index = 1
	coins = 0
	current_hp = 25
	max_hp = 25
	attack = 2
	defense = 0
	pending_reward_choices.clear()
	run_started.emit()
	stats_changed.emit()
	reward_choices_changed.emit(pending_reward_choices)

func reset_run() -> void:
	seed = 0
	floor_index = 1
	coins = 0
	current_hp = 25
	max_hp = 25
	attack = 2
	defense = 0
	pending_reward_choices.clear()
	run_reset.emit()
	stats_changed.emit()
	reward_choices_changed.emit(pending_reward_choices)

func apply_damage(amount: int) -> void:
	current_hp = max(0, current_hp - max(1, amount - defense))
	stats_changed.emit()
	if current_hp <= 0:
		GameManager.end_run(false)

func heal(amount: int) -> void:
	current_hp = min(max_hp, current_hp + amount)
	stats_changed.emit()

func add_coins(amount: int) -> void:
	coins += amount
	stats_changed.emit()

func advance_floor() -> void:
	floor_index += 1
	floor_changed.emit(floor_index)
	stats_changed.emit()

func apply_modifier(modifier: RunModifierData) -> void:
	if modifier == null:
		return
	max_hp += modifier.max_hp_delta
	attack += modifier.attack_delta
	defense += modifier.defense_delta
	current_hp = min(max_hp, current_hp + modifier.heal_flat)
	stats_changed.emit()

func set_reward_choices(choices: Array[RunModifierData]) -> void:
	pending_reward_choices = choices
	reward_choices_changed.emit(pending_reward_choices)

func clear_reward_choices() -> void:
	pending_reward_choices.clear()
	reward_choices_changed.emit(pending_reward_choices)
