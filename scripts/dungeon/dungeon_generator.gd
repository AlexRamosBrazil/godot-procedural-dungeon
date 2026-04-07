extends Node2D
class_name DungeonGenerator

@export var width: int = 52
@export var height: int = 30
@export var tile_size: int = 16
@export var room_count: int = 7
@export var room_min_size: Vector2i = Vector2i(8, 6)
@export var room_max_size: Vector2i = Vector2i(13, 9)
@export var floor_tile: Color = Color(0.18, 0.18, 0.22, 1.0)
@export var wall_tile: Color = Color(0.06, 0.06, 0.08, 1.0)

var grid: Array = []
var rooms: Array[Rect2i] = []
var player_spawn_cell: Vector2i = Vector2i.ONE

func generate_layout() -> void:
	_seed_rng()
	_initialize_grid()
	rooms.clear()
	for index in room_count:
		var room: Rect2i = _roll_room()
		rooms.append(room)
		_carve_room(room)
		if index > 0:
			_connect_rooms(rooms[index - 1], room)
	if not rooms.is_empty():
		player_spawn_cell = rooms[0].get_center()
	queue_redraw()

func get_player_spawn_world() -> Vector2:
	return cell_to_world(player_spawn_cell)

func get_world_size() -> Vector2i:
	return Vector2i(width * tile_size, height * tile_size)

func get_world_rect() -> Rect2i:
	return Rect2i(Vector2i.ZERO, get_world_size())

func cell_to_world(cell: Vector2i) -> Vector2:
	return Vector2(cell * tile_size)

func world_to_cell(world_position: Vector2) -> Vector2i:
	return Vector2i(round(world_position.x / tile_size), round(world_position.y / tile_size))

func get_random_cell_in_room(room: Rect2i, margin: int = 1) -> Vector2i:
	var min_x: int = room.position.x + margin
	var max_x: int = room.end.x - margin - 1
	var min_y: int = room.position.y + margin
	var max_y: int = room.end.y - margin - 1
	if min_x > max_x:
		min_x = room.position.x
		max_x = room.end.x - 1
	if min_y > max_y:
		min_y = room.position.y
		max_y = room.end.y - 1
	return Vector2i(
		randi_range(min_x, max_x),
		randi_range(min_y, max_y)
	)

func is_blocked_world(world_position: Vector2) -> bool:
	var cell: Vector2i = world_to_cell(world_position)
	if cell.x < 0 or cell.y < 0 or cell.x >= width or cell.y >= height:
		return true
	return grid[cell.y][cell.x] == 1

func _draw() -> void:
	for y in height:
		for x in width:
			var color: Color = floor_tile if grid.size() > 0 and grid[y][x] == 0 else wall_tile
			draw_rect(Rect2(Vector2(x, y) * tile_size, Vector2.ONE * tile_size), color)

func _seed_rng() -> void:
	if RunState.seed != 0:
		seed(RunState.seed + RunState.floor_index)
	else:
		randomize()

func _initialize_grid() -> void:
	grid.clear()
	for y in height:
		var row: Array[int] = []
		for _x in width:
			row.append(1)
		grid.append(row)

func _roll_room() -> Rect2i:
	var size: Vector2i = Vector2i(
		randi_range(room_min_size.x, room_max_size.x),
		randi_range(room_min_size.y, room_max_size.y)
	)
	var pos: Vector2i = Vector2i(
		randi_range(1, width - size.x - 2),
		randi_range(1, height - size.y - 2)
	)
	return Rect2i(pos, size)

func _carve_room(room: Rect2i) -> void:
	for y in range(room.position.y, room.end.y):
		for x in range(room.position.x, room.end.x):
			grid[y][x] = 0

func _connect_rooms(a: Rect2i, b: Rect2i) -> void:
	var center_a: Vector2i = a.get_center()
	var center_b: Vector2i = b.get_center()
	for x in range(min(center_a.x, center_b.x), max(center_a.x, center_b.x) + 1):
		grid[center_a.y][x] = 0
	for y in range(min(center_a.y, center_b.y), max(center_a.y, center_b.y) + 1):
		grid[y][center_b.x] = 0
