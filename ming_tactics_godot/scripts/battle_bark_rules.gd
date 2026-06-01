extends RefCounted

const CRITICAL_QUOTES := {
	"朱元璋": [
		"这一刀下去，路就开了！",
	],
	"汤和": [
		"挡路的，给我滚开！",
	],
	"徐达": [
		"阵开了，往前压！",
	],
	"常遇春": [
		"还敢挡？给我碎！",
	],
	"邓愈": [
		"稳住这口气，再往前压！",
	],
	"朱文正": [
		"城还在，人就不能退！",
	],
	"李文忠": [
		"侧翼开了，我去吃进去！",
	],
	"沐英": [
		"别慌，刀落下去，阵就稳了。",
	],
	"蓝玉": [
		"给我冲穿，别留活口！",
	],
}

const CRITICAL_VOICE_PATHS := {
	"朱元璋": "res://assets/voices/critical/zhu_yuanzhang_crit_01.mp3",
	"汤和": "res://assets/voices/critical/tang_he_crit_01.mp3",
	"徐达": "res://assets/voices/critical/xu_da_crit_01.mp3",
	"常遇春": "res://assets/voices/critical/chang_yuchun_crit_01.mp3",
	"邓愈": "res://assets/voices/critical/deng_yu_crit_01.mp3",
	"朱文正": "res://assets/voices/critical/zhu_wenzheng_crit_01.mp3",
	"李文忠": "res://assets/voices/critical/li_wenzhong_crit_01.mp3",
	"沐英": "res://assets/voices/critical/mu_ying_crit_01.mp3",
}

const CRITICAL_HIT_REACTIONS := {
	"流寇头目": "这一下够狠……",
	"元军指挥": "竟能一刀压到这一步？",
	"元军压阵官": "别得意，阵还没崩！",
	"元军先锋": "你们倒真敢顶上来！",
	"守粮官": "敢碰粮仓，你们是找死！",
	"渡口守将": "桥口还在，你们过不去！",
	"城门守将": "城门没破，别先做梦！",
	"残元都尉": "进了城，也别想站稳！",
	"残部统领": "新旗号还没立稳，就想压我？",
	"陈军先锋": "这一下，倒打得有火气！",
	"陈军都督": "朱军也有这等狠手？",
	"陈友谅": "好一记狠手！",
	"陈友仁": "想逼我退？还差一口气！",
	"张士信": "城里巷战，可没这么简单！",
	"张士诚": "你这刀，倒真不轻！",
	"王保保": "来得凶，还没完！",
	"元顺帝": "护驾！挡住他们！",
}

const ENEMY_LOW_HP_REACTIONS := {
	"陈友仁": "旗舰还没失，我还能压住！",
	"张士信": "退半步都不成，给我顶住！",
}

const LOW_HP_REACTIONS := {
	"朱元璋": "还撑得住，阵别乱。",
	"汤和": "啧，疼是疼，线不能丢。",
	"徐达": "伤不碍事，口子还在。",
	"常遇春": "这点伤，压不住我！",
	"邓愈": "还能打，别替我分神。",
	"李文忠": "伤口先放着，先把这阵吃下来。",
	"朱文正": "城头没丢，我就不退。",
	"沐英": "先别看我，先把队形收住。",
	"蓝玉": "还没死，就轮不到你们喘气！",
}

const BOSS_DEFEAT_REACTIONS := {
	"流寇头目": "撤……这口肥肉，今天算你们护住了……",
	"元军指挥": "撤旗！先退回去！",
	"元军压阵官": "压阵压到这份上……先退！",
	"元军先锋": "滁州这口气，今天让你们守住了！",
	"守粮官": "粮仓守不住了，快撤！",
	"渡口守将": "渡口失了，退回对岸！",
	"城门守将": "城门被撕开了……退入内线！",
	"残元都尉": "府衙保不住了，撤！",
	"残部统领": "这支新军……竟真被你们整出来了……",
	"陈军先锋": "前锋被打穿，快收船退开！",
	"陈军都督": "洪都这一口气，终究让你们续上了……",
	"陈友谅": "这一阵，是我失算了……",
	"张士诚": "城还没完，别以为就这么算了！",
	"王保保": "今日先退，他日再战！",
	"元顺帝": "退……退入宫门！",
}

func critical_quote(unit: Dictionary, _defender: Dictionary = {}) -> String:
	var name := str(unit.get("name", ""))
	var quotes: Array = CRITICAL_QUOTES.get(name, [])
	if quotes.is_empty():
		return ""
	return str(quotes[0])

func critical_voice_path(unit: Dictionary) -> String:
	return str(CRITICAL_VOICE_PATHS.get(str(unit.get("name", "")), ""))

func critical_feedback(unit: Dictionary, defender: Dictionary = {}) -> Dictionary:
	return {
		"quote": critical_quote(unit, defender),
		"voice_path": critical_voice_path(unit),
	}

func reaction_lines(attacker: Dictionary, defender: Dictionary, combat_result: Dictionary) -> Array[String]:
	var lines: Array[String] = []
	if bool(combat_result.get("critical", false)) and not bool(combat_result.get("defender_defeated", false)):
		var critical_reaction := _critical_hit_reaction(defender)
		if critical_reaction != "":
			lines.append(str(defender.get("name", "")) + "：" + critical_reaction)
	if bool(combat_result.get("defender_defeated", false)) and bool(defender.get("boss", false)):
		var defeat_reaction := _boss_defeat_reaction(defender)
		if defeat_reaction != "":
			lines.append(str(defender.get("name", "")) + "：" + defeat_reaction)
	if not bool(combat_result.get("defender_defeated", false)):
		var defender_low_hp := _low_hp_reaction(defender, int(combat_result.get("defender_hp", defender.get("hp", 0))))
		if defender_low_hp != "":
			lines.append(str(defender.get("name", "")) + "：" + defender_low_hp)
	if bool(combat_result.get("countered", false)) and not bool(combat_result.get("attacker_defeated", false)):
		var attacker_low_hp := _low_hp_reaction(attacker, int(combat_result.get("attacker_hp", attacker.get("hp", 0))))
		if attacker_low_hp != "":
			lines.append(str(attacker.get("name", "")) + "：" + attacker_low_hp)
	return lines

func _critical_hit_reaction(unit: Dictionary) -> String:
	var name := str(unit.get("name", ""))
	if CRITICAL_HIT_REACTIONS.has(name):
		return str(CRITICAL_HIT_REACTIONS.get(name, ""))
	if bool(unit.get("boss", false)):
		return "啧，这刀够重。"
	if str(unit.get("faction", "")) == "player":
		return str(LOW_HP_REACTIONS.get(name, "还没到倒下的时候。"))
	return ""

func _boss_defeat_reaction(unit: Dictionary) -> String:
	return str(BOSS_DEFEAT_REACTIONS.get(str(unit.get("name", "")), "撤！这一阵先让给你们。"))

func _low_hp_reaction(unit: Dictionary, hp_value: int) -> String:
	var name := str(unit.get("name", ""))
	var max_hp := int(unit.get("max_hp", unit.get("hp", 0)))
	if max_hp <= 0 or hp_value <= 0:
		return ""
	if float(hp_value) / float(max_hp) > 0.35:
		return ""
	if LOW_HP_REACTIONS.has(name):
		return str(LOW_HP_REACTIONS.get(name, ""))
	if ENEMY_LOW_HP_REACTIONS.has(name):
		return str(ENEMY_LOW_HP_REACTIONS.get(name, ""))
	return ""
