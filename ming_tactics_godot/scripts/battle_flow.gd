extends RefCounted

const BattleBarkRules = preload("res://scripts/battle_bark_rules.gd")

func mark_unit_acted(units: Array[Dictionary], unit_id: int) -> Array[Dictionary]:
	var updated: Array[Dictionary] = []
	for unit in units:
		var next_unit := unit.duplicate(true)
		if int(next_unit.get("id", -1)) == unit_id:
			next_unit["acted"] = true
		updated.append(next_unit)
	return updated

func mark_all_player_controlled_acted(units: Array[Dictionary]) -> Array[Dictionary]:
	var updated: Array[Dictionary] = []
	for unit in units:
		var next_unit := unit.duplicate(true)
		if is_player_controlled_unit(next_unit) and bool(next_unit.get("alive", true)):
			next_unit["acted"] = true
		updated.append(next_unit)
	return updated

func finish_selected_unit_state(units: Array[Dictionary], selected_unit_id: int, message: String) -> Dictionary:
	var updated_units := mark_unit_acted(units, selected_unit_id)
	var should_start_enemy_turn := all_player_units_acted(updated_units)
	return {
		"units": updated_units,
		"selected_unit_id": -1,
		"phase": "enemy" if should_start_enemy_turn else "player_select",
		"status_text": "敌军回合。" if should_start_enemy_turn else message,
		"should_start_enemy_turn": should_start_enemy_turn,
	}

func force_end_player_turn_state(units: Array[Dictionary]) -> Dictionary:
	return {
		"units": mark_all_player_controlled_acted(units),
		"selected_unit_id": -1,
		"phase": "enemy",
		"status_text": "我方结束回合。",
		"should_start_enemy_turn": true,
	}

func reset_player_turn_units(units: Array[Dictionary]) -> Array[Dictionary]:
	var updated: Array[Dictionary] = []
	for unit in units:
		var next_unit := unit.duplicate(true)
		if str(next_unit.get("faction", "")) == "player":
			next_unit["acted"] = false
			next_unit["used_skills"] = {}
		updated.append(next_unit)
	return updated

func begin_player_turn_state(units: Array[Dictionary], turn_number: int) -> Dictionary:
	return {
		"units": reset_player_turn_units(units),
		"turn_number": turn_number + 1,
		"phase": "player_select",
		"selected_unit_id": -1,
	}

func finish_enemy_turn_state(units: Array[Dictionary], turn_number: int) -> Dictionary:
	var turn_state := begin_player_turn_state(units, turn_number)
	turn_state["status_text"] = "第 " + str(turn_state["turn_number"]) + " 回合。我方行动。"
	return turn_state

func all_player_units_acted(units: Array[Dictionary]) -> bool:
	var has_alive_player := false
	for unit in units:
		if not is_player_controlled_unit(unit) or not bool(unit.get("alive", true)):
			continue
		has_alive_player = true
		if not bool(unit.get("acted", false)):
			return false
	return has_alive_player

func is_player_controlled_unit(unit: Dictionary) -> bool:
	return str(unit.get("faction", "")) == "player" and not bool(unit.get("npc", false))

