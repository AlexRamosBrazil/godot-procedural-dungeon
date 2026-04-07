extends Node2D

const CHEST_SCENE: PackedScene = preload("res://scenes/entities/Chest.tscn")
const EXIT_DOOR_SCENE: PackedScene = preload("res://scenes/entities/ExitDoor.tscn")
const SLIME_SCENE: PackedScene = preload("res://scenes/entities/Slime.tscn")
const BAT_SCENE: PackedScene = preload("res://scenes/entities/Bat.tscn")
const SKELETON_SCENE: PackedScene = preload("res://scenes/entities/Skeleton.tscn")

const SLIME_DATA: EnemyData = preload("res://resources/enemies/slime.tres")
const BAT_DATA: EnemyData = preload("res://resources/enemies/bat.tres")
const SKELETON_DATA: EnemyData = preload("res://resources/enemies/skeleton.tres")
const ATK_UP_DATA: RunModifierData = preload("res://resources/run_modifiers/atk_up.tres")
const HP_UP_DATA: RunModifierData = preload("res://resources/run_modifiers/hp_up.tres")
const HEAL_UP_DATA: RunModifierData = preload("res://resources/run_modifiers/heal_up.tres")
const DEF_UP_DATA: RunModifierData = preload("res://resources/run_modifiers/def_up.tres")

@onready var dungeon: DungeonGenerator = $Dungeon
@onready var player: CharacterBody2D = $Player
@onready var player_camera: Camera2D = $Player/Camera2D
@onready var hud: UIHUD = $HUD
@onready var turn_manager: TurnManager = $TurnManager
@onready var touch_controls: Control = $HUD/TouchControls
@onready var reward_choice: RewardChoiceUI = $HUD/RewardChoice
@onready var runtime_entities: Node2D = $RuntimeEntities

var spawned_chests: Array[ChestEntity] = []
var exit_door: ExitDoor = null
var occupied_cells: Dictionary[Vector2i, String] = {}
var awaiting_reward_choice: bool = false

func _ready() -> void:
	dungeon.generate_layout()
	_reset_runtime_state()
	_spawn_player()
	_configure_camera()
	_spawn_floor_content()
	hud.bind_run_state(RunState)
	turn_manager.setup(player, dungeon)
	if touch_controls.has_signal("direction_pressed"):
		touch_controls.direction_pressed.connect(turn_manager.request_player_action)
	hud.set_touch_controls_visible(true)
	reward_choice.reward_picked.connect(_on_reward_picked)
	player.stepped.connect(_on_player_stepped)
	for enemy in get_tree().get_nodes_in_group("enemies"):
		_register_enemy(enemy)
	_update_exit_state()
	_update_hud_progress()

func _spawn_player() -> void:
	player.global_position = dungeon.get_player_spawn_world()
	occupied_cells[dungeon.world_to_cell(player.global_position)] = "player"

func _configure_camera() -> void:
	var dungeon_rect: Rect2i = dungeon.get_world_rect()
	player_camera.limit_left = dungeon_rect.position.x
	player_camera.limit_top = dungeon_rect.position.y
	player_camera.limit_right = dungeon_rect.end.x
	player_camera.limit_bottom = dungeon_rect.end.y
	player_camera.reset_smoothing()

func _spawn_floor_content() -> void:
	var rooms: Array[Rect2i] = dungeon.rooms
	if rooms.size() <= 1:
		return

	for room_index in range(1, rooms.size()):
		var enemy_count: int = _get_enemy_count_for_room(room_index, rooms.size())
		for _i in enemy_count:
			_spawn_enemy_in_room(rooms[room_index])

	var chest_room_index: int = min(rooms.size() - 1, max(1, int(rooms.size() / 2)))
	var chest_room: Rect2i = rooms[chest_room_index]
	_spawn_chest_in_room(chest_room)
	_spawn_exit_in_room(rooms[rooms.size() - 1])

func _spawn_enemy_in_room(room: Rect2i) -> void:
	var cell: Vector2i = _find_free_cell_in_room(room)
	if cell == Vector2i(-1, -1):
		return

	var enemy_selection: Dictionary[String, Variant] = _roll_enemy_for_floor()
	var enemy_scene: PackedScene = enemy_selection["scene"] as PackedScene
	var enemy_data: EnemyData = enemy_selection["data"] as EnemyData

	var enemy: EnemyBase = enemy_scene.instantiate() as EnemyBase
	enemy.enemy_data = enemy_data
	enemy.global_position = dungeon.cell_to_world(cell)
	runtime_entities.add_child(enemy)
	occupied_cells[cell] = "enemy"

func _spawn_chest_in_room(room: Rect2i) -> void:
	var cell: Vector2i = _find_free_cell_in_room(room)
	if cell == Vector2i(-1, -1):
		return
	var chest: ChestEntity = CHEST_SCENE.instantiate() as ChestEntity
	chest.global_position = dungeon.cell_to_world(cell)
	runtime_entities.add_child(chest)
	spawned_chests.append(chest)
	occupied_cells[cell] = "chest"

func _spawn_exit_in_room(room: Rect2i) -> void:
	var cell: Vector2i = _find_free_cell_in_room(room)
	if cell == Vector2i(-1, -1):
		return
	exit_door = EXIT_DOOR_SCENE.instantiate() as ExitDoor
	exit_door.global_position = dungeon.cell_to_world(cell)
	exit_door.entered.connect(_on_exit_entered)
	runtime_entities.add_child(exit_door)
	occupied_cells[cell] = "exit"

