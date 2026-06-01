extends RefCounted

const MISSION_MAP_LAYERS_PATH := "res://data/art/mission_map_layers.json"
const MissionRules = preload("res://scripts/mission_rules.gd")
const TerrainRules = preload("res://scripts/terrain_rules.gd")
const CampRules = preload("res://scripts/camp_rules.gd")

const ANCHOR_TERRAIN_EXPECTATIONS := {
	1: {
		"evacuation_cell": ["road"],
	},
	2: {
		"player_flag_cell": ["village"],
		"enemy_flag_cell": ["village"],
		"camp_gate_cell": ["road"],
		"forest_flank_cell": ["forest"],
		"supply_wagon_cell": ["village"],
	},
	3: {
		"vanguard_break_cell": ["road"],
		"central_line_cell": ["road"],
		"left_wing_cell": ["road"],
		"right_wing_cell": ["road"],
		"command_post_cell": ["village"],
	},
	4: {
		"player_flag_cell": ["village"],
		"gate_tower_cell": ["road"],
		"upper_gate_lane_cell": ["road"],
		"riverbank_lane_cell": ["road"],
	},
	5: {
		"player_flag_cell": ["road"],
		"enemy_flag_cell": ["village"],
		"granary_gate_cell": ["road"],
		"drying_yard_cell": ["road"],
		"granary_inner_cell": ["village"],
	},
	6: {
		"player_flag_cell": ["road"],
		"enemy_flag_cell": ["road"],
		"bridgehead_cell": ["road"],
		"shallows_crossing_cell": ["road"],
		"opposite_wharf_cell": ["road"],
	},
	7: {
		"player_flag_cell": ["road"],
		"enemy_flag_cell": ["road"],
		"wallhead_upper_cell": ["road"],
		"gate_lane_cell": ["road"],
		"wallhead_lower_cell": ["road"],
	},
	8: {
		"player_flag_cell": ["road"],
		"enemy_flag_cell": ["road"],
		"main_street_cell": ["road"],
		"yamen_front_cell": ["road"],
		"residential_order_cell": ["village"],
	},
	9: {
		"player_flag_cell": ["village"],
		"command_axis_cell": ["road"],
		"drill_ground_cell": ["village"],
		"barracks_cell": ["village"],
	},
	10: {
		"player_flag_cell": ["road"],
		"enemy_flag_cell": ["road"],
		"bay_waterline_cell": ["water"],
		"ambush_woods_cell": ["forest"],
		"cutoff_lane_cell": ["road"],
	},
	11: {
		"player_flag_cell": ["village"],
		"enemy_flag_cell": ["road"],
		"bridge_choke_cell": ["road"],
		"bridge_front_pressure_cell": ["grass"],
		"east_pressure_lane_cell": ["road"],
	},
	12: {
		"player_flag_cell": ["village"],
		"enemy_flag_cell": ["village"],
		"side_waterlane_cell": ["road"],
		"flagship_front_cell": ["road"],
		"outer_ring_ship_cell": ["road"],
	},
	13: {
		"player_flag_cell": ["road"],
		"enemy_flag_cell": ["road"],
		"gate_entry_cell": ["road"],
		"main_street_cell": ["road"],
		"side_lane_cell": ["road"],
		"inner_wall_cell": ["road"],
	},
	14: {
		"player_flag_cell": ["road"],
		"enemy_flag_cell": ["road"],
		"river_line_cell": ["road"],
		"left_flank_cell": ["forest"],
		"right_flank_cell": ["road"],
		"central_crossing_cell": ["road"],
	},
	15: {
		"player_flag_cell": ["road"],
		"enemy_flag_cell": ["road"],
		"outer_gate_cell": ["road"],
		"imperial_way_cell": ["road"],
		"inner_wall_cell": ["road"],
		"side_gate_cell": ["road"],
	},
}

var layer_data: Dictionary = {}
var mission_rules := MissionRules.new()
var terrain_rules := TerrainRules.new()
var camp_rules := CampRules.new()

func _init() -> void:
	layer_data = _load_layer_data()

func project_version() -> String:
	return str(layer_data.get("version", "Prototype Unknown"))

func target_pixel_size() -> Vector2i:
	var target := layer_data.get("target_size", {}) as Dictionary
	var pixels := target.get("pixels", []) as Array
	if pixels.size() < 2:
		return Vector2i.ZERO
	return Vector2i(int(pixels[0]), int(pixels[1]))

func runtime_pixel_size() -> Vector2i:
	var target := layer_data.get("target_size", {}) as Dictionary
	var pixels := target.get("runtime_pixels", []) as Array
	if pixels.size() < 2:
		return target_pixel_size()
	return Vector2i(int(pixels[0]), int(pixels[1]))

func master_pixel_size() -> Vector2i:
	var target := layer_data.get("target_size", {}) as Dictionary
	var pixels := target.get("master_pixels", []) as Array
	if pixels.size() < 2:
		return runtime_pixel_size()
	return Vector2i(int(pixels[0]), int(pixels[1]))

func mission_entry(mission_id: int) -> Dictionary:
	var missions := layer_data.get("missions", {}) as Dictionary
	return (missions.get(str(mission_id), {}) as Dictionary).duplicate(true)

func mission_layers(mission_id: int) -> Array[Dictionary]:
	var entry := mission_entry(mission_id)
	if not bool(entry.get("enabled", false)):
		return []
	var layers: Array[Dictionary] = []
	for layer in entry.get("layers", []) as Array:
		layers.append((layer as Dictionary).duplicate(true))
	return layers

func mission_layer_paths(mission_id: int) -> Array[String]:
	var paths: Array[String] = []
	for layer in mission_layers(mission_id):
		var path := str(layer.get("path", ""))
		if path != "":
			paths.append(path)
	return paths

