extends CharacterBody2D
class_name EnemyBase

@export var enemy_data: EnemyData
@export var tile_size: int = 16

@onready var health_component: HealthComponent = $HealthComponent
@onready var grid_movement: GridMovement = $GridMovement
@onready var stats_component: StatsComponent = $StatsComponent
@onready var body_visual: Polygon2D = $Body

var body_base_color: Color = Color(0.82, 0.34, 0.34, 1.0)

func _ready() -> void:
	add_to_group("enemies")
	health_component.died.connect(_on_died)
	health_component.damage_taken.connect(_on_damage_taken)
	if enemy_data != null:
		apply_enemy_data(enemy_data)

func apply_enemy_data(data: EnemyData) -> void:
	enemy_data = data
	health_component.max_health = data.max_hp
	health_component.reset_to_full()
	stats_component.attack = data.attack
	stats_component.defense = data.defense
	match String(data.id):
		"slime":
			body_base_color = Color(0.31, 0.84, 0.45, 1.0)
		"bat":
			body_base_color = Color(0.58, 0.58, 0.68, 1.0)
		"skeleton":
			body_base_color = Color(0.87, 0.87, 0.81, 1.0)
		_:
			body_base_color = Color(0.82, 0.34, 0.34, 1.0)
	body_visual.color = body_base_color

func take_turn(player: CharacterBody2D, dungeon: DungeonGenerator) -> void:
	var distance: Vector2 = player.global_position - global_position
	if abs(distance.x) + abs(distance.y) <= tile_size:
		player.receive_hit(stats_component.attack)
		return
	var step: Vector2i = Vector2i.ZERO
	if abs(distance.x) > abs(distance.y):
		step.x = signi(int(distance.x))
	else:
		step.y = signi(int(distance.y))
	await grid_movement.move_actor(
		self,
		step,
		func(world_pos: Vector2) -> bool:
			return dungeon.is_blocked_world(world_pos)
	)

func receive_hit(amount: int) -> void:
	health_component.take_damage(max(1, amount - stats_component.defense))

func _on_died() -> void:
	_spawn_death_fx()
	RunState.add_coins(enemy_data.coins_drop if enemy_data != null else 1)
	queue_free()

func _on_damage_taken(_amount: int) -> void:
	var tween: Tween = create_tween()
	body_visual.color = Color(1.0, 0.45, 0.45, 1.0)
	tween.tween_property(body_visual, "color", body_base_color, 0.14)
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
