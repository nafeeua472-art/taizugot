extends RefCounted

const GROWTH_SCALE := 100

const BASE_STATS := {
	"hp": 22,
	"attack": 8,
	"defense": 4,
	"technique": 4,
	"spirit": 4,
	"speed": 4,
	"move": 4,
	"hit": 90,
	"evasion": 0,
	"crit": 3,
}

const CLASS_STAT_PROFILES := {
	"infantry": {"hp": 110, "attack": 100, "defense": 115, "technique": 80, "spirit": 80, "speed": 90, "move": 4, "hit": 90, "evasion": 0, "crit": 3},
	"blade_shield": {"hp": 115, "attack": 95, "defense": 130, "technique": 85, "spirit": 90, "speed": 85, "move": 4, "hit": 90, "evasion": 2, "crit": 4},
	"tiger_guard": {"hp": 135, "attack": 110, "defense": 150, "technique": 90, "spirit": 100, "speed": 85, "move": 4, "hit": 92, "evasion": 3, "crit": 5},
	"vanguard": {"hp": 125, "attack": 145, "defense": 125, "technique": 100, "spirit": 85, "speed": 90, "move": 4, "hit": 92, "evasion": 3, "crit": 10},
	"elite_infantry": {"hp": 120, "attack": 110, "defense": 125, "technique": 85, "spirit": 85, "speed": 95, "move": 4, "hit": 92, "evasion": 2, "crit": 4},
	"heavy_infantry": {"hp": 135, "attack": 115, "defense": 145, "technique": 80, "spirit": 90, "speed": 75, "move": 3, "hit": 90, "evasion": 0, "crit": 3},
	"guard": {"hp": 125, "attack": 90, "defense": 145, "technique": 95, "spirit": 110, "speed": 90, "move": 4, "hit": 92, "evasion": 3, "crit": 4},
	"spearman": {"hp": 105, "attack": 105, "defense": 120, "technique": 85, "spirit": 80, "speed": 80, "move": 3, "hit": 88, "evasion": 0, "crit": 4},
	"pike": {"hp": 115, "attack": 115, "defense": 130, "technique": 90, "spirit": 85, "speed": 80, "move": 3, "hit": 90, "evasion": 0, "crit": 5},
	"assault_spear": {"hp": 120, "attack": 130, "defense": 120, "technique": 95, "spirit": 85, "speed": 85, "move": 3, "hit": 90, "evasion": 1, "crit": 7},
	"shield_spear": {"hp": 130, "attack": 105, "defense": 145, "technique": 85, "spirit": 95, "speed": 75, "move": 3, "hit": 88, "evasion": 0, "crit": 3},
	"light_cav": {"hp": 95, "attack": 110, "defense": 80, "technique": 100, "spirit": 75, "speed": 140, "move": 6, "hit": 92, "evasion": 8, "crit": 6},
	"flying_cav": {"hp": 100, "attack": 125, "defense": 85, "technique": 110, "spirit": 80, "speed": 155, "move": 6, "hit": 94, "evasion": 10, "crit": 8},
	"cavalry": {"hp": 105, "attack": 120, "defense": 95, "technique": 95, "spirit": 80, "speed": 125, "move": 5, "hit": 90, "evasion": 5, "crit": 6},
	"elite_cavalry": {"hp": 115, "attack": 130, "defense": 105, "technique": 105, "spirit": 85, "speed": 135, "move": 5, "hit": 92, "evasion": 7, "crit": 8},
	"assault_cavalry": {"hp": 115, "attack": 145, "defense": 95, "technique": 110, "spirit": 80, "speed": 145, "move": 6, "hit": 92, "evasion": 8, "crit": 10},
	"armored_cavalry": {"hp": 130, "attack": 135, "defense": 125, "technique": 95, "spirit": 90, "speed": 115, "move": 5, "hit": 90, "evasion": 4, "crit": 6},
	"archer": {"hp": 85, "attack": 95, "defense": 75, "technique": 125, "spirit": 85, "speed": 100, "move": 4, "hit": 92, "evasion": 3, "crit": 6},
	"strong_archer": {"hp": 90, "attack": 110, "defense": 80, "technique": 135, "spirit": 90, "speed": 105, "move": 4, "hit": 94, "evasion": 4, "crit": 8},
	"marksman": {"hp": 95, "attack": 120, "defense": 80, "technique": 155, "spirit": 95, "speed": 110, "move": 4, "hit": 96, "evasion": 5, "crit": 12},
	"crossbowman": {"hp": 95, "attack": 130, "defense": 90, "technique": 130, "spirit": 90, "speed": 85, "move": 3, "hit": 92, "evasion": 1, "crit": 7},
	"navy": {"hp": 100, "attack": 100, "defense": 95, "technique": 105, "spirit": 90, "speed": 105, "move": 4, "hit": 90, "evasion": 5, "crit": 5},
	"dragon_navy": {"hp": 110, "attack": 120, "defense": 110, "technique": 115, "spirit": 95, "speed": 110, "move": 4, "hit": 92, "evasion": 6, "crit": 7},
	"fleet_soldier": {"hp": 110, "attack": 110, "defense": 105, "technique": 115, "spirit": 95, "speed": 110, "move": 4, "hit": 92, "evasion": 6, "crit": 6},
	"tower_ship": {"hp": 130, "attack": 120, "defense": 135, "technique": 110, "spirit": 100, "speed": 80, "move": 3, "hit": 90, "evasion": 2, "crit": 5},
	"fire_ship": {"hp": 105, "attack": 140, "defense": 85, "technique": 130, "spirit": 90, "speed": 125, "move": 5, "hit": 92, "evasion": 7, "crit": 10},
	"strategist": {"hp": 75, "attack": 40, "defense": 60, "technique": 165, "spirit": 145, "speed": 85, "move": 4, "hit": 95, "evasion": 3, "crit": 4},
	"advisor": {"hp": 80, "attack": 60, "defense": 65, "technique": 130, "spirit": 125, "speed": 90, "move": 4, "hit": 94, "evasion": 4, "crit": 4},
	"logistician": {"hp": 85, "attack": 55, "defense": 75, "technique": 115, "spirit": 135, "speed": 80, "move": 4, "hit": 92, "evasion": 2, "crit": 3},
	"quartermaster": {"hp": 90, "attack": 60, "defense": 85, "technique": 120, "spirit": 140, "speed": 80, "move": 4, "hit": 92, "evasion": 2, "crit": 3},
	"scholar": {"hp": 80, "attack": 50, "defense": 65, "technique": 120, "spirit": 145, "speed": 80, "move": 4, "hit": 92, "evasion": 2, "crit": 3},
	"envoy": {"hp": 80, "attack": 50, "defense": 65, "technique": 125, "spirit": 130, "speed": 95, "move": 4, "hit": 94, "evasion": 5, "crit": 3},
	"grand_strategist": {"hp": 80, "attack": 60, "defense": 70, "technique": 170, "spirit": 150, "speed": 90, "move": 4, "hit": 96, "evasion": 4, "crit": 5},
	"firearm": {"hp": 90, "attack": 125, "defense": 70, "technique": 140, "spirit": 90, "speed": 85, "move": 3, "hit": 94, "evasion": 2, "crit": 10},
	"shenji": {"hp": 100, "attack": 145, "defense": 80, "technique": 160, "spirit": 100, "speed": 90, "move": 3, "hit": 96, "evasion": 3, "crit": 15},
	"cannon": {"hp": 95, "attack": 160, "defense": 65, "technique": 115, "spirit": 95, "speed": 60, "move": 2, "hit": 80, "evasion": 1, "crit": 8},
	"rocketeer": {"hp": 85, "attack": 120, "defense": 65, "technique": 135, "spirit": 85, "speed": 100, "move": 4, "hit": 92, "evasion": 3, "crit": 8},
	"wagon": {"hp": 110, "attack": 100, "defense": 130, "technique": 100, "spirit": 85, "speed": 70, "move": 3, "hit": 90, "evasion": 0, "crit": 3},
	"fire_wagon": {"hp": 115, "attack": 130, "defense": 140, "technique": 110, "spirit": 90, "speed": 70, "move": 3, "hit": 92, "evasion": 0, "crit": 5},
}

