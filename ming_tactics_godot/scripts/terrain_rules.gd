extends RefCounted

const WeatherRules = preload("res://scripts/weather_rules.gd")

const BLOCKED_COST := 99
const VILLAGE_TURN_HEAL := 4

const TERRAIN_GRASS := 0
const TERRAIN_FOREST := 1
const TERRAIN_WATER := 2
const TERRAIN_ROAD := 3
const TERRAIN_VILLAGE := 4
const TERRAIN_OBSTACLE := 5

const TERRAIN_COLORS := {
	TERRAIN_GRASS: Color(0.34, 0.53, 0.31),
	TERRAIN_FOREST: Color(0.16, 0.36, 0.22),
	TERRAIN_WATER: Color(0.17, 0.35, 0.59),
	TERRAIN_ROAD: Color(0.55, 0.46, 0.33),
	TERRAIN_VILLAGE: Color(0.57, 0.43, 0.29),
	TERRAIN_OBSTACLE: Color(0.24, 0.22, 0.18),
}

const TERRAIN_NAMES := {
	TERRAIN_GRASS: "平地",
	TERRAIN_FOREST: "树林",
	TERRAIN_WATER: "河水",
	TERRAIN_ROAD: "道路",
	TERRAIN_VILLAGE: "村庄",
	TERRAIN_OBSTACLE: "障碍",
}

const TERRAIN_NAME_TO_ID := {
	"grass": TERRAIN_GRASS,
	"plain": TERRAIN_GRASS,
	"field": TERRAIN_GRASS,
	"forest": TERRAIN_FOREST,
	"woods": TERRAIN_FOREST,
	"water": TERRAIN_WATER,
	"river": TERRAIN_WATER,
	"lake": TERRAIN_WATER,
	"road": TERRAIN_ROAD,
	"bridge": TERRAIN_ROAD,
	"street": TERRAIN_ROAD,
	"dock": TERRAIN_ROAD,
	"village": TERRAIN_VILLAGE,
	"camp": TERRAIN_VILLAGE,
	"plaza": TERRAIN_VILLAGE,
	"obstacle": TERRAIN_OBSTACLE,
	"wall": TERRAIN_OBSTACLE,
	"palisade": TERRAIN_OBSTACLE,
	"stockade": TERRAIN_OBSTACLE,
	"cliff": TERRAIN_OBSTACLE,
	"mountain": TERRAIN_OBSTACLE,
}

const TERRAIN_STATS := {
	TERRAIN_GRASS: {"defense_bonus": 0, "evade_bonus": 0, "turn_heal": 0},
	TERRAIN_FOREST: {"defense_bonus": 1, "evade_bonus": 20, "turn_heal": 0},
	TERRAIN_WATER: {"defense_bonus": 0, "evade_bonus": 0, "turn_heal": 0},
	TERRAIN_ROAD: {"defense_bonus": 0, "evade_bonus": 0, "turn_heal": 0},
	TERRAIN_VILLAGE: {"defense_bonus": 2, "evade_bonus": 10, "turn_heal": VILLAGE_TURN_HEAL},
	TERRAIN_OBSTACLE: {"defense_bonus": 0, "evade_bonus": 0, "turn_heal": 0},
}

const PROFILE_FOOT := "foot"
const PROFILE_MOUNTED := "mounted"
const PROFILE_NAVY := "navy"
const PROFILE_ADVISOR := "advisor"
const PROFILE_SIEGE := "siege"
const PROFILE_CIVILIAN := "civilian"

const MOVEMENT_PROFILE_LABELS := {
	PROFILE_FOOT: "步",
	PROFILE_MOUNTED: "骑",
	PROFILE_NAVY: "水",
	PROFILE_ADVISOR: "谋",
	PROFILE_SIEGE: "器",
	PROFILE_CIVILIAN: "民",
}

