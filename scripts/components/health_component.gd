extends Node
class_name HealthComponent

signal health_changed(current_value: int, max_value: int)
signal damage_taken(amount: int)
signal died

@export var max_health: int = 10
var current_health: int = 0

func _ready() -> void:
	current_health = max_health
	health_changed.emit(current_health, max_health)

func reset_to_full() -> void:
	current_health = max_health
	health_changed.emit(current_health, max_health)

func take_damage(amount: int) -> void:
	var final_damage: int = max(1, amount)
	current_health = max(0, current_health - final_damage)
	damage_taken.emit(final_damage)
	health_changed.emit(current_health, max_health)
	if current_health == 0:
		died.emit()

func heal(amount: int) -> void:
	current_health = min(max_health, current_health + amount)
	health_changed.emit(current_health, max_health)