const PERSON_GROWTH_PROFILES := {
	"朱元璋": {"hp": 110, "attack": 95, "defense": 105, "technique": 115, "spirit": 140, "speed": 95},
	"徐达": {"hp": 115, "attack": 135, "defense": 110, "technique": 115, "spirit": 100, "speed": 115},
	"常遇春": {"hp": 105, "attack": 155, "defense": 90, "technique": 125, "spirit": 95, "speed": 120},
	"汤和": {"hp": 120, "attack": 105, "defense": 140, "technique": 90, "spirit": 110, "speed": 85},
	"邓愈": {"hp": 120, "attack": 120, "defense": 125, "technique": 100, "spirit": 110, "speed": 95},
	"刘基": {"hp": 70, "attack": 40, "defense": 60, "technique": 165, "spirit": 150, "speed": 90},
	"李善长": {"hp": 80, "attack": 45, "defense": 70, "technique": 125, "spirit": 145, "speed": 80},
	"宋濂": {"hp": 75, "attack": 40, "defense": 60, "technique": 125, "spirit": 155, "speed": 75},
	"李文忠": {"hp": 110, "attack": 125, "defense": 105, "technique": 110, "spirit": 100, "speed": 130},
	"傅友德": {"hp": 115, "attack": 140, "defense": 105, "technique": 100, "spirit": 85, "speed": 110},
	"沐英": {"hp": 110, "attack": 120, "defense": 110, "technique": 120, "spirit": 100, "speed": 115},
	"朱文正": {"hp": 105, "attack": 100, "defense": 115, "technique": 110, "spirit": 105, "speed": 90},
	"蓝玉": {"hp": 110, "attack": 145, "defense": 95, "technique": 125, "spirit": 85, "speed": 135},
	"胡大海": {"hp": 125, "attack": 130, "defense": 110, "technique": 90, "spirit": 95, "speed": 95},
}