const CLASS_MOVEMENT_PROFILES := {
	"zhu_commander": PROFILE_FOOT,
	"zhu_monk": PROFILE_FOOT,
	"zhu_rebel_leader": PROFILE_FOOT,
	"zhu_wu_king": PROFILE_FOOT,
	"zhu_emperor": PROFILE_FOOT,
	"chang_archer": PROFILE_FOOT,
	"chang_vanguard": PROFILE_FOOT,
	"chang_kaiping": PROFILE_FOOT,
	"chang_survival": PROFILE_FOOT,
	"infantry": PROFILE_FOOT,
	"elite_infantry": PROFILE_FOOT,
	"heavy_infantry": PROFILE_FOOT,
	"guard": PROFILE_FOOT,
	"blade_shield": PROFILE_FOOT,
	"tiger_guard": PROFILE_FOOT,
	"spearman": PROFILE_FOOT,
	"pike": PROFILE_FOOT,
	"assault_spear": PROFILE_FOOT,
	"shield_spear": PROFILE_FOOT,
	"vanguard": PROFILE_FOOT,
	"militia": PROFILE_FOOT,
	"bandit": PROFILE_FOOT,
	"commander": PROFILE_FOOT,
	"archer": PROFILE_FOOT,
	"strong_archer": PROFILE_FOOT,
	"marksman": PROFILE_FOOT,
	"crossbowman": PROFILE_FOOT,
	"cavalry": PROFILE_MOUNTED,
	"elite_cavalry": PROFILE_MOUNTED,
	"assault_cavalry": PROFILE_MOUNTED,
	"armored_cavalry": PROFILE_MOUNTED,
	"light_cav": PROFILE_MOUNTED,
	"flying_cav": PROFILE_MOUNTED,
	"navy": PROFILE_NAVY,
	"sailor": PROFILE_NAVY,
	"fleet_soldier": PROFILE_NAVY,
	"tower_ship": PROFILE_NAVY,
	"fire_ship": PROFILE_NAVY,
	"dragon_navy": PROFILE_NAVY,
	"strategist": PROFILE_ADVISOR,
	"chief_strategist": PROFILE_ADVISOR,
	"astronomer_strategist": PROFILE_ADVISOR,
	"tactician_master": PROFILE_ADVISOR,
	"advisor": PROFILE_ADVISOR,
	"council_advisor": PROFILE_ADVISOR,
	"trick_advisor": PROFILE_ADVISOR,
	"staff_officer": PROFILE_ADVISOR,
	"logistician": PROFILE_ADVISOR,
	"grain_officer": PROFILE_ADVISOR,
	"transport_commissioner": PROFILE_ADVISOR,
	"chancellor": PROFILE_ADVISOR,
	"scholar": PROFILE_ADVISOR,
	"confucian": PROFILE_ADVISOR,
	"academy_officer": PROFILE_ADVISOR,
	"ritual_official": PROFILE_ADVISOR,
	"hanlin": PROFILE_ADVISOR,
	"envoy": PROFILE_ADVISOR,
	"persuader": PROFILE_ADVISOR,
	"diplomat": PROFILE_ADVISOR,
	"pacification_envoy": PROFILE_ADVISOR,
	"quartermaster": PROFILE_ADVISOR,
	"grand_strategist": PROFILE_ADVISOR,
	"firearm": PROFILE_SIEGE,
	"shenji": PROFILE_SIEGE,
	"cannon": PROFILE_SIEGE,
	"rocketeer": PROFILE_SIEGE,
	"wagon": PROFILE_SIEGE,
	"fire_wagon": PROFILE_SIEGE,
	"civilian": PROFILE_CIVILIAN,
}

const PROFILE_MOVEMENT_COSTS := {
	PROFILE_FOOT: {
		TERRAIN_GRASS: 1,
		TERRAIN_FOREST: 2,
		TERRAIN_WATER: BLOCKED_COST,
		TERRAIN_ROAD: 1,
		TERRAIN_VILLAGE: 1,
		TERRAIN_OBSTACLE: BLOCKED_COST,
	},
	PROFILE_MOUNTED: {
		TERRAIN_GRASS: 1,
		TERRAIN_FOREST: 3,
		TERRAIN_WATER: BLOCKED_COST,
		TERRAIN_ROAD: 1,
		TERRAIN_VILLAGE: 1,
		TERRAIN_OBSTACLE: BLOCKED_COST,
	},
	PROFILE_NAVY: {
		TERRAIN_GRASS: 2,
		TERRAIN_FOREST: BLOCKED_COST,
		TERRAIN_WATER: 1,
		TERRAIN_ROAD: 2,
		TERRAIN_VILLAGE: 2,
		TERRAIN_OBSTACLE: BLOCKED_COST,
	},
	PROFILE_ADVISOR: {
		TERRAIN_GRASS: 1,
		TERRAIN_FOREST: 2,
		TERRAIN_WATER: BLOCKED_COST,
		TERRAIN_ROAD: 1,
		TERRAIN_VILLAGE: 1,
		TERRAIN_OBSTACLE: BLOCKED_COST,
	},
	PROFILE_SIEGE: {
		TERRAIN_GRASS: 2,
		TERRAIN_FOREST: BLOCKED_COST,
		TERRAIN_WATER: BLOCKED_COST,
		TERRAIN_ROAD: 1,
		TERRAIN_VILLAGE: 2,
		TERRAIN_OBSTACLE: BLOCKED_COST,
	},
	PROFILE_CIVILIAN: {
		TERRAIN_GRASS: 1,
		TERRAIN_FOREST: 3,
		TERRAIN_WATER: BLOCKED_COST,
		TERRAIN_ROAD: 1,
		TERRAIN_VILLAGE: 1,
		TERRAIN_OBSTACLE: BLOCKED_COST,
	},
}

