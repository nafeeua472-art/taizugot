extends RefCounted

func apply_stabilize_order(
	units: Array[Dictionary],
	origin: Vector2i,
	range_cells: int,
	heal_amount: int,
	command_points: int,
	command_cost: int
) -> Dictionary:
	if command_points < command_cost:
		return {
			"success": false,
			"units": units.duplicate(true),
			"command_points": command_points,
			"affected_count": 0,
		}

	var updated_units: Array[Dictionary] = units.duplicate(true)
	var affected_count := 0

	for i in range(updated_units.size()):
		var unit := updated_units[i]
		if str(unit.get("faction", "")) != "player":
			continue
		if not bool(unit.get("alive", true)):
			continue
		if _manhattan_distance(origin, unit.get("pos", origin) as Vector2i) > range_cells:
			continue

		var current_hp := int(unit.get("hp", 0))
		var max_hp := int(unit.get("max_hp", current_hp))
		var healed_hp: int = mini(max_hp, current_hp + heal_amount)
		if healed_hp > current_hp:
			affected_count += 1
		unit["hp"] = healed_hp
		updated_units[i] = unit

	return {
		"success": true,
		"units": updated_units,
		"command_points": command_points - command_cost,
		"affected_count": affected_count,
	}

func _manhattan_distance(a: Vector2i, b: Vector2i) -> int:
	return abs(a.x - b.x) + abs(a.y - b.y)