func has_enabled_layers(mission_id: int) -> bool:
	return not mission_layers(mission_id).is_empty()

func concept_reference(mission_id: int) -> String:
	return str(mission_entry(mission_id).get("concept_reference", ""))

func scaled_base_path(mission_id: int) -> String:
	return str(mission_entry(mission_id).get("scaled_base", ""))

func alignment_check_path(mission_id: int) -> String:
	return str(mission_entry(mission_id).get("alignment_check", ""))

func has_enabled_runtime_base(mission_id: int) -> bool:
	var entry := mission_entry(mission_id)
	if not bool(entry.get("enabled", false)):
		return false
	return scaled_base_path(mission_id) != ""

func season_id(mission_id: int) -> String:
	return str(mission_entry(mission_id).get("season_id", ""))

func visual_qc_recommendation(mission_id: int) -> String:
	return str(mission_entry(mission_id).get("visual_qc_recommendation", ""))

func season_profile(mission_id: int) -> Dictionary:
	var profiles := ((layer_data.get("season_policy", {}) as Dictionary).get("profiles", {}) as Dictionary)
	return (profiles.get(season_id(mission_id), {}) as Dictionary).duplicate(true)

func season_prompt_text(mission_id: int) -> String:
	var profile := season_profile(mission_id)
	if profile.is_empty():
		return ""
	return "季节：" + str(profile.get("label", "")) + "。色调：" + str(profile.get("palette", "")) + "。表现：" + str(profile.get("visual_notes", ""))

func missions_pending_visual_qc() -> Array[int]:
	var result: Array[int] = []
	var missions := layer_data.get("missions", {}) as Dictionary
	var ids: Array[int] = []
	for key in missions.keys():
		ids.append(int(str(key)))
	ids.sort()
	for mission_id in ids:
		var entry := mission_entry(mission_id)
		if str(entry.get("redesign_status", "")) == "selected_master_pending_visual_qc":
			result.append(mission_id)
	return result

func missions_ready_to_enable() -> Array[int]:
	var result: Array[int] = []
	for mission_id in missions_pending_visual_qc():
		if visual_qc_recommendation(mission_id) == "ready_to_enable":
			result.append(mission_id)
	return result

func missions_default_formal_bases() -> Array[int]:
	var result: Array[int] = []
	var missions := layer_data.get("missions", {}) as Dictionary
	var ids: Array[int] = []
	for key in missions.keys():
		ids.append(int(str(key)))
	ids.sort()
	for mission_id in ids:
		var entry := mission_entry(mission_id)
		if str(entry.get("redesign_status", "")) == "default_runtime_base_enabled":
			result.append(mission_id)
	return result

func default_formal_terrain_contract_report(
	terrain_specs: Dictionary,
	board_size: Vector2i,
	valid_terrain_names := []
) -> Dictionary:
	var checked_missions := missions_default_formal_bases()
	var passed_missions: Array[int] = []
	var failed_missions: Array[int] = []
	var mission_reports: Dictionary = {}
	for mission_id in checked_missions:
		var terrain_spec := terrain_specs.get(mission_id, {}) as Dictionary
		var report := terrain_contract_report(mission_id, terrain_spec, board_size, valid_terrain_names)
		mission_reports[mission_id] = report
		if bool(report.get("success", false)):
			passed_missions.append(mission_id)
		else:
			failed_missions.append(mission_id)
	var success := not checked_missions.is_empty() and failed_missions.is_empty()
	return {
		"success": success,
		"checked_missions": checked_missions,
		"passed_missions": passed_missions,
		"failed_missions": failed_missions,
		"mission_reports": mission_reports,
		"message": "地图-地形合同通过：默认正式底图批次已和逻辑地形绑定。" if success else "地图-地形合同未通过：默认正式底图批次仍有地图或地形缺口。",
	}

