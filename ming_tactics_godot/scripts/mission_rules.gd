extends RefCounted

const MissionDataLoader = preload("res://scripts/mission_data_loader.gd")
const MISSION_BRIEFS_PATH := "res://data/missions/mission_briefs.json"
const MISSION_SETUPS_BASE_PATH := "res://data/missions/mission_setups_base.json"
const MISSION_SETUP_UNITS_PATH := "res://data/missions/mission_setup_units.json"
const MISSION_TERRAIN_SPECS_PATH := "res://data/missions/mission_terrain_specs.json"
const MISSION_ONE_CIVILIAN_ESCAPE_PATH: Array[Vector2i] = [
	Vector2i(5, 8),
	Vector2i(6, 8),
	Vector2i(7, 8),
	Vector2i(7, 9),
	Vector2i(8, 9),
	Vector2i(9, 9),
	Vector2i(9, 10),
	Vector2i(10, 10),
	Vector2i(11, 10),
	Vector2i(11, 11),
	Vector2i(12, 11),
	Vector2i(13, 11),
	Vector2i(13, 12),
	Vector2i(14, 12),
]
const MISSION_REINFORCEMENTS := {
	1: [
		{
			"id": "m1_turn_2_upper_chasers",
			"turn": 2,
			"log": "上方破墙又有流寇追来，弓手也压上来了！",
			"units": [
				{"id": 104, "name": "追兵", "faction": "enemy", "class_id": "bandit", "level": 1, "exp": 0, "pos": Vector2i(5, 3), "hp": 14, "max_hp": 14, "attack": 6, "defense": 2, "move": 3, "leader": false, "boss": false},
				{"id": 106, "name": "追兵弓手", "faction": "enemy", "class_id": "archer", "level": 1, "exp": 0, "pos": Vector2i(7, 4), "hp": 12, "max_hp": 12, "attack": 5, "defense": 2, "move": 3, "equipment": {"weapon": "hunting_bow"}, "leader": false, "boss": false},
			],
		},
		{
			"id": "m1_turn_3_rear_chasers",
			"turn": 3,
			"log": "后路尘土扬起，追兵已经摸到田埂后侧！",
			"units": [
				{"id": 105, "name": "追兵", "faction": "enemy", "class_id": "bandit", "level": 1, "exp": 0, "pos": Vector2i(3, 6), "hp": 14, "max_hp": 14, "attack": 6, "defense": 2, "move": 3, "leader": false, "boss": false},
			],
		},
	],
}

const INVALID_MISSION := {
	"title": "未知关卡",
	"victory": "无",
	"defeat": "无",
	"optional": "无",
	"teaching": "无",
	"campaign": "无",
}

const MISSION_BRIEFS := {
	1: {
		"title": "第 1 关：乱世求生",
		"victory": "击败流寇头目",
		"defeat": "朱元璋撤退",
		"optional": "护送 2 名村民沿溪桥撤离",
		"teaching": "移动、护送、卡位与撤离",
		"campaign": "乱世求生：朱元璋和汤和带着乡民穿过破村与田埂，在乱兵追逼下寻一条活路。",
	},
	2: {
		"title": "第 2 关：投身濠州",
		"victory": "占领红旗或击败元军指挥",
		"defeat": "朱元璋撤退，或蓝旗被夺",
		"optional": "至少 4 名我方单位存活",
		"teaching": "蓝旗营心、营门续气、林侧分压",
		"campaign": "投身濠州：破村逃出来后投进濠州营盘，这一战先争的不是多杀几人，而是蓝旗营心和营门去路。",
	},
	3: {
		"title": "第 3 关：濠州整军",
		"victory": "击败元军压阵官",
		"defeat": "朱元璋撤退",
		"optional": "徐达和义军弓手均存活",
		"teaching": "中线开阵、两翼成军、号令续线",
		"campaign": "濠州整军：徐达初入阵，这支义军第一次学着把缺口、两翼和中线揉成一支真正能打的军。",
	},
	4: {
		"title": "第 4 关：滁州保卫战",
		"victory": "守住蓝旗至第 5 回合，或击败元军先锋",
		"defeat": "朱元璋撤退，或蓝旗被夺",
		"optional": "至少 4 名我方单位存活",
		"teaching": "门楼守旗、河岸续气、侧路拦截",
		"campaign": "滁州保卫：从整军走向守城，护住的不是一面蓝旗，而是门楼、河岸和城里刚交出来的第一处立足点。",
	},
	5: {
		"title": "第 5 关：和州取粮",
		"victory": "占领红旗粮仓，或击败守粮官",
		"defeat": "朱元璋撤退",
		"optional": "至少 4 名我方单位存活",
		"teaching": "仓门争粮、晒谷场开路、粮道续军",
		"campaign": "和州取粮：常遇春归附后，朱元璋从守城转入主动夺粮，这一仗抢的是仓门、晒谷场和继续养军的那口补给气。",
	},
	6: {
		"title": "第 6 关：采石渡口",
		"victory": "占领红旗渡口，或击败渡口守将",
		"defeat": "朱元璋撤退",
		"optional": "至少 4 名我方单位存活",
		"teaching": "桥头卡口、浅滩争渡、对岸立足",
		"campaign": "采石渡口：粮草初定后终于望向江岸，这一仗要踩住窄桥、浅滩和渡口，把渡江那扇门先撬开。",
	},
	7: {
		"title": "第 7 关：集庆城外",
		"victory": "占领红旗城门，或击败城门守将",
		"defeat": "朱元璋撤退",
		"optional": "至少 4 名我方单位存活",
		"teaching": "护城河找口、门道破关、入门续攻",
		"campaign": "集庆城外：渡江之后第一次逼近大城，先争护城河缺口和门道，不然再多人也站不到城门脸前。",
	},
	8: {
		"title": "第 8 关：应天安民",
		"victory": "占领红旗府衙，或击败残元都尉",
		"defeat": "朱元璋撤退",
		"optional": "至少 5 名我方单位存活",
		"teaching": "府衙镇心、主街稳民、开门归城",
		"campaign": "应天安民：城是打下来了，人心还没稳。应天这一仗要先让街巷和府衙重新归整，再谈真正的治城。",
	},
	9: {
		"title": "第 9 关：应天整军",
		"victory": "守住蓝旗至第 5 回合，或击败残部统领",
		"defeat": "朱元璋撤退，或蓝旗被夺",
		"optional": "至少 5 名我方单位存活",
		"teaching": "蓝旗营心、军府稳阵、号令立军",
		"campaign": "应天整军：安民之后要把散兵、校场和军府重新捏成一支军，这一关守的是秩序，不只是蓝旗。",
	},
	10: {
		"title": "第 10 关：龙湾设伏",
		"victory": "占领红旗水寨，或击败陈军先锋",
		"defeat": "朱元璋撤退",
		"optional": "至少 5 名我方单位存活",
		"teaching": "水湾设伏、断腰收口、水寨封退",
		"campaign": "龙湾设伏：应天初定后，朱元璋开始在江面迎击陈军前锋。这一战要的不是硬拼船多，而是把敌军送进水湾后合口，先把江面主动气翻过来。",
	},
	11: {
		"title": "第 11 关：洪都驰援",
		"victory": "守住蓝旗至第 5 回合，或击败陈军都督",
		"defeat": "朱文正撤退，或蓝旗被夺",
		"optional": "至少 5 名我方单位存活",
		"teaching": "三线死守、桥口补位、城心续气",
		"campaign": "洪都驰援：朱文正死守洪都，桥口、湖汊、城心三口气一处都不能漏。只要撑住陈军最狠的一波，后面的决战就还有余地。",
	},
	12: {
		"title": "第 12 关：鄱阳湖决战",
		"victory": "占领红旗旗舰，或击败陈友谅",
		"defeat": "朱元璋撤退",
		"optional": "至少 5 名我方单位存活",
		"teaching": "廖永忠压水道、焦立火龙枪、旗舰总压",
		"campaign": "鄱阳湖决战：洪都之后，朱元璋在鄱阳湖与陈友谅争江南胜势。先让廖永忠压住侧水道，再把焦立的火龙枪和火攻送到旗舰脸前，这才是这一战真正的先手。",
	},
	13: {
		"title": "第 13 关：平江之战",
		"victory": "占领红旗府衙，或击败张士诚",
		"defeat": "朱元璋撤退",
		"optional": "至少 5 名我方单位存活",
		"teaching": "主街夺口、侧巷卡位、夹墙硬破",
		"campaign": "平江之战：克陈友谅后东进平江，先争的不是府衙名头，而是十字主街。只要主街稳不住，再多兵也会被这座深城一层层磨掉。",
	},
	14: {
		"title": "第 14 关：北伐中原",
		"victory": "占领红旗军阵，或击败王保保",
		"defeat": "朱元璋撤退",
		"optional": "至少 5 名我方单位存活",
		"teaching": "河线稳阵、两翼反骑、过河破中军",
		"campaign": "北伐中原：江南既定，徐达与常遇春北上。这一战先换的是河线与两翼那口中原气，不让王保保把平野卷起来，中军才有被踹开的时机。",
	},
	15: {
		"title": "第 15 关：大都入城",
		"victory": "占领红旗宫城，或击败元顺帝",
		"defeat": "徐达撤退",
		"optional": "至少 5 名我方单位存活",
		"teaching": "分层破门、偏门穿插、宫城收气",
		"campaign": "大都入城：北伐推进到大都，破的不是一道门，而是偏门、御道、内墙几层旧势。只要宫城那口旧气还续着，这场入城就不算完。",
	},
}

const INVALID_SETUP := {
	"has_flags": false,
	"player_flag_cell": Vector2i(-1, -1),
	"enemy_flag_cell": Vector2i(-1, -1),
	"optional_survivor_goal": 0,
	"cursor_cell": Vector2i(0, 0),
	"event_anchor_cells": {},
	"turn_event_anchor_links": {},
	"threat_forecast_anchor_links": {},
	"camp_anchor_links": {},
	"setup_text_anchor_links": {},
	"result_dialogue_anchor_links": {},
	"status_text": "未知关卡。",
	"opening_log": "战斗开始。",
	"units": [],
	"reserve_units": [],
	"deployment_limit": 0,
}

