extends RefCounted

func clamp_menu_position(anchor_position: Vector2, menu_size: Vector2, viewport_size: Vector2, padding: int) -> Vector2:
	var min_pos := Vector2(float(padding), float(padding))
	var max_pos := viewport_size - menu_size - min_pos
	max_pos.x = maxf(min_pos.x, max_pos.x)
	max_pos.y = maxf(min_pos.y, max_pos.y)

	return Vector2(
		clampf(anchor_position.x, min_pos.x, max_pos.x),
		clampf(anchor_position.y, min_pos.y, max_pos.y)
	)

func unit_action_labels(has_adjacent_enemy: bool, command_available: bool, item_available := false, skill_available := false) -> Array[String]:
	var labels: Array[String] = []
	labels.append("移动")
	if has_adjacent_enemy:
		labels.append("攻击")
	if skill_available:
		labels.append("技能")
	if item_available:
		labels.append("道具：干粮")
	if command_available:
		labels.append("军令：稳住阵脚")
	labels.append("待机")
	return labels

func action_help_text(label: String, after_move := false) -> String:
	match label:
		"移动":
			return "选择蓝色格移动。"
		"攻击":
			return "选择红色目标攻击，攻击后结束行动。"
		"技能":
			return "展开当前武将可用技能。"
		"技能：安众号令":
			return "治疗附近友军，消耗军心。"
		"技能：破阵摧坚":
			return "蓄势，下一次攻击伤害翻倍。"
		"道具：干粮":
			return "回复自身 HP，使用后结束行动。"
		"军令：稳住阵脚":
			return "朱元璋军令，治疗绿色范围内友军。"
		"待机":
			return "结束该单位行动。" if after_move else "不移动，直接结束行动。"
	return ""

func global_action_labels() -> Array[String]:
	return ["结束回合", "部队", "目标", "道具", "保存", "读取", "重开"]

func global_action_help_text(label: String) -> String:
	match label:
		"结束回合":
			return "让所有未行动武将待机，进入 NPC 和敌军回合。"
		"部队":
			return "查看部队、营帐、出战与战役名册。"
		"目标":
			return "查看当前胜败条件和可选目标进度。"
		"道具":
			return "查看当前战役库存。"
		"保存":
			return "保存当前战役进度。"
		"读取":
			return "读取战役进度。"
		"重开":
			return "重新开始当前关卡。"
	return ""