func _register_enemy(enemy: EnemyBase) -> void:
	turn_manager.register_enemy(enemy)
	enemy.tree_exited.connect(_on_enemy_removed.bind(enemy), CONNECT_ONE_SHOT)

func _on_enemy_removed(enemy: EnemyBase) -> void:
	var cell: Vector2i = dungeon.world_to_cell(enemy.global_position)
	if occupied_cells.get(cell) == "enemy":
		occupied_cells.erase(cell)
	_update_exit_state()
	_update_hud_progress()

func _on_player_stepped(world_position: Vector2) -> void:
	if awaiting_reward_choice:
		return
	var player_cell: Vector2i = dungeon.world_to_cell(world_position)
	for chest in spawned_chests:
		if is_instance_valid(chest) and dungeon.world_to_cell(chest.global_position) == player_cell:
			chest.open()
			occupied_cells.erase(player_cell)
	if exit_door != null and is_instance_valid(exit_door):
		if dungeon.world_to_cell(exit_door.global_position) == player_cell:
			exit_door.activate()

func _update_exit_state() -> void:
	if exit_door == null or not is_instance_valid(exit_door):
		return
	var enemies_remaining: int = _get_enemy_count()
	if enemies_remaining == 0:
		exit_door.unlock()
	_update_hud_progress()

func _get_enemy_count() -> int:
	var enemies_remaining: int = 0
	for child in runtime_entities.get_children():
		if child is EnemyBase and is_instance_valid(child):
			enemies_remaining += 1
	return enemies_remaining

func _update_hud_progress() -> void:
	var exit_unlocked: bool = exit_door != null and is_instance_valid(exit_door) and exit_door.is_unlocked
	hud.set_progress(_get_enemy_count(), exit_unlocked)

func _on_exit_entered() -> void:
	if awaiting_reward_choice:
		return
	awaiting_reward_choice = true
	player.can_act = false
	hud.set_touch_controls_visible(false)
	var reward_choices: Array[RunModifierData] = _roll_reward_choices()
	RunState.set_reward_choices(reward_choices)
	reward_choice.present(reward_choices)

func _on_reward_picked(modifier: RunModifierData) -> void:
	RunState.apply_modifier(modifier)
	RunState.clear_reward_choices()
	reward_choice.hide_panel()
	awaiting_reward_choice = false
	player.can_act = true
	hud.set_touch_controls_visible(true)
	RunState.advance_floor()
	SceneRouter.change_scene(GameManager.GAME_SCENE)

func _roll_reward_choices() -> Array[RunModifierData]:
	var reward_pool: Array[RunModifierData] = [HEAL_UP_DATA, ATK_UP_DATA, DEF_UP_DATA, HP_UP_DATA]
	reward_pool.shuffle()
	var rolled_choices: Array[RunModifierData] = []
	for index in range(min(3, reward_pool.size())):
		rolled_choices.append(reward_pool[index])
	return rolled_choices

func _get_enemy_count_for_room(room_index: int, total_rooms: int) -> int:
	var floor_index: int = RunState.floor_index
	if floor_index <= 1:
		if room_index == total_rooms - 1:
			return 0
		return 1 if room_index % 2 == 1 else 0
	if floor_index == 2:
		if room_index == total_rooms - 1:
			return 1
		return 1 if room_index <= 2 else 2
	if floor_index == 3:
		return 1 if room_index == 1 else 2
	return 2 if room_index < total_rooms - 1 else 3

func _roll_enemy_for_floor() -> Dictionary[String, Variant]:
	var roll: int = randi_range(1, 100)
	if RunState.floor_index <= 1:
		return {
			"scene": SLIME_SCENE,
			"data": SLIME_DATA,
		}
	if RunState.floor_index == 2:
		if roll <= 70:
			return {
				"scene": SLIME_SCENE,
				"data": SLIME_DATA,
			}
		return {
			"scene": BAT_SCENE,
			"data": BAT_DATA,
		}
	if RunState.floor_index == 3:
		if roll <= 45:
			return {
				"scene": SLIME_SCENE,
				"data": SLIME_DATA,
			}
		if roll <= 80:
			return {
				"scene": BAT_SCENE,
				"data": BAT_DATA,
			}
		return {
			"scene": SKELETON_SCENE,
			"data": SKELETON_DATA,
		}
	if roll <= 20:
		return {
			"scene": SLIME_SCENE,
			"data": SLIME_DATA,
		}
	if roll <= 55:
		return {
			"scene": BAT_SCENE,
			"data": BAT_DATA,
		}
	return {
		"scene": SKELETON_SCENE,
		"data": SKELETON_DATA,
	}

func _find_free_cell_in_room(room: Rect2i) -> Vector2i:
	for _attempt in 12:
		var cell: Vector2i = dungeon.get_random_cell_in_room(room)
		if not occupied_cells.has(cell):
			return cell
	return Vector2i(-1, -1)

func _reset_runtime_state() -> void:
	for child in runtime_entities.get_children():
		child.queue_free()
	spawned_chests.clear()
	exit_door = null
	occupied_cells.clear()