func terrain_contract_report(
	mission_id: int,
	terrain_spec: Dictionary,
	board_size: Vector2i,
	valid_terrain_names := []
) -> Dictionary:
	var entry := mission_entry(mission_id)
	var scaled_base := scaled_base_path(mission_id)
	var alignment_check := alignment_check_path(mission_id)
	var concept_path := concept_reference(mission_id)
	var terrain_layers := terrain_spec.get("layers", []) as Array
	var valid_name_lookup := _valid_terrain_name_lookup(valid_terrain_names)
	var missing_fields: Array[String] = []
	var missing_files: Array[String] = []
	var unknown_terrain_names: Array[String] = []
	var out_of_bounds_cells: Array[String] = []
	var out_of_bounds_rects: Array[String] = []
	var terrain_names: Array[String] = []
	var layer_terrain_names: Array[String] = []
	var terrain_cell_count := 0

	if entry.is_empty():
		missing_fields.append("mission_entry")
	if not bool(entry.get("enabled", false)):
		missing_fields.append("enabled")
	if str(entry.get("redesign_status", "")) != "default_runtime_base_enabled":
		missing_fields.append("redesign_status")
	if visual_qc_recommendation(mission_id) != "enabled_as_default_formal_base":
		missing_fields.append("visual_qc_recommendation")
	_require_existing_file("scaled_base", scaled_base, missing_fields, missing_files)
	_require_existing_file("alignment_check", alignment_check, missing_fields, missing_files)
	_require_existing_file("concept_reference", concept_path, missing_fields, missing_files)

	var default_terrain := str(terrain_spec.get("default", ""))
	if terrain_spec.is_empty():
		missing_fields.append("terrain_spec")
	if default_terrain == "":
		missing_fields.append("terrain_default")
	else:
		_record_terrain_name(default_terrain, terrain_names, unknown_terrain_names, valid_name_lookup)
	if terrain_layers.is_empty():
		missing_fields.append("terrain_layers")

	for layer_entry in terrain_layers:
		var layer_dict := layer_entry as Dictionary
		var layer_terrain := str(layer_dict.get("terrain", ""))
		if layer_terrain == "":
			missing_fields.append("layer_terrain")
		else:
			_record_terrain_name(layer_terrain, terrain_names, unknown_terrain_names, valid_name_lookup)
			_record_unique_name(layer_terrain, layer_terrain_names)
		for cell_entry in layer_dict.get("cells", []) as Array:
			var cell := _cell_from_value(cell_entry)
			terrain_cell_count += 1
			if not _cell_inside_board(cell, board_size):
				out_of_bounds_cells.append(str(cell))
		for rect_entry in layer_dict.get("rects", []) as Array:
			var rect_dict := rect_entry as Dictionary
			var rect_area := _rect_area(rect_dict)
			terrain_cell_count += rect_area
			if not _rect_inside_board(rect_dict, board_size):
				out_of_bounds_rects.append(_rect_label(rect_dict))

	terrain_names.sort()
	layer_terrain_names.sort()
	unknown_terrain_names.sort()
	var effective_terrain_histogram := _effective_terrain_histogram(terrain_spec, board_size)
	var missing_effective_terrain_names := _missing_effective_terrain_names(layer_terrain_names, effective_terrain_histogram)
	var anchor_summary := _anchor_terrain_summary(mission_id, terrain_spec)
	var blocked_unit_summary := _blocked_unit_summary(mission_id, terrain_spec)
	var runtime_point_summary := _runtime_point_summary(mission_id, terrain_spec)
	var turn_event_anchor_summary := _turn_event_anchor_summary(mission_id)
	var hint_anchor_summary := _hint_anchor_summary(mission_id)
	var setup_text_anchor_summary := _setup_text_anchor_summary(mission_id)
	var result_dialogue_anchor_summary := _result_dialogue_anchor_summary(mission_id)
	var success := (
		missing_fields.is_empty()
		and missing_files.is_empty()
		and unknown_terrain_names.is_empty()
		and out_of_bounds_cells.is_empty()
		and out_of_bounds_rects.is_empty()
		and missing_effective_terrain_names.is_empty()
		and (anchor_summary.get("failed_anchor_names", []) as Array).is_empty()
		and (blocked_unit_summary.get("blocked_unit_names", []) as Array).is_empty()
		and (runtime_point_summary.get("blocked_runtime_point_names", []) as Array).is_empty()
		and (turn_event_anchor_summary.get("failed_turn_event_link_ids", []) as Array).is_empty()
		and (hint_anchor_summary.get("failed_hint_link_keys", []) as Array).is_empty()
		and (setup_text_anchor_summary.get("failed_setup_text_link_keys", []) as Array).is_empty()
		and (result_dialogue_anchor_summary.get("failed_result_dialogue_link_keys", []) as Array).is_empty()
	)
	return {
		"success": success,
		"mission_id": mission_id,
		"name": str(entry.get("name", "")),
		"scaled_base": scaled_base,
		"alignment_check": alignment_check,
		"concept_reference": concept_path,
		"board_size": board_size,
		"layer_count": terrain_layers.size(),
		"terrain_cell_count": terrain_cell_count,
		"terrain_names": terrain_names,
		"layer_terrain_names": layer_terrain_names,
		"effective_terrain_histogram": effective_terrain_histogram,
		"missing_effective_terrain_names": missing_effective_terrain_names,
		"anchor_terrain_report": anchor_summary.get("anchor_terrain_report", {}),
		"failed_anchor_names": anchor_summary.get("failed_anchor_names", []),
		"turn_event_anchor_report": turn_event_anchor_summary.get("turn_event_anchor_report", {}),
		"failed_turn_event_link_ids": turn_event_anchor_summary.get("failed_turn_event_link_ids", []),
		"missing_turn_event_link_ids": turn_event_anchor_summary.get("missing_turn_event_link_ids", []),
		"unknown_turn_event_link_ids": turn_event_anchor_summary.get("unknown_turn_event_link_ids", []),
		"hint_anchor_report": hint_anchor_summary.get("hint_anchor_report", {}),
		"failed_hint_link_keys": hint_anchor_summary.get("failed_hint_link_keys", []),
		"missing_hint_link_keys": hint_anchor_summary.get("missing_hint_link_keys", []),
		"unknown_hint_link_keys": hint_anchor_summary.get("unknown_hint_link_keys", []),
		"setup_text_anchor_report": setup_text_anchor_summary.get("setup_text_anchor_report", {}),
		"failed_setup_text_link_keys": setup_text_anchor_summary.get("failed_setup_text_link_keys", []),
		"missing_setup_text_link_keys": setup_text_anchor_summary.get("missing_setup_text_link_keys", []),
		"unknown_setup_text_link_keys": setup_text_anchor_summary.get("unknown_setup_text_link_keys", []),
		"result_dialogue_anchor_report": result_dialogue_anchor_summary.get("result_dialogue_anchor_report", {}),
		"failed_result_dialogue_link_keys": result_dialogue_anchor_summary.get("failed_result_dialogue_link_keys", []),
		"missing_result_dialogue_link_keys": result_dialogue_anchor_summary.get("missing_result_dialogue_link_keys", []),
		"unknown_result_dialogue_link_keys": result_dialogue_anchor_summary.get("unknown_result_dialogue_link_keys", []),
		"blocked_unit_report": blocked_unit_summary.get("blocked_unit_report", []),
		"blocked_unit_names": blocked_unit_summary.get("blocked_unit_names", []),
		"runtime_point_report": runtime_point_summary.get("runtime_point_report", {}),
		"blocked_runtime_point_names": runtime_point_summary.get("blocked_runtime_point_names", []),
		"missing_fields": missing_fields,
		"missing_files": missing_files,
		"unknown_terrain_names": unknown_terrain_names,
		"out_of_bounds_cells": out_of_bounds_cells,
		"out_of_bounds_rects": out_of_bounds_rects,
		"message": _terrain_contract_message(
			success,
			missing_fields,
			missing_files,
			unknown_terrain_names,
			out_of_bounds_cells,
			out_of_bounds_rects,
			missing_effective_terrain_names,
			anchor_summary.get("failed_anchor_names", []) as Array,
			turn_event_anchor_summary.get("failed_turn_event_link_ids", []) as Array,
			hint_anchor_summary.get("failed_hint_link_keys", []) as Array,
			setup_text_anchor_summary.get("failed_setup_text_link_keys", []) as Array,
			result_dialogue_anchor_summary.get("failed_result_dialogue_link_keys", []) as Array,
			blocked_unit_summary.get("blocked_unit_names", []) as Array,
			runtime_point_summary.get("blocked_runtime_point_names", []) as Array
		),
	}

