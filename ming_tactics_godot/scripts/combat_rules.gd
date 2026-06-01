extends RefCounted

const DEFAULT_HIT_RATE := 90
const MIN_HIT_RATE := 30
const MAX_HIT_RATE := 100
const DEFAULT_CRIT_RATE := 8
const MIN_CRIT_RATE := 0
const MAX_CRIT_RATE := 100
const WeatherRules = preload("res://scripts/weather_rules.gd")

func _has_weapon(unit: Dictionary, weapon_ids: Array[String]) -> bool:
	var equipment := unit.get("equipment", {}) as Dictionary
	var weapon_id := str(equipment.get("weapon", ""))
	for wid in weapon_ids:
		if weapon_id == wid:
			return true
	return false

func _is_firearm(unit: Dictionary) -> bool:
	var class_id := str(unit.get("class_id", ""))
	if ["firearm", "shenji", "cannon", "rocketeer", "wagon", "fire_wagon"].has(class_id):
		return true
	# 装备火器武器的也算
	if _has_weapon(unit, ["hand_cannon", "shenji_cannon", "bowl_cannon", "general_cannon", "fire_arrow", "thorn_bomb"]):
		return true
	return false

func _is_cannon_type(unit: Dictionary) -> bool:
	var class_id := str(unit.get("class_id", ""))
	if class_id == "cannon":
		return true
	if _has_weapon(unit, ["bowl_cannon", "general_cannon"]):
		return true
	return false

func _is_thorn_bomb(unit: Dictionary) -> bool:
	return _has_weapon(unit, ["thorn_bomb"])

func resolve_attack(
	attacker: Dictionary,
	defender: Dictionary,
	defender_terrain: Dictionary,
	hit_roll := 1,
	weather_id := 0,
	crit_roll := 101
) -> Dictionary:
	var attack := int(attacker.get("attack", 0))
	var defense := int(defender.get("defense", 0))
	# 火器破甲：无视地形防御加成
	var terrain_defense := 0 if _is_firearm(attacker) else int(defender_terrain.get("defense_bonus", 0))
	var defender_hp := int(defender.get("hp", 0))
	var rate := hit_rate(attacker, defender, defender_terrain, weather_id)
	var rate_crit := crit_rate(attacker)
	var hit := int(hit_roll) <= rate
	var raw_damage: int = maxi(1, attack - defense - terrain_defense) if hit else 0
	var damage_percent := int(attacker.get("next_attack_damage_percent", 100))
	# 天气对火器伤害修正
	if hit and _is_firearm(attacker):
		var fire_mod := WeatherRules.fire_damage_mod(weather_id)
		damage_percent = clampi(damage_percent + fire_mod, 10, 200)
	raw_damage = ceili(float(raw_damage * damage_percent) / 100.0) if hit else 0
	var damage_taken_percent := int(defender.get("damage_taken_percent", 100))
	var damage: int = maxi(1, ceili(float(raw_damage * damage_taken_percent) / 100.0)) if hit else 0
	var critical := hit and int(crit_roll) <= rate_crit
	if critical:
		damage = ceili(float(damage) * 1.5)
	# 蒺藜炮暴击加成
	if hit and _is_thorn_bomb(attacker):
		damage = ceili(float(damage * 1.5))
	var remaining_hp: int = maxi(0, defender_hp - damage)

	return {
		"hit": hit,
		"hit_rate": rate,
		"critical": critical,
		"crit_rate": rate_crit,
		"damage": damage,
		"defender_hp": remaining_hp,
		"defender_defeated": remaining_hp <= 0,
	}

func hit_rate(attacker: Dictionary, defender: Dictionary, defender_terrain: Dictionary, weather_id := 0) -> int:
	var base_hit := int(attacker.get("hit", DEFAULT_HIT_RATE))
	var evasion := int(defender.get("evasion", 0))
	var terrain_evasion := int(defender_terrain.get("evade_bonus", 0))
	var weather_hit := WeatherRules.hit_mod(weather_id)
	var weather_evasion := WeatherRules.evasion_mod(weather_id)
	return clampi(base_hit + weather_hit - evasion - terrain_evasion - weather_evasion, MIN_HIT_RATE, MAX_HIT_RATE)

