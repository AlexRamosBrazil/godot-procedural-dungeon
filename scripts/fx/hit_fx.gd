extends Node2D

func _ready() -> void:
	scale = Vector2(0.4, 0.4)
	modulate = Color(1.0, 1.0, 1.0, 0.95)
	var tween: Tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "scale", Vector2(1.1, 1.1), 0.12)
	tween.tween_property(self, "modulate:a", 0.0, 0.12)
	await tween.finished
	queue_free()
