extends RefCounted

const ATTACK_EXP := 18
const DEFEAT_EXP := 42
const LEVEL_EXP := 100

const CLASS_LABELS := {
	"zhu_commander": "指挥步兵",
	"zhu_monk": "行僧",
	"zhu_rebel_leader": "义军首领",
	"zhu_wu_king": "吴王",
	"zhu_emperor": "太祖皇帝",
	"chang_archer": "义军弓将",
	"chang_vanguard": "先锋猛将",
	"chang_kaiping": "开平王",
	"chang_survival": "常胜将军",
	"liu_hermit": "隐士",
	"liu_mastermind": "谋主",
	"liu_boyi": "诚意伯",
	"infantry": "步兵",
	"elite_infantry": "精锐步兵",
	"heavy_infantry": "重甲步兵",
	"cavalry": "骑兵",
	"elite_cavalry": "精骑",
	"assault_cavalry": "突骑",
	"armored_cavalry": "铁骑",
	"militia": "义军",
	"spearman": "枪兵",
	"pike": "长枪兵",
	"assault_spear": "陷阵枪",
	"shield_spear": "盾枪卫",
	"archer": "弓兵",
	"strong_archer": "强弓手",
	"marksman": "神射手",
	"crossbowman": "弩手",
	"navy": "水军",
	"sailor": "水卒",
	"fleet_soldier": "舟师",
	"tower_ship": "楼船军",
	"fire_ship": "火船队",
	"guard": "亲卫",
	"strategist": "军师",
	"chief_strategist": "谋主",
	"astronomer_strategist": "天文军师",
	"tactician_master": "兵法宗师",
	"advisor": "谋士",
	"council_advisor": "军议谋士",
	"trick_advisor": "奇谋士",
	"staff_officer": "参军",
	"logistician": "后勤官",
	"grain_officer": "运粮官",
	"transport_commissioner": "都转运",
	"chancellor": "相国",
	"scholar": "儒臣",
	"confucian": "儒士",
	"academy_officer": "学官",
	"ritual_official": "礼臣",
	"hanlin": "翰林",
	"envoy": "使者",
	"persuader": "说客",
	"diplomat": "纵横使",
	"pacification_envoy": "招抚使",
	"bandit": "流寇",
	"commander": "指挥",
	"firearm": "火铳手",
	"shenji": "神机营",
	"cannon": "炮手",
	"rocketeer": "火箭兵",
	"wagon": "战车兵",
	"fire_wagon": "火器战车",
	"light_cav": "骡骑兵",
	"flying_cav": "骠骑",
	"blade_shield": "刀盾手",
	"tiger_guard": "虎贲军",
	"vanguard": "陷阵锐士",
	"dragon_navy": "龙江水师",
	"quartermaster": "军需官",
	"grand_strategist": "国师",
}

const PROMOTION_LINES := {
	"朱元璋": [
		{"class_id": "zhu_monk", "label": "行僧", "requirements": "开局身份"},
		{"class_id": "zhu_rebel_leader", "label": "义军首领", "min_level": 2, "required_mission": 2, "requirements": "等级 2，完成投身濠州"},
		{"class_id": "zhu_wu_king", "label": "吴王", "min_level": 8, "required_mission": 8, "requirements": "等级 8，取得并治理应天"},
		{"class_id": "zhu_emperor", "label": "太祖皇帝", "min_level": 20, "required_mission": 20, "requirements": "等级 20，完成建国终章"},
	],
	"常遇春": [
		{"class_id": "chang_archer", "label": "义军弓将", "requirements": "归附后初始身份"},
		{"class_id": "chang_vanguard", "label": "先锋猛将", "min_level": 6, "merit_key": "defeats", "min_merit": 8, "requirements": "等级 6，累计击破 8 人"},
		{"class_id": "chang_kaiping", "label": "开平王", "min_level": 12, "required_mission": 12, "merit_key": "defeats", "min_merit": 20, "requirements": "等级 12，鄱阳湖后累计击破 20 人"},
		{"class_id": "chang_survival", "label": "常胜将军", "min_level": 14, "route_flag": "chang_survives", "requirements": "完成常遇春改命支线"},
	],
	"刘基": [
		{"class_id": "liu_hermit", "label": "隐士", "requirements": "招募前身份"},
		{"class_id": "strategist", "label": "军师", "min_level": 1, "route_flag": "liu_joins", "requirements": "刘基加入"},
		{"class_id": "liu_mastermind", "label": "谋主", "min_level": 8, "merit_key": "scheme_success", "min_merit": 6, "requirements": "等级 8，计策成功 6 次"},
		{"class_id": "liu_boyi", "label": "诚意伯", "min_level": 12, "required_mission": 12, "requirements": "等级 12，完成鄱阳湖后战略节点"},
	],
}