const MISSION_SETUPS := {
	1: {
		"has_flags": false,
		"player_flag_cell": Vector2i(-1, -1),
		"enemy_flag_cell": Vector2i(-1, -1),
		"optional_survivor_goal": 0,
		"cursor_cell": Vector2i(3, 7),
		"status_text": "第 1 关：乱世求生。破村中汤和负伤，护着乡民冲过前方卡口，沿田埂奔向溪桥。",
		"opening_log": "战斗开始：破村已乱，前方卡口只有两名流寇拦路，但上方追兵很快会压到田埂。朱元璋与汤和护着乡民沿田埂撤离；乡民会自行前进，若被追兵贴身便会停步。初始军心 2 点，可使用一次稳住阵脚。",
		"units": [
			{"id": 1, "name": "朱元璋", "faction": "player", "class_id": "zhu_commander", "innate_skill": "hongwu_rule", "level": 1, "exp": 0, "pos": Vector2i(3, 7), "hp": 24, "max_hp": 24, "attack": 8, "defense": 4, "move": 4, "items": {"dry_ration": 1}, "equipment": {"weapon": "plain_blade", "armor": "cloth_armor"}, "leader": true, "boss": false},
			{"id": 2, "name": "汤和", "faction": "player", "class_id": "infantry", "innate_skill": "iron_wall", "level": 1, "exp": 0, "pos": Vector2i(3, 9), "hp": 20, "max_hp": 26, "attack": 9, "defense": 5, "move": 4, "items": {"dry_ration": 1}, "equipment": {"weapon": "plain_blade", "armor": "cloth_armor"}, "leader": false, "boss": false},
			{"id": 20, "name": "乡民", "faction": "player", "class_id": "civilian", "level": 1, "exp": 0, "pos": Vector2i(5, 8), "hp": 10, "max_hp": 10, "attack": 0, "defense": 0, "move": 0, "leader": false, "boss": false, "npc": true},
			{"id": 21, "name": "乡民", "faction": "player", "class_id": "civilian", "level": 1, "exp": 0, "pos": Vector2i(6, 8), "hp": 10, "max_hp": 10, "attack": 0, "defense": 0, "move": 0, "leader": false, "boss": false, "npc": true},
			{"id": 101, "name": "拦路流寇", "faction": "enemy", "class_id": "bandit", "level": 1, "exp": 0, "pos": Vector2i(8, 9), "hp": 14, "max_hp": 14, "attack": 6, "defense": 2, "move": 3, "leader": false, "boss": false},
			{"id": 102, "name": "拦路流寇", "faction": "enemy", "class_id": "bandit", "level": 1, "exp": 0, "pos": Vector2i(10, 10), "hp": 14, "max_hp": 14, "attack": 6, "defense": 2, "move": 3, "leader": false, "boss": false},
			{"id": 103, "name": "追兵弓手", "faction": "enemy", "class_id": "archer", "level": 1, "exp": 0, "pos": Vector2i(6, 4), "hp": 12, "max_hp": 12, "attack": 5, "defense": 2, "move": 3, "equipment": {"weapon": "hunting_bow"}, "leader": false, "boss": false},
			{"id": 199, "name": "流寇头目", "faction": "enemy", "class_id": "commander", "level": 1, "exp": 0, "pos": Vector2i(8, 3), "hp": 22, "max_hp": 22, "attack": 8, "defense": 3, "move": 3, "leader": false, "boss": true},
		],
	},
	2: {
		"has_flags": true,
		"player_flag_cell": Vector2i(3, 8),
		"enemy_flag_cell": Vector2i(18, 8),
		"optional_survivor_goal": 4,
		"cursor_cell": Vector2i(2, 8),
		"status_text": "第 2 关：投身濠州。先稳蓝旗营心和营门人心，再沿营门与林侧压红旗。",
		"opening_log": "濠州先争的不是多杀几人，而是蓝旗营心、营门去路和辎重车后那口人心。营门这口气若站不住，人就先散；若能借林地侧切红旗，这支小队才算真在濠州立住脚。",
		"units": [
			{"id": 1, "name": "朱元璋", "faction": "player", "class_id": "zhu_commander", "innate_skill": "hongwu_rule", "level": 1, "exp": 0, "pos": Vector2i(2, 8), "hp": 24, "max_hp": 24, "attack": 8, "defense": 4, "move": 4, "items": {"dry_ration": 1}, "equipment": {"weapon": "plain_blade", "armor": "cloth_armor"}, "leader": true, "boss": false},
			{"id": 2, "name": "汤和", "faction": "player", "class_id": "infantry", "innate_skill": "iron_wall", "level": 1, "exp": 0, "pos": Vector2i(3, 9), "hp": 26, "max_hp": 26, "attack": 9, "defense": 5, "move": 4, "items": {"dry_ration": 1}, "equipment": {"weapon": "plain_blade", "armor": "cloth_armor"}, "leader": false, "boss": false},
			{"id": 10, "name": "义军", "faction": "player", "class_id": "militia", "level": 1, "exp": 0, "pos": Vector2i(2, 6), "hp": 12, "max_hp": 18, "attack": 6, "defense": 3, "move": 3, "items": {"dry_ration": 1}, "equipment": {"weapon": "plain_blade"}, "leader": false, "boss": false},
			{"id": 11, "name": "义军枪兵", "faction": "player", "class_id": "spearman", "level": 1, "exp": 0, "pos": Vector2i(4, 8), "hp": 20, "max_hp": 20, "attack": 7, "defense": 4, "move": 3, "items": {"dry_ration": 1}, "equipment": {"weapon": "militia_spear"}, "leader": false, "boss": false},
			{"id": 12, "name": "义军弓手", "faction": "player", "class_id": "archer", "level": 1, "exp": 0, "pos": Vector2i(3, 11), "hp": 16, "max_hp": 16, "attack": 6, "defense": 2, "move": 3, "items": {"dry_ration": 1}, "equipment": {"weapon": "hunting_bow"}, "leader": false, "boss": false},
			{"id": 101, "name": "元兵", "faction": "enemy", "class_id": "infantry", "level": 1, "exp": 0, "pos": Vector2i(14, 7), "hp": 16, "max_hp": 16, "attack": 7, "defense": 3, "move": 3, "leader": false, "boss": false},
			{"id": 102, "name": "元兵", "faction": "enemy", "class_id": "infantry", "level": 1, "exp": 0, "pos": Vector2i(14, 10), "hp": 16, "max_hp": 16, "attack": 7, "defense": 3, "move": 3, "leader": false, "boss": false},
			{"id": 103, "name": "元军弓手", "faction": "enemy", "class_id": "archer", "level": 1, "exp": 0, "pos": Vector2i(16, 6), "hp": 14, "max_hp": 14, "attack": 6, "defense": 2, "move": 3, "equipment": {"weapon": "hunting_bow"}, "leader": false, "boss": false},
			{"id": 199, "name": "元军指挥", "faction": "enemy", "class_id": "commander", "level": 1, "exp": 0, "pos": Vector2i(18, 10), "hp": 24, "max_hp": 24, "attack": 8, "defense": 4, "move": 3, "leader": false, "boss": true},
		],
	},
	3: {
		"has_flags": false,
		"player_flag_cell": Vector2i(-1, -1),
		"enemy_flag_cell": Vector2i(-1, -1),
		"optional_survivor_goal": 4,
		"cursor_cell": Vector2i(3, 8),
		"status_text": "第 3 关：濠州整军。先稳中线、两翼和号令，再让徐达开阵压住前线。",
		"opening_log": "濠州整军先要开的不是火气，而是中线、两翼和号令这口阵气。徐达请战顶前；中线若站不住、两翼若压不开，这支义军就还只是一群人。",
		"units": [
			{"id": 1, "name": "朱元璋", "faction": "player", "class_id": "zhu_commander", "innate_skill": "hongwu_rule", "level": 2, "exp": 0, "pos": Vector2i(3, 8), "hp": 26, "max_hp": 26, "attack": 9, "defense": 5, "move": 4, "items": {"dry_ration": 1}, "equipment": {"weapon": "plain_blade", "armor": "cloth_armor"}, "leader": true, "boss": false},
			{"id": 2, "name": "汤和", "faction": "player", "class_id": "infantry", "innate_skill": "iron_wall", "level": 2, "exp": 0, "pos": Vector2i(3, 10), "hp": 28, "max_hp": 28, "attack": 10, "defense": 6, "move": 4, "items": {"dry_ration": 1}, "equipment": {"weapon": "plain_blade", "armor": "cloth_armor"}, "leader": false, "boss": false},
			{"id": 3, "name": "徐达", "faction": "player", "class_id": "cavalry", "innate_skill": "break_array", "level": 1, "exp": 0, "pos": Vector2i(2, 7), "hp": 28, "max_hp": 28, "attack": 10, "defense": 4, "move": 5, "items": {"dry_ration": 1}, "equipment": {"weapon": "militia_spear", "armor": "cloth_armor"}, "leader": false, "boss": false},
			{"id": 12, "name": "义军弓手", "faction": "player", "class_id": "archer", "level": 1, "exp": 0, "pos": Vector2i(2, 11), "hp": 18, "max_hp": 18, "attack": 7, "defense": 3, "move": 4, "items": {"dry_ration": 1}, "equipment": {"weapon": "hunting_bow"}, "leader": false, "boss": false},
			{"id": 101, "name": "元兵", "faction": "enemy", "class_id": "infantry", "level": 1, "exp": 0, "pos": Vector2i(12, 7), "hp": 18, "max_hp": 18, "attack": 7, "defense": 4, "move": 3, "leader": false, "boss": false},
			{"id": 102, "name": "元兵", "faction": "enemy", "class_id": "infantry", "level": 1, "exp": 0, "pos": Vector2i(12, 10), "hp": 18, "max_hp": 18, "attack": 7, "defense": 4, "move": 3, "leader": false, "boss": false},
			{"id": 103, "name": "元军弓手", "faction": "enemy", "class_id": "archer", "level": 1, "exp": 0, "pos": Vector2i(14, 6), "hp": 14, "max_hp": 14, "attack": 6, "defense": 2, "move": 3, "equipment": {"weapon": "hunting_bow"}, "leader": false, "boss": false},
			{"id": 104, "name": "元军骑哨", "faction": "enemy", "class_id": "cavalry", "level": 1, "exp": 0, "pos": Vector2i(15, 11), "hp": 20, "max_hp": 20, "attack": 8, "defense": 3, "move": 5, "equipment": {"weapon": "militia_spear"}, "leader": false, "boss": false},
			{"id": 199, "name": "元军压阵官", "faction": "enemy", "class_id": "commander", "level": 2, "exp": 0, "pos": Vector2i(18, 9), "hp": 28, "max_hp": 28, "attack": 9, "defense": 5, "move": 3, "leader": false, "boss": true},
		],
	},
	4: {
		"has_flags": true,
		"player_flag_cell": Vector2i(4, 8),
		"enemy_flag_cell": Vector2i(18, 8),
		"optional_survivor_goal": 4,
		"cursor_cell": Vector2i(4, 8),
		"status_text": "第 4 关：滁州保卫战。先守门楼、河岸和蓝旗前那口信任，别让侧路先被冲穿。",
		"opening_log": "滁州先守的不是一面旗，而是门楼、河岸和城里那口信任。元军沿城门大道和侧路一齐压上；只要门楼前蓝旗和河岸缺口续住气，这座城才会真的把门交给义军。",
		"units": [
			{"id": 1, "name": "朱元璋", "faction": "player", "class_id": "zhu_commander", "innate_skill": "hongwu_rule", "level": 2, "exp": 0, "pos": Vector2i(4, 8), "hp": 26, "max_hp": 26, "attack": 9, "defense": 5, "move": 4, "items": {"dry_ration": 1}, "equipment": {"weapon": "plain_blade", "armor": "cloth_armor"}, "leader": true, "boss": false},
			{"id": 2, "name": "汤和", "faction": "player", "class_id": "infantry", "innate_skill": "iron_wall", "level": 2, "exp": 0, "pos": Vector2i(5, 9), "hp": 28, "max_hp": 28, "attack": 10, "defense": 6, "move": 4, "items": {"dry_ration": 1}, "equipment": {"weapon": "plain_blade", "armor": "cloth_armor"}, "leader": false, "boss": false},
			{"id": 3, "name": "徐达", "faction": "player", "class_id": "cavalry", "innate_skill": "break_array", "level": 1, "exp": 0, "pos": Vector2i(3, 7), "hp": 28, "max_hp": 28, "attack": 10, "defense": 4, "move": 5, "items": {"dry_ration": 1}, "equipment": {"weapon": "militia_spear", "armor": "cloth_armor"}, "leader": false, "boss": false},
			{"id": 12, "name": "义军弓手", "faction": "player", "class_id": "archer", "level": 1, "exp": 0, "pos": Vector2i(4, 11), "hp": 18, "max_hp": 18, "attack": 7, "defense": 3, "move": 4, "items": {"dry_ration": 1}, "equipment": {"weapon": "hunting_bow"}, "leader": false, "boss": false},
			{"id": 10, "name": "义军", "faction": "player", "class_id": "militia", "level": 1, "exp": 0, "pos": Vector2i(5, 6), "hp": 18, "max_hp": 18, "attack": 6, "defense": 3, "move": 3, "items": {"dry_ration": 1}, "equipment": {"weapon": "plain_blade"}, "leader": false, "boss": false},
			{"id": 101, "name": "元兵", "faction": "enemy", "class_id": "infantry", "level": 1, "exp": 0, "pos": Vector2i(13, 6), "hp": 18, "max_hp": 18, "attack": 7, "defense": 4, "move": 3, "leader": false, "boss": false},
			{"id": 102, "name": "元兵", "faction": "enemy", "class_id": "infantry", "level": 1, "exp": 0, "pos": Vector2i(13, 10), "hp": 18, "max_hp": 18, "attack": 7, "defense": 4, "move": 3, "leader": false, "boss": false},
			{"id": 103, "name": "元军弓手", "faction": "enemy", "class_id": "archer", "level": 1, "exp": 0, "pos": Vector2i(15, 5), "hp": 14, "max_hp": 14, "attack": 6, "defense": 2, "move": 3, "equipment": {"weapon": "hunting_bow"}, "leader": false, "boss": false},
			{"id": 104, "name": "元军骑哨", "faction": "enemy", "class_id": "cavalry", "level": 1, "exp": 0, "pos": Vector2i(15, 12), "hp": 20, "max_hp": 20, "attack": 8, "defense": 3, "move": 5, "equipment": {"weapon": "militia_spear"}, "leader": false, "boss": false},
			{"id": 199, "name": "元军先锋", "faction": "enemy", "class_id": "commander", "level": 2, "exp": 0, "pos": Vector2i(18, 8), "hp": 30, "max_hp": 30, "attack": 9, "defense": 5, "move": 3, "leader": false, "boss": true},
		],
	},
	5: {
		"has_flags": true,
		"player_flag_cell": Vector2i(3, 9),
		"enemy_flag_cell": Vector2i(18, 9),
		"optional_survivor_goal": 4,
		"deployment_limit": 5,
		"cursor_cell": Vector2i(3, 9),
		"status_text": "第 5 关：和州取粮。先开仓门、压晒谷场，把后头那口补给气抢回来。",
		"opening_log": "和州先抢的不是红旗名头，而是仓门、晒谷场和后头那口补给气。仓门不开、晒谷场不松，再多的人也只会在粮车外头干耗。",
		"units": [
			{"id": 1, "name": "朱元璋", "faction": "player", "class_id": "zhu_commander", "innate_skill": "hongwu_rule", "level": 3, "exp": 0, "pos": Vector2i(3, 9), "hp": 28, "max_hp": 28, "attack": 10, "defense": 6, "move": 4, "items": {"dry_ration": 1}, "equipment": {"weapon": "plain_blade", "armor": "cloth_armor"}, "leader": true, "boss": false},
			{"id": 2, "name": "汤和", "faction": "player", "class_id": "infantry", "innate_skill": "iron_wall", "level": 2, "exp": 0, "pos": Vector2i(3, 11), "hp": 28, "max_hp": 28, "attack": 10, "defense": 6, "move": 4, "items": {"dry_ration": 1}, "equipment": {"weapon": "plain_blade", "armor": "cloth_armor"}, "leader": false, "boss": false},
			{"id": 3, "name": "徐达", "faction": "player", "class_id": "cavalry", "innate_skill": "break_array", "level": 2, "exp": 0, "pos": Vector2i(2, 8), "hp": 30, "max_hp": 30, "attack": 11, "defense": 5, "move": 5, "items": {"dry_ration": 1}, "equipment": {"weapon": "militia_spear", "armor": "cloth_armor"}, "leader": false, "boss": false},
			{"id": 4, "name": "常遇春", "faction": "player", "class_id": "archer", "innate_skill": "wanren_enemy", "level": 2, "exp": 0, "pos": Vector2i(4, 12), "hp": 22, "max_hp": 22, "attack": 9, "defense": 4, "move": 4, "items": {"dry_ration": 1}, "equipment": {"weapon": "hunting_bow"}, "leader": false, "boss": false},
			{"id": 10, "name": "义军枪兵", "faction": "player", "class_id": "spearman", "level": 1, "exp": 0, "pos": Vector2i(4, 7), "hp": 20, "max_hp": 20, "attack": 7, "defense": 4, "move": 3, "items": {"dry_ration": 1}, "equipment": {"weapon": "militia_spear"}, "leader": false, "boss": false},
			{"id": 101, "name": "元兵", "faction": "enemy", "class_id": "infantry", "level": 2, "exp": 0, "pos": Vector2i(12, 8), "hp": 20, "max_hp": 20, "attack": 8, "defense": 4, "move": 3, "leader": false, "boss": false},
			{"id": 102, "name": "元兵", "faction": "enemy", "class_id": "infantry", "level": 2, "exp": 0, "pos": Vector2i(12, 11), "hp": 20, "max_hp": 20, "attack": 8, "defense": 4, "move": 3, "leader": false, "boss": false},
			{"id": 103, "name": "元军弓手", "faction": "enemy", "class_id": "archer", "level": 2, "exp": 0, "pos": Vector2i(16, 7), "hp": 16, "max_hp": 16, "attack": 7, "defense": 3, "move": 3, "equipment": {"weapon": "hunting_bow"}, "leader": false, "boss": false},
			{"id": 104, "name": "元军骑哨", "faction": "enemy", "class_id": "cavalry", "level": 2, "exp": 0, "pos": Vector2i(15, 12), "hp": 22, "max_hp": 22, "attack": 9, "defense": 4, "move": 5, "equipment": {"weapon": "militia_spear"}, "leader": false, "boss": false},
			{"id": 105, "name": "粮仓守卫", "faction": "enemy", "class_id": "spearman", "level": 2, "exp": 0, "pos": Vector2i(17, 10), "hp": 22, "max_hp": 22, "attack": 8, "defense": 5, "move": 3, "equipment": {"weapon": "militia_spear"}, "leader": false, "boss": false},
			{"id": 199, "name": "守粮官", "faction": "enemy", "class_id": "commander", "level": 3, "exp": 0, "pos": Vector2i(18, 9), "hp": 32, "max_hp": 32, "attack": 10, "defense": 6, "move": 3, "leader": false, "boss": true},
		],
		"reserve_units": [
			{"id": 11, "name": "义军弓手", "faction": "player", "class_id": "archer", "level": 1, "exp": 0, "pos": Vector2i(2, 10), "hp": 16, "max_hp": 16, "attack": 6, "defense": 2, "move": 3, "items": {"dry_ration": 1}, "equipment": {"weapon": "hunting_bow"}, "leader": false, "boss": false},
		],
	},
	6: {
		"has_flags": true,
		"player_flag_cell": Vector2i(3, 10),
		"enemy_flag_cell": Vector2i(18, 7),
		"optional_survivor_goal": 4,
		"deployment_limit": 5,
		"cursor_cell": Vector2i(3, 10),
		"status_text": "第 6 关：采石渡口。先踩桥头、浅滩和码头，别让过江这口气断在水口。",
		"opening_log": "采石先踩的不是一面旗，而是桥头、浅滩和码头这三层渡口。脚不过江，手里有粮也还是守在这一岸；只有先稳桥头，再借浅滩前压，义军才真有渡江资格。",
		"units": [
			{"id": 1, "name": "朱元璋", "faction": "player", "class_id": "zhu_commander", "innate_skill": "hongwu_rule", "level": 3, "exp": 0, "pos": Vector2i(3, 10), "hp": 28, "max_hp": 28, "attack": 10, "defense": 6, "move": 4, "items": {"dry_ration": 1}, "equipment": {"weapon": "plain_blade", "armor": "cloth_armor"}, "leader": true, "boss": false},
			{"id": 2, "name": "汤和", "faction": "player", "class_id": "infantry", "innate_skill": "iron_wall", "level": 2, "exp": 0, "pos": Vector2i(4, 11), "hp": 28, "max_hp": 28, "attack": 10, "defense": 6, "move": 4, "items": {"dry_ration": 1}, "equipment": {"weapon": "plain_blade", "armor": "cloth_armor"}, "leader": false, "boss": false},
			{"id": 3, "name": "徐达", "faction": "player", "class_id": "cavalry", "innate_skill": "break_array", "level": 2, "exp": 0, "pos": Vector2i(3, 8), "hp": 30, "max_hp": 30, "attack": 11, "defense": 5, "move": 5, "items": {"dry_ration": 1}, "equipment": {"weapon": "militia_spear", "armor": "cloth_armor"}, "leader": false, "boss": false},
			{"id": 4, "name": "常遇春", "faction": "player", "class_id": "archer", "innate_skill": "wanren_enemy", "level": 2, "exp": 0, "pos": Vector2i(2, 12), "hp": 22, "max_hp": 22, "attack": 9, "defense": 4, "move": 4, "items": {"dry_ration": 1}, "equipment": {"weapon": "hunting_bow"}, "leader": false, "boss": false},
			{"id": 10, "name": "义军枪兵", "faction": "player", "class_id": "spearman", "level": 1, "exp": 0, "pos": Vector2i(5, 9), "hp": 20, "max_hp": 20, "attack": 7, "defense": 4, "move": 3, "items": {"dry_ration": 1}, "equipment": {"weapon": "militia_spear"}, "leader": false, "boss": false},
			{"id": 101, "name": "元兵", "faction": "enemy", "class_id": "infantry", "level": 2, "exp": 0, "pos": Vector2i(12, 8), "hp": 20, "max_hp": 20, "attack": 8, "defense": 4, "move": 3, "leader": false, "boss": false},
			{"id": 102, "name": "元兵", "faction": "enemy", "class_id": "infantry", "level": 2, "exp": 0, "pos": Vector2i(12, 11), "hp": 20, "max_hp": 20, "attack": 8, "defense": 4, "move": 3, "leader": false, "boss": false},
			{"id": 103, "name": "元军弓手", "faction": "enemy", "class_id": "archer", "level": 2, "exp": 0, "pos": Vector2i(15, 6), "hp": 16, "max_hp": 16, "attack": 7, "defense": 3, "move": 3, "equipment": {"weapon": "hunting_bow"}, "leader": false, "boss": false},
			{"id": 104, "name": "元军弓手", "faction": "enemy", "class_id": "archer", "level": 2, "exp": 0, "pos": Vector2i(15, 10), "hp": 16, "max_hp": 16, "attack": 7, "defense": 3, "move": 3, "equipment": {"weapon": "hunting_bow"}, "leader": false, "boss": false},
			{"id": 105, "name": "元军骑哨", "faction": "enemy", "class_id": "cavalry", "level": 2, "exp": 0, "pos": Vector2i(16, 12), "hp": 22, "max_hp": 22, "attack": 9, "defense": 4, "move": 5, "equipment": {"weapon": "militia_spear"}, "leader": false, "boss": false},
			{"id": 199, "name": "渡口守将", "faction": "enemy", "class_id": "commander", "level": 3, "exp": 0, "pos": Vector2i(18, 7), "hp": 34, "max_hp": 34, "attack": 10, "defense": 6, "move": 3, "leader": false, "boss": true},
		],
		"reserve_units": [
			{"id": 11, "name": "义军弓手", "faction": "player", "class_id": "archer", "level": 1, "exp": 0, "pos": Vector2i(2, 9), "hp": 16, "max_hp": 16, "attack": 6, "defense": 2, "move": 3, "items": {"dry_ration": 1}, "equipment": {"weapon": "hunting_bow"}, "leader": false, "boss": false},
		],
	},
	7: {
		"has_flags": true,
		"player_flag_cell": Vector2i(3, 9),
		"enemy_flag_cell": Vector2i(18, 8),
		"optional_survivor_goal": 4,
		"deployment_limit": 5,
		"cursor_cell": Vector2i(3, 9),
		"status_text": "第 7 关：集庆城外。先清墙头、贴门道，续住墙下那口攻城气。",
		"opening_log": "集庆先开的不是城门名头，而是护城河、门道和墙下那口攻城气。谁在河边散成一团，谁就会被墙头压住；只有先清墙头、再贴门道，这座大城才会真露出门缝。",
		"units": [
			{"id": 1, "name": "朱元璋", "faction": "player", "class_id": "zhu_commander", "innate_skill": "hongwu_rule", "level": 4, "exp": 0, "pos": Vector2i(3, 9), "hp": 30, "max_hp": 30, "attack": 11, "defense": 7, "move": 4, "items": {"dry_ration": 1}, "equipment": {"weapon": "plain_blade", "armor": "cloth_armor"}, "leader": true, "boss": false},
			{"id": 2, "name": "汤和", "faction": "player", "class_id": "infantry", "innate_skill": "iron_wall", "level": 3, "exp": 0, "pos": Vector2i(4, 10), "hp": 30, "max_hp": 30, "attack": 11, "defense": 7, "move": 4, "items": {"dry_ration": 1}, "equipment": {"weapon": "plain_blade", "armor": "cloth_armor"}, "leader": false, "boss": false},
			{"id": 3, "name": "徐达", "faction": "player", "class_id": "cavalry", "innate_skill": "break_array", "level": 3, "exp": 0, "pos": Vector2i(3, 7), "hp": 32, "max_hp": 32, "attack": 12, "defense": 6, "move": 5, "items": {"dry_ration": 1}, "equipment": {"weapon": "militia_spear", "armor": "cloth_armor"}, "leader": false, "boss": false},
			{"id": 4, "name": "常遇春", "faction": "player", "class_id": "archer", "innate_skill": "wanren_enemy", "level": 3, "exp": 0, "pos": Vector2i(2, 11), "hp": 24, "max_hp": 24, "attack": 10, "defense": 5, "move": 4, "items": {"dry_ration": 1}, "equipment": {"weapon": "hunting_bow"}, "leader": false, "boss": false},
			{"id": 10, "name": "义军枪兵", "faction": "player", "class_id": "spearman", "level": 2, "exp": 0, "pos": Vector2i(5, 8), "hp": 22, "max_hp": 22, "attack": 8, "defense": 5, "move": 3, "items": {"dry_ration": 1}, "equipment": {"weapon": "militia_spear"}, "leader": false, "boss": false},
			{"id": 101, "name": "城外元兵", "faction": "enemy", "class_id": "infantry", "level": 3, "exp": 0, "pos": Vector2i(12, 7), "hp": 22, "max_hp": 22, "attack": 9, "defense": 5, "move": 3, "leader": false, "boss": false},
			{"id": 102, "name": "城外元兵", "faction": "enemy", "class_id": "infantry", "level": 3, "exp": 0, "pos": Vector2i(12, 10), "hp": 22, "max_hp": 22, "attack": 9, "defense": 5, "move": 3, "leader": false, "boss": false},
			{"id": 103, "name": "城墙弓手", "faction": "enemy", "class_id": "archer", "level": 3, "exp": 0, "pos": Vector2i(16, 6), "hp": 18, "max_hp": 18, "attack": 8, "defense": 4, "move": 3, "equipment": {"weapon": "hunting_bow"}, "leader": false, "boss": false},
			{"id": 104, "name": "城墙弓手", "faction": "enemy", "class_id": "archer", "level": 3, "exp": 0, "pos": Vector2i(16, 10), "hp": 18, "max_hp": 18, "attack": 8, "defense": 4, "move": 3, "equipment": {"weapon": "hunting_bow"}, "leader": false, "boss": false},
			{"id": 105, "name": "城门骑哨", "faction": "enemy", "class_id": "cavalry", "level": 3, "exp": 0, "pos": Vector2i(14, 12), "hp": 24, "max_hp": 24, "attack": 10, "defense": 5, "move": 5, "equipment": {"weapon": "militia_spear"}, "leader": false, "boss": false},
			{"id": 199, "name": "城门守将", "faction": "enemy", "class_id": "commander", "level": 4, "exp": 0, "pos": Vector2i(18, 8), "hp": 36, "max_hp": 36, "attack": 11, "defense": 7, "move": 3, "leader": false, "boss": true},
		],
		"reserve_units": [
			{"id": 11, "name": "义军弓手", "faction": "player", "class_id": "archer", "level": 2, "exp": 0, "pos": Vector2i(2, 8), "hp": 18, "max_hp": 18, "attack": 7, "defense": 3, "move": 3, "items": {"dry_ration": 1}, "equipment": {"weapon": "hunting_bow"}, "leader": false, "boss": false},
		],
	},
	8: {
		"has_flags": true,
		"player_flag_cell": Vector2i(3, 10),
		"enemy_flag_cell": Vector2i(18, 8),
		"optional_survivor_goal": 5,
		"deployment_limit": 6,
		"cursor_cell": Vector2i(3, 10),
		"status_text": "第 8 关：应天安民。先镇府衙、主街和街巷军纪，别让城心再乱起来。",
		"opening_log": "应天先稳的不是一条街，而是府衙、主街和街巷里那口城心气。只有先把府衙镇住、把街口军纪立住，老百姓才敢信这支军能治城。",
		"units": [
			{"id": 1, "name": "朱元璋", "faction": "player", "class_id": "zhu_commander", "innate_skill": "hongwu_rule", "level": 4, "exp": 0, "pos": Vector2i(3, 10), "hp": 30, "max_hp": 30, "attack": 11, "defense": 7, "move": 4, "items": {"dry_ration": 1}, "equipment": {"weapon": "plain_blade", "armor": "cloth_armor"}, "leader": true, "boss": false},
			{"id": 2, "name": "汤和", "faction": "player", "class_id": "infantry", "innate_skill": "iron_wall", "level": 3, "exp": 0, "pos": Vector2i(4, 11), "hp": 30, "max_hp": 30, "attack": 11, "defense": 7, "move": 4, "items": {"dry_ration": 1}, "equipment": {"weapon": "plain_blade", "armor": "cloth_armor"}, "leader": false, "boss": false},
			{"id": 3, "name": "徐达", "faction": "player", "class_id": "cavalry", "innate_skill": "break_array", "level": 3, "exp": 0, "pos": Vector2i(3, 8), "hp": 32, "max_hp": 32, "attack": 12, "defense": 6, "move": 5, "items": {"dry_ration": 1}, "equipment": {"weapon": "militia_spear", "armor": "cloth_armor"}, "leader": false, "boss": false},
			{"id": 4, "name": "常遇春", "faction": "player", "class_id": "archer", "innate_skill": "wanren_enemy", "level": 3, "exp": 0, "pos": Vector2i(2, 12), "hp": 24, "max_hp": 24, "attack": 10, "defense": 5, "move": 4, "items": {"dry_ration": 1}, "equipment": {"weapon": "hunting_bow"}, "leader": false, "boss": false},
			{"id": 10, "name": "义军枪兵", "faction": "player", "class_id": "spearman", "level": 2, "exp": 0, "pos": Vector2i(5, 9), "hp": 22, "max_hp": 22, "attack": 8, "defense": 5, "move": 3, "items": {"dry_ration": 1}, "equipment": {"weapon": "militia_spear"}, "leader": false, "boss": false},
			{"id": 11, "name": "义军弓手", "faction": "player", "class_id": "archer", "level": 2, "exp": 0, "pos": Vector2i(2, 8), "hp": 18, "max_hp": 18, "attack": 7, "defense": 3, "move": 3, "items": {"dry_ration": 1}, "equipment": {"weapon": "hunting_bow"}, "leader": false, "boss": false},
			{"id": 101, "name": "残元兵", "faction": "enemy", "class_id": "infantry", "level": 3, "exp": 0, "pos": Vector2i(12, 8), "hp": 22, "max_hp": 22, "attack": 9, "defense": 5, "move": 3, "leader": false, "boss": false},
			{"id": 102, "name": "残元兵", "faction": "enemy", "class_id": "infantry", "level": 3, "exp": 0, "pos": Vector2i(12, 11), "hp": 22, "max_hp": 22, "attack": 9, "defense": 5, "move": 3, "leader": false, "boss": false},
			{"id": 103, "name": "府衙弓手", "faction": "enemy", "class_id": "archer", "level": 3, "exp": 0, "pos": Vector2i(15, 7), "hp": 18, "max_hp": 18, "attack": 8, "defense": 4, "move": 3, "equipment": {"weapon": "hunting_bow"}, "leader": false, "boss": false},
			{"id": 104, "name": "府衙弓手", "faction": "enemy", "class_id": "archer", "level": 3, "exp": 0, "pos": Vector2i(15, 11), "hp": 18, "max_hp": 18, "attack": 8, "defense": 4, "move": 3, "equipment": {"weapon": "hunting_bow"}, "leader": false, "boss": false},
			{"id": 105, "name": "残元骑哨", "faction": "enemy", "class_id": "cavalry", "level": 3, "exp": 0, "pos": Vector2i(16, 13), "hp": 24, "max_hp": 24, "attack": 10, "defense": 5, "move": 5, "equipment": {"weapon": "militia_spear"}, "leader": false, "boss": false},
			{"id": 199, "name": "残元都尉", "faction": "enemy", "class_id": "commander", "level": 4, "exp": 0, "pos": Vector2i(18, 8), "hp": 38, "max_hp": 38, "attack": 11, "defense": 7, "move": 3, "leader": false, "boss": true},
		],
	},
	9: {
		"has_flags": true,
		"player_flag_cell": Vector2i(5, 9),
		"enemy_flag_cell": Vector2i(18, 9),
		"optional_survivor_goal": 5,
		"deployment_limit": 6,
		"cursor_cell": Vector2i(5, 9),
		"status_text": "第 9 关：应天整军。先守军府、校场和营舍秩序，别让蓝旗后头的号令断掉。",
		"opening_log": "应天整军先守的不是一面蓝旗，而是军府、校场和营舍这一整口秩序。蓝旗能守一时，规矩得一路压进营舍；只有让号令不断、两翼不乱，这支军才算真立下法度。",
		"units": [
			{"id": 1, "name": "朱元璋", "faction": "player", "class_id": "zhu_commander", "innate_skill": "hongwu_rule", "level": 4, "exp": 0, "pos": Vector2i(5, 9), "hp": 30, "max_hp": 30, "attack": 11, "defense": 7, "move": 4, "items": {"dry_ration": 1}, "equipment": {"weapon": "plain_blade", "armor": "cloth_armor"}, "leader": true, "boss": false},
			{"id": 2, "name": "汤和", "faction": "player", "class_id": "infantry", "innate_skill": "iron_wall", "level": 3, "exp": 0, "pos": Vector2i(5, 11), "hp": 30, "max_hp": 30, "attack": 11, "defense": 7, "move": 4, "items": {"dry_ration": 1}, "equipment": {"weapon": "plain_blade", "armor": "cloth_armor"}, "leader": false, "boss": false},
			{"id": 3, "name": "徐达", "faction": "player", "class_id": "cavalry", "innate_skill": "break_array", "level": 3, "exp": 0, "pos": Vector2i(4, 8), "hp": 32, "max_hp": 32, "attack": 12, "defense": 6, "move": 5, "items": {"dry_ration": 1}, "equipment": {"weapon": "militia_spear", "armor": "cloth_armor"}, "leader": false, "boss": false},
			{"id": 4, "name": "常遇春", "faction": "player", "class_id": "archer", "innate_skill": "wanren_enemy", "level": 3, "exp": 0, "pos": Vector2i(4, 12), "hp": 24, "max_hp": 24, "attack": 10, "defense": 5, "move": 4, "items": {"dry_ration": 1}, "equipment": {"weapon": "hunting_bow"}, "leader": false, "boss": false},
			{"id": 10, "name": "义军枪兵", "faction": "player", "class_id": "spearman", "level": 2, "exp": 0, "pos": Vector2i(6, 8), "hp": 22, "max_hp": 22, "attack": 8, "defense": 5, "move": 3, "items": {"dry_ration": 1}, "equipment": {"weapon": "militia_spear"}, "leader": false, "boss": false},
			{"id": 11, "name": "义军弓手", "faction": "player", "class_id": "archer", "level": 2, "exp": 0, "pos": Vector2i(6, 12), "hp": 18, "max_hp": 18, "attack": 7, "defense": 3, "move": 3, "items": {"dry_ration": 1}, "equipment": {"weapon": "hunting_bow"}, "leader": false, "boss": false},
			{"id": 101, "name": "残部步兵", "faction": "enemy", "class_id": "infantry", "level": 3, "exp": 0, "pos": Vector2i(13, 7), "hp": 22, "max_hp": 22, "attack": 9, "defense": 5, "move": 3, "leader": false, "boss": false},
			{"id": 102, "name": "残部步兵", "faction": "enemy", "class_id": "infantry", "level": 3, "exp": 0, "pos": Vector2i(13, 11), "hp": 22, "max_hp": 22, "attack": 9, "defense": 5, "move": 3, "leader": false, "boss": false},
			{"id": 103, "name": "残部弓手", "faction": "enemy", "class_id": "archer", "level": 3, "exp": 0, "pos": Vector2i(15, 6), "hp": 18, "max_hp": 18, "attack": 8, "defense": 4, "move": 3, "equipment": {"weapon": "hunting_bow"}, "leader": false, "boss": false},
			{"id": 104, "name": "残部弓手", "faction": "enemy", "class_id": "archer", "level": 3, "exp": 0, "pos": Vector2i(15, 12), "hp": 18, "max_hp": 18, "attack": 8, "defense": 4, "move": 3, "equipment": {"weapon": "hunting_bow"}, "leader": false, "boss": false},
			{"id": 105, "name": "残部骑哨", "faction": "enemy", "class_id": "cavalry", "level": 3, "exp": 0, "pos": Vector2i(17, 13), "hp": 24, "max_hp": 24, "attack": 10, "defense": 5, "move": 5, "equipment": {"weapon": "militia_spear"}, "leader": false, "boss": false},
			{"id": 199, "name": "残部统领", "faction": "enemy", "class_id": "commander", "level": 4, "exp": 0, "pos": Vector2i(18, 9), "hp": 38, "max_hp": 38, "attack": 11, "defense": 7, "move": 3, "leader": false, "boss": true},
		],
	},
	10: {
		"has_flags": true,
		"player_flag_cell": Vector2i(3, 10),
		"enemy_flag_cell": Vector2i(18, 8),
		"optional_survivor_goal": 5,
		"deployment_limit": 6,
		"cursor_cell": Vector2i(3, 10),
		"status_text": "第 10 关：龙湾设伏。先别硬拼，把陈军送进水湾，再借伏兵林和侧腰一口收死。",
		"opening_log": "龙湾先不是硬拼，而是把陈军送进芦苇水湾，再借伏兵林和侧腰一口收死。正面若先亮刀，这场设伏就白布了。",
		"units": [
			{"id": 1, "name": "朱元璋", "faction": "player", "class_id": "zhu_commander", "innate_skill": "hongwu_rule", "level": 5, "exp": 0, "pos": Vector2i(3, 10), "hp": 32, "max_hp": 32, "attack": 12, "defense": 8, "move": 4, "items": {"dry_ration": 1}, "equipment": {"weapon": "plain_blade", "armor": "cloth_armor"}, "leader": true, "boss": false},
			{"id": 2, "name": "汤和", "faction": "player", "class_id": "infantry", "innate_skill": "iron_wall", "level": 4, "exp": 0, "pos": Vector2i(4, 11), "hp": 32, "max_hp": 32, "attack": 12, "defense": 8, "move": 4, "items": {"dry_ration": 1}, "equipment": {"weapon": "plain_blade", "armor": "cloth_armor"}, "leader": false, "boss": false},
			{"id": 3, "name": "徐达", "faction": "player", "class_id": "cavalry", "innate_skill": "break_array", "level": 4, "exp": 0, "pos": Vector2i(3, 8), "hp": 34, "max_hp": 34, "attack": 13, "defense": 7, "move": 5, "items": {"dry_ration": 1}, "equipment": {"weapon": "militia_spear", "armor": "cloth_armor"}, "leader": false, "boss": false},
			{"id": 4, "name": "常遇春", "faction": "player", "class_id": "archer", "innate_skill": "wanren_enemy", "level": 4, "exp": 0, "pos": Vector2i(2, 12), "hp": 26, "max_hp": 26, "attack": 11, "defense": 6, "move": 4, "items": {"dry_ration": 1}, "equipment": {"weapon": "hunting_bow"}, "leader": false, "boss": false},
			{"id": 10, "name": "义军枪兵", "faction": "player", "class_id": "spearman", "level": 3, "exp": 0, "pos": Vector2i(5, 9), "hp": 24, "max_hp": 24, "attack": 9, "defense": 6, "move": 3, "items": {"dry_ration": 1}, "equipment": {"weapon": "militia_spear"}, "leader": false, "boss": false},
			{"id": 11, "name": "义军弓手", "faction": "player", "class_id": "archer", "level": 3, "exp": 0, "pos": Vector2i(5, 12), "hp": 20, "max_hp": 20, "attack": 8, "defense": 4, "move": 3, "items": {"dry_ration": 1}, "equipment": {"weapon": "hunting_bow"}, "leader": false, "boss": false},
			{"id": 101, "name": "陈军水卒", "faction": "enemy", "class_id": "infantry", "level": 4, "exp": 0, "pos": Vector2i(12, 8), "hp": 24, "max_hp": 24, "attack": 10, "defense": 6, "move": 3, "leader": false, "boss": false},
			{"id": 102, "name": "陈军水卒", "faction": "enemy", "class_id": "infantry", "level": 4, "exp": 0, "pos": Vector2i(12, 11), "hp": 24, "max_hp": 24, "attack": 10, "defense": 6, "move": 3, "leader": false, "boss": false},
			{"id": 103, "name": "水寨弓手", "faction": "enemy", "class_id": "archer", "level": 4, "exp": 0, "pos": Vector2i(15, 7), "hp": 20, "max_hp": 20, "attack": 9, "defense": 5, "move": 3, "equipment": {"weapon": "hunting_bow"}, "leader": false, "boss": false},
			{"id": 104, "name": "水寨弓手", "faction": "enemy", "class_id": "archer", "level": 4, "exp": 0, "pos": Vector2i(15, 11), "hp": 20, "max_hp": 20, "attack": 9, "defense": 5, "move": 3, "equipment": {"weapon": "hunting_bow"}, "leader": false, "boss": false},
			{"id": 105, "name": "陈军骑哨", "faction": "enemy", "class_id": "cavalry", "level": 4, "exp": 0, "pos": Vector2i(14, 13), "hp": 26, "max_hp": 26, "attack": 11, "defense": 6, "move": 5, "equipment": {"weapon": "militia_spear"}, "leader": false, "boss": false},
			{"id": 106, "name": "水寨护卫", "faction": "enemy", "class_id": "spearman", "level": 4, "exp": 0, "pos": Vector2i(17, 9), "hp": 26, "max_hp": 26, "attack": 10, "defense": 7, "move": 3, "equipment": {"weapon": "militia_spear"}, "leader": false, "boss": false},
			{"id": 199, "name": "陈军先锋", "faction": "enemy", "class_id": "commander", "level": 5, "exp": 0, "pos": Vector2i(18, 8), "hp": 42, "max_hp": 42, "attack": 12, "defense": 8, "move": 3, "leader": false, "boss": true},
		],
		"reserve_units": [
			{"id": 12, "name": "义军", "faction": "player", "class_id": "militia", "level": 3, "exp": 0, "pos": Vector2i(2, 9), "hp": 22, "max_hp": 22, "attack": 8, "defense": 5, "move": 3, "items": {"dry_ration": 1}, "equipment": {"weapon": "plain_blade"}, "leader": false, "boss": false},
		],
	},
	11: {
		"has_flags": true,
		"player_flag_cell": Vector2i(5, 10),
		"enemy_flag_cell": Vector2i(18, 10),
		"optional_survivor_goal": 5,
		"deployment_limit": 6,
		"cursor_cell": Vector2i(5, 10),
		"status_text": "第 11 关：洪都驰援。先守桥口、湖汊、城心三口气，别让陈军顺水灌进门楼。",
		"opening_log": "洪都先守的不是一座门楼，而是桥口、湖汊、城心这三口气。哪一口先漏，陈军就会顺着水网灌进城里。",
		"units": [
			{"id": 5, "name": "朱文正", "faction": "player", "class_id": "commander", "level": 5, "exp": 0, "pos": Vector2i(5, 10), "hp": 34, "max_hp": 34, "attack": 12, "defense": 9, "move": 4, "items": {"dry_ration": 1}, "equipment": {"weapon": "plain_blade", "armor": "cloth_armor"}, "leader": true, "boss": false},
			{"id": 6, "name": "邓愈", "faction": "player", "class_id": "infantry", "level": 4, "exp": 0, "pos": Vector2i(5, 12), "hp": 32, "max_hp": 32, "attack": 12, "defense": 8, "move": 4, "items": {"dry_ration": 1}, "equipment": {"weapon": "plain_blade", "armor": "cloth_armor"}, "leader": false, "boss": false},
			{"id": 7, "name": "赵德胜", "faction": "player", "class_id": "spearman", "level": 4, "exp": 0, "pos": Vector2i(4, 9), "hp": 30, "max_hp": 30, "attack": 12, "defense": 8, "move": 3, "items": {"dry_ration": 1}, "equipment": {"weapon": "militia_spear", "armor": "cloth_armor"}, "leader": false, "boss": false, "npc": true},
			{"id": 8, "name": "薛显", "faction": "player", "class_id": "cavalry", "level": 4, "exp": 0, "pos": Vector2i(4, 13), "hp": 32, "max_hp": 32, "attack": 12, "defense": 7, "move": 5, "items": {"dry_ration": 1}, "equipment": {"weapon": "militia_spear", "armor": "cloth_armor"}, "leader": false, "boss": false, "npc": true},
			{"id": 10, "name": "义军枪兵", "faction": "player", "class_id": "spearman", "level": 3, "exp": 0, "pos": Vector2i(6, 9), "hp": 24, "max_hp": 24, "attack": 9, "defense": 6, "move": 3, "items": {"dry_ration": 1}, "equipment": {"weapon": "militia_spear"}, "leader": false, "boss": false},
			{"id": 11, "name": "义军弓手", "faction": "player", "class_id": "archer", "level": 3, "exp": 0, "pos": Vector2i(6, 13), "hp": 20, "max_hp": 20, "attack": 8, "defense": 4, "move": 3, "items": {"dry_ration": 1}, "equipment": {"weapon": "hunting_bow"}, "leader": false, "boss": false},
			{"id": 101, "name": "陈军水卒", "faction": "enemy", "class_id": "infantry", "level": 4, "exp": 0, "pos": Vector2i(12, 8), "hp": 24, "max_hp": 24, "attack": 10, "defense": 6, "move": 3, "leader": false, "boss": false},
			{"id": 102, "name": "陈军水卒", "faction": "enemy", "class_id": "infantry", "level": 4, "exp": 0, "pos": Vector2i(13, 12), "hp": 24, "max_hp": 24, "attack": 10, "defense": 6, "move": 3, "leader": false, "boss": false},
			{"id": 103, "name": "陈军弓手", "faction": "enemy", "class_id": "archer", "level": 4, "exp": 0, "pos": Vector2i(15, 7), "hp": 20, "max_hp": 20, "attack": 9, "defense": 5, "move": 3, "equipment": {"weapon": "hunting_bow"}, "leader": false, "boss": false},
			{"id": 104, "name": "陈军弓手", "faction": "enemy", "class_id": "archer", "level": 4, "exp": 0, "pos": Vector2i(15, 13), "hp": 20, "max_hp": 20, "attack": 9, "defense": 5, "move": 3, "equipment": {"weapon": "hunting_bow"}, "leader": false, "boss": false},
			{"id": 105, "name": "陈军骑哨", "faction": "enemy", "class_id": "cavalry", "level": 4, "exp": 0, "pos": Vector2i(16, 10), "hp": 26, "max_hp": 26, "attack": 11, "defense": 6, "move": 5, "equipment": {"weapon": "militia_spear"}, "leader": false, "boss": false},
			{"id": 106, "name": "攻城护卫", "faction": "enemy", "class_id": "spearman", "level": 4, "exp": 0, "pos": Vector2i(17, 11), "hp": 26, "max_hp": 26, "attack": 10, "defense": 7, "move": 3, "equipment": {"weapon": "militia_spear"}, "leader": false, "boss": false},
			{"id": 199, "name": "陈军都督", "faction": "enemy", "class_id": "commander", "level": 5, "exp": 0, "pos": Vector2i(18, 10), "hp": 44, "max_hp": 44, "attack": 12, "defense": 8, "move": 3, "leader": false, "boss": true},
		],
		"reserve_units": [
			{"id": 12, "name": "义军", "faction": "player", "class_id": "militia", "level": 3, "exp": 0, "pos": Vector2i(4, 11), "hp": 22, "max_hp": 22, "attack": 8, "defense": 5, "move": 3, "items": {"dry_ration": 1}, "equipment": {"weapon": "plain_blade"}, "leader": false, "boss": false},
		],
	},
	12: {
		"has_flags": true,
		"player_flag_cell": Vector2i(3, 9),
		"enemy_flag_cell": Vector2i(18, 9),
		"optional_survivor_goal": 5,
		"deployment_limit": 6,
		"cursor_cell": Vector2i(3, 9),
		"status_text": "第 12 关：鄱阳湖决战。先让廖永忠压住侧水道，再把焦立的火龙枪和火攻送到陈友谅脸前。",
		"opening_log": "鄱阳湖先争的不是斩将，而是廖永忠能否压住侧水道，好让焦立的火龙枪贴到陈友谅旗舰前。",
		"units": [
			{"id": 1, "name": "朱元璋", "faction": "player", "class_id": "zhu_commander", "innate_skill": "hongwu_rule", "level": 6, "exp": 0, "pos": Vector2i(3, 9), "hp": 34, "max_hp": 34, "attack": 13, "defense": 9, "move": 4, "items": {"dry_ration": 1}, "equipment": {"weapon": "plain_blade", "armor": "cloth_armor"}, "leader": true, "boss": false},
			{"id": 2, "name": "汤和", "faction": "player", "class_id": "infantry", "innate_skill": "iron_wall", "level": 5, "exp": 0, "pos": Vector2i(4, 11), "hp": 34, "max_hp": 34, "attack": 13, "defense": 9, "move": 4, "items": {"dry_ration": 1}, "equipment": {"weapon": "plain_blade", "armor": "cloth_armor"}, "leader": false, "boss": false},
			{"id": 3, "name": "徐达", "faction": "player", "class_id": "cavalry", "innate_skill": "break_array", "level": 5, "exp": 0, "pos": Vector2i(4, 7), "hp": 36, "max_hp": 36, "attack": 14, "defense": 8, "move": 5, "items": {"dry_ration": 1}, "equipment": {"weapon": "militia_spear", "armor": "cloth_armor"}, "leader": false, "boss": false},
			{"id": 4, "name": "常遇春", "faction": "player", "class_id": "archer", "innate_skill": "wanren_enemy", "level": 5, "exp": 0, "pos": Vector2i(2, 12), "hp": 28, "max_hp": 28, "attack": 12, "defense": 7, "move": 4, "items": {"dry_ration": 1}, "equipment": {"weapon": "hunting_bow"}, "leader": false, "boss": false},
			{"id": 6, "name": "邓愈", "faction": "player", "class_id": "infantry", "level": 5, "exp": 0, "pos": Vector2i(3, 10), "hp": 34, "max_hp": 34, "attack": 13, "defense": 9, "move": 4, "items": {"dry_ration": 1}, "equipment": {"weapon": "plain_blade", "armor": "cloth_armor"}, "leader": false, "boss": false},
			{"id": 7, "name": "廖永忠", "faction": "player", "class_id": "navy", "level": 5, "exp": 0, "pos": Vector2i(5, 12), "hp": 30, "max_hp": 30, "attack": 12, "defense": 8, "move": 4, "items": {"dry_ration": 1}, "equipment": {"weapon": "militia_spear"}, "leader": false, "boss": false},
			{"id": 8, "name": "俞通海", "faction": "player", "class_id": "navy", "level": 5, "exp": 0, "pos": Vector2i(2, 7), "hp": 30, "max_hp": 30, "attack": 11, "defense": 8, "move": 4, "equipment": {"weapon": "plain_blade", "armor": "cloth_armor"}, "leader": false, "boss": false, "npc": true},
			{"id": 9, "name": "焦立", "faction": "player", "class_id": "firearm", "level": 4, "exp": 0, "pos": Vector2i(5, 9), "hp": 22, "max_hp": 22, "attack": 12, "defense": 5, "move": 3, "equipment": {"weapon": "hand_cannon"}, "leader": false, "boss": false, "npc": true},
			{"id": 101, "name": "陈军水卒", "faction": "enemy", "class_id": "infantry", "level": 5, "exp": 0, "pos": Vector2i(12, 8), "hp": 26, "max_hp": 26, "attack": 11, "defense": 7, "move": 3, "leader": false, "boss": false},
			{"id": 102, "name": "陈军水卒", "faction": "enemy", "class_id": "infantry", "level": 5, "exp": 0, "pos": Vector2i(12, 12), "hp": 26, "max_hp": 26, "attack": 11, "defense": 7, "move": 3, "leader": false, "boss": false},
			{"id": 103, "name": "楼船弓手", "faction": "enemy", "class_id": "archer", "level": 5, "exp": 0, "pos": Vector2i(15, 7), "hp": 22, "max_hp": 22, "attack": 10, "defense": 6, "move": 3, "equipment": {"weapon": "hunting_bow"}, "leader": false, "boss": false},
			{"id": 104, "name": "楼船弓手", "faction": "enemy", "class_id": "archer", "level": 5, "exp": 0, "pos": Vector2i(15, 12), "hp": 22, "max_hp": 22, "attack": 10, "defense": 6, "move": 3, "equipment": {"weapon": "hunting_bow"}, "leader": false, "boss": false},
			{"id": 105, "name": "陈军火船", "faction": "enemy", "class_id": "cavalry", "level": 5, "exp": 0, "pos": Vector2i(16, 10), "hp": 28, "max_hp": 28, "attack": 12, "defense": 6, "move": 5, "equipment": {"weapon": "militia_spear"}, "leader": false, "boss": false},
			{"id": 106, "name": "陈友仁", "faction": "enemy", "class_id": "commander", "level": 5, "exp": 0, "pos": Vector2i(17, 8), "hp": 38, "max_hp": 38, "attack": 12, "defense": 8, "move": 3, "leader": false, "boss": false},
			{"id": 199, "name": "陈友谅", "faction": "enemy", "class_id": "commander", "level": 6, "exp": 0, "pos": Vector2i(18, 9), "hp": 48, "max_hp": 48, "attack": 14, "defense": 9, "move": 3, "leader": false, "boss": true},
		],
		"reserve_units": [
			{"id": 10, "name": "义军枪兵", "faction": "player", "class_id": "spearman", "level": 4, "exp": 0, "pos": Vector2i(4, 12), "hp": 26, "max_hp": 26, "attack": 10, "defense": 7, "move": 3, "items": {"dry_ration": 1}, "equipment": {"weapon": "militia_spear"}, "leader": false, "boss": false},
		],
	},
	13: {
		"has_flags": true,
		"player_flag_cell": Vector2i(3, 9),
		"enemy_flag_cell": Vector2i(18, 9),
		"optional_survivor_goal": 5,
		"deployment_limit": 6,
		"cursor_cell": Vector2i(3, 9),
		"status_text": "第 13 关：平江之战。先夺十字主街，别在府衙名头前被深城夹墙耗死。",
		"opening_log": "平江先夺的不是府衙名头，而是城门后的十字主街。主街不稳，再多兵也只会被深墙夹城一层层磨碎。",
		"units": [
			{"id": 1, "name": "朱元璋", "faction": "player", "class_id": "zhu_commander", "innate_skill": "hongwu_rule", "level": 8, "exp": 0, "pos": Vector2i(3, 9), "hp": 38, "max_hp": 38, "attack": 15, "defense": 11, "move": 4, "items": {"dry_ration": 1}, "equipment": {"weapon": "plain_blade", "armor": "cloth_armor"}, "leader": true, "boss": false},
			{"id": 2, "name": "汤和", "faction": "player", "class_id": "infantry", "innate_skill": "iron_wall", "level": 6, "exp": 0, "pos": Vector2i(3, 11), "hp": 36, "max_hp": 36, "attack": 14, "defense": 10, "move": 4, "items": {"dry_ration": 1}, "equipment": {"weapon": "plain_blade", "armor": "cloth_armor"}, "leader": false, "boss": false},
			{"id": 3, "name": "徐达", "faction": "player", "class_id": "cavalry", "innate_skill": "break_array", "level": 7, "exp": 0, "pos": Vector2i(3, 7), "hp": 40, "max_hp": 40, "attack": 16, "defense": 10, "move": 5, "items": {"dry_ration": 1}, "equipment": {"weapon": "militia_spear", "armor": "cloth_armor"}, "leader": false, "boss": false},
			{"id": 4, "name": "常遇春", "faction": "player", "class_id": "archer", "innate_skill": "wanren_enemy", "level": 7, "exp": 0, "pos": Vector2i(2, 10), "hp": 32, "max_hp": 32, "attack": 14, "defense": 9, "move": 4, "items": {"dry_ration": 1}, "equipment": {"weapon": "hunting_bow"}, "leader": false, "boss": false},
			{"id": 6, "name": "邓愈", "faction": "player", "class_id": "infantry", "level": 6, "exp": 0, "pos": Vector2i(5, 9), "hp": 36, "max_hp": 36, "attack": 14, "defense": 10, "move": 4, "items": {"dry_ration": 1}, "equipment": {"weapon": "plain_blade", "armor": "cloth_armor"}, "leader": false, "boss": false},
			{"id": 10, "name": "义军枪兵", "faction": "player", "class_id": "spearman", "level": 5, "exp": 0, "pos": Vector2i(4, 8), "hp": 28, "max_hp": 28, "attack": 11, "defense": 8, "move": 3, "items": {"dry_ration": 1}, "equipment": {"weapon": "militia_spear"}, "leader": false, "boss": false},
			{"id": 101, "name": "张军近卫", "faction": "enemy", "class_id": "infantry", "level": 6, "exp": 0, "pos": Vector2i(10, 8), "hp": 28, "max_hp": 28, "attack": 12, "defense": 8, "move": 3, "leader": false, "boss": false},
			{"id": 102, "name": "张军近卫", "faction": "enemy", "class_id": "infantry", "level": 6, "exp": 0, "pos": Vector2i(10, 10), "hp": 28, "max_hp": 28, "attack": 12, "defense": 8, "move": 3, "leader": false, "boss": false},
			{"id": 103, "name": "城墙弓手", "faction": "enemy", "class_id": "archer", "level": 6, "exp": 0, "pos": Vector2i(13, 6), "hp": 24, "max_hp": 24, "attack": 11, "defense": 7, "move": 3, "equipment": {"weapon": "hunting_bow"}, "leader": false, "boss": false},
			{"id": 104, "name": "城墙弓手", "faction": "enemy", "class_id": "archer", "level": 6, "exp": 0, "pos": Vector2i(13, 12), "hp": 24, "max_hp": 24, "attack": 11, "defense": 7, "move": 3, "equipment": {"weapon": "hunting_bow"}, "leader": false, "boss": false},
			{"id": 105, "name": "张军骑哨", "faction": "enemy", "class_id": "cavalry", "level": 6, "exp": 0, "pos": Vector2i(15, 13), "hp": 30, "max_hp": 30, "attack": 13, "defense": 8, "move": 5, "equipment": {"weapon": "militia_spear"}, "leader": false, "boss": false},
			{"id": 106, "name": "内城护卫", "faction": "enemy", "class_id": "spearman", "level": 6, "exp": 0, "pos": Vector2i(17, 10), "hp": 32, "max_hp": 32, "attack": 12, "defense": 9, "move": 3, "equipment": {"weapon": "militia_spear"}, "leader": false, "boss": false},
			{"id": 107, "name": "张士信", "faction": "enemy", "class_id": "commander", "level": 6, "exp": 0, "pos": Vector2i(16, 9), "hp": 42, "max_hp": 42, "attack": 14, "defense": 10, "move": 3, "leader": false, "boss": false},
			{"id": 199, "name": "张士诚", "faction": "enemy", "class_id": "commander", "level": 8, "exp": 0, "pos": Vector2i(18, 9), "hp": 50, "max_hp": 50, "attack": 15, "defense": 11, "move": 3, "leader": false, "boss": true},
		],
		"reserve_units": [
			{"id": 11, "name": "义军弓手", "faction": "player", "class_id": "archer", "level": 5, "exp": 0, "pos": Vector2i(2, 9), "hp": 24, "max_hp": 24, "attack": 10, "defense": 6, "move": 3, "items": {"dry_ration": 1}, "equipment": {"weapon": "hunting_bow"}, "leader": false, "boss": false},
		],
	},
	14: {
		"has_flags": true,
		"player_flag_cell": Vector2i(3, 9),
		"enemy_flag_cell": Vector2i(18, 9),
		"optional_survivor_goal": 5,
		"deployment_limit": 6,
		"cursor_cell": Vector2i(3, 9),
		"status_text": "第 14 关：北伐中原。先稳河线与两翼，别让王保保把平野卷起来。",
		"opening_log": "北伐先换的不是一阵胜负，而是河线与两翼的那口中原气。只要让王保保把平野卷起来，前军再硬也会被撕开。",
		"units": [
			{"id": 1, "name": "朱元璋", "faction": "player", "class_id": "zhu_commander", "innate_skill": "hongwu_rule", "level": 9, "exp": 0, "pos": Vector2i(3, 9), "hp": 40, "max_hp": 40, "attack": 16, "defense": 12, "move": 4, "items": {"dry_ration": 1}, "equipment": {"weapon": "plain_blade", "armor": "cloth_armor"}, "leader": true, "boss": false},
			{"id": 2, "name": "汤和", "faction": "player", "class_id": "infantry", "innate_skill": "iron_wall", "level": 7, "exp": 0, "pos": Vector2i(4, 12), "hp": 38, "max_hp": 38, "attack": 15, "defense": 11, "move": 4, "items": {"dry_ration": 1}, "equipment": {"weapon": "plain_blade", "armor": "cloth_armor"}, "leader": false, "boss": false},
			{"id": 3, "name": "徐达", "faction": "player", "class_id": "cavalry", "innate_skill": "break_array", "level": 8, "exp": 0, "pos": Vector2i(3, 8), "hp": 42, "max_hp": 42, "attack": 17, "defense": 11, "move": 5, "items": {"dry_ration": 1}, "equipment": {"weapon": "militia_spear", "armor": "cloth_armor"}, "leader": false, "boss": false},
			{"id": 4, "name": "常遇春", "faction": "player", "class_id": "archer", "innate_skill": "wanren_enemy", "level": 8, "exp": 0, "pos": Vector2i(5, 9), "hp": 34, "max_hp": 34, "attack": 15, "defense": 10, "move": 4, "items": {"dry_ration": 1}, "equipment": {"weapon": "hunting_bow"}, "leader": false, "boss": false},
			{"id": 6, "name": "邓愈", "faction": "player", "class_id": "infantry", "level": 7, "exp": 0, "pos": Vector2i(4, 10), "hp": 38, "max_hp": 38, "attack": 15, "defense": 11, "move": 4, "items": {"dry_ration": 1}, "equipment": {"weapon": "plain_blade", "armor": "cloth_armor"}, "leader": false, "boss": false},
			{"id": 7, "name": "李文忠", "faction": "player", "class_id": "cavalry", "level": 7, "exp": 0, "pos": Vector2i(3, 5), "hp": 36, "max_hp": 36, "attack": 15, "defense": 9, "move": 5, "items": {"dry_ration": 1}, "equipment": {"weapon": "militia_spear"}, "leader": false, "boss": false},
			{"id": 101, "name": "元兵", "faction": "enemy", "class_id": "infantry", "level": 7, "exp": 0, "pos": Vector2i(11, 8), "hp": 30, "max_hp": 30, "attack": 13, "defense": 9, "move": 3, "leader": false, "boss": false},
			{"id": 102, "name": "元兵", "faction": "enemy", "class_id": "infantry", "level": 7, "exp": 0, "pos": Vector2i(11, 10), "hp": 30, "max_hp": 30, "attack": 13, "defense": 9, "move": 3, "leader": false, "boss": false},
			{"id": 103, "name": "元军弓手", "faction": "enemy", "class_id": "archer", "level": 7, "exp": 0, "pos": Vector2i(13, 6), "hp": 26, "max_hp": 26, "attack": 12, "defense": 8, "move": 3, "equipment": {"weapon": "hunting_bow"}, "leader": false, "boss": false},
			{"id": 104, "name": "元军弓手", "faction": "enemy", "class_id": "archer", "level": 7, "exp": 0, "pos": Vector2i(13, 12), "hp": 26, "max_hp": 26, "attack": 12, "defense": 8, "move": 3, "equipment": {"weapon": "hunting_bow"}, "leader": false, "boss": false},
			{"id": 105, "name": "元军铁骑", "faction": "enemy", "class_id": "cavalry", "level": 7, "exp": 0, "pos": Vector2i(17, 7), "hp": 34, "max_hp": 34, "attack": 14, "defense": 9, "move": 5, "equipment": {"weapon": "militia_spear"}, "leader": false, "boss": false},
			{"id": 106, "name": "元军铁骑", "faction": "enemy", "class_id": "cavalry", "level": 7, "exp": 0, "pos": Vector2i(17, 11), "hp": 34, "max_hp": 34, "attack": 14, "defense": 9, "move": 5, "equipment": {"weapon": "militia_spear"}, "leader": false, "boss": false},
			{"id": 199, "name": "王保保", "faction": "enemy", "class_id": "commander", "level": 9, "exp": 0, "pos": Vector2i(18, 9), "hp": 52, "max_hp": 52, "attack": 16, "defense": 12, "move": 3, "leader": false, "boss": true},
		],
		"reserve_units": [
			{"id": 10, "name": "义军枪兵", "faction": "player", "class_id": "spearman", "level": 5, "exp": 0, "pos": Vector2i(4, 10), "hp": 28, "max_hp": 28, "attack": 11, "defense": 8, "move": 3, "items": {"dry_ration": 1}, "equipment": {"weapon": "militia_spear"}, "leader": false, "boss": false},
		],
	},
	15: {
		"has_flags": true,
		"player_flag_cell": Vector2i(3, 9),
		"enemy_flag_cell": Vector2i(18, 9),
		"optional_survivor_goal": 5,
		"deployment_limit": 6,
		"cursor_cell": Vector2i(3, 9),
		"status_text": "第 15 关：大都入城。先破偏门、御道、内墙几层旧势，别被宫城拖住最后那口气。",
		"opening_log": "大都先破的不是一道门，而是偏门、御道、内墙这几层旧势。只要被宫城拖住，元廷就还能续住最后那口气。",
		"units": [
			{"id": 1, "name": "朱元璋", "faction": "player", "class_id": "zhu_commander", "innate_skill": "hongwu_rule", "level": 10, "exp": 0, "pos": Vector2i(3, 9), "hp": 42, "max_hp": 42, "attack": 17, "defense": 13, "move": 4, "items": {"dry_ration": 1}, "equipment": {"weapon": "plain_blade", "armor": "cloth_armor"}, "leader": true, "boss": false},
			{"id": 3, "name": "徐达", "faction": "player", "class_id": "cavalry", "innate_skill": "break_array", "level": 9, "exp": 0, "pos": Vector2i(4, 8), "hp": 44, "max_hp": 44, "attack": 18, "defense": 12, "move": 5, "items": {"dry_ration": 1}, "equipment": {"weapon": "militia_spear", "armor": "cloth_armor"}, "leader": false, "boss": false},
			{"id": 4, "name": "常遇春", "faction": "player", "class_id": "archer", "innate_skill": "wanren_enemy", "level": 9, "exp": 0, "pos": Vector2i(4, 11), "hp": 36, "max_hp": 36, "attack": 16, "defense": 11, "move": 4, "items": {"dry_ration": 1}, "equipment": {"weapon": "hunting_bow"}, "leader": false, "boss": false},
			{"id": 2, "name": "汤和", "faction": "player", "class_id": "infantry", "innate_skill": "iron_wall", "level": 8, "exp": 0, "pos": Vector2i(5, 9), "hp": 40, "max_hp": 40, "attack": 16, "defense": 12, "move": 4, "items": {"dry_ration": 1}, "equipment": {"weapon": "plain_blade", "armor": "cloth_armor"}, "leader": false, "boss": false},
			{"id": 7, "name": "李文忠", "faction": "player", "class_id": "cavalry", "level": 8, "exp": 0, "pos": Vector2i(2, 6), "hp": 38, "max_hp": 38, "attack": 16, "defense": 10, "move": 5, "items": {"dry_ration": 1}, "equipment": {"weapon": "militia_spear"}, "leader": false, "boss": false},
			{"id": 10, "name": "义军枪兵", "faction": "player", "class_id": "spearman", "level": 6, "exp": 0, "pos": Vector2i(4, 12), "hp": 30, "max_hp": 30, "attack": 12, "defense": 9, "move": 3, "items": {"dry_ration": 1}, "equipment": {"weapon": "militia_spear"}, "leader": false, "boss": false},
			{"id": 101, "name": "元禁卫军", "faction": "enemy", "class_id": "infantry", "level": 8, "exp": 0, "pos": Vector2i(13, 8), "hp": 34, "max_hp": 34, "attack": 14, "defense": 10, "move": 3, "leader": false, "boss": false},
			{"id": 102, "name": "元禁卫军", "faction": "enemy", "class_id": "infantry", "level": 8, "exp": 0, "pos": Vector2i(13, 10), "hp": 34, "max_hp": 34, "attack": 14, "defense": 10, "move": 3, "leader": false, "boss": false},
			{"id": 103, "name": "元廷弓手", "faction": "enemy", "class_id": "archer", "level": 8, "exp": 0, "pos": Vector2i(16, 6), "hp": 28, "max_hp": 28, "attack": 13, "defense": 9, "move": 3, "equipment": {"weapon": "hunting_bow"}, "leader": false, "boss": false},
			{"id": 104, "name": "元廷弓手", "faction": "enemy", "class_id": "archer", "level": 8, "exp": 0, "pos": Vector2i(16, 12), "hp": 28, "max_hp": 28, "attack": 13, "defense": 9, "move": 3, "equipment": {"weapon": "hunting_bow"}, "leader": false, "boss": false},
			{"id": 105, "name": "元廷铁骑", "faction": "enemy", "class_id": "cavalry", "level": 8, "exp": 0, "pos": Vector2i(15, 9), "hp": 36, "max_hp": 36, "attack": 15, "defense": 10, "move": 5, "equipment": {"weapon": "militia_spear"}, "leader": false, "boss": false},
			{"id": 199, "name": "元顺帝", "faction": "enemy", "class_id": "commander", "level": 9, "exp": 0, "pos": Vector2i(18, 9), "hp": 48, "max_hp": 48, "attack": 14, "defense": 10, "move": 3, "leader": false, "boss": true},
		],
		"reserve_units": [
			{"id": 11, "name": "义军弓手", "faction": "player", "class_id": "archer", "level": 6, "exp": 0, "pos": Vector2i(3, 11), "hp": 26, "max_hp": 26, "attack": 11, "defense": 7, "move": 3, "items": {"dry_ration": 1}, "equipment": {"weapon": "hunting_bow"}, "leader": false, "boss": false},
		],
	},
}

