extends RefCounted

func is_cell_occupied_by_faction(units: Array[Dictionary], cell: Vector2i, faction: String) -> bool:
	for unit in units:
		if str(unit.get("faction", "")) != faction:
			continue
		if not bool(unit.get("alive", true)):
			continue
		if (unit.get("pos", Vector2i(-999, -999)) as Vector2i) == cell:
			return true
	return false

func count_living_faction(units: Array[Dictionary], faction: String) -> int:
	var count := 0
	for unit in units:
		if str(unit.get("faction", "")) == faction and bool(unit.get("alive", true)) and not bool(unit.get("evacuated", false)):
			count += 1
	return count

func is_civilian_unit(unit: Dictionary) -> bool:
	return (
		str(unit.get("faction", "")) == "player"
		and bool(unit.get("npc", false))
		and (str(unit.get("class_id", "")) == "civilian" or str(unit.get("name", "")).contains("乡民"))
	)

func count_civilians(units: Array[Dictionary]) -> int:
	var count := 0
	for unit in units:
		if is_civilian_unit(unit):
			count += 1
	return count

func count_evacuated_civilians(units: Array[Dictionary]) -> int:
	var count := 0
	for unit in units:
		if is_civilian_unit(unit) and bool(unit.get("evacuated", false)):
			count += 1
	return count

func count_living_civilians_on_field(units: Array[Dictionary]) -> int:
	var count := 0
	for unit in units:
		if is_civilian_unit(unit) and bool(unit.get("alive", true)) and not bool(unit.get("evacuated", false)):
			count += 1
	return count

func are_all_civilians_lost_before_escape(units: Array[Dictionary]) -> bool:
	return count_civilians(units) > 0 and count_evacuated_civilians(units) == 0 and count_living_civilians_on_field(units) == 0

func advance_civilian_evacuation(units: Array[Dictionary], escape_path: Array[Vector2i]) -> Dictionary:
	var updated: Array[Dictionary] = []
	for unit in units:
		updated.append(unit.duplicate(true))

	if escape_path.is_empty():
		return {"units": updated, "moved_count": 0, "evacuated_count": 0, "blocked_count": 0, "events": []}

	var civilian_entries: Array[Dictionary] = []
	for i in range(updated.size()):
		var unit := updated[i]
		if not is_civilian_unit(unit):
			continue
		if not bool(unit.get("alive", true)) or bool(unit.get("evacuated", false)):
			continue
		var path_index := escape_path.find(unit.get("pos", escape_path[0]) as Vector2i)
		if path_index == -1:
			continue
		civilian_entries.append({"unit_index": i, "path_index": path_index})

	civilian_entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a["path_index"]) > int(b["path_index"])
	)

	var moved_count := 0
	var evacuated_count := 0
	var blocked_count := 0
	var events: Array[Dictionary] = []
	for entry in civilian_entries:
		var unit_index := int(entry["unit_index"])
		var path_index := int(entry["path_index"])
		var civilian := updated[unit_index]
		if _has_adjacent_enemy(updated, civilian.get("pos", Vector2i(-999, -999)) as Vector2i):
			blocked_count += 1
			events.append({"name": str(civilian.get("name", "乡民")), "type": "blocked_by_enemy", "pos": civilian["pos"]})
			continue
		if path_index >= escape_path.size() - 1:
			civilian["evacuated"] = true
			updated[unit_index] = civilian
			evacuated_count += 1
			events.append({"name": str(civilian.get("name", "乡民")), "type": "evacuated", "pos": civilian["pos"]})
			continue

		var next_cell := escape_path[path_index + 1]
		if _is_cell_blocked(updated, next_cell, int(civilian.get("id", -1))):
			continue

		civilian["pos"] = next_cell
		moved_count += 1
		if path_index + 1 >= escape_path.size() - 1:
			civilian["evacuated"] = true
			evacuated_count += 1
			events.append({"name": str(civilian.get("name", "乡民")), "type": "evacuated", "pos": next_cell})
		else:
			events.append({"name": str(civilian.get("name", "乡民")), "type": "moved", "pos": next_cell})
		updated[unit_index] = civilian

	return {
		"units": updated,
		"moved_count": moved_count,
		"evacuated_count": evacuated_count,
		"blocked_count": blocked_count,
		"events": events,
	}

func choose_enemy_target_cell(enemy_pos: Vector2i, units: Array[Dictionary], player_flag_cell: Vector2i, prefer_flag: bool, prefer_civilians := false) -> Vector2i:
	if prefer_flag and player_flag_cell != Vector2i(-1, -1):
		return player_flag_cell

	if prefer_civilians:
		var civilian_cell := _nearest_living_civilian_cell(enemy_pos, units)
		if civilian_cell != Vector2i(-1, -1):
			return civilian_cell

	var best_cell := enemy_pos
	var best_distance := 99999
	for unit in units:
		if str(unit.get("faction", "")) != "player":
			continue
		if not bool(unit.get("alive", true)):
			continue
		if bool(unit.get("evacuated", false)):
			continue

		var unit_pos := unit.get("pos", enemy_pos) as Vector2i
		var distance: int = abs(enemy_pos.x - unit_pos.x) + abs(enemy_pos.y - unit_pos.y)
		if distance < best_distance:
			best_distance = distance
			best_cell = unit_pos

	return best_cell

func _is_cell_blocked(units: Array[Dictionary], cell: Vector2i, except_unit_id: int) -> bool:
	return is_cell_blocked_for_evacuation(units, cell, except_unit_id)

func is_cell_blocked_for_evacuation(units: Array[Dictionary], cell: Vector2i, except_unit_id: int) -> bool:
	for unit in units:
		if int(unit.get("id", -1)) == except_unit_id:
			continue
		if not bool(unit.get("alive", true)) or bool(unit.get("evacuated", false)):
			continue
		if (unit.get("pos", Vector2i(-999, -999)) as Vector2i) == cell:
			return true
	return false

func _has_adjacent_enemy(units: Array[Dictionary], cell: Vector2i) -> bool:
	for unit in units:
		if str(unit.get("faction", "")) != "enemy":
			continue
		if not bool(unit.get("alive", true)) or bool(unit.get("evacuated", false)):
			continue
		var enemy_pos := unit.get("pos", Vector2i(-999, -999)) as Vector2i
		if abs(enemy_pos.x - cell.x) + abs(enemy_pos.y - cell.y) == 1:
			return true
	return false

func _nearest_living_civilian_cell(enemy_pos: Vector2i, units: Array[Dictionary]) -> Vector2i:
	var best_cell := Vector2i(-1, -1)
	var best_distance := 99999
	for unit in units:
		if not is_civilian_unit(unit):
			continue
		if not bool(unit.get("alive", true)) or bool(unit.get("evacuated", false)):
			continue
		var unit_pos := unit.get("pos", enemy_pos) as Vector2i
		var distance: int = abs(enemy_pos.x - unit_pos.x) + abs(enemy_pos.y - unit_pos.y)
		if distance < best_distance:
			best_distance = distance
			best_cell = unit_pos
	return best_cell
