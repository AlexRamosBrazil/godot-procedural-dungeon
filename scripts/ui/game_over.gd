extends Control

func _ready() -> void:
	%RetryButton.pressed.connect(_on_retry_pressed)
	%MenuButton.pressed.connect(_on_menu_pressed)

func _on_retry_pressed() -> void:
	GameManager.start_new_run()

func _on_menu_pressed() -> void:
	GameManager.return_to_menu()