const INVALID_TERRAIN_SPEC := {
	"default": "grass",
	"layers": [],
}

const MISSION_TERRAIN_SPECS := {
	1: {
		"default": "grass",
		"layers": [
			{"terrain": "village", "cells": [Vector2i(4, 6), Vector2i(5, 7), Vector2i(6, 8)]},
			{"terrain": "road", "cells": [
				Vector2i(1, 3), Vector2i(2, 3), Vector2i(2, 4), Vector2i(3, 5),
				Vector2i(4, 6), Vector2i(5, 7), Vector2i(5, 8), Vector2i(6, 8),
				Vector2i(7, 9), Vector2i(8, 9), Vector2i(9, 10), Vector2i(10, 10),
				Vector2i(11, 11), Vector2i(12, 11), Vector2i(13, 12), Vector2i(14, 12)
			]},
			{"terrain": "water", "cells": [
				Vector2i(16, 9), Vector2i(17, 9), Vector2i(17, 10), Vector2i(18, 10),
				Vector2i(18, 11), Vector2i(19, 11), Vector2i(19, 12), Vector2i(20, 12),
				Vector2i(20, 13), Vector2i(21, 13), Vector2i(17, 14), Vector2i(18, 14),
				Vector2i(19, 14), Vector2i(20, 14), Vector2i(21, 14), Vector2i(17, 15),
				Vector2i(18, 15), Vector2i(19, 15), Vector2i(20, 15), Vector2i(21, 15),
				Vector2i(17, 16), Vector2i(18, 16), Vector2i(19, 16), Vector2i(20, 16),
				Vector2i(21, 16), Vector2i(17, 17), Vector2i(18, 17), Vector2i(19, 17),
				Vector2i(20, 17), Vector2i(21, 17)
			]},
			{"terrain": "forest", "rects": [
				{"x": 7, "y": 3, "width": 3, "height": 3},
				{"x": 2, "y": 12, "width": 4, "height": 3},
			]},
		],
	},
	2: {
		"default": "grass",
		"layers": [
			{"terrain": "village", "cells": [Vector2i(3, 8), Vector2i(3, 9), Vector2i(4, 8)], "rects": [{"x": 16, "y": 6, "width": 5, "height": 5}]},
			{"terrain": "road", "rects": [
				{"x": 2, "y": 8, "width": 14, "height": 1},
				{"x": 16, "y": 7, "width": 2, "height": 3},
				{"x": 18, "y": 6, "width": 1, "height": 5},
				{"x": 6, "y": 6, "width": 1, "height": 5},
				{"x": 10, "y": 10, "width": 6, "height": 1}
			]},
			{"terrain": "forest", "rects": [
				{"x": 7, "y": 4, "width": 4, "height": 3},
				{"x": 11, "y": 10, "width": 4, "height": 4},
			]},
		],
	},
	3: {
		"default": "grass",
		"layers": [
			{"terrain": "village", "cells": [Vector2i(5, 10), Vector2i(6, 10), Vector2i(17, 8)]},
			{"terrain": "road", "rects": [
				{"x": 2, "y": 7, "width": 6, "height": 4},
				{"x": 14, "y": 7, "width": 6, "height": 4},
				{"x": 8, "y": 8, "width": 6, "height": 1},
			]},
			{"terrain": "forest", "rects": [
				{"x": 7, "y": 5, "width": 3, "height": 4},
				{"x": 11, "y": 11, "width": 3, "height": 3},
			]},
			{"terrain": "water", "rects": [{"x": 0, "y": 14, "width": 22, "height": 4}]},
		],
	},
	4: {
		"default": "grass",
		"layers": [
			{"terrain": "village", "cells": [Vector2i(4, 8), Vector2i(4, 9), Vector2i(5, 8), Vector2i(5, 9), Vector2i(3, 10)]},
			{"terrain": "road", "rects": [
				{"x": 4, "y": 8, "width": 9, "height": 1},
				{"x": 11, "y": 7, "width": 8, "height": 1},
				{"x": 8, "y": 5, "width": 1, "height": 6},
				{"x": 10, "y": 10, "width": 8, "height": 1},
			]},
			{"terrain": "forest", "rects": [
				{"x": 6, "y": 3, "width": 3, "height": 3},
				{"x": 11, "y": 11, "width": 5, "height": 3},
			]},
			{"terrain": "water", "cells": [
				Vector2i(0, 13), Vector2i(1, 13), Vector2i(2, 13), Vector2i(3, 13),
				Vector2i(0, 14), Vector2i(1, 14), Vector2i(2, 14), Vector2i(3, 14),
				Vector2i(4, 14), Vector2i(5, 14), Vector2i(0, 15), Vector2i(1, 15),
				Vector2i(2, 15), Vector2i(3, 15), Vector2i(4, 15), Vector2i(5, 15),
				Vector2i(0, 16), Vector2i(1, 16), Vector2i(2, 16), Vector2i(3, 16),
				Vector2i(4, 16), Vector2i(5, 16), Vector2i(0, 17), Vector2i(1, 17),
				Vector2i(2, 17), Vector2i(3, 17), Vector2i(4, 17), Vector2i(5, 17)
			]},
		],
	},
	5: {
		"default": "grass",
		"layers": [
			{"terrain": "village", "rects": [{"x": 16, "y": 7, "width": 5, "height": 5}], "cells": [Vector2i(15, 9), Vector2i(16, 9)]},
			{"terrain": "road", "rects": [
				{"x": 3, "y": 9, "width": 13, "height": 1},
				{"x": 15, "y": 8, "width": 5, "height": 1},
				{"x": 12, "y": 5, "width": 1, "height": 8},
				{"x": 7, "y": 12, "width": 9, "height": 1},
				{"x": 15, "y": 10, "width": 4, "height": 1},
			]},
			{"terrain": "forest", "rects": [
				{"x": 6, "y": 5, "width": 4, "height": 4},
				{"x": 8, "y": 12, "width": 3, "height": 3},
			]},
			{"terrain": "water", "rects": [{"x": 0, "y": 0, "width": 22, "height": 2}]},
		],
	},
	6: {
		"default": "grass",
		"layers": [
			{"terrain": "road", "rects": [
				{"x": 3, "y": 10, "width": 8, "height": 1},
				{"x": 10, "y": 8, "width": 1, "height": 4},
				{"x": 11, "y": 8, "width": 8, "height": 1},
				{"x": 17, "y": 7, "width": 3, "height": 2},
				{"x": 12, "y": 11, "width": 4, "height": 1},
			]},
			{"terrain": "water", "rects": [
				{"x": 0, "y": 0, "width": 22, "height": 3},
				{"x": 0, "y": 15, "width": 22, "height": 3},
				{"x": 8, "y": 3, "width": 3, "height": 12},
			]},
			{"terrain": "village", "cells": [Vector2i(5, 11), Vector2i(18, 7), Vector2i(17, 8)]},
			{"terrain": "forest", "rects": [
				{"x": 5, "y": 5, "width": 3, "height": 3},
				{"x": 13, "y": 10, "width": 4, "height": 3},
			]},
		],
	},
	7: {
		"default": "grass",
		"layers": [
			{"terrain": "road", "rects": [
				{"x": 3, "y": 9, "width": 16, "height": 1},
				{"x": 17, "y": 7, "width": 2, "height": 4},
				{"x": 12, "y": 8, "width": 5, "height": 1},
			]},
			{"terrain": "water", "rects": [
				{"x": 10, "y": 5, "width": 2, "height": 8},
				{"x": 16, "y": 4, "width": 1, "height": 10},
			]},
			{"terrain": "village", "cells": [Vector2i(5, 9), Vector2i(6, 8), Vector2i(17, 8), Vector2i(18, 8)]},
			{"terrain": "forest", "rects": [
				{"x": 6, "y": 6, "width": 3, "height": 2},
				{"x": 7, "y": 11, "width": 5, "height": 3},
			]},
		],
	},
	8: {
		"default": "grass",
		"layers": [
			{"terrain": "road", "rects": [
				{"x": 3, "y": 10, "width": 16, "height": 1},
				{"x": 9, "y": 6, "width": 1, "height": 8},
				{"x": 14, "y": 7, "width": 5, "height": 3},
			]},
			{"terrain": "village", "cells": [Vector2i(6, 9), Vector2i(7, 11)], "rects": [
				{"x": 5, "y": 8, "width": 3, "height": 2},
				{"x": 6, "y": 11, "width": 3, "height": 2},
				{"x": 11, "y": 7, "width": 2, "height": 2},
				{"x": 14, "y": 11, "width": 4, "height": 2},
			]},
			{"terrain": "forest", "rects": [
				{"x": 5, "y": 5, "width": 3, "height": 2},
				{"x": 12, "y": 12, "width": 2, "height": 3},
			]},
			{"terrain": "water", "rects": [
				{"x": 0, "y": 0, "width": 22, "height": 2},
				{"x": 0, "y": 16, "width": 22, "height": 2},
			]},
		],
	},
	9: {
		"default": "grass",
		"layers": [
			{"terrain": "village", "cells": [Vector2i(5, 9), Vector2i(5, 10), Vector2i(6, 9)], "rects": [
				{"x": 12, "y": 7, "width": 2, "height": 2},
				{"x": 13, "y": 10, "width": 2, "height": 2},
			]},
			{"terrain": "road", "rects": [
				{"x": 5, "y": 9, "width": 14, "height": 1},
				{"x": 10, "y": 6, "width": 1, "height": 8},
				{"x": 15, "y": 6, "width": 1, "height": 8},
				{"x": 7, "y": 12, "width": 7, "height": 1},
			]},
			{"terrain": "forest", "rects": [
				{"x": 7, "y": 5, "width": 2, "height": 3},
				{"x": 7, "y": 12, "width": 3, "height": 3},
			]},
			{"terrain": "water", "rects": [
				{"x": 0, "y": 0, "width": 22, "height": 2},
				{"x": 0, "y": 16, "width": 22, "height": 2},
			]},
		],
	},
	10: {
		"default": "grass",
		"layers": [
			{"terrain": "road", "rects": [
				{"x": 3, "y": 10, "width": 16, "height": 1},
				{"x": 10, "y": 8, "width": 1, "height": 5},
				{"x": 16, "y": 7, "width": 3, "height": 3},
				{"x": 12, "y": 12, "width": 4, "height": 1},
			]},
			{"terrain": "water", "rects": [
				{"x": 0, "y": 0, "width": 22, "height": 3},
				{"x": 0, "y": 15, "width": 22, "height": 3},
				{"x": 8, "y": 4, "width": 3, "height": 10},
				{"x": 18, "y": 5, "width": 1, "height": 7},
				{"x": 19, "y": 5, "width": 3, "height": 8},
			]},
			{"terrain": "village", "cells": [Vector2i(5, 10), Vector2i(6, 11), Vector2i(17, 8), Vector2i(18, 8)]},
			{"terrain": "forest", "rects": [
				{"x": 4, "y": 6, "width": 4, "height": 3},
				{"x": 11, "y": 12, "width": 5, "height": 3},
			]},
		],
	},
	11: {
		"default": "grass",
		"layers": [
			{"terrain": "village", "cells": [Vector2i(5, 10), Vector2i(5, 11), Vector2i(6, 10), Vector2i(6, 11)]},
			{"terrain": "road", "rects": [
				{"x": 5, "y": 10, "width": 14, "height": 1},
				{"x": 11, "y": 7, "width": 1, "height": 7},
				{"x": 10, "y": 9, "width": 3, "height": 1},
				{"x": 16, "y": 9, "width": 3, "height": 3},
			]},
			{"terrain": "water", "rects": [
				{"x": 0, "y": 0, "width": 22, "height": 3},
				{"x": 0, "y": 15, "width": 22, "height": 3},
				{"x": 8, "y": 5, "width": 2, "height": 9},
				{"x": 13, "y": 6, "width": 2, "height": 6},
				{"x": 19, "y": 6, "width": 3, "height": 8},
			]},
			{"terrain": "forest", "rects": [
				{"x": 6, "y": 6, "width": 2, "height": 3},
				{"x": 12, "y": 12, "width": 4, "height": 3},
			]},
		],
	},
	12: {
		"default": "grass",
		"layers": [
			{"terrain": "village", "cells": [Vector2i(3, 9), Vector2i(4, 10), Vector2i(17, 9), Vector2i(18, 9)]},
			{"terrain": "road", "rects": [
				{"x": 0, "y": 9, "width": 22, "height": 2},
				{"x": 8, "y": 6, "width": 2, "height": 8},
				{"x": 14, "y": 7, "width": 5, "height": 3},
				{"x": 12, "y": 12, "width": 5, "height": 1},
			]},
			{"terrain": "water", "rects": [
				{"x": 6, "y": 5, "width": 10, "height": 3},
				{"x": 6, "y": 12, "width": 11, "height": 3},
				{"x": 10, "y": 8, "width": 2, "height": 5},
				{"x": 16, "y": 8, "width": 1, "height": 4},
			]},
			{"terrain": "forest", "rects": [
				{"x": 4, "y": 6, "width": 3, "height": 2},
				{"x": 13, "y": 11, "width": 4, "height": 2},
			]},
		],
	},
	13: {
		"default": "grass",
		"layers": [
			{"terrain": "road", "rects": [
				{"x": 3, "y": 9, "width": 18, "height": 2},
				{"x": 9, "y": 6, "width": 2, "height": 9},
				{"x": 14, "y": 8, "width": 6, "height": 2},
				{"x": 16, "y": 6, "width": 2, "height": 7},
				{"x": 12, "y": 12, "width": 5, "height": 1},
			]},
			{"terrain": "water", "rects": [
				{"x": 7, "y": 4, "width": 1, "height": 11},
				{"x": 13, "y": 4, "width": 1, "height": 11},
				{"x": 7, "y": 4, "width": 7, "height": 1},
				{"x": 7, "y": 14, "width": 7, "height": 1},
			]},
			{"terrain": "village", "cells": [
				Vector2i(3, 8), Vector2i(4, 8), Vector2i(5, 9),
				Vector2i(6, 10), Vector2i(7, 10), Vector2i(10, 8),
				Vector2i(11, 7), Vector2i(14, 8), Vector2i(15, 10),
				Vector2i(16, 9), Vector2i(17, 10), Vector2i(18, 8),
				Vector2i(18, 10),
			]},
			{"terrain": "forest", "rects": [
				{"x": 4, "y": 6, "width": 2, "height": 2},
				{"x": 11, "y": 11, "width": 2, "height": 2},
				{"x": 17, "y": 12, "width": 2, "height": 2},
			]},
		],
	},
	14: {
		"default": "grass",
		"layers": [
			{"terrain": "road", "rects": [
				{"x": 3, "y": 9, "width": 18, "height": 2},
				{"x": 9, "y": 6, "width": 2, "height": 5},
				{"x": 11, "y": 10, "width": 5, "height": 1},
				{"x": 15, "y": 8, "width": 4, "height": 2},
			]},
			{"terrain": "forest", "rects": [
				{"x": 6, "y": 5, "width": 3, "height": 3},
				{"x": 13, "y": 12, "width": 4, "height": 2},
			]},
			{"terrain": "water", "rects": [
				{"x": 10, "y": 7, "width": 2, "height": 5},
				{"x": 12, "y": 8, "width": 2, "height": 3},
			]},
			{"terrain": "village", "cells": [
				Vector2i(3, 9), Vector2i(6, 9), Vector2i(9, 9),
				Vector2i(13, 8), Vector2i(14, 8), Vector2i(14, 10),
				Vector2i(17, 9),
			]},
		],
	},
	15: {
		"default": "grass",
		"layers": [
			{"terrain": "road", "rects": [
				{"x": 3, "y": 9, "width": 18, "height": 2},
				{"x": 7, "y": 5, "width": 2, "height": 10},
				{"x": 13, "y": 6, "width": 2, "height": 8},
				{"x": 9, "y": 7, "width": 5, "height": 2},
				{"x": 15, "y": 8, "width": 5, "height": 2},
				{"x": 16, "y": 6, "width": 2, "height": 7},
			]},
			{"terrain": "water", "rects": [
				{"x": 5, "y": 5, "width": 1, "height": 10},
				{"x": 11, "y": 5, "width": 1, "height": 10},
				{"x": 5, "y": 5, "width": 7, "height": 1},
				{"x": 5, "y": 14, "width": 7, "height": 1},
			]},
			{"terrain": "village", "cells": [
				Vector2i(4, 7), Vector2i(4, 11), Vector2i(8, 8), Vector2i(8, 10),
				Vector2i(14, 7), Vector2i(14, 8), Vector2i(16, 8), Vector2i(16, 9),
				Vector2i(18, 8), Vector2i(18, 9), Vector2i(18, 10),
			]},
		],
	},
}

