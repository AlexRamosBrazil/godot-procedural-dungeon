extends Control

func _ready() -> void:
	visible = false
	%ResumeButton.pressed.connect(_on_resume_pressed)
	%MenuButton.pressed.connect(_on_menu_pressed)

func toggle() -> void:
	visible = not visible
	get_tree().paused = visible

func _on_resume_pressed() -> void:
	toggle()

func _on_menu_pressed() -> void:
	get_tree().paused = false
	GameManager.return_to_menu()
