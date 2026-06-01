extends RefCounted

func best_enemy_move_toward(
	enemy: Dictionary,
	target_pos: Vector2i,
	units: Array[Dictionary],
	terrain_grid: Array,
	movement_costs: Dictionary,
	grid_rules: Variant
) -> Vector2i:
	var enemy_pos := enemy["pos"] as Vector2i
	var reachable: Array[Vector2i] = grid_rules.get_reachable_cells(
		enemy_pos,
		int(enemy["move"]),
		terrain_grid,
		occupied_cells(units, int(enemy["id"])),
		movement_costs
	)
	var best_cell := enemy_pos
	var best_distance: int = grid_rules.manhattan_distance(enemy_pos, target_pos)

	for cell in reachable:
		var distance: int = grid_rules.manhattan_distance(cell, target_pos)
		if distance < best_distance:
			best_distance = distance
			best_cell = cell

	return best_cell

func plan_enemy_turn_step(
	enemy_index: int,
	units: Array[Dictionary],
	player_flag_cell: Vector2i,
	prioritize_player_flag: bool,
	civilian_escape_active: bool,
	terrain_grid: Array,
	movement_costs: Dictionary,
	grid_rules: Variant,
	range_rules: Variant,
	objective_rules: Variant,
	weather_id := 0
) -> Dictionary:
	var updated_units := duplicate_units(units)
	var enemy := updated_units[enemy_index]
	var enemy_pos := enemy["pos"] as Vector2i
	var target_index := player_target_index_in_attack_range(enemy, updated_units, range_rules, weather_id)
	if target_index != -1:
		return {
			"units": updated_units,
			"moved": false,
			"cursor_cell": enemy_pos,
			"log_line": "",
			"target_index": target_index,
		}

	var target_cell: Vector2i = objective_rules.choose_enemy_target_cell(
		enemy_pos,
		updated_units,
		player_flag_cell,
		prioritize_player_flag,
		civilian_escape_active
	)
	var destination := best_enemy_move_toward(enemy, target_cell, updated_units, terrain_grid, movement_costs, grid_rules)
	enemy["pos"] = destination
	updated_units[enemy_index] = enemy
	return {
		"units": updated_units,
		"moved": destination != enemy_pos,
		"cursor_cell": destination,
		"log_line": str(enemy["name"]) + ("直扑我方营旗。" if prioritize_player_flag else "向我方逼近。"),
		"target_index": player_target_index_in_attack_range(enemy, updated_units, range_rules, weather_id),
	}

func player_target_index_in_attack_range(enemy: Dictionary, units: Array[Dictionary], range_rules: Variant, weather_id := 0) -> int:
	return range_rules.target_index_in_range(
		units,
		enemy["pos"] as Vector2i,
		"player",
		range_rules.attack_range(enemy, weather_id)
	)

func nearest_player_index(from_cell: Vector2i, units: Array[Dictionary], grid_rules: Variant) -> int:
	var best_index := -1
	var best_distance := 999
	for i in range(units.size()):
		var unit := units[i]
		if not bool(unit["alive"]) or bool(unit.get("evacuated", false)) or str(unit["faction"]) != "player":
			continue
		var distance: int = grid_rules.manhattan_distance(from_cell, unit["pos"] as Vector2i)
		if distance < best_distance:
			best_distance = distance
			best_index = i
	return best_index

func adjacent_player_index(from_cell: Vector2i, units: Array[Dictionary], grid_rules: Variant) -> int:
	var best_index := -1
	var best_hp := 99999
	for i in range(units.size()):
		var unit := units[i]
		if not bool(unit["alive"]) or bool(unit.get("evacuated", false)) or str(unit["faction"]) != "player":
			continue
		if grid_rules.manhattan_distance(from_cell, unit["pos"] as Vector2i) != 1:
			continue
		var hp := int(unit["hp"])
		if hp < best_hp:
			best_hp = hp
			best_index = i
	return best_index

func distance_between_units(first_index: int, second_index: int, units: Array[Dictionary], grid_rules: Variant) -> int:
	var first := units[first_index]
	var second := units[second_index]
	return grid_rules.manhattan_distance(first["pos"] as Vector2i, second["pos"] as Vector2i)

func occupied_cells(units: Array[Dictionary], except_unit_id: int = -1) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	for unit in units:
		if not bool(unit["alive"]) or bool(unit.get("evacuated", false)):
			continue
		if int(unit["id"]) == except_unit_id:
			continue
		result.append(unit["pos"] as Vector2i)
	return result

func duplicate_units(units: Array[Dictionary]) -> Array[Dictionary]:
	var updated: Array[Dictionary] = []
	for unit in units:
		updated.append(unit.duplicate(true))
	return updated