func _valid_terrain_name_lookup(valid_terrain_names: Array) -> Dictionary:
	var lookup: Dictionary = {}
	for name_entry in valid_terrain_names:
		lookup[str(name_entry).to_lower()] = true
	return lookup

func _record_terrain_name(
	terrain_key: String,
	terrain_names: Array[String],
	unknown_terrain_names: Array[String],
	valid_name_lookup: Dictionary
) -> void:
	var normalized_key := terrain_key.to_lower()
	if not terrain_names.has(normalized_key):
		terrain_names.append(normalized_key)
	if not valid_name_lookup.is_empty() and not bool(valid_name_lookup.get(normalized_key, false)):
		if not unknown_terrain_names.has(normalized_key):
			unknown_terrain_names.append(normalized_key)

func _record_unique_name(terrain_key: String, terrain_names: Array[String]) -> void:
	var normalized_key := terrain_key.to_lower()
	if not terrain_names.has(normalized_key):
		terrain_names.append(normalized_key)

func _require_existing_file(
	field_name: String,
	path: String,
	missing_fields: Array[String],
	missing_files: Array[String]
) -> void:
	if path == "":
		missing_fields.append(field_name)
	elif not FileAccess.file_exists(path):
		missing_files.append(field_name + ":" + path)

func _cell_from_value(cell_value: Variant) -> Vector2i:
	if cell_value is Vector2i:
		return cell_value as Vector2i
	if cell_value is Array:
		var cell_array := cell_value as Array
		if cell_array.size() >= 2:
			return Vector2i(int(cell_array[0]), int(cell_array[1]))
	return Vector2i(-9999, -9999)

func _cell_inside_board(cell: Vector2i, board_size: Vector2i) -> bool:
	return cell.x >= 0 and cell.y >= 0 and cell.x < board_size.x and cell.y < board_size.y

func _effective_terrain_histogram(terrain_spec: Dictionary, board_size: Vector2i) -> Dictionary:
	var histogram: Dictionary = {}
	for y in range(board_size.y):
		for x in range(board_size.x):
			var terrain_key := _terrain_name_for_cell(terrain_spec, Vector2i(x, y)).to_lower()
			histogram[terrain_key] = int(histogram.get(terrain_key, 0)) + 1
	return histogram

func _terrain_name_for_cell(terrain_spec: Dictionary, cell: Vector2i) -> String:
	for layer_entry in terrain_spec.get("layers", []) as Array:
		var layer_dict := layer_entry as Dictionary
		if _cell_matches_layer(cell, layer_dict):
			return str(layer_dict.get("terrain", ""))
	return str(terrain_spec.get("default", ""))

func _cell_matches_layer(cell: Vector2i, layer_dict: Dictionary) -> bool:
	for cell_entry in layer_dict.get("cells", []) as Array:
		if _cell_from_value(cell_entry) == cell:
			return true
	for rect_entry in layer_dict.get("rects", []) as Array:
		if _cell_inside_rect(cell, rect_entry as Dictionary):
			return true
	return false

func _cell_inside_rect(cell: Vector2i, rect_dict: Dictionary) -> bool:
	var rect_x := int(rect_dict.get("x", -1))
	var rect_y := int(rect_dict.get("y", -1))
	var rect_width := int(rect_dict.get("width", 0))
	var rect_height := int(rect_dict.get("height", 0))
	return cell.x >= rect_x and cell.y >= rect_y and cell.x < rect_x + rect_width and cell.y < rect_y + rect_height

func _missing_effective_terrain_names(layer_terrain_names: Array[String], effective_terrain_histogram: Dictionary) -> Array[String]:
	var missing_names: Array[String] = []
	for terrain_key in layer_terrain_names:
		if int(effective_terrain_histogram.get(terrain_key, 0)) <= 0:
			missing_names.append(terrain_key)
	return missing_names

func _anchor_terrain_summary(mission_id: int, terrain_spec: Dictionary) -> Dictionary:
	var anchor_cells := _mission_anchor_cells(mission_id)
	var expectations := _anchor_expectations_for_mission(mission_id)
	var anchor_report: Dictionary = {}
	var failed_anchor_names: Array[String] = []
	for anchor_name in anchor_cells.keys():
		var cell := anchor_cells[anchor_name] as Vector2i
		if cell == Vector2i(-1, -1):
			continue
		var terrain_key := _terrain_name_for_cell(terrain_spec, cell).to_lower()
		var expected_names := (expectations.get(anchor_name, []) as Array).duplicate()
		var matched := expected_names.is_empty() or expected_names.has(terrain_key)
		anchor_report[anchor_name] = {
			"cell": cell,
			"terrain_name": terrain_key,
			"expected_terrain_names": expected_names,
			"success": matched,
		}
		if not matched:
			failed_anchor_names.append(str(anchor_name))
	failed_anchor_names.sort()
	return {
		"anchor_terrain_report": anchor_report,
		"failed_anchor_names": failed_anchor_names,
	}