func terrain_id_for_name(terrain_key: String) -> int:
	return int(TERRAIN_NAME_TO_ID.get(terrain_key.to_lower(), TERRAIN_GRASS))

func terrain_name(terrain_id: int) -> String:
	return str(TERRAIN_NAMES.get(terrain_id, "平地"))

func terrain_stats(terrain_id: int) -> Dictionary:
	return (TERRAIN_STATS.get(terrain_id, TERRAIN_STATS[TERRAIN_GRASS]) as Dictionary).duplicate(true)

func movement_profile_for_unit(unit: Dictionary) -> String:
	return movement_profile_for_class(str(unit.get("class_id", "")))

func movement_profile_for_class(class_id: String) -> String:
	var normalized := class_id.strip_edges()
	if normalized == "":
		return PROFILE_FOOT
	if CLASS_MOVEMENT_PROFILES.has(normalized):
		return str(CLASS_MOVEMENT_PROFILES[normalized])
	if normalized.contains("cav") or normalized.contains("cavalry"):
		return PROFILE_MOUNTED
	if normalized.contains("navy") or normalized.contains("ship") or normalized.contains("sailor"):
		return PROFILE_NAVY
	if normalized.contains("advisor") or normalized.contains("strategist") or normalized.contains("scholar") or normalized.contains("envoy") or normalized.contains("logistic"):
		return PROFILE_ADVISOR
	if normalized.contains("fire") or normalized.contains("cannon") or normalized.contains("rocket") or normalized.contains("wagon"):
		return PROFILE_SIEGE
	if normalized.contains("civilian"):
		return PROFILE_CIVILIAN
	return PROFILE_FOOT

func movement_cost_for_unit(unit: Dictionary, terrain_id: int, weather_id := WeatherRules.CLEAR) -> int:
	return movement_cost_for_profile(movement_profile_for_unit(unit), terrain_id, weather_id)

func movement_costs_for_unit(unit: Dictionary, weather_id := WeatherRules.CLEAR) -> Dictionary:
	return movement_costs_for_profile(movement_profile_for_unit(unit), weather_id)

func movement_cost_for_profile(profile: String, terrain_id: int, weather_id := WeatherRules.CLEAR) -> int:
	var profile_costs := PROFILE_MOVEMENT_COSTS.get(profile, PROFILE_MOVEMENT_COSTS[PROFILE_FOOT]) as Dictionary
	var base_cost := int(profile_costs.get(terrain_id, 1))
	if base_cost >= BLOCKED_COST:
		return BLOCKED_COST
	var weather_mod := WeatherRules.move_cost_mod(weather_id)
	return maxi(1, mini(BLOCKED_COST - 1, base_cost + weather_mod))

func movement_costs_for_profile(profile: String, weather_id := WeatherRules.CLEAR) -> Dictionary:
	var costs: Dictionary = {}
	for terrain_id in TERRAIN_NAMES.keys():
		costs[int(terrain_id)] = movement_cost_for_profile(profile, int(terrain_id), weather_id)
	return costs

func terrain_summary(terrain_id: int, selected_unit := {}, weather_id := WeatherRules.CLEAR) -> String:
	var stats := terrain_stats(terrain_id)
	var summary := terrain_name(terrain_id)
	var defense_bonus := int(stats.get("defense_bonus", 0))
	var evade_bonus := int(stats.get("evade_bonus", 0))
	var turn_heal := int(stats.get("turn_heal", 0))
	if defense_bonus > 0:
		summary += " 防+" + str(defense_bonus)
	if evade_bonus > 0:
		summary += " 避+" + str(evade_bonus) + "%"
	if turn_heal > 0:
		summary += " 回合回复+" + str(turn_heal)
	if selected_unit is Dictionary and not (selected_unit as Dictionary).is_empty():
		var unit := selected_unit as Dictionary
		var subject := str(unit.get("name", str(unit.get("class_id", "单位"))))
		summary += " 对" + subject + "：" + _movement_phrase(movement_cost_for_unit(unit, terrain_id, weather_id))
		return summary
	return summary + " " + _movement_overview_text(terrain_id, weather_id)

func _movement_overview_text(terrain_id: int, weather_id: int) -> String:
	var parts: Array[String] = []
	for profile in [PROFILE_FOOT, PROFILE_MOUNTED, PROFILE_NAVY]:
		var label := str(MOVEMENT_PROFILE_LABELS.get(profile, "步"))
		parts.append(label + _compact_cost_text(movement_cost_for_profile(profile, terrain_id, weather_id)))
	return " ".join(parts)

func _compact_cost_text(cost: int) -> String:
	if cost >= BLOCKED_COST:
		return "禁"
	return str(cost)

func _movement_phrase(cost: int) -> String:
	if cost >= BLOCKED_COST:
		return "禁行"
	if cost <= 1:
		return "畅行"
	if cost == 2:
		return "移动减半"
	return "重度减速(" + str(cost) + "步耗)"