const PROMOTION_CLASS_ALIASES := {
	"朱元璋": {"zhu_commander": "zhu_rebel_leader"},
	"常遇春": {"archer": "chang_archer"},
	"刘基": {"advisor": "strategist"},
}

const GENERIC_PROMOTION_LINES := {
	"militia": [
		{"class_id": "militia", "label": "义军", "requirements": "初始兵种"},
		{"class_id": "elite_infantry", "label": "精锐步兵", "min_level": 5, "requirements": "等级 5"},
		{"class_id": "heavy_infantry", "label": "重甲步兵", "min_level": 10, "merit_key": "guard_success", "min_merit": 3, "requirements": "等级 10，守旗/护卫成功 3 次"},
	],
	"infantry": [
		{"class_id": "infantry", "label": "步兵", "requirements": "初始兵种"},
		{"class_id": "elite_infantry", "label": "精锐步兵", "min_level": 5, "requirements": "等级 5"},
		{"class_id": "guard", "label": "亲卫", "min_level": 10, "merit_key": "guard_success", "min_merit": 3, "requirements": "等级 10，护主/守旗成功 3 次"},
	],
	"spearman": [
		{"class_id": "spearman", "label": "枪兵", "requirements": "初始兵种"},
		{"class_id": "pike", "label": "长枪兵", "min_level": 5, "requirements": "等级 5"},
		{"class_id": "shield_spear", "label": "盾枪卫", "min_level": 10, "merit_key": "guard_success", "min_merit": 3, "requirements": "等级 10，守口成功 3 次"},
	],
	"cavalry": [
		{"class_id": "cavalry", "label": "骑兵", "requirements": "初始兵种"},
		{"class_id": "elite_cavalry", "label": "精骑", "min_level": 5, "requirements": "等级 5"},
		{"class_id": "assault_cavalry", "label": "突骑", "min_level": 10, "merit_key": "defeats", "min_merit": 8, "requirements": "等级 10，累计击破 8 人"},
	],
	"archer": [
		{"class_id": "archer", "label": "弓兵", "requirements": "初始兵种"},
		{"class_id": "strong_archer", "label": "强弓手", "min_level": 5, "requirements": "等级 5"},
		{"class_id": "marksman", "label": "神射手", "min_level": 10, "merit_key": "ranged_attacks", "min_merit": 10, "requirements": "等级 10，远程攻击 10 次"},
	],
	"navy": [
		{"class_id": "navy", "label": "水军", "requirements": "初始兵种"},
		{"class_id": "fleet_soldier", "label": "舟师", "min_level": 5, "requirements": "等级 5"},
		{"class_id": "fire_ship", "label": "火船队", "min_level": 10, "merit_key": "fire_attack_success", "min_merit": 3, "requirements": "等级 10，火攻成功 3 次"},
	],
	"advisor": [
		{"class_id": "advisor", "label": "谋士", "requirements": "初始兵种"},
		{"class_id": "council_advisor", "label": "军议谋士", "min_level": 5, "requirements": "等级 5"},
		{"class_id": "trick_advisor", "label": "奇谋士", "min_level": 10, "merit_key": "scheme_success", "min_merit": 6, "requirements": "等级 10，计策成功 6 次"},
	],
	"logistician": [
		{"class_id": "logistician", "label": "后勤官", "requirements": "初始兵种"},
		{"class_id": "grain_officer", "label": "运粮官", "min_level": 5, "requirements": "等级 5"},
		{"class_id": "transport_commissioner", "label": "都转运", "min_level": 10, "merit_key": "supply_success", "min_merit": 6, "requirements": "等级 10，补给成功 6 次"},
	],
	"scholar": [
		{"class_id": "scholar", "label": "儒臣", "requirements": "初始兵种"},
		{"class_id": "academy_officer", "label": "学官", "min_level": 5, "requirements": "等级 5"},
		{"class_id": "ritual_official", "label": "礼臣", "min_level": 10, "merit_key": "pacify_success", "min_merit": 6, "requirements": "等级 10，安民成功 6 次"},
	],
	"envoy": [
		{"class_id": "envoy", "label": "使者", "requirements": "初始兵种"},
		{"class_id": "persuader", "label": "说客", "min_level": 5, "requirements": "等级 5"},
		{"class_id": "pacification_envoy", "label": "招抚使", "min_level": 10, "merit_key": "recruit_success", "min_merit": 3, "requirements": "等级 10，招降成功 3 次"},
	],
	# ===== 火器系 =====
	"firearm": [
		{"class_id": "firearm", "label": "火铳手", "requirements": "初始兵种"},
		{"class_id": "shenji", "label": "神机营", "min_level": 5, "requirements": "等级 5"},
	],
	"cannon": [
		{"class_id": "cannon", "label": "炮手", "requirements": "初始兵种"},
		{"class_id": "shenji", "label": "神机营", "min_level": 8, "merit_key": "ranged_attacks", "min_merit": 10, "requirements": "等级 8，远程攻击 10 次"},
	],
	"rocketeer": [
		{"class_id": "rocketeer", "label": "火箭兵", "requirements": "初始兵种"},
		{"class_id": "shenji", "label": "神机营", "min_level": 6, "requirements": "等级 6"},
	],
	# ===== 车军系 =====
	"wagon": [
		{"class_id": "wagon", "label": "战车兵", "requirements": "初始兵种"},
		{"class_id": "fire_wagon", "label": "火器战车", "min_level": 5, "requirements": "等级 5"},
		{"class_id": "shenji", "label": "神机营", "min_level": 10, "required_mission": 12, "requirements": "等级 10，神机营建立后划归"},
	],
	# ===== 步军分支系 =====
	"blade_shield": [
		{"class_id": "blade_shield", "label": "刀盾手", "requirements": "初始兵种"},
		{"class_id": "tiger_guard", "label": "虎贲军", "min_level": 10, "merit_key": "guard_success", "min_merit": 5, "requirements": "等级 10，护卫成功 5 次"},
	],
	"assault_spear": [
		{"class_id": "assault_spear", "label": "陷阵枪", "requirements": "初始兵种"},
		{"class_id": "vanguard", "label": "陷阵锐士", "min_level": 10, "merit_key": "defeats", "min_merit": 10, "requirements": "等级 10，击破 10 人"},
	],
	# ===== 骑军分支系 =====
	"light_cav": [
		{"class_id": "light_cav", "label": "骡骑兵", "requirements": "初始兵种"},
		{"class_id": "flying_cav", "label": "骠骑", "min_level": 8, "requirements": "等级 8"},
		{"class_id": "assault_cavalry", "label": "突骑", "min_level": 12, "merit_key": "defeats", "min_merit": 12, "requirements": "等级 12，击破 12 人"},
	],
	# ===== 水军分支系 =====
	"dragon_navy": [
		{"class_id": "dragon_navy", "label": "龙江水师", "requirements": "初始兵种"},
		{"class_id": "tower_ship", "label": "楼船军", "min_level": 8, "requirements": "等级 8"},
	],
	# ===== 辎重分支系 =====
	"quartermaster": [
		{"class_id": "quartermaster", "label": "军需官", "requirements": "初始兵种"},
		{"class_id": "transport_commissioner", "label": "都转运", "min_level": 8, "merit_key": "supply_success", "min_merit": 6, "requirements": "等级 8，补给成功 6 次"},
	],
	# ===== 谋士分支系 =====
	"grand_strategist": [
		{"class_id": "grand_strategist", "label": "国师", "requirements": "初始兵种"},
		{"class_id": "trick_advisor", "label": "奇谋士", "min_level": 8, "merit_key": "scheme_success", "min_merit": 6, "requirements": "等级 8，计策成功 6 次"},
	],
}

