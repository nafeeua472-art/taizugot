extends RefCounted

const TERRAIN_ATLAS_COORDS := {
	0: Vector2i(0, 0),
	1: Vector2i(1, 0),
	2: Vector2i(2, 0),
	3: Vector2i(3, 0),
	4: Vector2i(4, 0),
	5: Vector2i(5, 0),
}

const DEFAULT_SOURCE_ID := 0
const DEFAULT_ALTERNATIVE_TILE := 0
const EMPTY_ATLAS_COORDS := Vector2i(-1, -1)
const TERRAIN_TILE_COUNT := 6
const DEFAULT_TERRAIN_TILE_PATHS := {
	0: "res://assets/tiles/plain.png",
	1: "res://assets/tiles/forest.png",
	2: "res://assets/tiles/water.png",
	3: "res://assets/tiles/city.png",
	4: "res://assets/tiles/camp.png",
	5: "res://assets/tiles/gate.png",
}

func is_tilemap_layer_available() -> bool:
	return ClassDB.class_exists("TileMapLayer")

func terrain_atlas_coords(terrain_id: int) -> Vector2i:
	return TERRAIN_ATLAS_COORDS.get(terrain_id, EMPTY_ATLAS_COORDS)

func build_cell_updates(terrain_grid: Array, source_id := DEFAULT_SOURCE_ID) -> Array[Dictionary]:
	var updates: Array[Dictionary] = []
	for y in range(terrain_grid.size()):
		var row := terrain_grid[y] as Array
		for x in range(row.size()):
			var terrain_id := int(row[x])
			updates.append({
				"cell": Vector2i(x, y),
				"terrain_id": terrain_id,
				"source_id": source_id,
				"atlas_coords": terrain_atlas_coords(terrain_id),
				"alternative_tile": DEFAULT_ALTERNATIVE_TILE,
			})
	return updates

func create_terrain_atlas_image(tile_size: int, terrain_colors: Dictionary) -> Image:
	var image := Image.create(tile_size * TERRAIN_TILE_COUNT, tile_size, false, Image.FORMAT_RGBA8)
	for terrain_id in range(TERRAIN_TILE_COUNT):
		var color: Color = terrain_colors.get(terrain_id, Color(0.4, 0.4, 0.4))
		var rect := Rect2i(Vector2i(terrain_id * tile_size, 0), Vector2i(tile_size, tile_size))
		image.fill_rect(rect, color)
		_draw_tile_grid_border(image, rect, Color(0.07, 0.08, 0.07, 0.45))
	return image

func create_graybox_tileset(tile_size: int, terrain_colors: Dictionary, source_id := DEFAULT_SOURCE_ID) -> TileSet:
	var tile_set := TileSet.new()
	tile_set.tile_size = Vector2i(tile_size, tile_size)

	var source := TileSetAtlasSource.new()
	source.texture = ImageTexture.create_from_image(create_terrain_atlas_image(tile_size, terrain_colors))
	source.texture_region_size = Vector2i(tile_size, tile_size)
	for terrain_id in range(TERRAIN_TILE_COUNT):
		source.create_tile(terrain_atlas_coords(terrain_id))

	tile_set.add_source(source, source_id)
	return tile_set

func terrain_asset_paths() -> Dictionary:
	return DEFAULT_TERRAIN_TILE_PATHS.duplicate()

func terrain_asset_health_report(terrain_tile_paths := DEFAULT_TERRAIN_TILE_PATHS) -> Dictionary:
	var missing_terrain_ids: Array[int] = []
	var missing_paths: Array[String] = []
	var existing_terrain_ids: Array[int] = []
	for terrain_id in range(TERRAIN_TILE_COUNT):
		var path := str(terrain_tile_paths.get(terrain_id, ""))
		if path == "" or not FileAccess.file_exists(path):
			missing_terrain_ids.append(terrain_id)
			missing_paths.append(path)
		else:
			existing_terrain_ids.append(terrain_id)
	return {
		"success": missing_terrain_ids.is_empty(),
		"required_count": TERRAIN_TILE_COUNT,
		"existing_count": existing_terrain_ids.size(),
		"existing_terrain_ids": existing_terrain_ids,
		"missing_terrain_ids": missing_terrain_ids,
		"missing_paths": missing_paths,
		"message": "TileMapLayer 地形资源齐全。" if missing_terrain_ids.is_empty() else "TileMapLayer 地形资源缺失。",
	}

