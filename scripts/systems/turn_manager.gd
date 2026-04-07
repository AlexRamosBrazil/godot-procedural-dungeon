extends Node
class_name TurnManager

signal player_turn_started
signal enemy_turn_started
signal turn_cycle_finished

var player: CharacterBody2D
var dungeon: DungeonGenerator
var enemies: Array[EnemyBase] = []
var busy: bool = false

func setup(player_ref: CharacterBody2D, dungeon_ref: DungeonGenerator) -> void:
	player = player_ref
	dungeon = dungeon_ref
	if player.has_method("sync_from_run_state"):
		player.sync_from_run_state()
	player.action_finished.connect(_on_player_action_finished)
	player_turn_started.emit()

func register_enemy(enemy: EnemyBase) -> void:
	enemies.append(enemy)

func request_player_action(direction: Vector2i) -> void:
	if busy:
		return
	busy = true
	var acted: bool = await player.try_act(direction, dungeon, _valid_enemies())
	if not acted:
		busy = false

func _on_player_action_finished() -> void:
	enemy_turn_started.emit()
	enemies = _valid_enemies()
	var current_turn_enemies: Array[EnemyBase] = _valid_enemies()
	for enemy in current_turn_enemies:
		if not is_instance_valid(enemy):
			continue
		await enemy.take_turn(player, dungeon)
		enemies = _valid_enemies()
	busy = false
	turn_cycle_finished.emit()
	player_turn_started.emit()

func _valid_enemies() -> Array[EnemyBase]:
	var valid_enemies: Array[EnemyBase] = []
	for enemy in enemies:
		if is_instance_valid(enemy):
			valid_enemies.append(enemy)
	return valid_enemies