func class_label(class_id: String) -> String:
	return str(CLASS_LABELS.get(class_id, "未知职业"))

func promotion_line(unit: Dictionary) -> Array:
	var unique_line := PROMOTION_LINES.get(str(unit.get("name", "")), []) as Array
	if not unique_line.is_empty():
		return unique_line.duplicate(true)
	var generic_line := GENERIC_PROMOTION_LINES.get(_generic_promotion_key(str(unit.get("class_id", ""))), []) as Array
	return generic_line.duplicate(true)

func current_promotion_label(unit: Dictionary) -> String:
	var line := promotion_line(unit)
	if line.is_empty():
		return class_label(str(unit.get("class_id", "")))
	var stage_index := _promotion_stage_index(unit, line)
	return str((line[stage_index] as Dictionary).get("label", class_label(str(unit.get("class_id", "")))))

func next_promotion(unit: Dictionary) -> Dictionary:
	var line := promotion_line(unit)
	if line.is_empty():
		return {}
	var next_index := _promotion_stage_index(unit, line) + 1
	if next_index >= line.size():
		return {}
	return (line[next_index] as Dictionary).duplicate(true)

func can_promote(unit: Dictionary, context: Dictionary) -> bool:
	var next := next_promotion(unit)
	if next.is_empty():
		return false
	if int(unit.get("level", 1)) < int(next.get("min_level", 1)):
		return false
	if _max_cleared_mission(context) < int(next.get("required_mission", 0)):
		return false
	var route_flag := str(next.get("route_flag", ""))
	if route_flag != "" and not _has_route_flag(context, route_flag):
		return false
	var merit_key := str(next.get("merit_key", ""))
	if merit_key != "" and int((context.get("merits", {}) as Dictionary).get(merit_key, 0)) < int(next.get("min_merit", 0)):
		return false
	return true