const MISSION_INTRO_DIALOGUES := {
	1: [
		{"speaker": "【旁白】", "text": "濠州钟离一带兵火四起。破村、哭声、火光，把本就贫苦的日子烧得只剩一条活路。"},
		{"speaker": "朱元璋", "text": "先别乱，先把眼前这几口人带出去。"},
		{"speaker": "汤和", "text": "重八，村子真烧起来了，后头那帮流寇咬上来了。"},
		{"speaker": "乡民", "text": "别丢下我们……前头溪桥那边，或许还能逃出去！"},
		{"speaker": "汤和", "text": "我给你垫后。前头就俩堵路的，真麻烦的是后头那股追兵。"},
		{"speaker": "朱元璋", "text": "都别回头。沿田埂走，先把人送到溪桥那头。"},
	],
	2: [
		{"speaker": "【旁白】", "text": "濠州先争的不是多杀几人，而是蓝旗营心、营门去路和辎重车后那口人心。营门这口气若站不住，再多人也只会各顾各的。"},
		{"speaker": "汤和", "text": "这就是濠州义军。人不少，营门里外却全是乱的。"},
		{"speaker": "义军", "text": "新来旧来挤在蓝旗边上，谁也不服谁。元兵若这时候压进来，营心真撑不住。"},
		{"speaker": "朱元璋", "text": "先把自家旗号站住。旗不倒，人心才有地方落。"},
		{"speaker": "汤和", "text": "重八，这仗你要是能把营门前这口气按住，往后大家才真服你。"},
		{"speaker": "义军", "text": "元兵压过来了！蓝旗若失，营里的人就真要散了。"},
	],
	3: [
		{"speaker": "【旁白】", "text": "濠州整军先要开的不是火气，而是中线、两翼和号令这口阵气。可这支杂糅起来的队伍离真正的军阵还差得远，就在此时，徐达主动请战。"},
		{"speaker": "徐达", "text": "人心还没拧成一股，可阵不能先散。我去顶前头。"},
		{"speaker": "汤和", "text": "这小子腿快，胆子也硬。使顺了，是把真刀。"},
		{"speaker": "义军弓手", "text": "弓手就位，从侧翼压住他们。"},
		{"speaker": "朱元璋", "text": "今天不光是把人打退，还得让大伙看明白，这仗该怎么打。"},
		{"speaker": "朱元璋", "text": "都给我站住位。今天不是逞狠，是把队伍拧成一股。"},
	],
	4: [
		{"speaker": "【旁白】", "text": "滁州先守的不是一面旗，而是门楼、河岸和城里那口刚聚起来的信任。只要前线一松，门楼后那点人心就会先散。"},
		{"speaker": "汤和", "text": "滁州这门楼刚立住，元军就顺着门道扑上来了。"},
		{"speaker": "义军", "text": "城里百姓刚肯开门送粮，要是今天守不住，明日谁还敢信我们？"},
		{"speaker": "徐达", "text": "正面给汤和，侧边那几匹快马不能放进河岸回廊。"},
		{"speaker": "朱元璋", "text": "这仗不是赌气，是要让滁州里外都看见，我们扛得住。"},
		{"speaker": "朱元璋", "text": "把门楼前这面旗守稳，再扛几轮，这城里的心就不会乱。"},
	],
	5: [
		{"speaker": "【旁白】", "text": "和州先抢的不是红旗名头，而是仓门、晒谷场和后头那口补给气。仓门不开，志气再硬，也很快会重新散回流民。"},
		{"speaker": "朱元璋", "text": "城是守住了，可弟兄们不能靠喝风打仗。和州粮仓，连同仓门后那批粮车，今天得搬回来。"},
		{"speaker": "汤和", "text": "米缸都快见底了，再磨两天，人还没上阵，心先散。"},
		{"speaker": "常遇春", "text": "晒谷场上那几个弓手碍眼得很，我先把路给你们撕开。"},
		{"speaker": "徐达", "text": "中路一开，后头的人就能卷上去。别在仓门和田埂口一块儿耗死。"},
		{"speaker": "徐达", "text": "红旗就在仓门里。口子一开，我就往粮车那头楔。"},
	],
	6: [
		{"speaker": "【旁白】", "text": "采石先踩的不是一面旗，而是桥头、浅滩和码头这三层渡口。脚不过江，手里有粮，也还只是守在这一岸。"},
		{"speaker": "朱元璋", "text": "采石渡口就在前头。脚不过江，后头的话都是空的。"},
		{"speaker": "常遇春", "text": "对岸那点人不算吓人，麻烦是弓手全架在后头，谁挤桥头谁就先成靶子。"},
		{"speaker": "汤和", "text": "渡口窄，别乱。盾往前顶，弓在后头跟上，别在湿岸边挤散。"},
		{"speaker": "徐达", "text": "今天要是把桥头和浅滩踩稳，咱们眼里看的就不是这点河滩了。"},
		{"speaker": "徐达", "text": "桥头我来抢，常遇春把对岸弓手和码头口按住。"},
	],
	7: [
		{"speaker": "【旁白】", "text": "集庆先开的不是城门名头，而是护城河、门道和墙下那口攻城气。可要争天下，光能在野地取胜还不够，还得推开大城之门。"},
		{"speaker": "朱元璋", "text": "集庆就在跟前。门不开，谁都只当我们是打野仗的。"},
		{"speaker": "汤和", "text": "城外那些流民、城里那些守军，都在拿眼瞧咱们到底站不站得住。"},
		{"speaker": "常遇春", "text": "墙头那帮弓手交给我，我先把门道上头那股气焰打下去。"},
		{"speaker": "徐达", "text": "河边那道门道只要撕开，后头的人就能一股脑灌进去。"},
		{"speaker": "徐达", "text": "缺口不多，别撒网，贴着门道照城门狠狠干。"},
	],
	8: [
		{"speaker": "【旁白】", "text": "应天先稳的不是一条街，而是府衙、主街和街巷里那口城心气。刀兵能破城，却未必能让百姓安心抬头。"},
		{"speaker": "朱元璋", "text": "进了城，主街和街口都给我收稳。谁敢扰民，我先拿谁开刀。"},
		{"speaker": "百姓", "text": "前几拨兵马进城，抢的抢、烧的烧。你们若也一样，我们就真没活路了。"},
		{"speaker": "汤和", "text": "府衙那边残兵还在窜，主街两边的百姓全把门死死顶着。"},
		{"speaker": "徐达", "text": "先把号令立住。残兵得清，老百姓那口气也得先顺下来。"},
		{"speaker": "徐达", "text": "府衙拿下，这城里说话的声音才算归一。"},
	],
	9: [
		{"speaker": "【旁白】", "text": "应天整军先守的不是一面蓝旗，而是军府、校场和营舍这一整口秩序。蓝旗能守一时，规矩得一路压进营舍才算数。"},
		{"speaker": "朱元璋", "text": "城拿下了，不等于心就齐了。今天守军府，也是把军规钉进校场。"},
		{"speaker": "汤和", "text": "旧人新人降兵都在瞧着呢。规矩要是压不到营舍里头，这城迟早还得翻。"},
		{"speaker": "汤和", "text": "东街那股残部冲上来了，蓝旗前头我来顶。"},
		{"speaker": "常遇春", "text": "我能把两边弓手压住，可后头的人要是散了，谁猛都白搭。"},
		{"speaker": "常遇春", "text": "两翼和营舍口交给我，别让他们把整军这口气搅黄了。"},
	],
	10: [
		{"speaker": "【旁白】", "text": "龙湾先不是硬拼，而是把陈军送进芦苇水湾，再借伏兵林和侧腰一口收死；正面若先亮刀，这场设伏就白布了。"},
		{"speaker": "朱元璋", "text": "正面别露太狠，把他们往湾里引。"},
		{"speaker": "汤和", "text": "明白。我顶住窄路，让他们觉得还能往前咬。"},
		{"speaker": "徐达", "text": "水寨红旗在东岸，退路就那么一截。我从侧腰断它。"},
		{"speaker": "常遇春", "text": "我从伏兵林压弓手，等陈军前锋露头。"},
	],
	11: [
		{"speaker": "【旁白】", "text": "洪都先守的不是一座门楼，而是桥口、湖汊、城心这三口气；哪一口先漏，陈军就会顺着水网灌进城里。"},
		{"speaker": "朱文正", "text": "洪都桥口被陈军咬住，蓝旗一倒，城心就乱。"},
		{"speaker": "赵德胜", "text": "我截桥口，邓愈守旗前，弓手压水岸。"},
		{"speaker": "薛显", "text": "哪边湖汊先松，我就往哪边补。今天谁都别想踏进门楼。"},
		{"speaker": "朱元璋", "text": "守住这一线，等援军合上，陈军锐气自折。"},
	],
	12: [
		{"speaker": "【旁白】", "text": "鄱阳湖先争的不是斩将，而是侧水道和旗舰前那口火势；压不住陈友谅的楼船，再多兵也会被湖面拖散。"},
		{"speaker": "【斥候】", "text": "主公！营帐外有人求见，自称焦立，从浙东而来，背着一杆铁筒，说是能破陈友谅的巨舰。"},
		{"speaker": "朱元璋", "text": "铁筒破巨舰？让他进来。"},
		{"speaker": "廖永忠", "text": "主公，侧水道我先顶着。只要把外圈楼船压歪，焦立这杆家伙就能贴到陈友谅旗舰脸前。"},
		{"speaker": "俞通海", "text": "俺也去收水口。别叫他们的大楼船把咱们前锋挤散了。"},
		{"speaker": "焦立", "text": "将军！此物名唤'火龙枪'。筒中装填火药与铁砂，点火即发，声响如雷，百步之内可穿铁甲。"},
		{"speaker": "朱元璋", "text": "（接过铁筒端详）铁筒也能杀人？你试给我看。"},
		{"speaker": "焦立", "text": "请将军看靶。"},
		{"speaker": "【轰——！】", "text": "火光一闪，白烟腾起。百步外那副铁甲被轰出一个拳头大的窟窿，铁皮边缘还冒着青烟。"},
		{"speaker": "徐达", "text": "（目瞪口呆）这是……雷公的法器不成？！"},
		{"speaker": "常遇春", "text": "管他法器不法器，能打穿铁甲的，就是好兵器！"},
		{"speaker": "朱元璋", "text": "焦立，你这火龙枪造一杆要多久？"},
		{"speaker": "焦立", "text": "若召集浙东的工匠，十日可造二十杆。只是火药耗量大，需备足硫磺与硝石。"},
		{"speaker": "朱元璋", "text": "十日就十日。传我军令：加紧赶造火龙枪，在鄱阳湖上给陈友谅一个'惊喜'。"},
		{"speaker": "【旁白】", "text": "这十杆'火龙枪'在后来的鄱阳湖大战中立下奇功。朱元璋此后愈发重视火器，终在洪武年间建立起中国历史上第一支独立建制火器部队——神机营。"},
	],
	13: [
		{"speaker": "【旁白】", "text": "平江先夺的不是府衙名头，而是城门后的十字主街；主街不稳，再多兵也只会被深墙夹城一层层磨碎。"},
		{"speaker": "朱元璋", "text": "这城不是一堵门，是一层层往里收。先把十字主街掐住，再谈府衙。"},
		{"speaker": "徐达", "text": "我顶正门，门一开就往主街钉。别让他们退回内城把口子补上。"},
		{"speaker": "常遇春", "text": "张士信要是敢在巷里拦，我就顺着侧巷狠狠干进去。"},
		{"speaker": "汤和", "text": "城头箭雨不轻，别抢着送命。街口一站稳，后头的人才跟得上。"},
	],
	14: [
		{"speaker": "【旁白】", "text": "北伐先换的不是一阵胜负，而是河线与两翼的那口中原气；只要让王保保把平野卷起来，中军再硬也会被撕开。"},
		{"speaker": "徐达", "text": "先稳住河线，别让他们一口气把前军卷散。中军阵一裂，这场就能拿。"},
		{"speaker": "李文忠", "text": "我去盯侧翼，一见铁骑兜过来，就先咬住他们的腿。"},
		{"speaker": "常遇春", "text": "正面要硬，侧面更要快。等他们一乱，我就把枪尖直接送到王保保脸前。"},
		{"speaker": "朱元璋", "text": "别跟着他们跑，把河线和土坡踩稳。今天要破的，不只是军阵，是元廷还压在中原头上的那口气。"},
	],
	15: [
		{"speaker": "【旁白】", "text": "大都先破的不是一道门，而是偏门、御道、内墙这几层旧势；只要被宫城拖住，元廷就还能续住最后那口气。"},
		{"speaker": "徐达", "text": "外门破了也别松，这城最会拿一道又一道门拖人。御道、偏门、内墙，都得一起咬住。"},
		{"speaker": "常遇春", "text": "他们越乱，我越往里压。今天不把宫城那面旗按下去，这口气就不算出完。"},
		{"speaker": "李文忠", "text": "我去摸偏门。只要侧面一开，里头那点硬撑就全得塌。"},
		{"speaker": "朱元璋", "text": "入城之后也别乱。我们是来收天下，不是来把旧都再打成一摊烂泥。"},
	],
}

