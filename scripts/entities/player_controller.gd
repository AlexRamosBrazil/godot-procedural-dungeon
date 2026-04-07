extends CharacterBody2D

signal action_finished
signal stepped(world_position: Vector2)

@export var tile_size: int = 16

@onready var grid_movement: GridMovement = $GridMovement
@onready var health_component: HealthComponent = $HealthComponent
@onready var stats_component: StatsComponent = $StatsComponent
@onready var body_visual: Polygon2D = $Body
@onready var shadow_visual: Polygon2D = $Shadow

var can_act: bool = true
var body_base_color: Color = Color(0.85, 0.88, 0.3, 1.0)
var shadow_base_color: Color = Color(0.0, 0.0, 0.0, 0.25)

func _ready() -> void:
	health_component.died.connect(_on_died)
	health_component.damage_taken.connect(_on_damage_taken)
	sync_from_run_state()

func _process(_delta: float) -> void:
	if not can_act:
		return
	var direction: Vector2i = _get_input_direction()
	if direction != Vector2i.ZERO and get_parent().has_node("TurnManager"):
		get_parent().get_node("TurnManager").request_player_action(direction)

func try_act(direction: Vector2i, dungeon: DungeonGenerator, enemies: Array) -> bool:
	if not can_act:
		return false
	var target_position: Vector2 = global_position + Vector2(direction) * tile_size
	for enemy in enemies:
		if not is_instance_valid(enemy):
			continue
		if enemy.global_position == target_position:
			enemy.receive_hit(stats_component.attack)
			action_finished.emit()
			return true
	var moved: bool = await grid_movement.move_actor(
		self,
		direction,
		func(world_pos: Vector2) -> bool:
			return dungeon.is_blocked_world(world_pos)
	)
	if moved:
		stepped.emit(global_position)
		action_finished.emit()
	return moved

func receive_hit(amount: int) -> void:
	health_component.take_damage(max(1, amount - stats_component.defense))
	RunState.current_hp = health_component.current_health
	RunState.stats_changed.emit()

func sync_from_run_state() -> void:
	health_component.max_health = RunState.max_hp
	health_component.current_health = RunState.current_hp
	stats_component.attack = RunState.attack
	stats_component.defense = RunState.defense
	health_component.health_changed.emit(health_component.current_health, health_component.max_health)

func _on_died() -> void:
	can_act = false
	_spawn_death_fx()
	GameManager.end_run(false)

func _get_input_direction() -> Vector2i:
	if Input.is_action_just_pressed("move_up") or Input.is_action_just_pressed("ui_up") or Input.is_key_pressed(KEY_UP) or _is_any_joypad_pressed(JOY_BUTTON_DPAD_UP):
		return Vector2i.UP
	if Input.is_action_just_pressed("move_down") or Input.is_action_just_pressed("ui_down") or Input.is_key_pressed(KEY_DOWN) or _is_any_joypad_pressed(JOY_BUTTON_DPAD_DOWN):
		return Vector2i.DOWN
	if Input.is_action_just_pressed("move_left") or Input.is_action_just_pressed("ui_left") or Input.is_key_pressed(KEY_LEFT) or _is_any_joypad_pressed(JOY_BUTTON_DPAD_LEFT):
		return Vector2i.LEFT
	if Input.is_action_just_pressed("move_right") or Input.is_action_just_pressed("ui_right") or Input.is_key_pressed(KEY_RIGHT) or _is_any_joypad_pressed(JOY_BUTTON_DPAD_RIGHT):
		return Vector2i.RIGHT
	return Vector2i.ZERO

func _is_any_joypad_pressed(button: JoyButton) -> bool:
	for device_id in Input.get_connected_joypads():
		if Input.is_joy_button_pressed(device_id, button):
			return true
	return false

func _on_damage_taken(_amount: int) -> void:
	_play_hit_feedback()

func _play_hit_feedback() -> void:
	var tween: Tween = create_tween()
	body_visual.color = Color(1.0, 0.45, 0.45, 1.0)
	shadow_visual.color = Color(0.25, 0.0, 0.0, 0.35)
	tween.tween_property(body_visual, "color", body_base_color, 0.14)
	tween.parallel().tween_property(shadow_visual, "color", shadow_base_color, 0.14)
	_spawn_hit_fx()

func _spawn_hit_fx() -> void:
	var hit_fx_scene: PackedScene = preload("res://scenes/fx/HitFX.tscn")
	var hit_fx: Node2D = hit_fx_scene.instantiate() as Node2D
	hit_fx.global_position = global_position
	get_parent().add_child(hit_fx)

func _spawn_death_fx() -> void:
	var death_fx_scene: PackedScene = preload("res://scenes/fx/DeathFX.tscn")
	var death_fx: Node2D = death_fx_scene.instantiate() as Node2D
	death_fx.global_position = global_position
	get_parent().add_child(death_fx)
