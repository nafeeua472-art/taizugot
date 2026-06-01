extends RefCounted

const EQUIPMENT_LABELS := {
	"plain_blade": "朴刀",
	"cloth_armor": "布甲",
	"militia_spear": "竹枪",
	"hunting_bow": "猎弓",
	"hand_cannon": "火龙枪",
	"shenji_cannon": "神机铳",
	"bowl_cannon": "碗口铳",
	"general_cannon": "将军炮",
	"fire_arrow": "火药箭",
	"thorn_bomb": "蒺藜炮",
}

const SKILL_LABELS := {
	"hongwu_rule": "洪武之治",
	"iron_wall": "铁壁",
	"wanren_enemy": "万人敌",
	"break_array": "破阵摧坚",
}

func build_camp_text(
	mission_brief: Dictionary,
	units: Array[Dictionary],
	class_labels: Dictionary,
	command_points: int,
	max_command_points: int,
	campaign_inventory_text := "",
	campaign_roster_text := "",
	reserve_units: Array[Dictionary] = [],
	deployment_limit := 0,
	reward_preview_text := ""
) -> String:
	var active_players := _player_units(units)
	var npc_players := _npc_units(units)
	var lines: Array[String] = [
		"营帐：" + str(mission_brief.get("title", "未知关卡")),
		"",
		"战役进程",
		str(mission_brief.get("campaign", "无")),
		"",
		"任务目标",
		"胜利：" + str(mission_brief.get("victory", "")),
		"失败：" + str(mission_brief.get("defeat", "")),
		"可选：" + str(mission_brief.get("optional", "")),
		"教学：" + str(mission_brief.get("teaching", "")),
		"军心：" + str(command_points) + "/" + str(max_command_points),
		"提示：" + _mission_advice(mission_brief),
		"",
	]
	if campaign_inventory_text != "":
		lines.append(campaign_inventory_text)
		lines.append("")

	if reward_preview_text != "":
		lines.append("胜利奖励预览")
		lines.append(reward_preview_text)
		lines.append("")

	lines.append("存档")
	lines.append("S：保存战役进度    L：读取战役进度")
	lines.append("")

	lines.append("出战计划")
	var limit_text := "无上限" if deployment_limit <= 0 else str(deployment_limit) + " 人"
	lines.append("当前出战：" + str(active_players.size()) + " 人；上限：" + limit_text + "；候补：" + str(reserve_units.size()) + " 人")
	lines.append("队形建议：" + _deployment_advice(mission_brief))
	lines.append("编成操作：第 1 回合未行动时，按数字键切换非主将出战/候补。")
	lines.append("")

	lines.append("我方编成")

	var slot := 1
	for unit in active_players:
		lines.append(str(slot) + ". 出战 " + _unit_roster_line(unit, class_labels))
		slot += 1
	for unit in reserve_units:
		lines.append(str(slot) + ". 候补 " + _unit_roster_line(unit, class_labels))
		slot += 1

	if not npc_players.is_empty():
		lines.append("")
		lines.append("友军 NPC")
		for unit in npc_players:
			lines.append("- " + _unit_roster_line(unit, class_labels))

	if campaign_roster_text != "":
		lines.append("")
		lines.append(campaign_roster_text)

	lines.append("")
	lines.append("C/Esc/右键：关闭营帐")
	return "\n".join(lines)

func mission_advice_text(mission_brief: Dictionary) -> String:
	return _mission_advice(mission_brief)

func deployment_advice_text(mission_brief: Dictionary) -> String:
	return _deployment_advice(mission_brief)

func _mission_advice(mission_brief: Dictionary) -> String:
	var title := str(mission_brief.get("title", ""))
	if title.contains("乱世求生"):
		return "让汤和卡住村口和田埂，朱元璋护乡民往溪桥走，军心别提前乱交。"
	if title.contains("投身濠州"):
		return "先把蓝旗营心稳住，再沿营门去路和林侧压红旗；别让弓手一个人掉出去，后面还得把营门这口气彻底推开。"
	if title.contains("濠州整军"):
		return "徐达先开中线，义军弓手压两翼，汤和把号令和阵脚一并接住；开阵后最怕又打回各顾各。"
	if title.contains("滁州保卫战"):
		return "汤和和义军先续住门楼与河岸那口气，徐达截侧路，别让蓝旗前先断线。"
	if title.contains("和州取粮"):
		return "先借树林贴近晒谷场和仓门，常遇春压弓手，徐达破阵后抢仓门和红旗；别只顾追人，把粮车和仓门一起捏住。"
	if title.contains("采石渡口"):
		return "别在桥头、浅滩、码头挤成一团，汤和顶前线，常遇春先压对岸弓手；真站过去之后，还得顺着码头再踩实半步。"
	if title.contains("集庆城外"):
		return "沿门道和墙下抱成一股，先清墙头火力，再破守将开城；进门后也别散，先把门道后的口子站住。"
	if title.contains("应天安民"):
		return "推进时先镇府衙和主街，街巷里也得守住军纪，再把城里人心稳住；能让人敢重新开门，比多占一条街更值钱。"
	if title.contains("应天整军"):
		return "守住蓝旗和军府中轴，别让残部冲乱校场和营舍，徐达截中轴，常遇春压两翼；规矩一旦立住，就得守到最后。"
	if title.contains("龙湾设伏"):
		return "先别硬拼，把陈军送进水湾口袋，再压水寨弓手收紧红旗退路；湾口一合，就别让他们把退船再翻回来。"
	if title.contains("洪都驰援"):
		return "先把桥口、湖汊、城心这三口气一并稳住，朱文正守旗，邓愈顶前，赵德胜卡桥；撑到后面，守的就是整座城还喘不喘得上气。"
	if title.contains("鄱阳湖决战"):
		return "先让廖永忠压住侧水道，再把焦立的火龙枪和火势一起送到旗舰前，别在外圈船阵里白耗。"
	if title.contains("平江之战"):
		return "先抢十字主街，侧巷别漏人，别一上来只盯着府衙名头硬挤深城。"
	if title.contains("北伐中原"):
		return "先踩稳河线和两翼，别让元军铁骑把平野卷起来，再寻口子过河压中军。"
	if title.contains("大都入城"):
		return "先拆偏门、御道、内墙几层旧势，别把人全挤在正门口被宫城一路耗死。"
	return "先看胜败条件，再决定推进还是防守。"

