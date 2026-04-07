extends Area2D
class_name ChestEntity

signal opened

@export var coin_reward: int = 3
@export var heal_reward: int = 1

@onready var body_visual: Polygon2D = $Body

var is_open: bool = false

func open() -> void:
	if is_open:
		return
	is_open = true
	RunState.add_coins(coin_reward)
	RunState.heal(heal_reward)
	body_visual.color = Color(0.65, 0.48, 0.18, 1.0)
	opened.emit()