const MISSION_RESULT_DIALOGUES := {
	1: {
		"victory": [
			{"speaker": "乡民", "text": "过桥了……我们真的活下来了。"},
			{"speaker": "汤和", "text": "行了，头目缩回去了，乡亲们总算都过了溪桥。"},
			{"speaker": "【旁白】", "text": "这一仗没有城池、没有旌旗，只是一群人从火里抢出几条命。可对朱元璋来说，这正是他往后要守的东西。"},
			{"speaker": "朱元璋", "text": "今天护住的不是一座破村，是几条还喘着气的活路。"},
		],
		"defeat": [
			{"speaker": "乡民", "text": "桥……桥还在前头……"},
			{"speaker": "朱元璋", "text": "我这一步要是先缩了，他们连跟着谁跑都不知道。"},
			{"speaker": "汤和", "text": "重八，先撤！留得命在，才有翻身时。"},
			{"speaker": "【旁白】", "text": "乱世里最沉的，不是丢下一块地，而是眼看着本该带走的人倒在身后。"},
		],
	},
	2: {
		"victory": [
			{"speaker": "汤和", "text": "红旗倒了，营门这口气归咱们了。营里那些摇来晃去的，这回该知道往哪边站。"},
			{"speaker": "义军", "text": "真压住了！营门里的人都往咱们这边靠了！"},
			{"speaker": "朱元璋", "text": "旗站住了，人心也就有地方站。今天之后，濠州会记住咱们。"},
			{"speaker": "【旁白】", "text": "自此，朱元璋不再只是乱兵中的一员；濠州营门前这口人心，开始肯往他的旗号下聚。"},
		],
		"defeat": [
			{"speaker": "汤和", "text": "蓝旗一丢，营门里这口人心先散了。刚拢起来这点气，叫他们一脚又踹回去了。"},
			{"speaker": "汤和", "text": "刚聚起来这点人心，一眨眼又给打散了，这才真伤。"},
			{"speaker": "朱元璋", "text": "人可以先退，心不能跟着散。把队重新拢起来。"},
			{"speaker": "【旁白】", "text": "濠州能给人一处容身，却也会在一场败仗后，把营门前刚聚起来的心再次打散。"},
		],
	},
	3: {
		"victory": [
			{"speaker": "徐达", "text": "压阵官一退，中线和两翼总算咬成一股了。"},
			{"speaker": "义军弓手", "text": "方才那一阵，前后左右竟真能接得上。"},
			{"speaker": "朱元璋", "text": "有敢打的人还不够，还得拧得成一股。今天这队伍，算是站住了。"},
			{"speaker": "【旁白】", "text": "从这一仗起，朱元璋麾下不再只是逃难者与聚众者，中线与两翼终于开始像一支真正的军。"},
		],
		"defeat": [
			{"speaker": "汤和", "text": "阵脚一松，弓再准也白搭。"},
			{"speaker": "徐达", "text": "是我抢快了，前头冲开了，后头却没跟成一股。"},
			{"speaker": "朱元璋", "text": "队伍没拧住，就先别谈别的。重来，把人心先拢齐。"},
			{"speaker": "【旁白】", "text": "打赢一仗靠的是勇，带起一支军靠的却是秩序。濠州这一关，还远没过去。"},
		],
	},
	4: {
		"victory": [
			{"speaker": "汤和", "text": "门楼和河岸都没丢。滁州这口城气，总算给我顶住了。"},
			{"speaker": "义军", "text": "城里的人都在往下看，这回他们该知道咱们不是来一阵就散的流兵。"},
			{"speaker": "朱元璋", "text": "能守住一城，才有资格去取下一城。"},
			{"speaker": "【旁白】", "text": "滁州一守，朱元璋手里的队伍第一次显出“能守土”的模样；乱世里的名声，往往就从门楼和河岸这样一条守线开始。"},
		],
		"defeat": [
			{"speaker": "汤和", "text": "蓝旗一倒，门楼这口城气就跟着松了。河岸那边再顶，也顶不住城里先发虚。"},
			{"speaker": "义军", "text": "城里又把门闩上了，我们方才争来的那点信任，全丢了。"},
			{"speaker": "朱元璋", "text": "退回去，重新整队。滁州不能这样丢。"},
			{"speaker": "【旁白】", "text": "一场守城若守不住，丢掉的不只是地势，还有门楼后头百姓刚刚愿意交出的那点信任。"},
		],
	},
	5: {
		"victory": [
			{"speaker": "常遇春", "text": "仓门和晒谷场都开了！这回谁也别想叫咱们饿着肚子跟他耗。"},
			{"speaker": "义军", "text": "粮车、仓栏全在手里了！军中总算能缓一口气。"},
			{"speaker": "朱元璋", "text": "有粮，才有军心；有军心，才有后面的仗。"},
			{"speaker": "【旁白】", "text": "从这一刻起，朱元璋所部不再只是“能战”，也开始学会为继续作战准备根本；仓门和晒谷场，成了军队站稳脚跟的另一道城门。"},
		],
		"defeat": [
			{"speaker": "常遇春", "text": "仓门没开，晒谷场那条路也堵死了。再拖下去，咱们不是输刀枪，是先输肚子。"},
			{"speaker": "汤和", "text": "人能忍一时，肚子忍不了。没粮，再好的阵也摆不住。"},
			{"speaker": "朱元璋", "text": "退，不是认输。重整队伍，再取和州。"},
			{"speaker": "【旁白】", "text": "乱世争雄，最冷硬的常不是刀枪，而是米袋；仓门不开，雄心也会跟着发空。"},
		],
	},
	6: {
		"victory": [
			{"speaker": "徐达", "text": "桥头和浅滩都踩稳了，渡口这口气终于换到咱们手里。"},
			{"speaker": "常遇春", "text": "桥头一开，江风都像换了个方向。"},
			{"speaker": "朱元璋", "text": "有了渡口，义军就不再困在一岸。"},
			{"speaker": "【旁白】", "text": "采石一役，让朱元璋真正把目光从守一城、取一仓，推向了桥头、浅滩之后那片渡江争天下的格局。"},
		],
		"defeat": [
			{"speaker": "汤和", "text": "水路逼得太紧，队伍被压回来了。"},
			{"speaker": "常遇春", "text": "对岸弓手没压住，桥头就像一把刀，谁冲谁伤。"},
			{"speaker": "朱元璋", "text": "渡江不能急，收拢阵脚，再夺采石。"},
			{"speaker": "【旁白】", "text": "江岸从不肯轻易给人让路。想过这道天险，只靠一股锐气还不够。"},
		],
	},
	7: {
		"victory": [
			{"speaker": "常遇春", "text": "门道和墙下那条杀路都叫我顶穿了！这城门再硬，也得给咱们松口。"},
			{"speaker": "义军", "text": "城门真动了！集庆守军后头先乱起来了！"},
			{"speaker": "朱元璋", "text": "从破村那条小路走到今天，总算是摸到天下这盘棋的边了。"},
			{"speaker": "【旁白】", "text": "集庆城门一破，朱元璋手中的局面第一次从“立足”真正转向“争城”；门道一开，天下也开始认真看他。"},
		],
		"defeat": [
			{"speaker": "徐达", "text": "门道这口气没续上，护城河前头一乱，墙上的箭就全压下来了。"},
			{"speaker": "徐达", "text": "门前那口气没续上，后头的人一下全卡死了。"},
			{"speaker": "朱元璋", "text": "这门不是一口气蛮撞开的。收回来，把队伍再捋顺。"},
			{"speaker": "【旁白】", "text": "大城不是靠一股猛劲就能推开的；门道前一失手，折掉的也不只是几步距离，而是整支军的气。"},
		],
	},
	8: {
		"victory": [
			{"speaker": "百姓", "text": "府衙和主街都静下来了……这回不像又要乱了。"},
			{"speaker": "汤和", "text": "敢把门开条缝看咱们了，这城才算真接住半边。"},
			{"speaker": "朱元璋", "text": "从今天起，这地方不能只会打，还得能让人安生过日子。"},
			{"speaker": "【旁白】", "text": "应天安民之后，朱元璋开始显出与寻常乱军不同的地方：他要的不只是城池，还要府衙与主街都肯把人留下来。"},
		],
		"defeat": [
			{"speaker": "百姓", "text": "街巷又乱了……你们也压不住，我们就只能先把门关上。"},
			{"speaker": "百姓", "text": "又乱了……兵一进城，我们就得先关门。"},
			{"speaker": "朱元璋", "text": "规矩没按住，这城就安不下来。先把自家人收住。"},
			{"speaker": "【旁白】", "text": "进城容易，安城极难；若连街巷和府衙前都压不住，人们看到的就不会是新主，而只是一拨更大的乱兵。"},
		],
	},
	9: {
		"victory": [
			{"speaker": "徐达", "text": "残部已退，蓝旗和军府中轴都稳住了。这支军总算不像全靠几个人硬顶。"},
			{"speaker": "汤和", "text": "往后这队伍不能老靠几个人硬顶了。规矩，总算给钉下去了。"},
			{"speaker": "朱元璋", "text": "从今天起，应天这支军，说话得算数，规矩得落地。"},
			{"speaker": "【旁白】", "text": "应天整军之后，朱元璋手里不再只是能打的兵，而是一支开始懂得号令、法度与归属的队伍；蓝旗和军府中轴终于把这口气立住了。"},
		],
		"defeat": [
			{"speaker": "徐达", "text": "蓝旗一摇，军府中轴先乱了。前头就算赢了，号令一断，后头照样得翻。"},
			{"speaker": "常遇春", "text": "前头打赢也没用，后头一没规矩，城心照样得翻回去。"},
			{"speaker": "朱元璋", "text": "规矩没立住，追下去也白追。先把队伍收回来。"},
			{"speaker": "【旁白】", "text": "一座城最怕的不是一时失守，而是刚立起来的秩序又被自己人冲散；军府中轴一乱，之前赢下来的东西就还没真正算数。"},
		],
	},
	10: {
		"victory": [
			{"speaker": "常遇春", "text": "水湾口子合上了，陈军前锋先在里头撞塌了。"},
			{"speaker": "徐达", "text": "退路一断，他们前后自己撞成一团，水寨旗号也跟着乱了。"},
			{"speaker": "朱元璋", "text": "兵强未必能胜。龙湾之后，江面局势就不同了。"},
			{"speaker": "【旁白】", "text": "龙湾这一口收紧之后，江面上就不再只是比谁船大谁多，而开始比谁更会拿水势和人心吃掉对手。"},
		],
		"defeat": [
			{"speaker": "徐达", "text": "水路被他们压住，口袋没能合上。"},
			{"speaker": "常遇春", "text": "他们没进湾，我们先把伏兵亮早了。"},
			{"speaker": "朱元璋", "text": "设伏要稳，不能急。收队，再夺龙湾。"},
			{"speaker": "【旁白】", "text": "龙湾这一口没收住，丢掉的就不只是一次设伏，而是整片江面上本该翻过来的那口主动气。"},
		],
	},
	11: {
		"victory": [
			{"speaker": "朱文正", "text": "桥口、湖汊、城心都还在，陈军这口猛劲先被我顶回去了。"},
			{"speaker": "邓愈", "text": "湖汊那边也续上了，城心总算能缓口气。"},
			{"speaker": "朱元璋", "text": "洪都一线不失，后面的决战才有余地。"},
			{"speaker": "【旁白】", "text": "洪都这一守，守住的不只是城门和蓝旗，更是把陈友谅最凶的一波气势硬生生钉死在了城外。"},
		],
		"defeat": [
			{"speaker": "义军", "text": "蓝旗被冲散，城心守不住了！"},
			{"speaker": "赵德胜", "text": "桥口一失，后头的人全得往城里缩。"},
			{"speaker": "朱文正", "text": "城心若失，援军再近也难合围。收拢队伍，再守洪都。"},
			{"speaker": "【旁白】", "text": "洪都这一线一旦被挤开，丢掉的就不只是桥口和蓝旗，而是把陈军挡在城外的整口城心。"},
		],
	},
	12: {
		"victory": [
			{"speaker": "焦立", "text": "火龙枪打穿了陈友谅的舵楼，旗舰和侧水道都已经被我们钉死了！"},
			{"speaker": "徐达", "text": "陈友谅旗舰乱了，湖面上的阵势散开了——追！"},
			{"speaker": "朱元璋", "text": "（望着一艘艘起火沉没的楼船）焦立，你这火龙枪，今日改写了江南的格局。"},
			{"speaker": "焦立", "text": "将军，火器的路才刚开始。若给我工匠与银两，我能造出比火龙枪更厉害的东西。"},
			{"speaker": "朱元璋", "text": "好。战后我要你专司火器营造，日后我大明军中，当有一支专掌火器的劲旅。"},
			{"speaker": "【旁白】", "text": "鄱阳湖这一胜，不只是陈友谅的楼船沉了，也是火器第一次把江南的天平狠狠干向朱元璋这边压过去。"},
		],
		"defeat": [
			{"speaker": "邓愈", "text": "湖口没截住，陈军巨舰又压回来了！火器虽猛，但弹药快用尽了！"},
			{"speaker": "朱元璋", "text": "火龙枪手先撤，火器不能落在陈军手里。今晚这口湖势先让给他，改日我再连船带旗舰一并讨回来。"},
		],
	},
	13: {
		"victory": [
			{"speaker": "徐达", "text": "主街和府衙都拿下了，张士诚这口硬撑终于断了。"},
			{"speaker": "常遇春", "text": "这城真能熬，可主街一破、内城一穿，再厚的墙也只是摆设。"},
			{"speaker": "汤和", "text": "城里百姓总算能把门缝推开了。死守了这么久，他们也该喘口气。"},
			{"speaker": "朱元璋", "text": "逐鹿江南，到今日才算真正收官。平江一松，东南就再没人能靠一座深城跟我们对耗了。"},
		],
		"defeat": [
			{"speaker": "汤和", "text": "城下损兵太多，主街也没站住，不能再硬顶了。"},
			{"speaker": "徐达", "text": "门口这口气没抢下来，里头的夹墙就只会越守越死。"},
			{"speaker": "常遇春", "text": "巷子里太碎，再往里送只会白白折人。"},
			{"speaker": "朱元璋", "text": "先撤。平江不是不能打，是不能这么硬耗。今天没剥开的这层深城壳，我迟早要一层层全给它剥下来。"},
		],
	},
	14: {
		"victory": [
			{"speaker": "徐达", "text": "河线以北已经踹开，王保保那道骑阵也续不上气了。"},
			{"speaker": "李文忠", "text": "铁骑也就那样，真被咬住了腿，一样得乱。"},
			{"speaker": "常遇春", "text": "今天不是赶跑一队人，是把元军最能撑场面的那股锐气狠狠干折了。"},
			{"speaker": "朱元璋", "text": "北伐第一步已成。接下来，不只是再往北推，而是要让天下都看清中原这口气已经换到我们手里了。"},
		],
		"defeat": [
			{"speaker": "常遇春", "text": "王保保的骑兵太快了，河线一松，整片平野都要被他们踩碎！"},
			{"speaker": "李文忠", "text": "侧翼没咬住，他们转起来就没完没了。"},
			{"speaker": "徐达", "text": "先退过河，别把整支前军扔在野地里。"},
			{"speaker": "朱元璋", "text": "撤回去，整顿阵型再战。今天没换过来的这口中原气，我就拿下一阵、再下一阵，迟早亲手给它换过来。"},
		],
	},
	15: {
		"victory": [
			{"speaker": "徐达", "text": "偏门和御道都开了，元顺帝北逃。大都这座城，到底还是开给了我们。"},
			{"speaker": "常遇春", "text": "外门、内墙、正殿，一层层压过去，元廷最后那口硬气也就剩个空架子了。"},
			{"speaker": "李文忠", "text": "偏门那边已经没人再肯死撑。宫城一乱，整座城也就跟着倒了。"},
			{"speaker": "朱元璋", "text": "自红巾军起义以来，我们终于站到了这里。大元在中原的那口旧气，到今天，算是尽了。"},
		],
		"defeat": [
			{"speaker": "李文忠", "text": "偏门和御道都被拖住了，宫门守军一时啃不穿。"},
			{"speaker": "常遇春", "text": "他们明明已经乱了，可越到宫城里，越像在咬一层硬壳。"},
			{"speaker": "徐达", "text": "退兵城外，别在宫门前把锐气磨光。"},
			{"speaker": "朱元璋", "text": "大都已是孤城，不急这一日。今天没收掉的这最后一层门，我就把它锁死、围透，再亲手把那口旧气掐灭。"},
		],
	},
}

