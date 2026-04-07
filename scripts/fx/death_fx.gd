extends Node2D

func _ready() -> void:
	scale = Vector2(0.6, 0.6)
	modulate = Color(1.0, 0.9, 0.6, 0.95)
	var tween: Tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "scale", Vector2(1.8, 1.8), 0.22)
	tween.tween_property(self, "modulate:a", 0.0, 0.22)
	await tween.finished
	queue_free()
