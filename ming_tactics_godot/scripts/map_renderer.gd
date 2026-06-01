extends RefCounted

func draw_map(
	canvas: CanvasItem,
	terrain_grid: Array,
	board_size: Vector2i,
	map_origin: Vector2,
	tile_size: int,
	terrain_colors: Dictionary
) -> void:
	for y in range(board_size.y):
		for x in range(board_size.x):
			var cell := Vector2i(x, y)
			var terrain_id: int = int((terrain_grid[y] as Array)[x])
			var rect := Rect2(cell_to_screen(cell, map_origin, tile_size), Vector2(tile_size, tile_size))
			canvas.draw_rect(rect, terrain_colors[terrain_id], true)
			canvas.draw_rect(rect, Color(0.07, 0.08, 0.07, 0.45), false, 1.0)

func draw_layered_map(
	canvas: CanvasItem,
	layer_textures: Array[Texture2D],
	board_size: Vector2i,
	map_origin: Vector2,
	tile_size: int
) -> int:
	var map_rect := Rect2(map_origin, Vector2(board_size.x * tile_size, board_size.y * tile_size))
	var drawn_count := 0
	for texture in layer_textures:
		if texture == null:
			continue
		canvas.draw_texture_rect(texture, map_rect, false)
		drawn_count += 1
	if drawn_count > 0:
		draw_grid(canvas, board_size, map_origin, tile_size)
	return drawn_count

func draw_grid(canvas: CanvasItem, board_size: Vector2i, map_origin: Vector2, tile_size: int) -> void:
	for y in range(board_size.y):
		for x in range(board_size.x):
			var rect := Rect2(cell_to_screen(Vector2i(x, y), map_origin, tile_size), Vector2(tile_size, tile_size))
			canvas.draw_rect(rect, Color(0.07, 0.08, 0.07, 0.42), false, 1.0)

func draw_objectives(
	canvas: CanvasItem,
	has_flags: bool,
	player_flag_cell: Vector2i,
	enemy_flag_cell: Vector2i,
	map_origin: Vector2,
	tile_size: int
) -> void:
	if not has_flags:
		return
	draw_flag_cell(canvas, player_flag_cell, map_origin, tile_size, Color(0.18, 0.42, 0.95), Color(0.7, 0.86, 1.0), "守")
	draw_flag_cell(canvas, enemy_flag_cell, map_origin, tile_size, Color(0.78, 0.18, 0.16), Color(1.0, 0.72, 0.5), "取")

func draw_evacuation_cell(canvas: CanvasItem, cell: Vector2i, map_origin: Vector2, tile_size: int) -> void:
	if cell == Vector2i(-1, -1):
		return
	draw_flag_cell(canvas, cell, map_origin, tile_size, Color(0.16, 0.58, 0.38), Color(0.78, 1.0, 0.72), "撤")

func draw_flag_cell(
	canvas: CanvasItem,
	cell: Vector2i,
	map_origin: Vector2,
	tile_size: int,
	fill_color: Color,
	border_color: Color,
	marker_text: String
) -> void:
	var rect := Rect2(cell_to_screen(cell, map_origin, tile_size) + Vector2(3, 3), Vector2(tile_size - 6, tile_size - 6))
	canvas.draw_rect(rect, Color(fill_color.r, fill_color.g, fill_color.b, 0.45), true)
	canvas.draw_rect(rect, border_color, false, 3.0)
	draw_centered_marker(canvas, marker_text, rect.get_center() + Vector2(0, 5), 18, Color(1.0, 0.96, 0.78))

func draw_overlays(
	canvas: CanvasItem,
	reachable_cells: Array[Vector2i],
	command_range_cells: Array[Vector2i],
	attack_target_cells: Array[Vector2i],
	map_origin: Vector2,
	tile_size: int
) -> void:
	for cell in reachable_cells:
		var rect := Rect2(cell_to_screen(cell, map_origin, tile_size), Vector2(tile_size, tile_size))
		canvas.draw_rect(rect, Color(0.36, 0.68, 1.0, 0.35), true)
	for cell in command_range_cells:
		var rect := Rect2(cell_to_screen(cell, map_origin, tile_size), Vector2(tile_size, tile_size))
		canvas.draw_rect(rect, Color(0.35, 0.95, 0.42, 0.28), true)
	for cell in attack_target_cells:
		var rect := Rect2(cell_to_screen(cell, map_origin, tile_size), Vector2(tile_size, tile_size))
		canvas.draw_rect(rect, Color(1.0, 0.25, 0.18, 0.35), true)

func draw_cursor(canvas: CanvasItem, cursor_cell: Vector2i, map_origin: Vector2, tile_size: int) -> void:
	var rect := Rect2(cell_to_screen(cursor_cell, map_origin, tile_size), Vector2(tile_size, tile_size))
	canvas.draw_rect(rect, Color(1.0, 1.0, 1.0), false, 3.0)

func cell_to_screen(cell: Vector2i, map_origin: Vector2, tile_size: int) -> Vector2:
	return map_origin + Vector2(cell.x * tile_size, cell.y * tile_size)

func draw_centered_marker(canvas: CanvasItem, text: String, center: Vector2, font_size: int, color: Color) -> void:
	if text == "":
		return
	var font := ThemeDB.fallback_font
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	canvas.draw_string(font, center - Vector2(width * 0.5, 0.0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)
