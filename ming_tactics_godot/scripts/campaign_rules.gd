extends RefCounted

const SAVE_VERSION := 1

func initial_state() -> Dictionary:
	return {
		"silver": 0,
		"treasures": [],
		"cleared_missions": [],
	}

func save_text(campaign_state: Dictionary) -> String:
	return JSON.stringify({
		"version": SAVE_VERSION,
		"campaign_state": _normalized_state(campaign_state),
	})

func load_text(text: String) -> Dictionary:
	var parsed: Variant = JSON.parse_string(text)
	if not parsed is Dictionary:
		return initial_state()
	var parsed_dict := parsed as Dictionary
	return _normalized_state(parsed_dict.get("campaign_state", {}))

func apply_reward(campaign_state: Dictionary, mission_id: int, reward: Dictionary) -> Dictionary:
	var updated := campaign_state.duplicate(true)
	updated["silver"] = int(updated.get("silver", 0)) + int(reward.get("silver", 0))

	var treasures := updated.get("treasures", []) as Array
	var treasure := str(reward.get("treasure", "无"))
	if treasure != "" and treasure != "无" and not treasures.has(treasure):
		treasures.append(treasure)
	updated["treasures"] = treasures

	var cleared_missions := updated.get("cleared_missions", []) as Array
	if mission_id > 0 and not cleared_missions.has(mission_id):
		cleared_missions.append(mission_id)
	updated["cleared_missions"] = cleared_missions
	return updated

func save_roster(campaign_state: Dictionary, units: Array[Dictionary]) -> Dictionary:
	var updated := campaign_state.duplicate(true)
	var roster := updated.get("roster", {}) as Dictionary
	for unit in units:
		if str(unit.get("faction", "")) != "player" or bool(unit.get("npc", false)):
			continue
		if not bool(unit.get("alive", true)):
			continue
		roster[str(unit.get("name", ""))] = _saved_unit_state(unit)
	updated["roster"] = roster
	return updated

func apply_roster(campaign_state: Dictionary, units: Array[Dictionary]) -> Array[Dictionary]:
	var roster := campaign_state.get("roster", {}) as Dictionary
	var updated_units: Array[Dictionary] = []
	for unit in units:
		var updated_unit := unit.duplicate(true)
		var name := str(updated_unit.get("name", ""))
		if str(updated_unit.get("faction", "")) == "player" and not bool(updated_unit.get("npc", false)) and roster.has(name):
			_apply_saved_unit_state(updated_unit, roster[name] as Dictionary)
		updated_units.append(updated_unit)
	return updated_units

func inventory_text(campaign_state: Dictionary) -> String:
	var treasures := campaign_state.get("treasures", []) as Array
	var treasure_text := "无"
	if not treasures.is_empty():
		treasure_text = "、".join(treasures)
	return (
		"战役库存\n"
		+ "银两：" + str(campaign_state.get("silver", 0)) + "\n"
		+ "宝物：" + treasure_text + "\n"
		+ "已通关：" + _cleared_missions_text(campaign_state)
	)

func roster_archive_text(campaign_state: Dictionary) -> String:
	var roster := campaign_state.get("roster", {}) as Dictionary
	if roster.is_empty():
		return "战役名册\n尚无已保存成长的武将"

	var lines: Array[String] = ["战役名册"]
	var names := roster.keys()
	names.sort()
	for name in names:
		var saved := roster[name] as Dictionary
		lines.append(
			str(name)
			+ " Lv" + str(saved.get("level", 1))
			+ " EXP " + str(saved.get("exp", 0)) + "/100"
			+ " HP上限 " + str(saved.get("max_hp", 0))
			+ " 攻" + str(saved.get("attack", 0))
			+ " 防" + str(saved.get("defense", 0))
			+ _saved_skill_growth_text(saved)
		)
	return "\n".join(lines)

func _cleared_missions_text(campaign_state: Dictionary) -> String:
	var cleared := campaign_state.get("cleared_missions", []) as Array
	if cleared.is_empty():
		return "无"

	var labels: Array[String] = []
	for mission_id in cleared:
		labels.append("第 " + str(mission_id) + " 关")
	return "、".join(labels)

func _saved_unit_state(unit: Dictionary) -> Dictionary:
	return {
		"level": int(unit.get("level", 1)),
		"exp": int(unit.get("exp", 0)),
		"max_hp": int(unit.get("max_hp", 1)),
		"attack": int(unit.get("attack", 0)),
		"defense": int(unit.get("defense", 0)),
		"wanren_attack_bonus": int(unit.get("wanren_attack_bonus", 0)),
	}

func _apply_saved_unit_state(unit: Dictionary, saved: Dictionary) -> void:
	unit["level"] = int(saved.get("level", unit.get("level", 1)))
	unit["exp"] = int(saved.get("exp", unit.get("exp", 0)))
	unit["max_hp"] = int(saved.get("max_hp", unit.get("max_hp", 1)))
	unit["attack"] = int(saved.get("attack", unit.get("attack", 0)))
	unit["defense"] = int(saved.get("defense", unit.get("defense", 0)))
	unit["wanren_attack_bonus"] = int(saved.get("wanren_attack_bonus", unit.get("wanren_attack_bonus", 0)))
	unit["hp"] = mini(int(unit.get("hp", unit["max_hp"])), int(unit["max_hp"]))

func _saved_skill_growth_text(saved: Dictionary) -> String:
	var wanren_bonus := int(saved.get("wanren_attack_bonus", 0))
	if wanren_bonus <= 0:
		return ""
	return " 万人敌+" + str(wanren_bonus)

func _normalized_state(raw_state: Variant) -> Dictionary:
	var raw := raw_state as Dictionary if raw_state is Dictionary else {}
	var normalized := initial_state()
	normalized["silver"] = maxi(0, int(raw.get("silver", 0)))
	normalized["treasures"] = _normalized_string_array(raw.get("treasures", []))
	normalized["cleared_missions"] = _normalized_int_array(raw.get("cleared_missions", []))
	normalized["roster"] = _normalized_roster(raw.get("roster", {}))
	return normalized

func _normalized_string_array(raw_value: Variant) -> Array:
	var result: Array = []
	if not raw_value is Array:
		return result
	for value in raw_value:
		var text := str(value)
		if text != "" and not result.has(text):
			result.append(text)
	return result

func _normalized_int_array(raw_value: Variant) -> Array:
	var result: Array = []
	if not raw_value is Array:
		return result
	for value in raw_value:
		var number := int(value)
		if number > 0 and not result.has(number):
			result.append(number)
	return result

func _normalized_roster(raw_value: Variant) -> Dictionary:
	var result := {}
	if not raw_value is Dictionary:
		return result
	var raw_roster := raw_value as Dictionary
	for name in raw_roster.keys():
		var text_name := str(name)
		if text_name == "":
			continue
		var saved := raw_roster[name] as Dictionary if raw_roster[name] is Dictionary else {}
		result[text_name] = {
			"level": maxi(1, int(saved.get("level", 1))),
			"exp": clampi(int(saved.get("exp", 0)), 0, 99),
			"max_hp": maxi(1, int(saved.get("max_hp", 1))),
			"attack": maxi(0, int(saved.get("attack", 0))),
			"defense": maxi(0, int(saved.get("defense", 0))),
			"wanren_attack_bonus": clampi(int(saved.get("wanren_attack_bonus", 0)), 0, 20),
		}
	return result