func _mission_anchor_cells(mission_id: int) -> Dictionary:
	var anchor_cells: Dictionary = {}
	var setup := mission_rules.get_mission_setup(mission_id)
	var player_flag := setup.get("player_flag_cell", Vector2i(-1, -1)) as Vector2i
	var enemy_flag := setup.get("enemy_flag_cell", Vector2i(-1, -1)) as Vector2i
	if player_flag != Vector2i(-1, -1):
		anchor_cells["player_flag_cell"] = player_flag
	if enemy_flag != Vector2i(-1, -1):
		anchor_cells["enemy_flag_cell"] = enemy_flag
	var evacuation_cell := mission_rules.civilian_escape_cell(mission_id)
	if evacuation_cell != Vector2i(-1, -1):
		anchor_cells["evacuation_cell"] = evacuation_cell
	var event_anchor_cells := mission_rules.event_anchor_cells(mission_id)
	for anchor_name in event_anchor_cells.keys():
		var anchor_cell := event_anchor_cells[anchor_name] as Vector2i
		if anchor_cell != Vector2i(-1, -1):
			anchor_cells[str(anchor_name)] = anchor_cell
	return anchor_cells

func _anchor_expectations_for_mission(mission_id: int) -> Dictionary:
	var expectations := (ANCHOR_TERRAIN_EXPECTATIONS.get(mission_id, {}) as Dictionary).duplicate(true)
	for anchor_name in expectations.keys():
		var names: Array[String] = []
		for terrain_name in expectations[anchor_name] as Array:
			names.append(str(terrain_name).to_lower())
		expectations[anchor_name] = names
	return expectations

func _blocked_unit_summary(mission_id: int, terrain_spec: Dictionary) -> Dictionary:
	var setup := mission_rules.get_mission_setup(mission_id)
	var blocked_unit_report: Array[Dictionary] = []
	var blocked_unit_names: Array[String] = []
	for unit_entry in setup.get("units", []) as Array:
		var unit_dict := unit_entry as Dictionary
		var pos := unit_dict.get("pos", Vector2i(-1, -1)) as Vector2i
		if pos == Vector2i(-1, -1):
			continue
		var terrain_key := _terrain_name_for_cell(terrain_spec, pos).to_lower()
		var terrain_id := terrain_rules.terrain_id_for_name(terrain_key)
		var movement_cost := terrain_rules.movement_cost_for_unit(unit_dict, terrain_id)
		if movement_cost < TerrainRules.BLOCKED_COST:
			continue
		var unit_name := str(unit_dict.get("name", ""))
		blocked_unit_report.append({
			"name": unit_name,
			"cell": pos,
			"terrain_name": terrain_key,
			"movement_profile": terrain_rules.movement_profile_for_unit(unit_dict),
		})
		blocked_unit_names.append(unit_name)
	blocked_unit_names.sort()
	return {
		"blocked_unit_report": blocked_unit_report,
		"blocked_unit_names": blocked_unit_names,
	}

func _runtime_point_summary(mission_id: int, terrain_spec: Dictionary) -> Dictionary:
	var setup := mission_rules.get_mission_setup(mission_id)
	var runtime_point_report: Dictionary = {}
	var blocked_runtime_point_names: Array[String] = []

	var cursor_cell := setup.get("cursor_cell", Vector2i(-1, -1)) as Vector2i
	if cursor_cell != Vector2i(-1, -1):
		var cursor_unit := _unit_for_cursor_anchor(setup, cursor_cell)
		var cursor_report := _runtime_point_entry("cursor_cell", cursor_cell, terrain_spec, cursor_unit)
		runtime_point_report["cursor_cell"] = cursor_report
		if not bool(cursor_report.get("success", false)):
			blocked_runtime_point_names.append("cursor_cell")

	var evacuation_cell := mission_rules.civilian_escape_cell(mission_id)
	if evacuation_cell != Vector2i(-1, -1):
		var evacuation_report := _runtime_point_entry(
			"evacuation_cell",
			evacuation_cell,
			terrain_spec,
			{"name": "撤离点", "class_id": "civilian"}
		)
		runtime_point_report["evacuation_cell"] = evacuation_report
		if not bool(evacuation_report.get("success", false)):
			blocked_runtime_point_names.append("evacuation_cell")

	var reserve_unit_points: Array[Dictionary] = []
	for reserve_entry in setup.get("reserve_units", []) as Array:
		var reserve_unit := reserve_entry as Dictionary
		var reserve_cell := reserve_unit.get("pos", Vector2i(-1, -1)) as Vector2i
		if reserve_cell == Vector2i(-1, -1):
			continue
		var reserve_report := _runtime_point_entry("reserve_unit", reserve_cell, terrain_spec, reserve_unit)
		reserve_unit_points.append(reserve_report)
		if not bool(reserve_report.get("success", false)):
			blocked_runtime_point_names.append("reserve:" + str(reserve_unit.get("name", "")))
	if not reserve_unit_points.is_empty():
		runtime_point_report["reserve_unit_points"] = reserve_unit_points

	var reinforcement_points: Array[Dictionary] = []
	for event_entry in mission_rules.reinforcement_schedule(mission_id):
		var event_dict := event_entry as Dictionary
		var event_id := str(event_dict.get("id", ""))
		for unit_entry in event_dict.get("units", []) as Array:
			var reinforcement_unit := unit_entry as Dictionary
			var reinforcement_cell := reinforcement_unit.get("pos", Vector2i(-1, -1)) as Vector2i
			if reinforcement_cell == Vector2i(-1, -1):
				continue
			var reinforcement_report := _runtime_point_entry("reinforcement_unit", reinforcement_cell, terrain_spec, reinforcement_unit)
			reinforcement_report["event_id"] = event_id
			reinforcement_points.append(reinforcement_report)
			if not bool(reinforcement_report.get("success", false)):
				blocked_runtime_point_names.append(
					"reinforcement:" + event_id + ":" + str(reinforcement_unit.get("name", ""))
				)
	if not reinforcement_points.is_empty():
		runtime_point_report["reinforcement_points"] = reinforcement_points

	blocked_runtime_point_names.sort()
	return {
		"runtime_point_report": runtime_point_report,
		"blocked_runtime_point_names": blocked_runtime_point_names,
	}