const MISSION_TURN_DIALOGUE_EVENTS := {
	1: [
		{
			"id": "m1_turn_2_pressure",
			"turn": 2,
			"dialogue": [
				{"speaker": "汤和", "text": "流寇没有散，弓手也沿破墙压上来了。"},
				{"speaker": "乡民", "text": "他们追得太近了，我们腿都软了！"},
				{"speaker": "朱元璋", "text": "前面只清一条路就够，别被他们拖住，护着人往溪桥退。"},
			],
		},
		{
			"id": "m1_turn_3_last_push",
			"turn": 3,
			"dialogue": [
				{"speaker": "汤和", "text": "后路也有人摸上来了，再慢半步就要被他们咬住。"},
				{"speaker": "朱元璋", "text": "人往前送，我来断后。只要把这几步顶过去，溪桥就在眼前。"},
			],
		},
	],
	2: [
		{
			"id": "m2_turn_2_flag_pressure",
			"turn": 2,
			"dialogue": [
				{"speaker": "义军", "text": "元兵直奔蓝旗营心来了，还想顺着营门和林侧把我们一刀劈开！"},
				{"speaker": "汤和", "text": "一味往前冲没用，守旗的人一乱，后面的人立刻就散。"},
				{"speaker": "朱元璋", "text": "分人守蓝旗，其余人借林侧压红旗。先把营心续住，再谈营门去路。"},
			],
		},
		{
			"id": "m2_turn_3_hearts_unsettled",
			"turn": 3,
			"dialogue": [
				{"speaker": "义军", "text": "营里还有人在观望，他们都在看这口气最后落到谁手里。"},
				{"speaker": "朱元璋", "text": "那就让他们看清楚。蓝旗守得住，红旗也拿得下，这支队伍才真有往后。"},
			],
		},
		{
			"id": "m2_turn_4_open_the_camp_gate",
			"turn": 4,
			"dialogue": [
				{"speaker": "义军", "text": "蓝旗这口气续住了，可营门外那帮人还想把我们重新堵回营里！"},
				{"speaker": "汤和", "text": "守旗的人别动，能压营门的跟我上。营心不散，这道门就得给我们让开。"},
				{"speaker": "朱元璋", "text": "蓝旗站住，营门再开，这些观望的人才会真往我们这边靠。"},
			],
		},
	],
	3: [
		{
			"id": "m3_turn_2_new_generals",
			"turn": 2,
			"dialogue": [
				{"speaker": "汤和", "text": "徐达把前口撞开了，可中线和两翼要是接不上，阵还是白开。"},
				{"speaker": "朱元璋", "text": "骑兵开阵，弓手压侧，中线把口子接住。能咬成一处，才叫军。"},
			],
		},
		{
			"id": "m3_turn_3_order_takes_shape",
			"turn": 3,
			"dialogue": [
				{"speaker": "徐达", "text": "前锋顶住了，中线也没塌，这支队伍终于开始像一股军了。"},
				{"speaker": "朱元璋", "text": "记住这种接法。今后我们遇到的仗，只会比今天更硬。"},
			],
		},
		{
			"id": "m3_turn_4_hold_the_line",
			"turn": 4,
			"dialogue": [
				{"speaker": "徐达", "text": "前锋、中线、两翼终于咬住了，再不是各打各的。"},
				{"speaker": "汤和", "text": "记住这种接法。往后人再多，阵也得这么拧成一股。"},
				{"speaker": "朱元璋", "text": "今天若能把这口阵气稳到底，我们手里才算真有一支军。"},
			],
		},
	],
	4: [
		{
			"id": "m4_turn_3_hold_gate",
			"turn": 3,
			"dialogue": [
				{"speaker": "义军", "text": "门道和河岸都还在翻人，像要把门楼前这口气一点点磨断！"},
				{"speaker": "汤和", "text": "蓝旗一倒，城里的心就先散。正面我守住，你们把河岸侧面截死！"},
				{"speaker": "朱元璋", "text": "汤和守旗，徐达截快马，弓手压住上路。再撑两轮，这城才算真交到我们手里！"},
			],
		},
		{
			"id": "m4_turn_4_city_trust",
			"turn": 4,
			"dialogue": [
				{"speaker": "义军", "text": "城头有人在看着我们，他们在等我们到底守不守得住。"},
				{"speaker": "朱元璋", "text": "那就让他们看见。今日守住这面旗，明日他们才会把城门真正交给我们。"},
			],
		},
	],
	5: [
		{
			"id": "m5_turn_2_grain_pressure",
			"turn": 2,
			"dialogue": [
				{"speaker": "常遇春", "text": "晒谷场那几个弓手把口子卡死了，硬冲仓门只会把人送上去挨射。"},
				{"speaker": "汤和", "text": "别全堆在仓门口，先拆晒谷场，再断田埂侧路，不然门前只会一直流血。"},
				{"speaker": "朱元璋", "text": "借树林贴近，徐达等破口再冲。粮仓和粮车都经不起久拖。"},
			],
		},
		{
			"id": "m5_turn_3_hungry_army",
			"turn": 3,
			"dialogue": [
				{"speaker": "义军", "text": "弟兄们都知道这仓里是命根子，越往前冲，火气越容易乱。"},
				{"speaker": "朱元璋", "text": "越是这样越不能乱。把仓门拿下来，后面千百人的肚子才真正有着落。"},
			],
		},
		{
			"id": "m5_turn_4_hold_the_granary",
			"turn": 4,
			"dialogue": [
				{"speaker": "常遇春", "text": "仓门松了，别只顾着砍，把粮车和晒谷场一并攥住。"},
				{"speaker": "汤和", "text": "人能往前冲，靠的是后头这口粮。今天拿下，往后才不是天天饿着拼命。"},
				{"speaker": "朱元璋", "text": "守住仓门，粮道就续上了。这一仗争的不是一堆谷子，是整支军往后的脚。"},
			],
		},
	],
	6: [
		{
			"id": "m6_turn_2_crossing_pressure",
			"turn": 2,
			"dialogue": [
				{"speaker": "义军", "text": "桥头、浅滩、码头全把队形拆开了，对岸弓手就等着我们挤成一团！"},
				{"speaker": "常遇春", "text": "别挤成一股，我去逼他们弓手后撤，给桥头和码头口腾一口气。"},
				{"speaker": "朱元璋", "text": "前锋顶桥头，后排压对岸，再顺浅滩过。谁乱挤，谁就先把这道渡口送掉。"},
			],
		},
		{
			"id": "m6_turn_3_beyond_the_river",
			"turn": 3,
			"dialogue": [
				{"speaker": "徐达", "text": "桥头要是稳住了，对岸就不只是敌阵，也是我们往后出兵的路。"},
				{"speaker": "朱元璋", "text": "先把脚站过去。能站过去，江南这盘局才算真正开了。"},
			],
		},
		{
			"id": "m6_turn_4_foothold_beyond_the_river",
			"turn": 4,
			"dialogue": [
				{"speaker": "义军", "text": "桥头这口气顶住了，浅滩那边也有人过去了！"},
				{"speaker": "徐达", "text": "别在岸边停，顺着码头再压半步。脚一站稳，对岸就不只是渡口。"},
				{"speaker": "朱元璋", "text": "把这半步踩实。今日过江，明日我们才有资格谈江南。"},
			],
		},
	],
	7: [
		{
			"id": "m7_turn_2_gate_pressure",
			"turn": 2,
			"dialogue": [
				{"speaker": "汤和", "text": "护城河把队形逼窄了，墙头和门道正等我们在河边挤成一团。"},
				{"speaker": "常遇春", "text": "别都堵在门前，我去压墙头，你们把门道那条缝狠狠干开。"},
				{"speaker": "朱元璋", "text": "别散冲。徐达破门道，汤和顶正面，弓手先把墙头火力清下去。"},
			],
		},
		{
			"id": "m7_turn_3_city_before_us",
			"turn": 3,
			"dialogue": [
				{"speaker": "徐达", "text": "门道前这仗若顶不过去，后面的人就永远觉得我们只会打野仗。"},
				{"speaker": "朱元璋", "text": "那就把门推开。让天下看看，我们不只是能活下来，也能取下一座大城。"},
			],
		},
		{
			"id": "m7_turn_4_break_the_gate",
			"turn": 4,
			"dialogue": [
				{"speaker": "常遇春", "text": "墙头火力已经塌下一截，门道再狠狠干一轮，就能见里头街口！"},
				{"speaker": "徐达", "text": "一进门别乱散，先把门道后的口子站住，不然还是要被他们吐出来。"},
				{"speaker": "朱元璋", "text": "先把城门这口气打穿，再谈城里。天下先看的，就是我们能不能跨过这道门。"},
			],
		},
	],
	8: [
		{
			"id": "m8_turn_2_order_first",
			"turn": 2,
			"dialogue": [
				{"speaker": "朱元璋", "text": "传令，不得扰民。先镇府衙，再稳主街和街口。"},
				{"speaker": "百姓", "text": "若你们真能守规矩，我们才敢把门再开大一点。"},
				{"speaker": "常遇春", "text": "明白。箭往残兵和府衙去，不往民居和市口里偏。"},
			],
		},
		{
			"id": "m8_turn_3_city_breathes",
			"turn": 3,
			"dialogue": [
				{"speaker": "汤和", "text": "街巷里已经有人探头了，他们在看我们会不会跟前几拨兵一样乱。"},
				{"speaker": "朱元璋", "text": "那就让他们安心看。能让一座城先安静下来，比再拿一条街更要紧。"},
			],
		},
		{
			"id": "m8_turn_4_people_reopen_doors",
			"turn": 4,
			"dialogue": [
				{"speaker": "百姓", "text": "街口真静下来了，敢把门再开一扇的人也多了。"},
				{"speaker": "汤和", "text": "守规矩这口气一续上，比多占一条街都值钱。"},
				{"speaker": "朱元璋", "text": "记住今天。能让人敢开门，这城才算真往我们手里转。"},
			],
		},
	],
	9: [
		{
			"id": "m9_turn_2_hold_yamen",
			"turn": 2,
			"dialogue": [
				{"speaker": "义军", "text": "残部直奔蓝旗和校场口来了，军府中轴眼看就要被扯断！"},
				{"speaker": "常遇春", "text": "前面我来压，后头的人不能乱。今日要守的是蓝旗，也是整支军的规矩。"},
				{"speaker": "朱元璋", "text": "守旗如守军心。汤和顶中路，徐达截穿营那条线，别让军府这口气断掉。"},
			],
		},
		{
			"id": "m9_turn_3_rules_take_root",
			"turn": 3,
			"dialogue": [
				{"speaker": "徐达", "text": "人一多，就更得靠规矩，不然谁都以为自己是在替军里出力。"},
				{"speaker": "朱元璋", "text": "打天下不能总靠几个人拼命。规矩得让所有人都知道，这支军往后该怎么站、怎么打。"},
			],
		},
		{
			"id": "m9_turn_4_discipline_holds",
			"turn": 4,
			"dialogue": [
				{"speaker": "徐达", "text": "蓝旗还在，校场也没乱，这支军总算不是一拥而上的人堆。"},
				{"speaker": "常遇春", "text": "规矩立住了，往后再碰硬仗，才不会一散就各顾各的。"},
				{"speaker": "朱元璋", "text": "把这口号令守到底。今日稳住军府，明日这支军才撑得起更大的战场。"},
			],
		},
	],
	10: [
		{
			"id": "m10_turn_2_longwan_ambush",
			"turn": 2,
			"dialogue": [
				{"speaker": "汤和", "text": "陈军水卒沿窄路压来了，湾口还没收死，谁先亮刀谁就先把局打坏。"},
				{"speaker": "徐达", "text": "他们再往前半截，侧腰和退路就一块露出来了。"},
				{"speaker": "朱元璋", "text": "汤和先顶住，别让正面先散。徐达断腰，常遇春压弓手，这一口得一并合上。"},
			],
		},
		{
			"id": "m10_turn_3_close_the_pocket",
			"turn": 3,
			"dialogue": [
				{"speaker": "义军", "text": "陈军已经挤进湾口，可水寨那边还想往回收，像要把退路重新咬开！"},
				{"speaker": "徐达", "text": "别让他们把这口子再翻回来。侧腰一断死，水湾就会自己把他们吞进去。"},
				{"speaker": "朱元璋", "text": "正面继续顶住，别贪着乱追。先把龙湾这只口袋收死，再谈红旗和追兵。"},
			],
		},
		{
			"id": "m10_turn_4_break_the_waterline",
			"turn": 4,
			"dialogue": [
				{"speaker": "义军", "text": "湾口已经合上，陈军水寨和退船都乱成一团了！"},
				{"speaker": "徐达", "text": "别给他们往回翻的空，断腰那条线再压死半步，水上这口势就彻底归我们。"},
				{"speaker": "朱元璋", "text": "正面顶住，侧腰收紧。今日把龙湾这一口收到底，江上人心就知道谁占势。"},
			],
		},
	],
	11: [
		{
			"id": "m11_turn_2_hongdu_bridge",
			"turn": 2,
			"dialogue": [
				{"speaker": "义军", "text": "桥口、湖汊、蓝旗前三处一齐吃紧，陈军就在等我们先漏一口气！"},
				{"speaker": "朱文正", "text": "邓愈守旗，赵德胜截桥，薛显补湖汊。今天不是守一处，是三口气一口都不能断。"},
				{"speaker": "薛显", "text": "哪边先松我就先顶哪边，桥口和湖汊今天一尺都不能让。"},
			],
		},
		{
			"id": "m11_turn_3_hold_the_three_breaths",
			"turn": 3,
			"dialogue": [
				{"speaker": "义军", "text": "桥口暂时顶住了，可湖汊和蓝旗前还在一阵阵往里渗人！"},
				{"speaker": "朱文正", "text": "顶住就别换气。桥口、湖汊、城心三处得一起稳，少一处都叫守漏了。"},
				{"speaker": "邓愈", "text": "蓝旗前我继续扛，你们别把补位的人全耗在桥面上。"},
			],
		},
		{
			"id": "m11_turn_4_city_still_breathes",
			"turn": 4,
			"dialogue": [
				{"speaker": "义军", "text": "桥口还顶得住，蓝旗前的人也没散，陈军这口气像快换不过来了！"},
				{"speaker": "朱文正", "text": "就是现在。桥口、湖汊、城心三处都别松，城还在，人心就在。"},
				{"speaker": "邓愈", "text": "蓝旗前我继续扛，你们只管把敢往门楼上压的人打回水里。"},
			],
		},
	],
	12: [
		{
			"id": "m12_turn_2_fire_attack",
			"turn": 2,
			"dialogue": [
				{"speaker": "焦立", "text": "火龙枪装填已毕！请将军下令。"},
				{"speaker": "俞通海", "text": "侧水道我给你们撕开了，趁这口子还在，照着旗舰船头狠狠干！"},
				{"speaker": "朱元璋", "text": "好——火龙枪手，列阵船头。先压住侧水道，把火势和铁砂都送到陈友谅旗舰脸前！"},
				{"speaker": "【轰——！】", "text": "火龙枪齐发，白烟弥漫湖面。陈军巨舰上传来惊呼和惨叫，铁砂将船楼打成了筛子。"},
				{"speaker": "徐达", "text": "他们的船乱了！趁现在——全军压上！"},
			],
		},
		{
			"id": "m12_turn_3_lock_the_flagship",
			"turn": 3,
			"dialogue": [
				{"speaker": "廖永忠", "text": "外圈楼船还想往回合，我盯着这条侧水道，谁也别让它重新合上！"},
				{"speaker": "常遇春", "text": "旗舰那边乱起来了，可外圈楼船还在挡，侧水道这口火势不能断！"},
				{"speaker": "徐达", "text": "先别贪着追沉船，顺着水道把前脸压歪，逼他们的旗舰彻底转不回来。"},
				{"speaker": "朱元璋", "text": "压住侧水道，把火龙枪和火攻继续送过去。先叫陈友谅的旗舰乱透，湖面这口势才会真翻。"},
			],
		},
		{
			"id": "m12_turn_4_firestorm",
			"turn": 4,
			"dialogue": [
				{"speaker": "常遇春", "text": "陈军旗舰在往后撤！侧水道已经让出来了，火龙枪的火力把他们打怕了！"},
				{"speaker": "朱元璋", "text": "追！火龙枪手压住船头，顺着风头推，别让他们有喘息之机。今日必要在湖上定江南！"},
				{"speaker": "焦立", "text": "火药还剩三成，但够再打一轮齐射。将军，这一仗打完——火器的威名怕是再也藏不住了。"},
			],
		},
	],
	13: [
		{
			"id": "m13_turn_2_gate_push",
			"turn": 2,
			"dialogue": [
				{"speaker": "汤和", "text": "正门箭矢太密，主街口还没站住，后头的人根本送不上来。"},
				{"speaker": "徐达", "text": "给我一口门缝就够。我先钉进去，你们别让他们把主街口再堵回去。"},
				{"speaker": "朱元璋", "text": "常遇春盯死侧巷，别让张士信横切出来。主街不稳，前头这口气就全白打。"},
			],
		},
		{
			"id": "m13_turn_3_street_hold",
			"turn": 3,
			"dialogue": [
				{"speaker": "义军", "text": "主街口抢下来了，可两边侧巷还在往外冒人，像要把我们这口子重新咬断！"},
				{"speaker": "汤和", "text": "别贪着往里冲，先把街口两边钉牢。主街一丢，前头全得白打。"},
				{"speaker": "朱元璋", "text": "徐达继续顶前脸，常遇春看死侧巷。只要主街不乱，内城那道夹墙就只是死墙。"},
			],
		},
		{
			"id": "m13_turn_4_inner_wall",
			"turn": 4,
			"dialogue": [
				{"speaker": "义军", "text": "城门已破，但内城还有一道夹墙，张士信就在府衙前死守！"},
				{"speaker": "常遇春", "text": "那就狠狠干到他脸上。主街都让出来了，他守的也只剩最后一口硬气。"},
				{"speaker": "朱元璋", "text": "一鼓作气。破了内城，张士诚就再没有地方能把这一城人心拢回去。"},
			],
		},
	],
	14: [
		{
			"id": "m14_turn_2_cavalry_flank",
			"turn": 2,
			"dialogue": [
				{"speaker": "常遇春", "text": "元军铁骑从侧翼压过来了，河线一松，他们就能把整片平野卷起来！"},
				{"speaker": "李文忠", "text": "我先去咬住那道侧翼，别让他们跑出转身的空。"},
				{"speaker": "朱元璋", "text": "弓手压正面，骑兵盯两翼。先别让平野卷起来，再把王保保的阵脚一点点拧断。"},
			],
		},
		{
			"id": "m14_turn_3_hold_the_bank",
			"turn": 3,
			"dialogue": [
				{"speaker": "徐达", "text": "河线已经松开一道口子，但两翼还没完全压住，谁先乱过河谁就先被咬。"},
				{"speaker": "李文忠", "text": "上翼我先扛着，你们别把整队都塞到河滩里。"},
				{"speaker": "朱元璋", "text": "先分人盯侧翼，再过中军。今天要的是把这口中原气换过来，不是比谁先冲得快。"},
			],
		},
		{
			"id": "m14_turn_4_river_crossing",
			"turn": 4,
			"dialogue": [
				{"speaker": "徐达", "text": "河对岸就是王保保的中军。河线已经松了，这时候不过，前面白打。"},
				{"speaker": "常遇春", "text": "我先过，把他们的前脸狠狠干歪。"},
				{"speaker": "朱元璋", "text": "全军过河。过了这条线，北地就不再只是元军的马场，而是我们的前路。"},
			],
		},
	],
	15: [
		{
			"id": "m15_turn_2_gate_breach",
			"turn": 2,
			"dialogue": [
				{"speaker": "义军", "text": "外门已经撞开了！可宫城里头还有一道内墙，偏门也在关，他们就等着把我们拆在几层门里！"},
				{"speaker": "李文忠", "text": "我去摸偏门。只盯正门，反而会被他们拖在御道上。"},
				{"speaker": "徐达", "text": "不要停。外门只是第一层，趁他们心乱，把偏门、御道、内墙几口一起顶开！"},
			],
		},
		{
			"id": "m15_turn_3_inner_gates",
			"turn": 3,
			"dialogue": [
				{"speaker": "义军", "text": "御道前顶住了，可偏门和内墙把人马拆成了两截，像要把我们生生耗死在宫城口！"},
				{"speaker": "李文忠", "text": "偏门我来咬，你们别全挤正道。宫城最会拿这几层口子耗人。"},
				{"speaker": "徐达", "text": "正面稳住，侧门别断。只要里外两道口一起开，宫城就再也续不回那口旧气了。"},
			],
		},
		{
			"id": "m15_turn_4_palace",
			"turn": 4,
			"dialogue": [
				{"speaker": "李文忠", "text": "宫城里已经乱了，元廷大员挤着偏门往外逃！"},
				{"speaker": "常遇春", "text": "跑得越乱越好。正殿前那面旗一倒，这口旧气就再也续不上了。"},
				{"speaker": "徐达", "text": "占住宫城正殿，迎主公入城。大元，到此为止。"},
			],
		},
	],
}

