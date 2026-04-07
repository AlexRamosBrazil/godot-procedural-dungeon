extends RefCounted
class_name GridUtils

static func world_to_cell(world_position: Vector2, tile_size: int) -> Vector2i:
	return Vector2i(round(world_position.x / tile_size), round(world_position.y / tile_size))

static func cell_to_world(cell: Vector2i, tile_size: int) -> Vector2:
	return Vector2(cell * tile_size)
