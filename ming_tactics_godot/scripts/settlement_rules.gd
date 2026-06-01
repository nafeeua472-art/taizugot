extends RefCounted

const FAST_CLEAR_TURN_LIMIT := 6
const MISSION_REWARDS := {
	1: {
		"base_exp": 20,
		"base_silver": 80,
		"fast_silver_bonus": 20,
		"virtue_silver_bonus": 20,
		"discipline_silver_bonus": 20,
		"perfect_treasure": "乡勇护符",
	},
	2: {
		"base_exp": 30,
		"base_silver": 120,
		"fast_silver_bonus": 30,
		"virtue_silver_bonus": 30,
		"discipline_silver_bonus": 30,
		"perfect_treasure": "濠州军旗",
	},
	3: {
		"base_exp": 35,
		"base_silver": 150,
		"fast_silver_bonus": 30,
		"virtue_silver_bonus": 40,
		"discipline_silver_bonus": 30,
		"perfect_treasure": "整军令牌",
	},
	4: {
		"base_exp": 40,
		"base_silver": 180,
		"fast_silver_bonus": 20,
		"virtue_silver_bonus": 50,
		"discipline_silver_bonus": 30,
		"perfect_treasure": "滁州义旗",
	},
	5: {
		"base_exp": 45,
		"base_silver": 210,
		"fast_silver_bonus": 40,
		"virtue_silver_bonus": 50,
		"discipline_silver_bonus": 40,
		"perfect_treasure": "和州粮牌",
	},
	6: {
		"base_exp": 50,
		"base_silver": 240,
		"fast_silver_bonus": 40,
		"virtue_silver_bonus": 60,
		"discipline_silver_bonus": 40,
		"perfect_treasure": "渡江令箭",
	},
	7: {
		"base_exp": 55,
		"base_silver": 280,
		"fast_silver_bonus": 50,
		"virtue_silver_bonus": 60,
		"discipline_silver_bonus": 50,
		"perfect_treasure": "集庆门符",
	},
	8: {
		"base_exp": 60,
		"base_silver": 320,
		"fast_silver_bonus": 50,
		"virtue_silver_bonus": 70,
		"discipline_silver_bonus": 50,
		"perfect_treasure": "应天安民榜",
	},
	9: {
		"base_exp": 65,
		"base_silver": 360,
		"fast_silver_bonus": 60,
		"virtue_silver_bonus": 70,
		"discipline_silver_bonus": 60,
		"perfect_treasure": "应天整军册",
	},
	10: {
		"base_exp": 70,
		"base_silver": 420,
		"fast_silver_bonus": 70,
		"virtue_silver_bonus": 80,
		"discipline_silver_bonus": 70,
		"perfect_treasure": "龙湾伏兵图",
	},
	11: {
		"base_exp": 75,
		"base_silver": 470,
		"fast_silver_bonus": 70,
		"virtue_silver_bonus": 90,
		"discipline_silver_bonus": 70,
		"perfect_treasure": "洪都守城图",
	},
}
const DEFAULT_REWARD := {
	"base_exp": 15,
	"base_silver": 60,
	"fast_silver_bonus": 0,
	"virtue_silver_bonus": 0,
	"discipline_silver_bonus": 0,
	"perfect_treasure": "无",
}

func build_victory_report(
	mission_id: int,
	turn_count: int,
	units: Array[Dictionary],
	optional_survivor_goal: int,
	optional_progress_override := -1,
	optional_detail_label := "友军存活"
) -> Dictionary:
	var player_survivors := _count_players(units, true)
	var player_retreats := _count_players(units, false)
	var optional_progress := player_survivors if optional_progress_override < 0 else optional_progress_override
	var martial := "甲" if turn_count <= FAST_CLEAR_TURN_LIMIT else "乙"
	var virtue := _virtue_grade(player_survivors, player_retreats, optional_survivor_goal, optional_progress)
	var discipline := "甲" if player_retreats == 0 else "乙"
	var detail := _detail_text(turn_count, player_retreats, optional_survivor_goal, optional_progress, optional_detail_label)
	var reward := _reward_for_grades(mission_id, martial, virtue, discipline)

	return {
		"martial": martial,
		"virtue": virtue,
		"discipline": discipline,
		"summary": "战后评价：武勋" + martial + "  仁义" + virtue + "  军纪" + discipline,
		"detail": detail,
		"reward": reward,
		"reward_note": _reward_text(reward),
	}

func perfect_reward_preview_text(mission_id: int) -> String:
	var reward := _reward_for_grades(mission_id, "甲", "甲", "甲")
	return _reward_text(reward)

func _reward_for_grades(mission_id: int, martial: String, virtue: String, discipline: String) -> Dictionary:
	var data := (MISSION_REWARDS.get(mission_id, DEFAULT_REWARD) as Dictionary)
	var silver := int(data["base_silver"])
	if martial == "甲":
		silver += int(data["fast_silver_bonus"])
	if virtue == "甲":
		silver += int(data["virtue_silver_bonus"])
	if discipline == "甲":
		silver += int(data["discipline_silver_bonus"])

	var treasure := "无"
	if martial == "甲" and virtue == "甲" and discipline == "甲":
		treasure = str(data["perfect_treasure"])

	return {
		"exp": int(data["base_exp"]),
		"silver": silver,
		"treasure": treasure,
	}

func _reward_text(reward: Dictionary) -> String:
	return (
		"奖励：全员经验 +" + str(reward.get("exp", 0))
		+ "；银两 +" + str(reward.get("silver", 0))
		+ "；宝物：" + str(reward.get("treasure", "无"))
	)

func _virtue_grade(_player_survivors: int, player_retreats: int, optional_survivor_goal: int, optional_progress: int) -> String:
	if optional_survivor_goal > 0:
		return "甲" if optional_progress >= optional_survivor_goal else "乙"
	return "甲" if player_retreats == 0 else "乙"

func _detail_text(
	turn_count: int,
	player_retreats: int,
	optional_survivor_goal: int,
	optional_progress: int,
	optional_detail_label: String
) -> String:
	var text := "用时 " + str(turn_count) + " 回合；我方撤退 " + str(player_retreats) + " 人"
	if optional_survivor_goal > 0:
		text += "；" + optional_detail_label + " " + str(optional_progress) + "/" + str(optional_survivor_goal)
	return text

func _count_players(units: Array[Dictionary], alive: bool) -> int:
	var count := 0
	for unit in units:
		if str(unit.get("faction", "")) != "player":
			continue
		if bool(unit.get("evacuated", false)):
			if alive:
				count += 1
			continue
		if bool(unit.get("alive", true)) == alive:
			count += 1
	return count