func _deployment_advice(mission_brief: Dictionary) -> String:
	var title := str(mission_brief.get("title", ""))
	if title.contains("乱世求生"):
		return "汤和顶村口，朱元璋护乡民中线，别让两人同时离开撤离路。"
	if title.contains("投身濠州"):
		return "留一人稳蓝旗营心，其余沿营门去路和林侧分两股压红旗；到后面还得有人回身把营门口续住。"
	if title.contains("濠州整军"):
		return "徐达走前锋开中线，义军弓手站两翼射程位，汤和守住中线号令，别让前锋开完口子后两翼又掉节。"
	if title.contains("滁州保卫战"):
		return "汤和守旗门楼，徐达截侧路，义军弓手看河岸和蓝旗外沿。"
	if title.contains("和州取粮"):
		return "徐达抢仓门和红旗，常遇春与枪兵贴中路，远程先拆晒谷场火线；粮车和仓栏一松就立刻接手。"
	if title.contains("采石渡口"):
		return "汤和守桥头狭路，徐达踩浅滩，常遇春压对岸码头，远程跟第二线；过江后别在岸边停住。"
	if title.contains("集庆城外"):
		return "汤和和枪兵压门道正面，徐达从缺口突入，常遇春清墙头再压侧翼弓手；进门后先钉住门道后的街口。"
	if title.contains("应天安民"):
		return "朱元璋居中稳军心，汤和压街口，远程清府衙守军，别把战线拖进街巷民居，也别把重新开门的人吓回去。"
	if title.contains("应天整军"):
		return "汤和和枪兵守旗与军府门前，徐达截中轴，常遇春压两翼反扑；营舍和校场口都得守到号令传稳。"
	if title.contains("龙湾设伏"):
		return "汤和顶住窄路口，徐达沿水岸断腰，常遇春贴林线压弓手和红旗退路；湾口一收，立刻盯死退船和水寨。"
	if title.contains("洪都驰援"):
		return "朱文正守城心蓝旗，邓愈和枪兵顶桥前，赵德胜卡桥口，薛显补湖汊缺口；哪一口快松，就先把补位送过去。"
	if title.contains("鄱阳湖决战"):
		return "汤和和俞通海先稳侧水道，廖永忠与焦立跟第二线压船头，徐达与常遇春盯旗舰破口。"
	if title.contains("平江之战"):
		return "徐达压主街正口，常遇春卡侧巷追兵，汤和和枪兵顶住夹墙前的第一层。"
	if title.contains("北伐中原"):
		return "徐达先踩河线，李文忠盯两翼骑阵，汤和与枪兵护住过河口再压中军。"
	if title.contains("大都入城"):
		return "徐达压御道主线，李文忠试偏门，汤和与枪兵啃内墙口，别把全队塞成一列。"
	return "按主将、前锋、远程、守备分工排布。"

func _player_units(units: Array[Dictionary]) -> Array[Dictionary]:
	var players: Array[Dictionary] = []
	for unit in units:
		if str(unit.get("faction", "")) == "player" and not bool(unit.get("npc", false)):
			players.append(unit)
	return players

func _npc_units(units: Array[Dictionary]) -> Array[Dictionary]:
	var npcs: Array[Dictionary] = []
	for unit in units:
		if str(unit.get("faction", "")) == "player" and bool(unit.get("npc", false)):
			npcs.append(unit)
	return npcs

func _unit_roster_line(unit: Dictionary, class_labels: Dictionary) -> String:
	var class_id := str(unit.get("class_id", ""))
	var class_label := str(class_labels.get(class_id, "未知职业"))
	return (
		str(unit.get("name", "未知单位"))
		+ " " + class_label
		+ " Lv" + str(unit.get("level", 1))
		+ " EXP " + str(unit.get("exp", 0)) + "/100"
		+ " HP " + str(unit.get("hp", 0)) + "/" + str(unit.get("max_hp", 0))
		+ " 攻" + str(unit.get("attack", 0))
		+ " 防" + str(unit.get("defense", 0))
		+ " 移" + str(unit.get("move", 0))
		+ " 技" + _skill_summary(unit)
		+ " 装" + _equipment_summary(unit)
	)

func _skill_summary(unit: Dictionary) -> String:
	var skill_id := str(unit.get("innate_skill", ""))
	return str(SKILL_LABELS.get(skill_id, "无天赋"))

func _equipment_summary(unit: Dictionary) -> String:
	var equipment := unit.get("equipment", {}) as Dictionary
	var labels: Array[String] = []
	for slot in ["weapon", "armor"]:
		var item_id := str(equipment.get(slot, ""))
		if EQUIPMENT_LABELS.has(item_id):
			labels.append(str(EQUIPMENT_LABELS[item_id]))
	if labels.is_empty():
		return "无装备"
	return "/".join(labels)
