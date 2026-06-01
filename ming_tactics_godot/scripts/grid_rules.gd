extends RefCounted

const BLOCKED_COST := 99
const DIRECTIONS: Array[Vector2i] = [
	Vector2i(1, 0),
	Vector2i(-1, 0),
	Vector2i(0, 1),
	Vector2i(0, -1),
]

func get_reachable_cells(
	origin: Vector2i,
	move_points: int,
	terrain_grid: Array,
	occupied_cells: Array[Vector2i],
	movement_costs: Dictionary
) -> Array[Vector2i]:
	var occupied := {}
	for cell in occupied_cells:
		occupied[cell] = true

	var best_cost := {origin: 0}
	var frontier: Array[Vector2i] = [origin]
	var reachable: Array[Vector2i] = []

	while not frontier.is_empty():
		var current := frontier.pop_front() as Vector2i
		var current_cost := best_cost[current] as int

		for direction in DIRECTIONS:
			var next := current + direction
			if not _is_inside_grid(next, terrain_grid):
				continue
			if occupied.has(next):
				continue

			var terrain_id := int(terrain_grid[next.y][next.x])
			var step_cost := int(movement_costs.get(terrain_id, 1))
			if step_cost >= BLOCKED_COST:
				continue

			var next_cost := current_cost + step_cost
			if next_cost > move_points:
				continue
			if best_cost.has(next) and int(best_cost[next]) <= next_cost:
				continue

			best_cost[next] = next_cost
			frontier.append(next)
			if not reachable.has(next):
				reachable.append(next)

	return reachable

func manhattan_distance(a: Vector2i, b: Vector2i) -> int:
	return abs(a.x - b.x) + abs(a.y - b.y)

func screen_to_cell(screen_position: Vector2, map_origin: Vector2, tile_size: int, board_size: Vector2i) -> Vector2i:
	var local_position := screen_position - map_origin
	if local_position.x < 0.0 or local_position.y < 0.0:
		return Vector2i(-1, -1)

	var cell := Vector2i(floori(local_position.x / float(tile_size)), floori(local_position.y / float(tile_size)))
	if cell.x < 0 or cell.y < 0 or cell.x >= board_size.x or cell.y >= board_size.y:
		return Vector2i(-1, -1)

	return cell

func _is_inside_grid(cell: Vector2i, terrain_grid: Array) -> bool:
	if terrain_grid.is_empty():
		return false
	var height := terrain_grid.size()
	var width := (terrain_grid[0] as Array).size()
	return cell.x >= 0 and cell.y >= 0 and cell.x < width and cell.y < height