func _turn_event_anchor_summary(mission_id: int) -> Dictionary:
	var turn_event_anchor_report: Dictionary = {}
	var failed_turn_event_link_ids: Array[String] = []
	var missing_turn_event_link_ids: Array[String] = []
	var unknown_turn_event_link_ids: Array[String] = []
	var configured_links := mission_rules.turn_event_anchor_links(mission_id)
	if configured_links.is_empty():
		return {
			"turn_event_anchor_report": turn_event_anchor_report,
			"failed_turn_event_link_ids": failed_turn_event_link_ids,
			"missing_turn_event_link_ids": missing_turn_event_link_ids,
			"unknown_turn_event_link_ids": unknown_turn_event_link_ids,
		}

	var anchor_cells := _mission_anchor_cells(mission_id)
	var turn_events_by_id: Dictionary = {}
	for event_entry in mission_rules.turn_dialogue_events(mission_id):
		var event_dict := event_entry as Dictionary
		turn_events_by_id[str(event_dict.get("id", ""))] = event_dict

	for event_id in turn_events_by_id.keys():
		var normalized_event_id := str(event_id)
		if configured_links.has(normalized_event_id):
			continue
		missing_turn_event_link_ids.append(normalized_event_id)
		failed_turn_event_link_ids.append("missing:" + normalized_event_id)
		var missing_event_dict := turn_events_by_id[normalized_event_id] as Dictionary
		turn_event_anchor_report[normalized_event_id] = {
			"turn": int(missing_event_dict.get("turn", -1)),
			"anchor_names": [],
			"missing_anchor_names": [],
			"missing_link": true,
			"unknown_event_id": false,
			"success": false,
		}

	for raw_event_id in configured_links.keys():
		var normalized_event_id := str(raw_event_id)
		var anchor_names: Array[String] = []
		for anchor_name_entry in (configured_links[raw_event_id] as Array):
			anchor_names.append(str(anchor_name_entry))
		var missing_anchor_names: Array[String] = []
		var event_exists := turn_events_by_id.has(normalized_event_id)
		if not event_exists:
			unknown_turn_event_link_ids.append(normalized_event_id)
			failed_turn_event_link_ids.append("unknown:" + normalized_event_id)
		for anchor_name in anchor_names:
			if not anchor_cells.has(anchor_name):
				missing_anchor_names.append(anchor_name)
		missing_anchor_names.sort()
		var success := event_exists and missing_anchor_names.is_empty()
		if not success and event_exists:
			failed_turn_event_link_ids.append(normalized_event_id)
		var turn_number := -1
		if event_exists:
			turn_number = int((turn_events_by_id[normalized_event_id] as Dictionary).get("turn", -1))
		turn_event_anchor_report[normalized_event_id] = {
			"turn": turn_number,
			"anchor_names": anchor_names,
			"missing_anchor_names": missing_anchor_names,
			"missing_link": false,
			"unknown_event_id": not event_exists,
			"success": success,
		}

	missing_turn_event_link_ids.sort()
	unknown_turn_event_link_ids.sort()
	failed_turn_event_link_ids.sort()
	return {
		"turn_event_anchor_report": turn_event_anchor_report,
		"failed_turn_event_link_ids": failed_turn_event_link_ids,
		"missing_turn_event_link_ids": missing_turn_event_link_ids,
		"unknown_turn_event_link_ids": unknown_turn_event_link_ids,
	}

