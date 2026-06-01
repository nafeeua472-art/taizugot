extends RefCounted

# 天气类型
const CLEAR := 0
const RAIN := 1
const SNOW := 2
const FOG := 3
const WIND := 4
const HEAT := 5

# 天气配置：名称、移动消耗修正、命中修正、火器伤害修正、射程修正、回避修正、描述
const WEATHER_CONFIG := {
	CLEAR: {
		"name": "☀️ 晴天",
		"move_cost_mod": 0,
		"hit_mod": 0,
		"fire_damage_mod": 0,
		"range_mod": 0,
		"evasion_mod": 0,
		"description": "天气晴朗，视野开阔，攻防如常。",
	},
	RAIN: {
		"name": "🌧️ 雨天",
		"move_cost_mod": 1,
		"hit_mod": -10,
		"fire_damage_mod": -30,
		"range_mod": 0,
		"evasion_mod": 5,
		"description": "大雨滂沱，道路泥泞。火铳引信受潮，火器威力大减。",
	},
	SNOW: {
		"name": "❄️ 雪天",
		"move_cost_mod": 2,
		"hit_mod": -15,
		"fire_damage_mod": -20,
		"range_mod": 0,
		"evasion_mod": 10,
		"description": "大雪覆盖，步履维艰。寒气侵蚀引信，火器装填缓慢。",
	},
	FOG: {
		"name": "🌫️ 大雾",
		"move_cost_mod": 0,
		"hit_mod": -20,
		"fire_damage_mod": 0,
		"range_mod": -1,
		"evasion_mod": 15,
		"description": "大雾弥漫，目不能及远。远程攻击大打折扣。",
	},
	WIND: {
		"name": "💨 大风",
		"move_cost_mod": 0,
		"hit_mod": -15,
		"fire_damage_mod": -15,
		"range_mod": -1,
		"evasion_mod": 10,
		"description": "狂风呼啸，箭矢偏移。河中浪急，水战不利。",
	},
	HEAT: {
		"name": "🔥 酷暑",
		"move_cost_mod": 0,
		"hit_mod": -5,
		"fire_damage_mod": 15,
		"range_mod": 0,
		"evasion_mod": -5,
		"description": "烈日当空，盔甲炙人。火铳身管发烫，威力略增但命中略降。",
	},
}

# 各关默认天气（未配置则晴天）
const MISSION_WEATHER := {
	1: CLEAR,
	2: CLEAR,
	3: CLEAR,
	4: RAIN,
	5: CLEAR,
	6: FOG,
	7: CLEAR,
	8: CLEAR,
	9: SNOW,
	10: WIND,
	11: RAIN,
	12: WIND,
	13: CLEAR,
	14: HEAT,
	15: SNOW,
}

static func weather_name(weather_id: int) -> String:
	var config := WEATHER_CONFIG.get(weather_id, WEATHER_CONFIG[CLEAR]) as Dictionary
	return str(config.get("name", "晴天"))

static func weather_description(weather_id: int) -> String:
	var config := WEATHER_CONFIG.get(weather_id, WEATHER_CONFIG[CLEAR]) as Dictionary
	return str(config.get("description", ""))

static func mission_weather(mission_id: int) -> int:
	return MISSION_WEATHER.get(mission_id, CLEAR)

static func move_cost_mod(weather_id: int) -> int:
	var config := WEATHER_CONFIG.get(weather_id, WEATHER_CONFIG[CLEAR]) as Dictionary
	return int(config.get("move_cost_mod", 0))

static func hit_mod(weather_id: int) -> int:
	var config := WEATHER_CONFIG.get(weather_id, WEATHER_CONFIG[CLEAR]) as Dictionary
	return int(config.get("hit_mod", 0))

static func fire_damage_mod(weather_id: int) -> int:
	var config := WEATHER_CONFIG.get(weather_id, WEATHER_CONFIG[CLEAR]) as Dictionary
	return int(config.get("fire_damage_mod", 0))

static func range_mod(weather_id: int) -> int:
	var config := WEATHER_CONFIG.get(weather_id, WEATHER_CONFIG[CLEAR]) as Dictionary
	return int(config.get("range_mod", 0))

static func evasion_mod(weather_id: int) -> int:
	var config := WEATHER_CONFIG.get(weather_id, WEATHER_CONFIG[CLEAR]) as Dictionary
	return int(config.get("evasion_mod", 0))

static func weather_summary(weather_id: int) -> String:
	var config := WEATHER_CONFIG.get(weather_id, WEATHER_CONFIG[CLEAR]) as Dictionary
	var parts: Array[String] = []
	parts.append(str(config.get("name", "")))
	var move_mod := int(config.get("move_cost_mod", 0))
	if move_mod > 0:
		parts.append("移速+" + str(move_mod))
	var hit := int(config.get("hit_mod", 0))
	if hit != 0:
		parts.append(("命中" + str(hit)) if hit < 0 else ("命中+" + str(hit)))
	var fire := int(config.get("fire_damage_mod", 0))
	if fire != 0:
		parts.append(("火器" + str(fire)) if fire < 0 else ("火器+" + str(fire)))
	var range_m := int(config.get("range_mod", 0))
	if range_m < 0:
		parts.append("射程" + str(range_m))
	return "｜".join(parts)
