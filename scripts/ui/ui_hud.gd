extends CanvasLayer
class_name UIHUD

@onready var hp_label: Label = %HPLabel
@onready var floor_label: Label = %FloorLabel
@onready var coin_label: Label = %CoinLabel
@onready var enemies_label: Label = %EnemiesLabel
@onready var objective_label: Label = %ObjectiveLabel
@onready var touch_controls: Control = $TouchControls

func bind_run_state(run_state: Node) -> void:
	run_state.stats_changed.connect(_refresh.bind(run_state))
	_refresh(run_state)

func _refresh(run_state: Node) -> void:
	hp_label.text = "HP %d/%d" % [run_state.current_hp, run_state.max_hp]
	floor_label.text = "Floor %d" % run_state.floor_index
	coin_label.text = "Coins %d" % run_state.coins

func set_progress(enemies_remaining: int, exit_unlocked: bool) -> void:
	enemies_label.text = "Enemies %d" % enemies_remaining
	if exit_unlocked:
		objective_label.text = "Exit unlocked"
		objective_label.modulate = Color(0.45, 1.0, 0.62, 1.0)
	else:
		objective_label.text = "Defeat all enemies"
		objective_label.modulate = Color(1.0, 0.85, 0.45, 1.0)

func set_touch_controls_visible(is_visible: bool) -> void:
	if is_instance_valid(touch_controls):
		touch_controls.visible = is_visible