func promotion_status_text(unit: Dictionary, context: Dictionary) -> String:
	var current := current_promotion_label(unit)
	var next := next_promotion(unit)
	if next.is_empty():
		return current + " 已达当前最高阶"
	var ready := "可转职" if can_promote(unit, context) else "未满足"
	return current + " -> " + str(next.get("label", "")) + "：" + ready + "；需求：" + str(next.get("requirements", "无"))

func promote_unit(unit: Dictionary, context: Dictionary) -> Dictionary:
	var updated := unit.duplicate(true)
	if not can_promote(updated, context):
		return updated
	var next := next_promotion(updated)
	updated["class_id"] = str(next.get("class_id", updated.get("class_id", "")))
	updated["max_hp"] = int(updated.get("max_hp", 1)) + 2
	updated["hp"] = mini(int(updated.get("hp", updated["max_hp"])) + 2, int(updated["max_hp"]))
	updated["attack"] = int(updated.get("attack", 0)) + 1
	updated["defense"] = int(updated.get("defense", 0)) + 1
	return updated

func grant_combat_exp(unit: Dictionary, defeated_enemy: bool) -> Dictionary:
	var updated := unit.duplicate()
	var exp_gained := DEFEAT_EXP if defeated_enemy else ATTACK_EXP
	return _grant_exp(updated, exp_gained)

func grant_flat_exp(unit: Dictionary, exp_gained: int) -> Dictionary:
	var updated := unit.duplicate()
	return _grant_exp(updated, exp_gained)

func _grant_exp(unit: Dictionary, exp_gained: int) -> Dictionary:
	var current_exp := int(unit.get("exp", 0)) + exp_gained
	var leveled_up := false

	while current_exp >= LEVEL_EXP:
		current_exp -= LEVEL_EXP
		leveled_up = true
		_apply_level_up(unit)

	unit["exp"] = current_exp
	return {
		"unit": unit,
		"exp_gained": exp_gained,
		"leveled_up": leveled_up,
	}

func _apply_level_up(unit: Dictionary) -> void:
	unit["level"] = int(unit.get("level", 1)) + 1
	unit["max_hp"] = int(unit.get("max_hp", 1)) + 2
	unit["hp"] = mini(int(unit.get("hp", 1)) + 2, int(unit["max_hp"]))
	unit["attack"] = int(unit.get("attack", 0)) + 1
	unit["defense"] = int(unit.get("defense", 0)) + 1

func _promotion_stage_index(unit: Dictionary, line: Array) -> int:
	var name := str(unit.get("name", ""))
	var class_id := str(unit.get("class_id", ""))
	var aliases := PROMOTION_CLASS_ALIASES.get(name, {}) as Dictionary
	class_id = str(aliases.get(class_id, class_id))
	for i in range(line.size()):
		if str((line[i] as Dictionary).get("class_id", "")) == class_id:
			return i
	return 0

func _generic_promotion_key(class_id: String) -> String:
	for base_class in GENERIC_PROMOTION_LINES.keys():
		for stage in GENERIC_PROMOTION_LINES[base_class] as Array:
			if str((stage as Dictionary).get("class_id", "")) == class_id:
				return str(base_class)
	return class_id

func _max_cleared_mission(context: Dictionary) -> int:
	var cleared := context.get("cleared_missions", []) as Array
	var max_mission := int(context.get("mission", 0))
	for mission_id in cleared:
		max_mission = maxi(max_mission, int(mission_id))
	return max_mission

func _has_route_flag(context: Dictionary, route_flag: String) -> bool:
	var flags := context.get("route_flags", []) as Array
	return flags.has(route_flag)
