extends RefCounted

func apply_turn_start_healing(
	units: Array[Dictionary],
	terrain_grid: Array,
	healing_terrain_ids: Array,
	heal_amount: int,
	faction: String
) -> Dictionary:
	var healed_units: Array[Dictionary] = []
	var events: Array[Dictionary] = []

	for unit in units:
		var updated_unit := unit.duplicate(true)
		if _can_heal_on_terrain(updated_unit, terrain_grid, healing_terrain_ids, faction):
			var before_hp := int(updated_unit["hp"])
			var after_hp: int = mini(int(updated_unit["max_hp"]), before_hp + heal_amount)
			if after_hp > before_hp:
				updated_unit["hp"] = after_hp
				events.append({
					"name": str(updated_unit["name"]),
					"healed": after_hp - before_hp,
					"hp": after_hp,
					"max_hp": int(updated_unit["max_hp"]),
				})
		healed_units.append(updated_unit)

	return {
		"units": healed_units,
		"events": events,
		"healed_count": events.size(),
	}

func _can_heal_on_terrain(unit: Dictionary, terrain_grid: Array, healing_terrain_ids: Array, faction: String) -> bool:
	if not bool(unit.get("alive", false)):
		return false
	if str(unit.get("faction", "")) != faction:
		return false
	if int(unit.get("hp", 0)) >= int(unit.get("max_hp", 0)):
		return false

	var pos := unit.get("pos", Vector2i(-1, -1)) as Vector2i
	if not _is_inside_grid(pos, terrain_grid):
		return false

	var terrain_id := int(terrain_grid[pos.y][pos.x])
	return healing_terrain_ids.has(terrain_id)

func _is_inside_grid(cell: Vector2i, terrain_grid: Array) -> bool:
	if terrain_grid.is_empty():
		return false
	var height := terrain_grid.size()
	var width := (terrain_grid[0] as Array).size()
	return cell.x >= 0 and cell.y >= 0 and cell.x < width and cell.y < height
