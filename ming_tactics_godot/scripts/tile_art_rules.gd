extends RefCounted

const TILE_AI_PIPELINE_PATH := "res://data/art/tile_ai_pipeline.json"

var pipeline_data: Dictionary = {}

func _init() -> void:
	pipeline_data = _load_pipeline()

func style_reference_path() -> String:
	var style_reference := pipeline_data.get("style_reference", {}) as Dictionary
	return str(style_reference.get("path", ""))

func reference_crop_path(tile_name: String) -> String:
	var crops := pipeline_data.get("reference_crops", {}) as Dictionary
	return str(crops.get(tile_name, ""))

func experimental_tile_path(tile_name: String) -> String:
	var tiles := pipeline_data.get("experimental_tiles", {}) as Dictionary
	return str(tiles.get(tile_name, ""))

func experimental_terrain_tile_paths() -> Dictionary:
	return {
		0: experimental_tile_path("plain"),
		1: experimental_tile_path("forest"),
		2: experimental_tile_path("water"),
		3: experimental_tile_path("road"),
		4: experimental_tile_path("village"),
	}

func has_experimental_tiles() -> bool:
	for path in experimental_terrain_tile_paths().values():
		if str(path) == "" or not FileAccess.file_exists(str(path)):
			return false
	return true

func _load_pipeline() -> Dictionary:
	if not FileAccess.file_exists(TILE_AI_PIPELINE_PATH):
		return {}
	var text := FileAccess.get_file_as_string(TILE_AI_PIPELINE_PATH)
	var parsed = JSON.parse_string(text)
	if not parsed is Dictionary:
		return {}
	return parsed as Dictionary
