extends RefCounted

const ITEM_DATA := {
	"dry_ration": {
		"label": "干粮",
		"heal": 8,
	},
}

func can_use_item(unit: Dictionary, item_id: String) -> bool:
	if not ITEM_DATA.has(item_id):
		return false

	var items := unit.get("items", {}) as Dictionary
	if int(items.get(item_id, 0)) <= 0:
		return false

	return int(unit.get("hp", 0)) < int(unit.get("max_hp", 0))

func apply_item(unit: Dictionary, item_id: String) -> Dictionary:
	var updated := unit.duplicate(true)
	if not can_use_item(updated, item_id):
		return {
			"success": false,
			"unit": updated,
			"label": item_label(item_id),
			"heal_amount": 0,
			"healed": 0,
		}

	var data := ITEM_DATA[item_id] as Dictionary
	var heal_amount := int(data["heal"])
	var current_hp := int(updated.get("hp", 0))
	var max_hp := int(updated.get("max_hp", current_hp))
	var healed_hp: int = mini(max_hp, current_hp + heal_amount)
	var items := updated.get("items", {}) as Dictionary
	items[item_id] = int(items.get(item_id, 0)) - 1
	updated["items"] = items
	updated["hp"] = healed_hp

	return {
		"success": true,
		"unit": updated,
		"label": str(data["label"]),
		"heal_amount": heal_amount,
		"healed": healed_hp - current_hp,
	}

func item_label(item_id: String) -> String:
	if not ITEM_DATA.has(item_id):
		return "未知道具"
	return str((ITEM_DATA[item_id] as Dictionary)["label"])
