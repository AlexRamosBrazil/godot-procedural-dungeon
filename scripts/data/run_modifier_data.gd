extends Resource
class_name RunModifierData

@export var id: StringName
@export var display_name: String = ""
@export_multiline var description: String = ""
@export var max_hp_delta: int = 0
@export var attack_delta: int = 0
@export var defense_delta: int = 0
@export var heal_flat: int = 0
