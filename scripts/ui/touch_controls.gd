extends Control

signal direction_pressed(direction: Vector2i)

func _ready() -> void:
	%UpButton.button_down.connect(func(): direction_pressed.emit(Vector2i.UP))
	%DownButton.button_down.connect(func(): direction_pressed.emit(Vector2i.DOWN))
	%LeftButton.button_down.connect(func(): direction_pressed.emit(Vector2i.LEFT))
	%RightButton.button_down.connect(func(): direction_pressed.emit(Vector2i.RIGHT))