func create_asset_terrain_atlas_image(tile_size: int, terrain_colors: Dictionary, terrain_tile_paths := DEFAULT_TERRAIN_TILE_PATHS) -> Image:
	var atlas := Image.create(tile_size * TERRAIN_TILE_COUNT, tile_size, false, Image.FORMAT_RGBA8)
	for terrain_id in range(TERRAIN_TILE_COUNT):
		var rect := Rect2i(Vector2i(terrain_id * tile_size, 0), Vector2i(tile_size, tile_size))
		var tile_image := _load_tile_image(str(terrain_tile_paths.get(terrain_id, "")), tile_size)
		if tile_image == null:
			atlas.fill_rect(rect, terrain_colors.get(terrain_id, Color(0.4, 0.4, 0.4)))
		else:
			atlas.blit_rect(tile_image, Rect2i(Vector2i.ZERO, Vector2i(tile_size, tile_size)), rect.position)
		_draw_tile_grid_border(atlas, rect, Color(0.07, 0.08, 0.07, 0.45))
	return atlas

func create_asset_tileset(tile_size: int, terrain_colors: Dictionary, terrain_tile_paths := DEFAULT_TERRAIN_TILE_PATHS, source_id := DEFAULT_SOURCE_ID) -> TileSet:
	var tile_set := TileSet.new()
	tile_set.tile_size = Vector2i(tile_size, tile_size)

	var source := TileSetAtlasSource.new()
	source.texture = ImageTexture.create_from_image(create_asset_terrain_atlas_image(tile_size, terrain_colors, terrain_tile_paths))
	source.texture_region_size = Vector2i(tile_size, tile_size)
	for terrain_id in range(TERRAIN_TILE_COUNT):
		source.create_tile(terrain_atlas_coords(terrain_id))

	tile_set.add_source(source, source_id)
	return tile_set

func ensure_graybox_tileset(tilemap_layer: Node, tile_size: int, terrain_colors: Dictionary, source_id := DEFAULT_SOURCE_ID) -> Dictionary:
	if tilemap_layer == null:
		return {"success": false, "message": "TileMapLayer 节点为空。"}
	if not ("tile_set" in tilemap_layer):
		return {"success": false, "message": "节点没有 tile_set 属性。"}

	var tile_set = tilemap_layer.get("tile_set")
	if tile_set == null:
		tile_set = create_graybox_tileset(tile_size, terrain_colors, source_id)
		tilemap_layer.set("tile_set", tile_set)
		return {"success": true, "message": "已创建灰盒 TileSet。", "created": true}

	if "tile_size" in tile_set:
		tile_set.set("tile_size", Vector2i(tile_size, tile_size))
	return {"success": true, "message": "已复用现有 TileSet。", "created": false}

func ensure_asset_tileset(tilemap_layer: Node, tile_size: int, terrain_colors: Dictionary, terrain_tile_paths := DEFAULT_TERRAIN_TILE_PATHS, source_id := DEFAULT_SOURCE_ID) -> Dictionary:
	if tilemap_layer == null:
		return {"success": false, "message": "TileMapLayer 节点为空。"}
	if not ("tile_set" in tilemap_layer):
		return {"success": false, "message": "节点没有 tile_set 属性。"}

	tilemap_layer.set("tile_set", create_asset_tileset(tile_size, terrain_colors, terrain_tile_paths, source_id))
	return {"success": true, "message": "已创建资源 TileSet。", "created": true}

func apply_to_layer(tilemap_layer: Node, terrain_grid: Array, _tile_size: int, map_origin: Vector2, source_id := DEFAULT_SOURCE_ID) -> Dictionary:
	if tilemap_layer == null:
		return {"success": false, "message": "TileMapLayer 节点为空。", "updated_cells": 0}
	if not tilemap_layer.has_method("set_cell") or not tilemap_layer.has_method("clear"):
		return {"success": false, "message": "节点不支持 TileMapLayer 单元格接口。", "updated_cells": 0}

	tilemap_layer.position = map_origin

	tilemap_layer.call("clear")
	var updates := build_cell_updates(terrain_grid, source_id)
	for update in updates:
		var update_dict := update as Dictionary
		var atlas_coords := update_dict["atlas_coords"] as Vector2i
		if atlas_coords == EMPTY_ATLAS_COORDS:
			continue
		tilemap_layer.call(
			"set_cell",
			update_dict["cell"] as Vector2i,
			int(update_dict["source_id"]),
			atlas_coords,
			int(update_dict["alternative_tile"])
		)

	return {"success": true, "message": "TileMapLayer 地形单元格已更新。", "updated_cells": updates.size()}

