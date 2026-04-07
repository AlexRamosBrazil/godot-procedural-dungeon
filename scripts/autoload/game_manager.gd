extends Node

signal run_started
signal run_finished(victory: bool)

const MENU_SCENE: String = "res://scenes/menu/MainMenu.tscn"
const GAME_SCENE: String = "res://scenes/core/Game.tscn"
const GAME_OVER_SCENE: String = "res://scenes/menu/GameOver.tscn"

var game_version: String = "0.1.0-scaffold"
var current_seed: int = 0

func _ready() -> void:
	randomize()

func start_new_run(seed: int = 0) -> void:
	current_seed = seed if seed != 0 else randi()
	RunState.start_run(current_seed)
	run_started.emit()
	SceneRouter.change_scene(GAME_SCENE)

func end_run(victory: bool = false) -> void:
	run_finished.emit(victory)
	SceneRouter.change_scene(GAME_OVER_SCENE)

func return_to_menu() -> void:
	SceneRouter.change_scene(MENU_SCENE)
