extends RefCounted

func load_dictionary_by_int_id(path: String, fallback: Dictionary) -> Dictionary:
	if not FileAccess.file_exists(path):
		return fallback.duplicate(true)

	var text := FileAccess.get_file_as_string(path)
	var parsed = JSON.parse_string(text)
	if not parsed is Dictionary:
		return fallback.duplicate(true)

	var loaded: Dictionary = {}
	for raw_id in (parsed as Dictionary).keys():
		var mission_id := int(str(raw_id))
		var value = (parsed as Dictionary)[raw_id]
		if value is Dictionary:
			loaded[mission_id] = (value as Dictionary).duplicate(true)

	if loaded.is_empty():
		return fallback.duplicate(true)
	return loaded

func vector2i_from_json(value, fallback := Vector2i.ZERO) -> Vector2i:
	if value is Array:
		var array := value as Array
		if array.size() >= 2:
			return Vector2i(int(array[0]), int(array[1]))
	if value is Dictionary:
		var dict := value as Dictionary
		if dict.has("x") and dict.has("y"):
			return Vector2i(int(dict["x"]), int(dict["y"]))
	return fallback

func vector2i_to_json(cell: Vector2i) -> Array[int]:
	return [cell.x, cell.y]

func convert_vector2i_fields(data: Dictionary, field_names: Array[String]) -> Dictionary:
	var converted := data.duplicate(true)
	for field_name in field_names:
		if converted.has(field_name):
			converted[field_name] = vector2i_from_json(converted[field_name], Vector2i(-1, -1))
	return converted

func convert_vector2i_dictionary(data: Dictionary) -> Dictionary:
	var converted: Dictionary = {}
	for key in data.keys():
		converted[key] = vector2i_from_json(data[key], Vector2i(-1, -1))
	return converted

func load_setup_base_by_int_id(path: String, fallback: Dictionary) -> Dictionary:
	var loaded := load_dictionary_by_int_id(path, {})
	if loaded.is_empty():
		return fallback.duplicate(true)

	var converted: Dictionary = {}
	for mission_id in loaded.keys():
		var setup := convert_vector2i_fields(
			loaded[mission_id] as Dictionary,
			["player_flag_cell", "enemy_flag_cell", "cursor_cell"]
		)
		var event_anchor_cells = setup.get("event_anchor_cells", {})
		if event_anchor_cells is Dictionary:
			setup["event_anchor_cells"] = convert_vector2i_dictionary(event_anchor_cells as Dictionary)
		converted[int(mission_id)] = setup
	return converted

func load_terrain_specs_by_int_id(path: String, fallback: Dictionary) -> Dictionary:
	var loaded := load_dictionary_by_int_id(path, {})
	if loaded.is_empty():
		return fallback.duplicate(true)

	var converted: Dictionary = {}
	for mission_id in loaded.keys():
		converted[int(mission_id)] = _convert_terrain_spec(loaded[mission_id] as Dictionary)
	return converted

func load_setup_units_by_int_id(path: String, fallback: Dictionary) -> Dictionary:
	var loaded := load_dictionary_by_int_id(path, {})
	if loaded.is_empty():
		return fallback.duplicate(true)

	var converted: Dictionary = {}
	for mission_id in loaded.keys():
		var setup := (loaded[mission_id] as Dictionary).duplicate(true)
		setup["units"] = _convert_unit_array(setup.get("units", []) as Array)
		setup["reserve_units"] = _convert_unit_array(setup.get("reserve_units", []) as Array)
		converted[int(mission_id)] = setup
	return converted

func _convert_terrain_spec(spec: Dictionary) -> Dictionary:
	var converted := spec.duplicate(true)
	var converted_layers: Array = []
	for raw_layer in converted.get("layers", []) as Array:
		var layer := (raw_layer as Dictionary).duplicate(true)
		var converted_cells: Array[Vector2i] = []
		for raw_cell in layer.get("cells", []) as Array:
			converted_cells.append(vector2i_from_json(raw_cell, Vector2i(-1, -1)))
		layer["cells"] = converted_cells
		converted_layers.append(layer)
	converted["layers"] = converted_layers
	return converted

func _convert_unit_array(raw_units: Array) -> Array[Dictionary]:
	var converted_units: Array[Dictionary] = []
	for raw_unit in raw_units:
		if not raw_unit is Dictionary:
			continue
		converted_units.append(convert_vector2i_fields(raw_unit as Dictionary, ["pos"]))
	return converted_units