func _hint_anchor_summary(mission_id: int) -> Dictionary:
	var hint_anchor_report := {
		"threat_forecast": {},
		"camp": {},
	}
	var failed_hint_link_keys: Array[String] = []
	var missing_hint_link_keys: Array[String] = []
	var unknown_hint_link_keys: Array[String] = []
	var anchor_cells := _mission_anchor_cells(mission_id)

	var threat_links := mission_rules.threat_forecast_anchor_links(mission_id)
	var camp_links := mission_rules.camp_anchor_links(mission_id)
	if threat_links.is_empty() and camp_links.is_empty():
		return {
			"hint_anchor_report": hint_anchor_report,
			"failed_hint_link_keys": failed_hint_link_keys,
			"missing_hint_link_keys": missing_hint_link_keys,
			"unknown_hint_link_keys": unknown_hint_link_keys,
		}

	var expected_threat_turns: Array[String] = []
	for current_turn in range(1, 5):
		if mission_rules.threat_forecast_text(mission_id, current_turn) != "":
			expected_threat_turns.append(str(current_turn))
	_hint_section_summary(
		"threat",
		expected_threat_turns,
		threat_links,
		anchor_cells,
		hint_anchor_report["threat_forecast"] as Dictionary,
		failed_hint_link_keys,
		missing_hint_link_keys,
		unknown_hint_link_keys
	)

	var mission_brief := mission_rules.get_mission_brief(mission_id)
	var expected_camp_sections: Array[String] = []
	if camp_rules.mission_advice_text(mission_brief) != "":
		expected_camp_sections.append("mission_advice")
	if camp_rules.deployment_advice_text(mission_brief) != "":
		expected_camp_sections.append("deployment_advice")
	_hint_section_summary(
		"camp",
		expected_camp_sections,
		camp_links,
		anchor_cells,
		hint_anchor_report["camp"] as Dictionary,
		failed_hint_link_keys,
		missing_hint_link_keys,
		unknown_hint_link_keys
	)

	failed_hint_link_keys.sort()
	missing_hint_link_keys.sort()
	unknown_hint_link_keys.sort()
	return {
		"hint_anchor_report": hint_anchor_report,
		"failed_hint_link_keys": failed_hint_link_keys,
		"missing_hint_link_keys": missing_hint_link_keys,
		"unknown_hint_link_keys": unknown_hint_link_keys,
	}

func _setup_text_anchor_summary(mission_id: int) -> Dictionary:
	var setup_text_anchor_report: Dictionary = {}
	var failed_setup_text_link_keys: Array[String] = []
	var missing_setup_text_link_keys: Array[String] = []
	var unknown_setup_text_link_keys: Array[String] = []
	var configured_links := mission_rules.setup_text_anchor_links(mission_id)
	if configured_links.is_empty():
		return {
			"setup_text_anchor_report": setup_text_anchor_report,
			"failed_setup_text_link_keys": failed_setup_text_link_keys,
			"missing_setup_text_link_keys": missing_setup_text_link_keys,
			"unknown_setup_text_link_keys": unknown_setup_text_link_keys,
		}

	var anchor_cells := _mission_anchor_cells(mission_id)
	var setup := mission_rules.get_mission_setup(mission_id)
	var expected_text_keys: Array[String] = []
	if str(setup.get("status_text", "")) != "":
		expected_text_keys.append("status_text")
	if str(setup.get("opening_log", "")) != "":
		expected_text_keys.append("opening_log")
	_hint_section_summary(
		"setup_text",
		expected_text_keys,
		configured_links,
		anchor_cells,
		setup_text_anchor_report,
		failed_setup_text_link_keys,
		missing_setup_text_link_keys,
		unknown_setup_text_link_keys
	)
	failed_setup_text_link_keys.sort()
	missing_setup_text_link_keys.sort()
	unknown_setup_text_link_keys.sort()
	return {
		"setup_text_anchor_report": setup_text_anchor_report,
		"failed_setup_text_link_keys": failed_setup_text_link_keys,
		"missing_setup_text_link_keys": missing_setup_text_link_keys,
		"unknown_setup_text_link_keys": unknown_setup_text_link_keys,
	}

func _result_dialogue_anchor_summary(mission_id: int) -> Dictionary:
	var result_dialogue_anchor_report: Dictionary = {}
	var failed_result_dialogue_link_keys: Array[String] = []
	var missing_result_dialogue_link_keys: Array[String] = []
	var unknown_result_dialogue_link_keys: Array[String] = []
	var configured_links := mission_rules.result_dialogue_anchor_links(mission_id)
	if configured_links.is_empty():
		return {
			"result_dialogue_anchor_report": result_dialogue_anchor_report,
			"failed_result_dialogue_link_keys": failed_result_dialogue_link_keys,
			"missing_result_dialogue_link_keys": missing_result_dialogue_link_keys,
			"unknown_result_dialogue_link_keys": unknown_result_dialogue_link_keys,
		}

	var anchor_cells := _mission_anchor_cells(mission_id)
	var expected_result_keys: Array[String] = []
	if not mission_rules.get_result_dialogue(mission_id, "victory").is_empty():
		expected_result_keys.append("victory")
	if not mission_rules.get_result_dialogue(mission_id, "defeat").is_empty():
		expected_result_keys.append("defeat")
	_hint_section_summary(
		"result_dialogue",
		expected_result_keys,
		configured_links,
		anchor_cells,
		result_dialogue_anchor_report,
		failed_result_dialogue_link_keys,
		missing_result_dialogue_link_keys,
		unknown_result_dialogue_link_keys
	)
	failed_result_dialogue_link_keys.sort()
	missing_result_dialogue_link_keys.sort()
	unknown_result_dialogue_link_keys.sort()
	return {
		"result_dialogue_anchor_report": result_dialogue_anchor_report,
		"failed_result_dialogue_link_keys": failed_result_dialogue_link_keys,
		"missing_result_dialogue_link_keys": missing_result_dialogue_link_keys,
		"unknown_result_dialogue_link_keys": unknown_result_dialogue_link_keys,
	}