const LEADER_DEFEAT_MESSAGES := {
	10: "朱元璋撤退，龙湾口子被反咬，设伏失利。按 R 重开。",
	11: "朱文正撤退，洪都驰援失败。按 R 重开。",
	12: "朱元璋撤退，旗舰未压住，鄱阳湖决战失败。按 R 重开。",
	13: "朱元璋撤退，平江城下攻势崩散。按 R 重开。",
	14: "朱元璋撤退，河线崩开，北伐失利。按 R 重开。",
	15: "徐达撤退，宫门前攻势断了，大都入城失败。按 R 重开。",
}
const BOSS_VICTORY_MESSAGES := {
	1: "流寇头目撤退，战斗胜利。按 R 重开。",
	2: "元军指挥撤退，战斗胜利。按 R 重开，按 N 下一关。",
	3: "元军压阵官撤退，整军胜利。按 R 重开，按 N 下一关。",
	4: "元军先锋撤退，滁州守住了。按 R 重开，按 N 下一关。",
	5: "守粮官撤退，和州粮仓到手。按 R 重开，按 N 下一关。",
	6: "渡口守将撤退，采石渡口已下。按 R 重开，按 N 下一关。",
	7: "城门守将撤退，集庆城外战胜利。按 R 重开，按 N 下一关。",
	8: "残元都尉撤退，应天府衙已定。按 R 重开，按 N 下一关。",
	9: "残部统领撤退，应天整军完成。按 R 重开，按 N 下一关。",
	10: "陈军先锋撤退，龙湾设伏胜利。按 R 重开，按 N 下一关。",
	11: "陈军都督撤退，洪都驰援胜利。按 R 重开，按 N 下一关。",
	12: "陈友谅撤退，鄱阳湖决战胜利。按 R 重开，按 N 下一关。",
	13: "张士诚撤退，平江之战胜利。按 R 重开，按 N 下一关。",
	14: "王保保撤退，北伐中原胜利。按 R 重开，按 N 下一关。",
	15: "元顺帝撤退，大都入城胜利。按 R 重开，按 N 下一关。",
}
const ENEMY_FLAG_VICTORY_MESSAGES := {
	2: "红旗已下，濠州营门这口气总算站住了。按 R 重开，按 N 下一关。",
	5: "粮仓红旗已夺，和州这一口军粮算是攥住了。按 R 重开，按 N 下一关。",
	6: "渡口红旗已下，采石江岸终于被我军踩稳。按 R 重开，按 N 下一关。",
	7: "城门红旗已夺，集庆外城这道口子被硬生生撕开了。按 R 重开，按 N 下一关。",
	8: "府衙红旗已下，应天主街和府前局面先稳住了。按 R 重开，按 N 下一关。",
	10: "湾口红旗已下，龙湾这只口袋算是彻底收紧了。按 R 重开，按 N 下一关。",
	12: "旗舰红旗已下，鄱阳湖上的胜势终于压到我军这边。按 R 重开，按 N 下一关。",
	13: "府衙红旗已下，平江十字主街和内城气势一并倒向我军。按 R 重开，按 N 下一关。",
	14: "中军红旗已下，河线以北这一阵终于被我军踹开。按 R 重开，按 N 下一关。",
	15: "宫城红旗已下，偏门、御道、正殿这一层层旧势都压垮了。按 R 重开，按 N 下一关。",
}

const FLAG_CAPTURE_VICTORY_MISSIONS := [2, 5, 6, 7, 8, 10, 12, 13, 14, 15]
const PLAYER_FLAG_DEFEAT_MESSAGES := {
	2: "蓝旗被夺，战斗失败。按 R 重开。",
	4: "蓝旗被夺，滁州失守。按 R 重开。",
	9: "蓝旗被夺，战斗失败。按 R 重开。",
	11: "蓝旗被夺，桥口也跟着失住，洪都失守。按 R 重开。",
}
const HOLDOUT_VICTORY_MESSAGES := {
	4: "守至第 5 回合，滁州保卫战胜利。按 R 重开，按 N 下一关。",
	9: "守至第 5 回合，应天整军胜利。按 R 重开，按 N 下一关。",
	11: "守至第 5 回合，洪都驰援胜利。按 R 重开，按 N 下一关。",
}
const DEFENSE_FLAG_PRESSURE_MISSIONS := [2, 4, 9, 11]

var mission_data_loader: Variant = MissionDataLoader.new()
var mission_briefs_cache: Dictionary = {}
var mission_setup_base_cache: Dictionary = {}
var mission_setup_units_cache: Dictionary = {}
var mission_terrain_specs_cache: Dictionary = {}

func max_mission_id() -> int:
	var max_id := 0
	for mission_id in _mission_briefs().keys():
		max_id = maxi(max_id, int(mission_id))
	return max_id

func get_mission_brief(mission_id: int) -> Dictionary:
	return _mission_briefs().get(mission_id, INVALID_MISSION).duplicate()

func get_mission_setup(mission_id: int) -> Dictionary:
	var setup: Dictionary = MISSION_SETUPS.get(mission_id, INVALID_SETUP).duplicate(true)
	var setup_units: Dictionary = _mission_setup_units().get(mission_id, {}).duplicate(true)
	var setup_base: Dictionary = _mission_setup_base().get(mission_id, {}).duplicate(true)
	for key in setup_units.keys():
		setup[key] = setup_units[key]
	for key in setup_base.keys():
		setup[key] = setup_base[key]
	return setup

func get_terrain_spec(mission_id: int) -> Dictionary:
	return _mission_terrain_specs().get(mission_id, INVALID_TERRAIN_SPEC).duplicate(true)

func get_intro_dialogue(mission_id: int) -> Array:
	return MISSION_INTRO_DIALOGUES.get(mission_id, []).duplicate(true)

func get_result_dialogue(mission_id: int, result: String) -> Array:
	var result_dialogues: Dictionary = MISSION_RESULT_DIALOGUES.get(mission_id, {})
	return (result_dialogues.get(result, []) as Array).duplicate(true)

func get_turn_dialogue_event(mission_id: int, turn: int) -> Dictionary:
	for event in MISSION_TURN_DIALOGUE_EVENTS.get(mission_id, []):
		var event_dict := event as Dictionary
		if int(event_dict["turn"]) == turn:
			return event_dict.duplicate(true)
	return {}