func resolve_attack_action(
	units: Array[Dictionary],
	attacker_index: int,
	defender_index: int,
	terrain_grid: Array,
	terrain_stats: Dictionary,
	command_points: int,
	max_command_points: int,
	combat_rules: Variant,
	range_rules: Variant,
	skill_rules: Variant,
	equipment_rules: Variant,
	progression_rules: Variant,
	attack_hit_roll: int,
	counter_hit_roll: int,
	weather_id: int,
	attack_crit_roll := 101,
	counter_crit_roll := 101
) -> Dictionary:
	var updated_units := duplicate_units(units)
	var attacker := updated_units[attacker_index]
	var defender := updated_units[defender_index]
	var bark_rules := BattleBarkRules.new()
	var effective_attacker: Dictionary = skill_rules.apply_defense_passives(equipment_rules.effective_unit(attacker))
	var effective_defender: Dictionary = skill_rules.apply_defense_passives(equipment_rules.effective_unit(defender))
	var attacker_pos := attacker["pos"] as Vector2i
	var defender_pos := defender["pos"] as Vector2i
	var defender_terrain_id := terrain_at(terrain_grid, defender_pos)
	var attacker_terrain_id := terrain_at(terrain_grid, attacker_pos)
	var can_counter: bool = range_rules.can_attack_cell(defender, defender_pos, attacker_pos, weather_id)
	var result: Dictionary = combat_rules.resolve_exchange(
		effective_attacker,
		effective_defender,
		terrain_stats[defender_terrain_id],
		terrain_stats[attacker_terrain_id],
		can_counter,
		attack_hit_roll,
		counter_hit_roll,
		weather_id,
		attack_crit_roll,
		counter_crit_roll
	)

	defender["hp"] = int(result["defender_hp"])
	if bool(result["defender_defeated"]):
		defender["alive"] = false
	attacker["hp"] = int(result["attacker_hp"])
	if bool(result["attacker_defeated"]):
		attacker["alive"] = false
	if attacker.has("next_attack_damage_percent"):
		attacker.erase("next_attack_damage_percent")

	updated_units[defender_index] = defender
	updated_units[attacker_index] = attacker
	var next_command_points := command_points
	var critical_feedback := {"quote": "", "voice_path": ""}
	var reaction_lines: Array[String] = []
	var line := str(attacker["name"]) + "攻击" + str(defender["name"]) + "。"
	if bool(result["hit"]):
		line += ("暴击，" if bool(result["critical"]) else "命中，") + "造成 " + str(result["damage"]) + " 点伤害。"
	else:
		line += "未命中。"
	if bool(result["defender_defeated"]):
		line += str(defender["name"]) + "撤退。"
		if str(attacker["faction"]) == "player" and str(defender["faction"]) == "enemy" and next_command_points < max_command_points:
			next_command_points += 1
			line += " 军心 +1。"
	elif bool(result["countered"]):
		line += str(defender["name"]) + "反击。"
		if bool(result["counter_hit"]):
			line += ("暴击，" if bool(result["counter_critical"]) else "命中，") + "造成 " + str(result["counter_damage"]) + " 点伤害。"
		else:
			line += "未命中。"
		if bool(result["attacker_defeated"]):
			line += str(attacker["name"]) + "撤退。"

	if bool(result["critical"]):
		critical_feedback = bark_rules.critical_feedback(attacker, defender)
	reaction_lines = bark_rules.reaction_lines(attacker, defender, result)

	if bool(attacker["alive"]) and str(attacker["faction"]) == "player" and str(defender["faction"]) == "enemy":
		var skill_result: Dictionary = skill_rules.apply_defeat_trigger(attacker, bool(result["defender_defeated"]))
		attacker = skill_result["unit"] as Dictionary
		var progression_result: Dictionary = progression_rules.grant_combat_exp(attacker, bool(result["defender_defeated"]))
		attacker = progression_result["unit"] as Dictionary
		updated_units[attacker_index] = attacker
		if bool(skill_result["triggered"]):
			line += str(attacker["name"]) + "发动" + skill_rules.skill_label(str(attacker.get("innate_skill", ""))) + "，攻击 +" + str(skill_result["attack_gain"]) + "。"
		line += " 经验 +" + str(progression_result["exp_gained"]) + "。"
		if bool(progression_result["leveled_up"]):
			line += str(attacker["name"]) + "升至 Lv" + str(attacker["level"]) + "！"

	return {
		"units": updated_units,
		"command_points": next_command_points,
		"log_line": line,
		"combat_result": result,
		"critical_feedback": critical_feedback,
		"reaction_lines": reaction_lines,
	}

func duplicate_units(units: Array[Dictionary]) -> Array[Dictionary]:
	var updated: Array[Dictionary] = []
	for unit in units:
		updated.append(unit.duplicate(true))
	return updated

func terrain_at(terrain_grid: Array, cell: Vector2i) -> int:
	return int((terrain_grid[cell.y] as Array)[cell.x])
