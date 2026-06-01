extends RefCounted

const HONGWU_RULE := "hongwu_rule"
const IRON_WALL := "iron_wall"
const ANZHONG_ORDER := "anzhong_order"
const WANREN_ENEMY := "wanren_enemy"
const BREAK_ARRAY := "break_array"

const SKILL_DATA := {
	HONGWU_RULE: {
		"label": "洪武之治",
		"description": "我方回合开始恢复 10% HP",
		"heal_percent": 10,
	},
	IRON_WALL: {
		"label": "铁壁",
		"description": "承受攻击伤害减半",
		"damage_taken_percent": 50,
	},
	ANZHONG_ORDER: {
		"label": "安众号令",
		"description": "消耗 1 军心，治疗 2 格内友军 4 HP",
		"command_cost": 1,
		"range": 2,
		"heal": 4,
	},
	WANREN_ENEMY: {
		"label": "万人敌",
		"description": "每击破一名敌军，攻击 +2，最多 +20",
		"attack_gain": 2,
		"attack_cap": 20,
	},
	BREAK_ARRAY: {
		"label": "破阵摧坚",
		"description": "消耗 1 军心，下一次攻击伤害翻倍",
		"command_cost": 1,
		"damage_percent": 200,
	},
}

func skill_label(skill_id: String) -> String:
	if not SKILL_DATA.has(skill_id):
		return "无天赋"
	return str((SKILL_DATA[skill_id] as Dictionary)["label"])

func skill_summary(unit: Dictionary) -> String:
	var skill_id := str(unit.get("innate_skill", ""))
	if skill_id == "":
		return "无天赋"
	if not SKILL_DATA.has(skill_id):
		return "未知天赋"
	var data := SKILL_DATA[skill_id] as Dictionary
	return str(data["label"]) + "：" + str(data["description"])

func apply_defense_passives(unit: Dictionary) -> Dictionary:
	var updated := unit.duplicate(true)
	var skill_id := str(updated.get("innate_skill", ""))
	if skill_id == IRON_WALL:
		updated["damage_taken_percent"] = int((SKILL_DATA[IRON_WALL] as Dictionary)["damage_taken_percent"])
	return updated

func apply_defeat_trigger(unit: Dictionary, defeated_enemy: bool) -> Dictionary:
	var updated := unit.duplicate(true)
	if not defeated_enemy:
		return {
			"unit": updated,
			"triggered": false,
			"attack_gain": 0,
		}
	if str(updated.get("innate_skill", "")) != WANREN_ENEMY:
		return {
			"unit": updated,
			"triggered": false,
			"attack_gain": 0,
		}

	var current_bonus := int(updated.get("wanren_attack_bonus", 0))
	var data := SKILL_DATA[WANREN_ENEMY] as Dictionary
	var cap := int(data["attack_cap"])
	if current_bonus >= cap:
		return {
			"unit": updated,
			"triggered": false,
			"attack_gain": 0,
		}

	var gain: int = mini(int(data["attack_gain"]), cap - current_bonus)
	updated["wanren_attack_bonus"] = current_bonus + gain
	updated["attack"] = int(updated.get("attack", 0)) + gain
	return {
		"unit": updated,
		"triggered": true,
		"attack_gain": gain,
	}

func apply_turn_start_passive_healing(units: Array[Dictionary], faction: String) -> Dictionary:
	var updated_units: Array[Dictionary] = []
	var events: Array[Dictionary] = []

	for unit in units:
		var updated_unit := unit.duplicate(true)
		if _can_apply_hongwu_healing(updated_unit, faction):
			var before_hp := int(updated_unit["hp"])
			var heal_amount := _hongwu_heal_amount(updated_unit)
			var after_hp: int = mini(int(updated_unit["max_hp"]), before_hp + heal_amount)
			if after_hp > before_hp:
				updated_unit["hp"] = after_hp
				events.append({
					"name": str(updated_unit["name"]),
					"skill": skill_label(HONGWU_RULE),
					"healed": after_hp - before_hp,
					"hp": after_hp,
					"max_hp": int(updated_unit["max_hp"]),
				})
		updated_units.append(updated_unit)

	return {
		"units": updated_units,
		"events": events,
		"healed_count": events.size(),
	}

func active_skill_labels(unit: Dictionary, command_points: int) -> Array[String]:
	var labels: Array[String] = []
	if _can_use_anzhong_order(unit, command_points):
		labels.append(skill_label(ANZHONG_ORDER))
	if _can_use_break_array(unit, command_points):
		labels.append(skill_label(BREAK_ARRAY))
	return labels

func anzhong_order_cost() -> int:
	return int((SKILL_DATA[ANZHONG_ORDER] as Dictionary)["command_cost"])

func anzhong_order_range() -> int:
	return int((SKILL_DATA[ANZHONG_ORDER] as Dictionary)["range"])