func turn_dialogue_events(mission_id: int) -> Array:
	var result: Array = []
	for event in MISSION_TURN_DIALOGUE_EVENTS.get(mission_id, []):
		result.append((event as Dictionary).duplicate(true))
	return result

func boss_victory_message(mission_id: int, boss_name: String) -> String:
	return str(BOSS_VICTORY_MESSAGES.get(
		mission_id,
		boss_name + "撤退，战斗胜利。按 R 重开，按 N 下一关。"
	))

func enemy_flag_victory_message(mission_id: int) -> String:
	return str(ENEMY_FLAG_VICTORY_MESSAGES.get(
		mission_id,
		"已占领敌方营旗，战斗胜利。按 R 重开，按 N 下一关。"
	))

func victory_log_line(mission_id: int) -> String:
	var lines := {
		1: "战局已定：溪桥前这口活路，总算被硬生生护出来了。",
		2: "战局已定：濠州营门和红旗这口势都站住了，营里那口摇晃的人心也开始往这边拢。",
		3: "战局已定：中线和两翼终于接成一股，这支队伍第一次真像一支吃得住号令的军。",
		4: "战局已定：滁州门楼和河岸这两口守势都没断，城里刚聚起来的信任也就没散。",
		5: "战局已定：仓门和晒谷场一攥住，粮仓这口命脉才真正落到我军手里。",
		6: "战局已定：桥头、浅滩、渡口一层层踩稳，眼前看的就不只是这一片江岸了。",
		7: "战局已定：门道和墙下杀路这层僵局终于被撕开，天下也开始认真看这支军。",
		8: "战局已定：府衙和主街的乱声压下去，应天这座城才算肯把门缝推开一点。",
		9: "战局已定：蓝旗和军府中轴都立住了，应天诸军这才真正有了规矩。",
		10: "战局已定：龙湾这只口袋已经收紧，江面上的主动权开始往我军这边翻。",
		11: "战局已定：洪都桥口、湖汊、城心这三道口子都续上了气，陈军最狠的一波先被顶住了。",
		12: "战局已定：侧水道和旗舰都压住了，鄱阳湖上的胜势终于彻底倒向我军。",
		13: "战局已定：平江十字主街和内城一松，张士诚靠一座深城死熬的路也就走到头了。",
		14: "战局已定：河线以北这一阵已经被我军踹开，元军最能撑场面的骑阵也开始发虚。",
		15: "战局已定：偏门、御道、宫城正殿这一层层旧势都垮下去，大元在中原的那口气终于尽了。",
	}
	return str(lines.get(mission_id, "战局已定：此战已分胜负。"))

func boss_defeat_report_line(mission_id: int, boss_name: String) -> String:
	var lines := {
		1: "战报：" + boss_name + "一倒，田埂上的追兵立刻散了，溪桥前终于让出一口活路。",
		2: "战报：" + boss_name + "被压退，营门和红旗这口势一稳，濠州义军开始认这支新队伍。",
		3: "战报：" + boss_name + "败退，中线和两翼总算接成一股，这场整军演战终于打出了成军的样子。",
		4: "战报：" + boss_name + "一退，门楼和河岸这两道守线就稳了下来。",
		5: "战报：" + boss_name + "倒下，仓门和晒谷场一松，粮仓这口命脉总算被我军攥住。",
		6: "战报：" + boss_name + "失守，桥头和浅滩终于被我军撕开一道口子。",
		7: "战报：" + boss_name + "一倒，门道和墙下杀路这口僵局终于被打穿。",
		8: "战报：" + boss_name + "败走，府衙和主街上的残兵再也撑不起场面。",
		9: "战报：" + boss_name + "撤退，蓝旗和军府中轴前的整军秩序算是真正立住了。",
		10: "战报：" + boss_name + "被破，龙湾水湾这只口袋终于彻底收紧，敌军水寨当场乱桨。",
		11: "战报：" + boss_name + "撑不住了，洪都桥口和蓝旗前这口气总算一起续上。",
		12: "战报：" + boss_name + "一败，鄱阳湖上的胜势终于倒向我军。",
		13: "战报：" + boss_name + "退走，平江十字主街终于被我军楔开，深城那口硬气开始漏了。",
		14: "战报：" + boss_name + "被压退，河线以北这道军阵大门总算被北伐军踹开。",
		15: "战报：" + boss_name + "北逃，元廷在中原的那口旧气也就此断了。",
	}
	return str(lines.get(mission_id, "战报：" + boss_name + "败退，敌阵已乱。"))

func boss_defeat_aftermath_line(mission_id: int, boss_name: String) -> String:
	var lines := {
		1: "余波：乡民腿一软又赶紧往前冲，溪桥边终于有人敢回头招手了。",
		2: "余波：营里原本观望的人开始往营门这边靠，蓝旗下那口心气算是接上了。",
		3: "余波：新收的兵不再乱挤乱撞，中线和两翼的队列第一次真正能彼此咬住了。",
		4: "余波：门楼和河岸一齐传来喝彩，守旗的弟兄终于能喘上一口气。",
		5: "余波：看仓门的敌兵先乱了，后面的义军立刻扑向晒谷场、粮车和仓栏。",
		6: "余波：桥头一松，后队立刻顺着浅滩往前压，渡口上的喊杀一下子高了半截。",
		7: "余波：护城河边的僵线断开，前锋的脚步终于敢往门道和城门根下贴。",
		8: "余波：府衙前和主街边关着的门板慢慢开了一条缝，城里人开始敢往外看。",
		9: "余波：蓝旗和军府前的乱声压下去了，队伍里的号令第一次传得又稳又直。",
		10: "余波：水寨边的橹桨一下乱了，伏兵的火势顺着风头直往湾口和寨船上压。",
		11: "余波：桥口守军齐齐提气，洪都城心蓝旗前那阵乱声终于先压了下去。",
		12: "余波：湖面上的陈军先乱了桨，随后整片水阵都开始往后缩。",
		13: "余波：平江主街两边先失了声，城内那股死守到底的劲明显松了。",
		14: "余波：元军前阵一散，两翼铁骑也不敢再兜，北伐诸军顺着缺口把战线往前推开。",
		15: "余波：宫城里的人心先垮了，偏门和御道上的逃散脚步声比刀兵声还乱。",
	}
	return str(lines.get(mission_id, "余波：" + boss_name + "一退，敌阵余势也跟着散了。"))

func defeat_log_line(mission_id: int) -> String:
	var lines := {
		1: "失败：溪桥前这口活路没护出来，乡民和断后的队伍先被追兵冲散了。",
		2: "失败：蓝旗和营门这口心气一散，濠州刚聚起来的人心又被打回去了。",
		3: "失败：中线和两翼没能接成一股，这支队伍还没真拧成军。",
		4: "失败：门楼或河岸一松，滁州城里的那口信任先散了。",
		5: "失败：仓门和晒谷场没拿住，粮道这口命脉还攥不进我军手里。",
		6: "失败：桥头和浅滩一乱，采石渡口这层渡江口子就没能真正踩稳。",
		7: "失败：门道和墙下杀路没撕开，集庆城门前的攻势先被卡死了。",
		8: "失败：府衙和主街没压稳，应天城里那口安民的气先翻回去了。",
		9: "失败：蓝旗和军府中轴一乱，应天整军刚立起来的规矩又被冲散了。",
		10: "失败：陈军没被送进水湾，龙湾这道伏势先散了。",
		11: "失败：桥口或蓝旗一松，洪都城心先乱了。",
		12: "失败：侧水道没站住，火势和火龙枪都压不到旗舰。",
		13: "失败：十字主街没抢住，平江攻势被夹城一点点磨散了。",
		14: "失败：河线一乱，两翼铁骑把前军整片卷开了。",
		15: "失败：外门后没续上内层攻势，宫城几道口把我军拖住了。",
	}
	return str(lines.get(mission_id, "失败：队伍被迫撤离。"))

func leader_defeat_message(mission_id: int, leader_name: String) -> String:
	return str(LEADER_DEFEAT_MESSAGES.get(
		mission_id,
		leader_name + "撤退，战斗失败。按 R 重开。"
	))

func allows_enemy_flag_capture_victory(mission_id: int) -> bool:
	return FLAG_CAPTURE_VICTORY_MISSIONS.has(mission_id)

func player_flag_defeat_message(mission_id: int) -> String:
	return str(PLAYER_FLAG_DEFEAT_MESSAGES.get(mission_id, ""))

func holdout_victory_message(mission_id: int) -> String:
	return str(HOLDOUT_VICTORY_MESSAGES.get(mission_id, ""))

func has_defense_flag_pressure(mission_id: int) -> bool:
	return DEFENSE_FLAG_PRESSURE_MISSIONS.has(mission_id)

func civilian_escape_path(mission_id: int) -> Array[Vector2i]:
	if mission_id == 1:
		return MISSION_ONE_CIVILIAN_ESCAPE_PATH.duplicate()
	var path: Array[Vector2i] = []
	return path

func civilian_escape_goal(mission_id: int) -> int:
	return 2 if mission_id == 1 else 0

func civilian_escape_cell(mission_id: int) -> Vector2i:
	var path := civilian_escape_path(mission_id)
	if path.is_empty():
		return Vector2i(-1, -1)
	return path[path.size() - 1]

func event_anchor_cells(mission_id: int) -> Dictionary:
	return (get_mission_setup(mission_id).get("event_anchor_cells", {}) as Dictionary).duplicate(true)

func turn_event_anchor_links(mission_id: int) -> Dictionary:
	return (get_mission_setup(mission_id).get("turn_event_anchor_links", {}) as Dictionary).duplicate(true)

func turn_event_anchor_names(mission_id: int, event_id: String) -> Array[String]:
	var anchor_names: Array[String] = []
	for anchor_name in (turn_event_anchor_links(mission_id).get(event_id, []) as Array):
		anchor_names.append(str(anchor_name))
	return anchor_names

func threat_forecast_anchor_links(mission_id: int) -> Dictionary:
	return (get_mission_setup(mission_id).get("threat_forecast_anchor_links", {}) as Dictionary).duplicate(true)

func threat_forecast_anchor_names(mission_id: int, current_turn: int) -> Array[String]:
	var anchor_names: Array[String] = []
	for anchor_name in (threat_forecast_anchor_links(mission_id).get(str(current_turn), []) as Array):
		anchor_names.append(str(anchor_name))
	return anchor_names

func camp_anchor_links(mission_id: int) -> Dictionary:
	return (get_mission_setup(mission_id).get("camp_anchor_links", {}) as Dictionary).duplicate(true)

func camp_anchor_names(mission_id: int, section_name: String) -> Array[String]:
	var anchor_names: Array[String] = []
	for anchor_name in (camp_anchor_links(mission_id).get(section_name, []) as Array):
		anchor_names.append(str(anchor_name))
	return anchor_names

func setup_text_anchor_links(mission_id: int) -> Dictionary:
	return (get_mission_setup(mission_id).get("setup_text_anchor_links", {}) as Dictionary).duplicate(true)

func setup_text_anchor_names(mission_id: int, text_key: String) -> Array[String]:
	var anchor_names: Array[String] = []
	for anchor_name in (setup_text_anchor_links(mission_id).get(text_key, []) as Array):
		anchor_names.append(str(anchor_name))
	return anchor_names

func result_dialogue_anchor_links(mission_id: int) -> Dictionary:
	return (get_mission_setup(mission_id).get("result_dialogue_anchor_links", {}) as Dictionary).duplicate(true)

func result_dialogue_anchor_names(mission_id: int, result_key: String) -> Array[String]:
	var anchor_names: Array[String] = []
	for anchor_name in (result_dialogue_anchor_links(mission_id).get(result_key, []) as Array):
		anchor_names.append(str(anchor_name))
	return anchor_names

func reinforcement_events(mission_id: int, turn: int) -> Array:
	var result: Array = []
	for event in MISSION_REINFORCEMENTS.get(mission_id, []):
		var event_dict := event as Dictionary
		if int(event_dict.get("turn", 0)) == turn:
			result.append(event_dict.duplicate(true))
	return result

func reinforcement_schedule(mission_id: int) -> Array:
	var result: Array = []
	for event in MISSION_REINFORCEMENTS.get(mission_id, []):
		result.append((event as Dictionary).duplicate(true))
	return result

func terrain_name_at(mission_id: int, cell: Vector2i) -> String:
	var spec := get_terrain_spec(mission_id)
	for layer in spec["layers"]:
		var layer_dict := layer as Dictionary
		if _cell_matches_layer(cell, layer_dict):
			return str(layer_dict["terrain"])
	return str(spec["default"])

func objective_summary(mission_id: int, optional_progress: int, optional_goal: int) -> String:
	var brief := get_mission_brief(mission_id)
	var optional_text := str(brief["optional"])
	if optional_goal > 0:
		optional_text += "（当前 " + str(optional_progress) + "/" + str(optional_goal) + "）"
	return (
		"胜利：" + str(brief["victory"])
		+ "；失败：" + str(brief["defeat"])
		+ "；可选：" + optional_text
		+ "；教学：" + str(brief["teaching"])
	)

func status_hint_text(mission_id: int) -> String:
	match mission_id:
		1:
			return "乡民会自动撤离；被敌贴身会停步；追兵优先追乡民。"
		2:
			return "蓝旗是营心；营墙不能穿，只能顶营门或绕林侧切红旗。"
		4:
			return "门楼前要守旗；上路门道和下路河岸都要分兵盯住。"
		5:
			return "仓门别硬耗；先拆晒谷场火力，再借田埂侧切红旗。"
		6:
			return "桥头、码头、浅滩要分步抢；别在窄口和湿岸边挤成一团。"
		7:
			return "先清墙头，再贴门道；谁在护城河边散开，谁就会被压住。"
		8:
			return "先压住府衙残兵，再稳主街和民居街口；军纪比多抢一格更要紧。"
		9:
			return "蓝旗是军府中枢；中路号令不能断，两翼营舍也别被冲散。"
		10:
			return "先把陈军送进水湾，再从伏兵林和侧腰一起收口。"
		11:
			return "桥口、湖汊、门楼前是一条命；哪处先松，城心就会跟着乱。"
		12:
			return "先站住侧水道，再借风头和火龙枪往旗舰脸上压。"
		13:
			return "城门只是第一层；先抢十字主街，再顺侧巷压内城，别在壕边散掉。"
		14:
			return "河线先站住，别让铁骑从两翼兜起来；谁先撕开中军，谁就拿住北地的气口。"
		15:
			return "外门破了不算完；御道、偏门、内墙要一起压，别让元廷在宫城里缓过气。"
	return ""

func threat_forecast_text(mission_id: int, current_turn: int) -> String:
	match mission_id:
		1:
			if current_turn <= 1:
				return "敌情：第 2 回合上方追兵与弓手会压上田埂。"
			if current_turn == 2:
				return "敌情：第 3 回合后路追兵会贴近撤离线。"
		2:
			if current_turn == 1:
				return "敌情：先稳蓝旗营心；元兵会沿营门正口和林侧两路试着把乱营撕开。"
			if current_turn == 2:
				return "敌情：下一步要看谁先摸到红旗去路，别让守蓝旗的人全被正门拖死。"
			if current_turn == 3:
				return "敌情：第 4 回合要把营门再推开，别让守蓝旗的人又被正口和红旗去路两头拖住。"
		3:
			if current_turn == 1:
				return "敌情：先把中线站住；元军压阵官会盯着徐达开阵后的第一道缺口反压。"
			if current_turn == 3:
				return "敌情：第 4 回合要看前锋、中线、两翼能不能一直咬成一股，别让开阵后又各自为战。"
		4:
			if current_turn == 1:
				return "敌情：门楼和河岸会同时吃压，哪一边先松，蓝旗前就得补第二口气。"
			if current_turn == 2:
				return "敌情：下一步会咬侧路快马，别让徐达和守旗的人被两头拆开。"
			if current_turn == 3:
				return "敌情：第 4 回合城里人心会盯着蓝旗和门楼，别让守旗线先松。"
		5:
			if current_turn == 1:
				return "敌情：先拆晒谷场火力；仓门正口很硬，田埂侧路才是真正会咬人的那口子。"
			if current_turn == 2:
				return "敌情：下一步要么开仓门，要么断侧路，别两边都摸一半。"
			if current_turn == 3:
				return "敌情：第 4 回合该把仓门、粮车、晒谷场一并捏住，别只顾追人把粮道放空。"
		6:
			if current_turn == 1:
				return "敌情：桥头、浅滩、码头会把队形拆开，对岸弓手就等你在窄口挤成一团。"
			if current_turn == 2:
				return "敌情：下一步要有人顶桥头、有人踩浅滩，别把前后排全塞进同一格口子。"
			if current_turn == 3:
				return "敌情：第 4 回合要把桥头站成前脚，顺着码头再压半步，别过了江还停在岸边。"
		7:
			if current_turn == 1:
				return "敌情：墙头和门道会一齐压你，谁先在护城河边散开，谁就先被射停。"
			if current_turn == 2:
				return "敌情：下一步得贴门道撞城门，别让清墙头的人和破门的人脱节。"
			if current_turn == 3:
				return "敌情：第 4 回合要贴门道穿城门，清墙头和破门的人得一起到位。"
		8:
			if current_turn == 1:
				return "敌情：先稳府衙和主街；只要街口军纪一松，残兵和百姓的乱声会一起翻起来。"
			if current_turn == 2:
				return "敌情：下一步要盯住市口和民居口，别追残兵追到把主街放空。"
			if current_turn == 3:
				return "敌情：第 4 回合要看谁先敢开门，别让主街刚静下来又被街口乱声翻回去。"
		9:
			if current_turn == 1:
				return "敌情：蓝旗、军府、校场是一口气；残部若冲断中轴，整军这阵就会先乱。"
			if current_turn == 2:
				return "敌情：下一步会两边扯营舍和校场口，别让守蓝旗的人孤在军府前。"
			if current_turn == 3:
				return "敌情：第 4 回合要把蓝旗、校场、军府一口气守到底，别让规矩刚立住又被营舍扯散。"
		13:
			if current_turn == 1:
				return "敌情：先顶住主街口；城头弓手和门线近卫会把第一波推进卡得很死。"
			if current_turn == 2:
				return "敌情：一旦门口松动，张士信会沿内城主街补位，别让前军散进侧巷。"
			if current_turn == 3:
				return "敌情：第 4 回合会转成府衙前夹墙硬守，最好先把主街站稳。"
		10:
			if current_turn == 1:
				return "敌情：先别亮刀；只要陈军还没完全进湾，龙湾这只口袋就还没到收死的时候。"
			if current_turn == 2:
				return "敌情：下一步要收的是侧腰和退路，谁先在正面散了，谁就先把设伏打白。"
			if current_turn == 3:
				return "敌情：第 4 回合要把湾口、水寨、退船一并压死，别让正面先乱。"
		11:
			if current_turn == 1:
				return "敌情：先守桥口、湖汊、城心这三口气；哪一口先漏，陈军就会顺着水网灌进门楼。"
			if current_turn == 2:
				return "敌情：下一步会同时咬桥口和蓝旗前，别让补位的人全被拖在一处。"
			if current_turn == 3:
				return "敌情：第 4 回合会再试桥口和城心最后一口气，三处谁也不能先松。"
		12:
			if current_turn == 1:
				return "敌情：先争侧水道和旗舰前火势；站不住水道，火龙枪和火攻就都送不到陈友谅脸前。"
			if current_turn == 2:
				return "敌情：下一步要把旗舰和外圈楼船一起压乱，别贪追沉船，先守住那口水道火势。"
			if current_turn == 3:
				return "敌情：第 4 回合会借风头逼总压，若旗舰和侧水道还没乱，外圈就会先被硬耗。"
		14:
			if current_turn == 1:
				return "敌情：第 2 回合元军铁骑会从两翼兜起，河线一松就会被整片卷散。"
			if current_turn == 2:
				return "敌情：河线一开，下一步就得有人盯中军、有人卡两翼，别全队一起过河。"
			if current_turn == 3:
				return "敌情：第 4 回合会逼强渡，若侧翼还在乱，中军阵前会被反咬。"
		15:
			if current_turn == 1:
				return "敌情：外门不是终点；禁卫和弓手都缩在御道内层，第一口子开了也别扑太深。"
			if current_turn == 2:
				return "敌情：偏门和内墙会把战线拆开，得有人咬御道、有人摸侧门。"
			if current_turn == 3:
				return "敌情：第 4 回合宫城里会彻底乱起来，先把内层几道口占住再压正殿。"
	return ""

func _mission_briefs() -> Dictionary:
	if mission_briefs_cache.is_empty():
		mission_briefs_cache = mission_data_loader.load_dictionary_by_int_id(MISSION_BRIEFS_PATH, MISSION_BRIEFS)
	return mission_briefs_cache

func _mission_setup_base() -> Dictionary:
	if mission_setup_base_cache.is_empty():
		mission_setup_base_cache = mission_data_loader.load_setup_base_by_int_id(MISSION_SETUPS_BASE_PATH, {})
	return mission_setup_base_cache

func _mission_setup_units() -> Dictionary:
	if mission_setup_units_cache.is_empty():
		mission_setup_units_cache = mission_data_loader.load_setup_units_by_int_id(
			MISSION_SETUP_UNITS_PATH,
			MISSION_SETUPS
		)
	return mission_setup_units_cache

func _mission_terrain_specs() -> Dictionary:
	if mission_terrain_specs_cache.is_empty():
		mission_terrain_specs_cache = mission_data_loader.load_terrain_specs_by_int_id(
			MISSION_TERRAIN_SPECS_PATH,
			MISSION_TERRAIN_SPECS
		)
	return mission_terrain_specs_cache

func _cell_matches_layer(cell: Vector2i, layer: Dictionary) -> bool:
	for row in layer.get("rows", []):
		if cell.y == int(row):
			return true
	for column in layer.get("columns", []):
		if cell.x == int(column):
			return true
	for rect in layer.get("rects", []):
		if _cell_in_rect(cell, rect as Dictionary):
			return true
	for layer_cell in layer.get("cells", []):
		if cell == (layer_cell as Vector2i):
			return true
	return false

func _cell_in_rect(cell: Vector2i, rect: Dictionary) -> bool:
	var x := int(rect["x"])
	var y := int(rect["y"])
	var width := int(rect["width"])
	var height := int(rect["height"])
	return cell.x >= x and cell.x < x + width and cell.y >= y and cell.y < y + height
