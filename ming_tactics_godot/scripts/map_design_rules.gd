extends RefCounted

const MAP_DESIGNS_PATH := "res://data/art/mission_map_designs.json"

var design_data: Dictionary = {}

func _init() -> void:
	design_data = _load_design_data()

func mission_design(mission_id: int) -> Dictionary:
	var missions := design_data.get("missions", {}) as Dictionary
	return (missions.get(str(mission_id), {}) as Dictionary).duplicate(true)

func archetype_id(mission_id: int) -> String:
	return str(mission_design(mission_id).get("archetype", ""))

func archetype_description(mission_id: int) -> String:
	var archetypes := design_data.get("archetypes", {}) as Dictionary
	return str(archetypes.get(archetype_id(mission_id), ""))

func visual_landmark(mission_id: int) -> String:
	return str(mission_design(mission_id).get("visual_landmark", ""))

func tactical_question(mission_id: int) -> String:
	return str(mission_design(mission_id).get("tactical_question", ""))

func redesign_notes(mission_id: int) -> String:
	return str(mission_design(mission_id).get("redesign_notes", ""))

func season_id(mission_id: int) -> String:
	return str(mission_design(mission_id).get("season_id", ""))

func art_brief(mission_id: int) -> String:
	var design := mission_design(mission_id)
	if design.is_empty():
		return ""
	return "地图原型：" + archetype_description(mission_id) \
		+ "\n视觉地标：" + visual_landmark(mission_id) \
		+ "\n战术命题：" + tactical_question(mission_id) \
		+ "\n重构备注：" + redesign_notes(mission_id)

func _load_design_data() -> Dictionary:
	if not FileAccess.file_exists(MAP_DESIGNS_PATH):
		return {}
	var text := FileAccess.get_file_as_string(MAP_DESIGNS_PATH)
	var parsed = JSON.parse_string(text)
	if not parsed is Dictionary:
		return {}
	return parsed as Dictionary
