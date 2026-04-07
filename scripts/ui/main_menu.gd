extends Control

func _ready() -> void:
	%StartButton.pressed.connect(_on_start_pressed)
	%QuitButton.pressed.connect(_on_quit_pressed)

func _on_start_pressed() -> void:
	GameManager.start_new_run()

func _on_quit_pressed() -> void:
	get_tree().quit()
