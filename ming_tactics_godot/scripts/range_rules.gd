extends RefCounted

const WeatherRules = preload("res://scripts/weather_rules.gd")

const RANGED_WEAPONS := {
	"hunting_bow": 2,
	"hand_cannon": 3,
	"shenji_cannon": 3,
	"bowl_cannon": 2,
	"general_cannon": 3,
	"fire_arrow": 4,
	"thorn_bomb": 2,
}

func attack_range(unit: Dictionary, weather_id := WeatherRules.CLEAR) -> int:
	var base_range := _base_attack_range(unit)
	if base_range <= 1:
		return base_range
	return maxi(1, base_range + WeatherRules.range_mod(weather_id))

func _base_attack_range(unit: Dictionary) -> int:
	var equipment := unit.get("equipment", {}) as Dictionary
	var weapon_id := str(equipment.get("weapon", ""))
	if RANGED_WEAPONS.has(weapon_id):
		return int(RANGED_WEAPONS[weapon_id])
	var class_id := str(unit.get("class_id", ""))
	if class_id == "archer":
		return 2
	if ["strategist", "advisor", "logistician", "scholar", "envoy"].has(class_id):
		return 2
	# 火器类 & 车载火器：根据武器决定，class fallback
	if ["firearm", "shenji", "fire_wagon"].has(class_id):
		return 3
	if ["cannon", "wagon"].has(class_id):
		return 2
	if ["rocketeer"].has(class_id):
		return 4
	# 其他兵种默认可反击范围
	return 1

func can_attack_cell(unit: Dictionary, origin: Vector2i, target: Vector2i, weather_id := WeatherRules.CLEAR) -> bool:
	var distance := manhattan_distance(origin, target)
	return distance >= 1 and distance <= attack_range(unit, weather_id)

func enemy_cells_in_range(units: Array[Dictionary], origin: Vector2i, faction: String, range_cells: int) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for unit in units:
		if str(unit.get("faction", "")) != faction:
			continue
		if not bool(unit.get("alive", true)) or bool(unit.get("evacuated", false)):
			continue
		var cell := unit.get("pos", origin) as Vector2i
		var distance := manhattan_distance(origin, cell)
		if distance >= 1 and distance <= range_cells:
			cells.append(cell)
	return cells

func target_index_in_range(units: Array[Dictionary], origin: Vector2i, faction: String, range_cells: int) -> int:
	var best_index := -1
	var best_distance := 999
	for i in range(units.size()):
		var unit := units[i]
		if str(unit.get("faction", "")) != faction:
			continue
		if not bool(unit.get("alive", true)) or bool(unit.get("evacuated", false)):
			continue
		var cell := unit.get("pos", origin) as Vector2i
		var distance := manhattan_distance(origin, cell)
		if distance < 1 or distance > range_cells:
			continue
		if distance < best_distance:
			best_distance = distance
			best_index = i
	return best_index

func manhattan_distance(a: Vector2i, b: Vector2i) -> int:
	return abs(a.x - b.x) + abs(a.y - b.y)