func crit_rate(attacker: Dictionary) -> int:
	if attacker.has("crit"):
		return clampi(int(attacker.get("crit", DEFAULT_CRIT_RATE)), MIN_CRIT_RATE, MAX_CRIT_RATE)

	var rate := DEFAULT_CRIT_RATE
	var name := str(attacker.get("name", ""))
	var faction := str(attacker.get("faction", ""))
	if ["朱元璋", "汤和", "徐达", "常遇春"].has(name):
		rate += 4
	if faction == "player":
		rate += 2
	if bool(attacker.get("boss", false)):
		rate += 2
	if str(attacker.get("innate_skill", "")) == "wanren_enemy":
		rate += 4
	return clampi(rate, MIN_CRIT_RATE, MAX_CRIT_RATE)

func preview_attack(attacker: Dictionary, defender: Dictionary, defender_terrain: Dictionary) -> Dictionary:
	var result := resolve_attack(attacker, defender, defender_terrain, 1, 0, 101)

	return {
		"attacker_name": str(attacker.get("name", "")),
		"defender_name": str(defender.get("name", "")),
		"hit": bool(result["hit"]),
		"hit_rate": int(result["hit_rate"]),
		"critical": bool(result["critical"]),
		"crit_rate": int(result["crit_rate"]),
		"damage": int(result["damage"]),
		"defender_hp": int(result["defender_hp"]),
		"defender_max_hp": int(defender.get("max_hp", defender.get("hp", 0))),
		"defender_defeated": bool(result["defender_defeated"]),
	}

func resolve_exchange(
	attacker: Dictionary,
	defender: Dictionary,
	defender_terrain: Dictionary,
	attacker_terrain: Dictionary,
	can_counter: bool,
	attack_hit_roll := 1,
	counter_hit_roll := 1,
	weather_id := 0,
	attack_crit_roll := 101,
	counter_crit_roll := 101
) -> Dictionary:
	var attack_result := resolve_attack(attacker, defender, defender_terrain, attack_hit_roll, weather_id, attack_crit_roll)
	var attacker_hp := int(attacker.get("hp", 0))
	var counter_damage := 0
	var countered := false
	var counter_defeated := false
	var counter_hit := false
	var counter_hit_rate := 0
	var counter_critical := false
	var counter_crit_rate := 0

	if can_counter and not bool(attack_result["defender_defeated"]):
		var counter_attacker := defender.duplicate()
		counter_attacker["hp"] = int(attack_result["defender_hp"])
		var counter_result := resolve_attack(counter_attacker, attacker, attacker_terrain, counter_hit_roll, weather_id, counter_crit_roll)
		countered = true
		counter_hit = bool(counter_result["hit"])
		counter_hit_rate = int(counter_result["hit_rate"])
		counter_critical = bool(counter_result["critical"])
		counter_crit_rate = int(counter_result["crit_rate"])
		counter_damage = int(counter_result["damage"])
		attacker_hp = int(counter_result["defender_hp"])
		counter_defeated = bool(counter_result["defender_defeated"])

	return {
		"hit": bool(attack_result["hit"]),
		"hit_rate": int(attack_result["hit_rate"]),
		"critical": bool(attack_result["critical"]),
		"crit_rate": int(attack_result["crit_rate"]),
		"damage": int(attack_result["damage"]),
		"defender_hp": int(attack_result["defender_hp"]),
		"defender_defeated": bool(attack_result["defender_defeated"]),
		"countered": countered,
		"counter_hit": counter_hit,
		"counter_hit_rate": counter_hit_rate,
		"counter_critical": counter_critical,
		"counter_crit_rate": counter_crit_rate,
		"counter_damage": counter_damage,
		"attacker_hp": attacker_hp,
		"attacker_defeated": counter_defeated,
	}
