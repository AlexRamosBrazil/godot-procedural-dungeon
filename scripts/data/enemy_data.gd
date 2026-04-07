extends Resource
class_name EnemyData

@export var id: StringName
@export var display_name: String = ""
@export var max_hp: int = 4
@export var attack: int = 1
@export var defense: int = 0
@export var move_range: int = 1
@export var coins_drop: int = 1
@export var ai_type: StringName = &"melee_chase"
