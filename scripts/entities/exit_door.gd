extends Area2D
class_name ExitDoor

signal entered

@onready var body_visual: Polygon2D = $Body

var is_unlocked: bool = false

func _ready() -> void:
	_update_visual()

func unlock() -> void:
	is_unlocked = true
	_update_visual()
	_play_unlock_feedback()

func activate() -> void:
	if not is_unlocked:
		return
	entered.emit()

func _update_visual() -> void:
	body_visual.color = Color(0.22, 0.85, 0.48, 1.0) if is_unlocked else Color(0.29, 0.29, 0.34, 1.0)

func _play_unlock_feedback() -> void:
	var tween: Tween = create_tween()
	scale = Vector2.ONE
	tween.tween_property(self, "scale", Vector2(1.18, 1.18), 0.12)
	tween.tween_property(self, "scale", Vector2.ONE, 0.12)
