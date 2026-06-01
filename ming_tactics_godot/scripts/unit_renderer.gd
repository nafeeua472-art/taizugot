extends RefCounted

func draw_units(
	canvas: CanvasItem,
	units: Array[Dictionary],
	selected_unit_id: int,
	map_origin: Vector2,
	tile_size: int
) -> void:
	for unit in units:
		if not bool(unit["alive"]) or bool(unit.get("evacuated", false)):
			continue

		var cell := unit["pos"] as Vector2i
		var center := cell_to_screen(cell, map_origin, tile_size) + Vector2(tile_size * 0.5, tile_size * 0.5)
		var faction := str(unit["faction"])
		var color := Color(0.18, 0.42, 0.95) if faction == "player" else Color(0.78, 0.18, 0.16)
		if bool(unit.get("npc", false)) and faction == "player":
			color = Color(0.34, 0.62, 0.76)
		var marker_style: Dictionary = unit_marker_style(unit)
		if int(unit["id"]) == selected_unit_id:
			canvas.draw_circle(center, 15.0, Color(1.0, 0.92, 0.35))
		canvas.draw_circle(center, 12.0, color)
		canvas.draw_circle(center, 12.0, Color(0.05, 0.05, 0.05), false, 2.0)
		if bool(marker_style["leader_ring"]):
			canvas.draw_circle(center, 16.0, Color(1.0, 0.84, 0.18), false, 3.0)
		if bool(marker_style["boss_ring"]):
			canvas.draw_circle(center, 16.0, Color(1.0, 0.48, 0.12), false, 3.0)
			canvas.draw_circle(center, 19.0, Color(1.0, 0.78, 0.36), false, 1.5)

		draw_centered_marker(canvas, unit_marker_text(unit), center + Vector2(0, 5), 14, Color(1.0, 1.0, 0.94))
		draw_unit_badge(canvas, center, marker_style)

		var hp_ratio := float(unit["hp"]) / float(unit["max_hp"])
		var bar_pos := cell_to_screen(cell, map_origin, tile_size) + Vector2(4, tile_size - 6)
		canvas.draw_rect(Rect2(bar_pos, Vector2(tile_size - 8, 4)), Color(0.1, 0.08, 0.07), true)
		canvas.draw_rect(Rect2(bar_pos, Vector2((tile_size - 8) * hp_ratio, 4)), Color(0.2, 0.85, 0.32), true)

func unit_marker_text(unit: Dictionary) -> String:
	if str(unit.get("faction", "")) == "enemy":
		return "将" if bool(unit.get("boss", false)) else "敌"

	if bool(unit.get("npc", false)) and (str(unit.get("name", "")).contains("乡民") or str(unit.get("class_id", "")) == "civilian"):
		return "民"

	match str(unit.get("name", "")):
		"朱元璋":
			return "朱"
		"朱文正":
			return "文"
		"汤和":
			return "汤"
		"徐达":
			return "徐"
		"常遇春":
			return "常"
		"邓愈":
			return "邓"
		"赵德胜":
			return "赵"
		"薛显":
			return "薛"
	return "义"

func unit_marker_style(unit: Dictionary) -> Dictionary:
	return {
		"leader_ring": bool(unit.get("leader", false)),
		"boss_ring": bool(unit.get("boss", false)),
		"charged_badge": unit.has("next_attack_damage_percent"),
		"growth_badge": int(unit.get("wanren_attack_bonus", 0)) > 0,
	}

func draw_unit_badge(canvas: CanvasItem, center: Vector2, marker_style: Dictionary) -> void:
	if bool(marker_style["charged_badge"]):
		var badge_center := center + Vector2(10, -10)
		canvas.draw_circle(badge_center, 5.0, Color(1.0, 0.9, 0.18))
		canvas.draw_circle(badge_center, 5.0, Color(0.15, 0.1, 0.02), false, 1.0)
	if bool(marker_style["growth_badge"]):
		var badge_pos := center + Vector2(-15, -17)
		canvas.draw_rect(Rect2(badge_pos, Vector2(14, 9)), Color(0.12, 0.54, 0.24, 0.95), true)
		canvas.draw_rect(Rect2(badge_pos, Vector2(14, 9)), Color(0.8, 1.0, 0.72), false, 1.0)
		draw_centered_marker(canvas, "+", badge_pos + Vector2(7, 8), 10, Color(0.92, 1.0, 0.82))

func cell_to_screen(cell: Vector2i, map_origin: Vector2, tile_size: int) -> Vector2:
	return map_origin + Vector2(cell.x * tile_size, cell.y * tile_size)

func draw_centered_marker(canvas: CanvasItem, text: String, center: Vector2, font_size: int, color: Color) -> void:
	if text == "":
		return
	var font := ThemeDB.fallback_font
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	canvas.draw_string(font, center - Vector2(width * 0.5, 0.0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)
