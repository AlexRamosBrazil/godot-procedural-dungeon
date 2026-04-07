extends Node
class_name GridMovement

@export var tile_size: int = 16
@export var move_duration: float = 0.12

var is_moving: bool = false

func move_actor(actor: Node2D, direction: Vector2i, blocked_callback: Callable) -> bool:
	if is_moving or direction == Vector2i.ZERO:
		return false
	var target_position: Vector2 = actor.global_position + Vector2(direction) * tile_size
	if blocked_callback.call(target_position):
		return false
	is_moving = true
	var tween: Tween = actor.create_tween()
	tween.tween_property(actor, "global_position", target_position, move_duration)
	await tween.finished
	is_moving = false
	return true
