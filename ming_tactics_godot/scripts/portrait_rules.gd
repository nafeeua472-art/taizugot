extends RefCounted

const PORTRAIT_INDEX_PATH := "res://data/portraits/portrait_index.json"

var portrait_index_cache: Dictionary = {}
var alias_to_name_cache: Dictionary = {}

func portrait_index() -> Dictionary:
	if portrait_index_cache.is_empty():
		portrait_index_cache = _load_portrait_index()
	return portrait_index_cache

func has_portrait(character_name: String) -> bool:
	return portrait_index().has(resolve_name(character_name))

func resolve_name(character_name: String) -> String:
	var index := portrait_index()
	if index.has(character_name):
		return character_name
	if alias_to_name_cache.is_empty():
		alias_to_name_cache = _build_alias_index(index)
	return str(alias_to_name_cache.get(character_name, character_name))

func default_stage(character_name: String) -> String:
	var entry := _entry_for(character_name)
	return str(entry.get("default", ""))

func stages(character_name: String) -> Array:
	var entry := _entry_for(character_name)
	return (entry.get("stages", {}) as Dictionary).keys()

func portrait_paths(character_name: String, stage := "") -> Dictionary:
	var entry := _entry_for(character_name)
	if entry.is_empty():
		return {}
	var stages_dict := entry.get("stages", {}) as Dictionary
	var stage_id := str(stage)
	if stage_id == "" or not stages_dict.has(stage_id):
		stage_id = str(entry.get("default", ""))
	if not stages_dict.has(stage_id):
		return {}
	var paths := (stages_dict[stage_id] as Dictionary).duplicate(true)
	paths["name"] = resolve_name(character_name)
	paths["stage"] = stage_id
	return paths

func face_path(character_name: String, stage := "") -> String:
	return str(portrait_paths(character_name, stage).get("face", ""))

func thumb_path(character_name: String, stage := "") -> String:
	return str(portrait_paths(character_name, stage).get("thumb", ""))

func available_portrait_names() -> Array:
	var names := portrait_index().keys()
	names.sort()
	return names

func _entry_for(character_name: String) -> Dictionary:
	return (portrait_index().get(resolve_name(character_name), {}) as Dictionary)

func _load_portrait_index() -> Dictionary:
	if not FileAccess.file_exists(PORTRAIT_INDEX_PATH):
		return {}
	var text := FileAccess.get_file_as_string(PORTRAIT_INDEX_PATH)
	var parsed = JSON.parse_string(text)
	if parsed is Dictionary:
		return (parsed as Dictionary)
	return {}

func _build_alias_index(index: Dictionary) -> Dictionary:
	var result := {}
	for character_name in index.keys():
		var entry := index[character_name] as Dictionary
		for alias in entry.get("aliases", []):
			result[str(alias)] = str(character_name)
	return result