func anzhong_order_heal() -> int:
	return int((SKILL_DATA[ANZHONG_ORDER] as Dictionary)["heal"])

func break_array_cost() -> int:
	return int((SKILL_DATA[BREAK_ARRAY] as Dictionary)["command_cost"])

func apply_break_array(unit: Dictionary, command_points: int) -> Dictionary:
	var updated := unit.duplicate(true)
	if not _can_use_break_array(updated, command_points):
		return {
			"success": false,
			"unit": updated,
			"command_points": command_points,
		}

	var used_skills := updated.get("used_skills", {}) as Dictionary
	used_skills[BREAK_ARRAY] = true
	updated["used_skills"] = used_skills
	updated["next_attack_damage_percent"] = int((SKILL_DATA[BREAK_ARRAY] as Dictionary)["damage_percent"])
	return {
		"success": true,
		"unit": updated,
		"command_points": command_points - break_array_cost(),
	}

func apply_anzhong_order(units: Array[Dictionary], caster_id: int, command_points: int) -> Dictionary:
	var cost := anzhong_order_cost()
	if command_points < cost:
		return {
			"success": false,
			"units": units.duplicate(true),
			"command_points": command_points,
			"affected_count": 0,
		}

	var updated_units: Array[Dictionary] = units.duplicate(true)
	var caster_index := _find_unit_index_by_id(updated_units, caster_id)
	if caster_index == -1:
		return {
			"success": false,
			"units": updated_units,
			"command_points": command_points,
			"affected_count": 0,
		}

	var caster := updated_units[caster_index] as Dictionary
	if not _can_use_anzhong_order(caster, command_points):
		return {
			"success": false,
			"units": updated_units,
			"command_points": command_points,
			"affected_count": 0,
		}

	var origin := caster["pos"] as Vector2i
	var affected_count := 0
	for i in range(updated_units.size()):
		var unit := updated_units[i] as Dictionary
		if str(unit.get("faction", "")) != str(caster.get("faction", "")):
			continue
		if not bool(unit.get("alive", false)):
			continue
		if _manhattan_distance(origin, unit.get("pos", origin) as Vector2i) > anzhong_order_range():
			continue

		var current_hp := int(unit.get("hp", 0))
		var max_hp := int(unit.get("max_hp", current_hp))
		var healed_hp: int = mini(max_hp, current_hp + anzhong_order_heal())
		if healed_hp > current_hp:
			affected_count += 1
			unit["hp"] = healed_hp
			updated_units[i] = unit

	caster = updated_units[caster_index] as Dictionary
	var used_skills := caster.get("used_skills", {}) as Dictionary
	used_skills[ANZHONG_ORDER] = true
	caster["used_skills"] = used_skills
	updated_units[caster_index] = caster

	return {
		"success": true,
		"units": updated_units,
		"command_points": command_points - cost,
		"affected_count": affected_count,
	}

func _can_use_anzhong_order(unit: Dictionary, command_points: int) -> bool:
	if str(unit.get("innate_skill", "")) != HONGWU_RULE:
		return false
	if not bool(unit.get("alive", false)):
		return false
	if bool(unit.get("acted", false)):
		return false
	var used_skills := unit.get("used_skills", {}) as Dictionary
	if bool(used_skills.get(ANZHONG_ORDER, false)):
		return false
	return command_points >= anzhong_order_cost()

func _can_use_break_array(unit: Dictionary, command_points: int) -> bool:
	if str(unit.get("innate_skill", "")) != BREAK_ARRAY:
		return false
	if not bool(unit.get("alive", false)):
		return false
	if bool(unit.get("acted", false)):
		return false
	var used_skills := unit.get("used_skills", {}) as Dictionary
	if bool(used_skills.get(BREAK_ARRAY, false)):
		return false
	return command_points >= break_array_cost()

func _can_apply_hongwu_healing(unit: Dictionary, faction: String) -> bool:
	if str(unit.get("innate_skill", "")) != HONGWU_RULE:
		return false
	if str(unit.get("faction", "")) != faction:
		return false
	if not bool(unit.get("alive", false)):
		return false
	return int(unit.get("hp", 0)) < int(unit.get("max_hp", 0))

func _hongwu_heal_amount(unit: Dictionary) -> int:
	var max_hp := int(unit.get("max_hp", 1))
	var percent := int((SKILL_DATA[HONGWU_RULE] as Dictionary)["heal_percent"])
	return maxi(1, floori(float(max_hp * percent) / 100.0))

func _find_unit_index_by_id(units: Array[Dictionary], unit_id: int) -> int:
	for i in range(units.size()):
		if int(units[i].get("id", -1)) == unit_id:
			return i
	return -1

func _manhattan_distance(a: Vector2i, b: Vector2i) -> int:
	return abs(a.x - b.x) + abs(a.y - b.y)