func _hint_section_summary(
	prefix: String,
	expected_keys: Array[String],
	configured_links: Dictionary,
	anchor_cells: Dictionary,
	section_report: Dictionary,
	failed_hint_link_keys: Array[String],
	missing_hint_link_keys: Array[String],
	unknown_hint_link_keys: Array[String]
) -> void:
	for expected_key in expected_keys:
		if configured_links.has(expected_key):
			continue
		var missing_label := prefix + ":" + expected_key
		missing_hint_link_keys.append(missing_label)
		failed_hint_link_keys.append("missing:" + missing_label)
		section_report[expected_key] = {
			"anchor_names": [],
			"missing_anchor_names": [],
			"missing_link": true,
			"unknown_key": false,
			"success": false,
		}

	for raw_key in configured_links.keys():
		var normalized_key := str(raw_key)
		var anchor_names: Array[String] = []
		for anchor_name_entry in (configured_links[raw_key] as Array):
			anchor_names.append(str(anchor_name_entry))
		var missing_anchor_names: Array[String] = []
		var key_exists := expected_keys.has(normalized_key)
		if not key_exists:
			var unknown_label := prefix + ":" + normalized_key
			unknown_hint_link_keys.append(unknown_label)
			failed_hint_link_keys.append("unknown:" + unknown_label)
		for anchor_name in anchor_names:
			if not anchor_cells.has(anchor_name):
				missing_anchor_names.append(anchor_name)
		missing_anchor_names.sort()
		var success := key_exists and missing_anchor_names.is_empty()
		if not success and key_exists:
			failed_hint_link_keys.append(prefix + ":" + normalized_key)
		section_report[normalized_key] = {
			"anchor_names": anchor_names,
			"missing_anchor_names": missing_anchor_names,
			"missing_link": false,
			"unknown_key": not key_exists,
			"success": success,
		}

func _unit_for_cursor_anchor(setup: Dictionary, cursor_cell: Vector2i) -> Dictionary:
	for unit_entry in setup.get("units", []) as Array:
		var unit_dict := unit_entry as Dictionary
		if (unit_dict.get("pos", Vector2i(-1, -1)) as Vector2i) == cursor_cell:
			return unit_dict
	return {"name": "起手光标", "class_id": "infantry"}

func _runtime_point_entry(point_name: String, cell: Vector2i, terrain_spec: Dictionary, unit_dict: Dictionary) -> Dictionary:
	var terrain_key := _terrain_name_for_cell(terrain_spec, cell).to_lower()
	var terrain_id := terrain_rules.terrain_id_for_name(terrain_key)
	var movement_profile := terrain_rules.movement_profile_for_unit(unit_dict)
	var movement_cost := terrain_rules.movement_cost_for_unit(unit_dict, terrain_id)
	return {
		"point_name": point_name,
		"unit_name": str(unit_dict.get("name", "")),
		"cell": cell,
		"terrain_name": terrain_key,
		"movement_profile": movement_profile,
		"success": movement_cost < TerrainRules.BLOCKED_COST,
	}

func _rect_inside_board(rect_dict: Dictionary, board_size: Vector2i) -> bool:
	var rect_x := int(rect_dict.get("x", -1))
	var rect_y := int(rect_dict.get("y", -1))
	var rect_width := int(rect_dict.get("width", 0))
	var rect_height := int(rect_dict.get("height", 0))
	return (
		rect_width > 0
		and rect_height > 0
		and rect_x >= 0
		and rect_y >= 0
		and rect_x + rect_width <= board_size.x
		and rect_y + rect_height <= board_size.y
	)

func _rect_area(rect_dict: Dictionary) -> int:
	var rect_width := int(rect_dict.get("width", 0))
	var rect_height := int(rect_dict.get("height", 0))
	return maxi(0, rect_width) * maxi(0, rect_height)

func _rect_label(rect_dict: Dictionary) -> String:
	return (
		str(rect_dict.get("x", "?"))
		+ ","
		+ str(rect_dict.get("y", "?"))
		+ ","
		+ str(rect_dict.get("width", "?"))
		+ "x"
		+ str(rect_dict.get("height", "?"))
	)

func _terrain_contract_message(
	success: bool,
	missing_fields: Array[String],
	missing_files: Array[String],
	unknown_terrain_names: Array[String],
	out_of_bounds_cells: Array[String],
	out_of_bounds_rects: Array[String],
	missing_effective_terrain_names: Array[String],
	failed_anchor_names: Array[String],
	failed_turn_event_link_ids: Array[String],
	failed_hint_link_keys: Array[String],
	failed_setup_text_link_keys: Array[String],
	failed_result_dialogue_link_keys: Array[String],
	blocked_unit_names: Array[String],
	blocked_runtime_point_names: Array[String]
) -> String:
	if success:
		return "地图-地形合同通过：正式底图、对齐图和逻辑 terrain_grid 已绑定。"
	var issues: Array[String] = []
	if not missing_fields.is_empty():
		issues.append("字段缺失")
	if not missing_files.is_empty():
		issues.append("资源缺失")
	if not unknown_terrain_names.is_empty():
		issues.append("未知地形")
	if not out_of_bounds_cells.is_empty() or not out_of_bounds_rects.is_empty():
		issues.append("格子越界")
	if not missing_effective_terrain_names.is_empty():
		issues.append("声明地形未落格")
	if not failed_anchor_names.is_empty():
		issues.append("任务锚点漂移")
	if not failed_turn_event_link_ids.is_empty():
		issues.append("战中事件锚点失联")
	if not failed_hint_link_keys.is_empty():
		issues.append("提示锚点失联")
	if not failed_setup_text_link_keys.is_empty():
		issues.append("开场提示锚点失联")
	if not failed_result_dialogue_link_keys.is_empty():
		issues.append("收束对白锚点失联")
	if not blocked_unit_names.is_empty():
		issues.append("开局站位踩错地形")
	if not blocked_runtime_point_names.is_empty():
		issues.append("运行锚点踩错地形")
	return "地图-地形合同未通过：" + "、".join(issues) + "。"

func _load_layer_data() -> Dictionary:
	if not FileAccess.file_exists(MISSION_MAP_LAYERS_PATH):
		return {}
	var text := FileAccess.get_file_as_string(MISSION_MAP_LAYERS_PATH)
	var parsed = JSON.parse_string(text)
	if not parsed is Dictionary:
		return {}
	return parsed as Dictionary
