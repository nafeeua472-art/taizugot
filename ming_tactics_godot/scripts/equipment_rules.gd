extends RefCounted

const EQUIPMENT_DATA := {
	"plain_blade": {
		"label": "朴刀",
		"attack": 2,
		"defense": 0,
	},
	"cloth_armor": {
		"label": "布甲",
		"attack": 0,
		"defense": 1,
	},
	"militia_spear": {
		"label": "竹枪",
		"attack": 1,
		"defense": 0,
	},
	"hunting_bow": {
		"label": "猎弓",
		"attack": 1,
		"defense": 0,
	},
	"hand_cannon": {
		"label": "火龙枪",
		"attack": 4,
		"defense": 0,
	},
	"shenji_cannon": {
		"label": "神机铳",
		"attack": 6,
		"defense": 0,
	},
	"bowl_cannon": {
		"label": "碗口铳",
		"attack": 7,
		"defense": 0,
	},
	"general_cannon": {
		"label": "将军炮",
		"attack": 10,
		"defense": 0,
	},
	"fire_arrow": {
		"label": "火药箭",
		"attack": 3,
		"defense": 0,
	},
	"thorn_bomb": {
		"label": "蒺藜炮",
		"attack": 6,
		"defense": 0,
	},
}

func effective_unit(unit: Dictionary) -> Dictionary:
	var updated := unit.duplicate(true)
	var bonus := equipment_bonus(unit)
	updated["attack"] = int(updated.get("attack", 0)) + int(bonus["attack"])
	updated["defense"] = int(updated.get("defense", 0)) + int(bonus["defense"])
	return updated

func equipment_bonus(unit: Dictionary) -> Dictionary:
	var equipment := unit.get("equipment", {}) as Dictionary
	var attack_bonus := 0
	var defense_bonus := 0
	for slot in ["weapon", "armor"]:
		var item_id := str(equipment.get(slot, ""))
		if not EQUIPMENT_DATA.has(item_id):
			continue
		var data := EQUIPMENT_DATA[item_id] as Dictionary
		attack_bonus += int(data.get("attack", 0))
		defense_bonus += int(data.get("defense", 0))
	return {
		"attack": attack_bonus,
		"defense": defense_bonus,
	}

func equipment_summary(unit: Dictionary) -> String:
	var equipment := unit.get("equipment", {}) as Dictionary
	var labels: Array[String] = []
	for slot in ["weapon", "armor"]:
		var item_id := str(equipment.get(slot, ""))
		if EQUIPMENT_DATA.has(item_id):
			labels.append(str((EQUIPMENT_DATA[item_id] as Dictionary)["label"]))
	if labels.is_empty():
		return "无装备"
	return "/".join(labels)