const RANK_THRESHOLDS := {
	"S": 135,
	"A": 115,
	"B": 100,
	"C": 85,
	"D": 0,
}

func class_profile(class_id: String) -> Dictionary:
	return (CLASS_STAT_PROFILES.get(class_id, CLASS_STAT_PROFILES.get("infantry")) as Dictionary).duplicate(true)

func person_growth(name: String) -> Dictionary:
	return (PERSON_GROWTH_PROFILES.get(name, {}) as Dictionary).duplicate(true)

func growth_rank(value: int) -> String:
	for rank in ["S", "A", "B", "C", "D"]:
		if value >= int(RANK_THRESHOLDS[rank]):
			return rank
	return "D"

func recommended_stats(name: String, class_id: String, level: int) -> Dictionary:
	var class_data := class_profile(class_id)
	var personal := person_growth(name)
	var safe_level: int = maxi(1, level)
	var stats := {}
	for key in ["hp", "attack", "defense", "technique", "spirit", "speed"]:
		var base_value := int(BASE_STATS[key])
		var class_growth := int(class_data.get(key, 100))
		var personal_growth := int(personal.get(key, 100))
		var growth := int(round(float(class_growth + personal_growth) / 2.0))
		stats[key] = base_value + int(round(float((safe_level - 1) * growth) / float(GROWTH_SCALE)))
	stats["move"] = int(class_data.get("move", BASE_STATS["move"]))
	stats["hit"] = int(class_data.get("hit", BASE_STATS["hit"]))
	stats["evasion"] = int(class_data.get("evasion", BASE_STATS["evasion"]))
	stats["crit"] = int(class_data.get("crit", BASE_STATS["crit"]))
	return stats

func apply_recommended_stats(unit: Dictionary) -> Dictionary:
	var updated := unit.duplicate(true)
	var stats := recommended_stats(str(updated.get("name", "")), str(updated.get("class_id", "infantry")), int(updated.get("level", 1)))
	for key in stats.keys():
		updated[key] = stats[key]
	updated["max_hp"] = int(stats["hp"])
	updated["hp"] = mini(int(unit.get("hp", stats["hp"])), int(stats["hp"]))
	return updated

func stat_summary(name: String, class_id: String) -> String:
	var class_data := class_profile(class_id)
	var personal := person_growth(name)
	var parts: Array[String] = []
	for key in ["hp", "attack", "defense", "technique", "spirit", "speed"]:
		var growth := int(round(float(int(class_data.get(key, 100)) + int(personal.get(key, 100))) / 2.0))
		parts.append(key + growth_rank(growth))
	return " ".join(parts)