func terrain_grid_size(terrain_grid: Array) -> Vector2i:
	if terrain_grid.is_empty():
		return Vector2i.ZERO
	var first_row := terrain_grid[0] as Array
	return Vector2i(first_row.size(), terrain_grid.size())

func expected_pixel_rect(terrain_grid: Array, tile_size: int, map_origin: Vector2) -> Rect2:
	var grid_size := terrain_grid_size(terrain_grid)
	return Rect2(map_origin, Vector2(grid_size.x * tile_size, grid_size.y * tile_size))

func preview_alignment_report(tilemap_layer: Node, terrain_grid: Array, tile_size: int, map_origin: Vector2) -> Dictionary:
	if tilemap_layer == null:
		return {"success": false, "message": "TileMapLayer 节点为空。"}
	if not tilemap_layer.has_method("get_used_rect"):
		return {"success": false, "message": "节点不支持 TileMapLayer 使用区域查询。"}

	var grid_size := terrain_grid_size(terrain_grid)
	var used_rect := tilemap_layer.call("get_used_rect") as Rect2i
	var tile_set = tilemap_layer.get("tile_set") if "tile_set" in tilemap_layer else null
	var actual_tile_size := Vector2i.ZERO
	if tile_set != null and "tile_size" in tile_set:
		actual_tile_size = tile_set.get("tile_size") as Vector2i

	var position_matches: bool = tilemap_layer.position == map_origin
	var tile_size_matches: bool = actual_tile_size == Vector2i(tile_size, tile_size)
	var used_rect_matches: bool = used_rect.position == Vector2i.ZERO and used_rect.size == grid_size
	var aligned: bool = position_matches and tile_size_matches and used_rect_matches
	return {
		"success": aligned,
		"message": "TileMapLayer 预览层已对齐。" if aligned else "TileMapLayer 预览层与手绘地图不一致。",
		"expected_grid_size": grid_size,
		"used_rect": used_rect,
		"expected_pixel_rect": expected_pixel_rect(terrain_grid, tile_size, map_origin),
		"position_matches": position_matches,
		"tile_size_matches": tile_size_matches,
		"used_rect_matches": used_rect_matches,
	}

func default_render_readiness_report(tilemap_layer: Node, terrain_grid: Array, tile_size: int, map_origin: Vector2, terrain_tile_paths := DEFAULT_TERRAIN_TILE_PATHS) -> Dictionary:
	var asset_report := terrain_asset_health_report(terrain_tile_paths)
	var alignment_report := preview_alignment_report(tilemap_layer, terrain_grid, tile_size, map_origin)
	var available := is_tilemap_layer_available()
	var ready := available and bool(asset_report.get("success", false)) and bool(alignment_report.get("success", false))
	return {
		"success": ready,
		"tilemap_available": available,
		"asset_report": asset_report,
		"alignment_report": alignment_report,
		"message": "TileMapLayer 已具备默认底图转正条件。" if ready else "TileMapLayer 仍需继续验收。",
	}

func _draw_tile_grid_border(image: Image, rect: Rect2i, color: Color) -> void:
	var left := rect.position.x
	var top := rect.position.y
	var right := rect.position.x + rect.size.x - 1
	var bottom := rect.position.y + rect.size.y - 1
	for x in range(left, right + 1):
		image.set_pixel(x, top, color)
		image.set_pixel(x, bottom, color)
	for y in range(top, bottom + 1):
		image.set_pixel(left, y, color)
		image.set_pixel(right, y, color)

func _load_tile_image(path: String, tile_size: int) -> Image:
	if path == "" or not FileAccess.file_exists(path):
		return null
	var image := Image.new()
	if image.load(ProjectSettings.globalize_path(path)) != OK:
		return null
	if image.get_format() != Image.FORMAT_RGBA8:
		image.convert(Image.FORMAT_RGBA8)
	if image.get_size() != Vector2i(tile_size, tile_size):
		image.resize(tile_size, tile_size, Image.INTERPOLATE_NEAREST)
	return image
