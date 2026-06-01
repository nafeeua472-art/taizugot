extends Node2D

const GridRules = preload("res://scripts/grid_rules.gd")
const CombatRules = preload("res://scripts/combat_rules.gd")
const CommandRules = preload("res://scripts/command_rules.gd")
const ObjectiveRules = preload("res://scripts/objective_rules.gd")
const MenuRules = preload("res://scripts/menu_rules.gd")
const MissionRules = preload("res://scripts/mission_rules.gd")
const DialogueRules = preload("res://scripts/dialogue_rules.gd")
const PortraitRules = preload("res://scripts/portrait_rules.gd")
const SettlementRules = preload("res://scripts/settlement_rules.gd")
const ProgressionRules = preload("res://scripts/progression_rules.gd")
const CampRules = preload("res://scripts/camp_rules.gd")
const ItemRules = preload("res://scripts/item_rules.gd")
const EquipmentRules = preload("res://scripts/equipment_rules.gd")
const RangeRules = preload("res://scripts/range_rules.gd")
const TerrainEffectRules = preload("res://scripts/terrain_effect_rules.gd")
const SkillRules = preload("res://scripts/skill_rules.gd")
const CampaignRules = preload("res://scripts/campaign_rules.gd")
const MapRenderer = preload("res://scripts/map_renderer.gd")
const UnitRenderer = preload("res://scripts/unit_renderer.gd")
const MapArtRules = preload("res://scripts/map_art_rules.gd")
const AIController = preload("res://scripts/ai_controller.gd")
const InputHandler = preload("res://scripts/input_handler.gd")
const BattleFlow = preload("res://scripts/battle_flow.gd")
const TileMapLayerAdapter = preload("res://scripts/tilemap_layer_adapter.gd")
const TileArtRules = preload("res://scripts/tile_art_rules.gd")
const WeatherRules = preload("res://scripts/weather_rules.gd")
const BattleBarkRules = preload("res://scripts/battle_bark_rules.gd")
const TerrainRules = preload("res://scripts/terrain_rules.gd")

const TILE_SIZE := 32
const BOARD_WIDTH := 22
const BOARD_HEIGHT := 18
const MAP_ORIGIN := Vector2(32, 32)

const TERRAIN_GRASS := TerrainRules.TERRAIN_GRASS
const TERRAIN_FOREST := TerrainRules.TERRAIN_FOREST
const TERRAIN_WATER := TerrainRules.TERRAIN_WATER
const TERRAIN_ROAD := TerrainRules.TERRAIN_ROAD
const TERRAIN_VILLAGE := TerrainRules.TERRAIN_VILLAGE
const VILLAGE_TURN_HEAL := TerrainRules.VILLAGE_TURN_HEAL
const TERRAIN_COLORS := TerrainRules.TERRAIN_COLORS
const TERRAIN_STATS := TerrainRules.TERRAIN_STATS

const MAX_COMMAND_POINTS := 5
const STARTING_COMMAND_POINTS := 2
const STABILIZE_COMMAND_COST := 2
const STABILIZE_RANGE := 2
const STABILIZE_HEAL := 6
const ZHU_UNIT_ID := 1
const CAMPAIGN_SAVE_PATH := "user://campaign_save.json"
const CAMP_MUSIC_PATH := "res://assets/music/UI-01_洪武大业_v1.mp3"
const CRITICAL_SHAKE_DURATION := 0.22
const CRITICAL_SHAKE_STRENGTH := 4.0
const CRITICAL_FLASH_DURATION := 0.32
const CRITICAL_TEXT_DURATION := 0.72

var grid_rules: Variant = GridRules.new()
var combat_rules: Variant = CombatRules.new()
var command_rules: Variant = CommandRules.new()
var objective_rules: Variant = ObjectiveRules.new()
var menu_rules: Variant = MenuRules.new()
var mission_rules: Variant = MissionRules.new()
var dialogue_rules: Variant = DialogueRules.new()
var portrait_rules: Variant = PortraitRules.new()
var settlement_rules: Variant = SettlementRules.new()
var progression_rules: Variant = ProgressionRules.new()
var camp_rules: Variant = CampRules.new()
var item_rules: Variant = ItemRules.new()
var equipment_rules: Variant = EquipmentRules.new()
var range_rules: Variant = RangeRules.new()
var terrain_effect_rules: Variant = TerrainEffectRules.new()
var skill_rules: Variant = SkillRules.new()
var campaign_rules: Variant = CampaignRules.new()
var map_renderer: Variant = MapRenderer.new()
var unit_renderer: Variant = UnitRenderer.new()
var map_art_rules: Variant = MapArtRules.new()
var ai_controller: Variant = AIController.new()
var input_handler: Variant = InputHandler.new()
var battle_flow: Variant = BattleFlow.new()
var battle_bark_rules: Variant = BattleBarkRules.new()
var terrain_rules: Variant = TerrainRules.new()
var tilemap_layer_adapter: Variant = TileMapLayerAdapter.new()
var tile_art_rules: Variant = TileArtRules.new()
var terrain_grid: Array = []
var units: Array[Dictionary] = []
var reserve_units: Array[Dictionary] = []
var campaign_state: Dictionary = {}
var active_dialogue: Array[Dictionary] = []
var dialogue_index := 0
var dialogue_active := false
var camp_active := false
var triggered_dialogue_events: Array[String] = []
var spawned_reinforcement_events: Array[String] = []
var cursor_cell := Vector2i(1, 1)
var selected_unit_id := -1
var reachable_cells: Array[Vector2i] = []
var attack_target_cells: Array[Vector2i] = []
var command_range_cells: Array[Vector2i] = []
var phase := "player_select"
var turn_number := 1
var command_points := STARTING_COMMAND_POINTS
var current_mission := 1
var current_weather := 0
var mission_title := "第 1 关：乱世求生"
var has_flags := false
var player_flag_cell := Vector2i(-1, -1)
var enemy_flag_cell := Vector2i(-1, -1)
var optional_survivor_goal := 0
var deployment_limit := 0
var status_text := "鼠标悬停移动光标，左键选择朱元璋或汤和。"
var combat_log: Array[String] = []
var settlement_text := ""
var last_mouse_click_position := Vector2.ZERO
var screen_shake_time_left := 0.0
var screen_shake_phase := 0.0
var screen_shake_offset := Vector2.ZERO
var critical_flash_effects: Array[Dictionary] = []
var floating_combat_texts: Array[Dictionary] = []

var status_label: Label
var roster_label: Label
var log_label: Label
var command_button: Button
var skill_button: Button
var global_menu_button: Button
var global_menu_panel: PanelContainer
var global_menu_box: VBoxContainer
var action_menu_panel: PanelContainer
var action_menu_box: VBoxContainer
var dialogue_panel: PanelContainer
var dialogue_content_row: HBoxContainer
var dialogue_portrait: TextureRect
var dialogue_box: VBoxContainer
var dialogue_speaker_label: Label
var dialogue_text_label: Label
var dialogue_hint_label: Label
var camp_panel: PanelContainer
var camp_portrait_row: HBoxContainer
var camp_label: Label
var camp_close_button: Button
var ui_music_player: AudioStreamPlayer
var combat_voice_player: AudioStreamPlayer
var tilemap_preview_enabled := false
var terrain_tilemap_layer: Node2D = null
var map_layer_texture_cache: Dictionary = {}

func _with_mission_status_hint(base_text: String) -> String:
	var hint: String = mission_rules.status_hint_text(current_mission)
	if hint == "":
		return base_text
	return base_text + " 提示：" + hint

func _ready() -> void:
	randomize()
	set_process(true)
	campaign_state = campaign_rules.initial_state()
	_setup_tilemap_preview_layer()
	_setup_ui()
	_reset_battle()
	queue_redraw()

func _process(delta: float) -> void:
	_advance_visual_effects(delta)

func _unhandled_input(event: InputEvent) -> void:
	if dialogue_active:
		_handle_dialogue_input(event)
		return

	if camp_active:
		_handle_camp_input(event)
		return

	if event is InputEventMouseMotion:
		_handle_mouse_motion(event as InputEventMouseMotion)
		return

	if event is InputEventMouseButton:
		_handle_mouse_button(event as InputEventMouseButton)
		return

	if not event is InputEventKey:
		return

	var key_event := event as InputEventKey
	if not key_event.pressed or key_event.echo:
		return

	var key_intent: String = input_handler.battle_key_intent(key_event.keycode)
	if key_intent == InputHandler.INTENT_RESET:
		_reset_battle()
		return
	if key_intent == InputHandler.INTENT_NEXT_MISSION:
		_load_mission(_next_mission_id())
		return
	if key_intent == InputHandler.INTENT_OPEN_CAMP:
		if phase != "enemy":
			_open_camp_panel()
		return

	if phase == "enemy" or phase == "victory" or phase == "defeat":
		return

	var movement: Vector2i = input_handler.movement_delta(key_event.keycode)
	if movement != Vector2i.ZERO:
		_move_cursor(movement)
		return

	match key_intent:
		InputHandler.INTENT_CONFIRM:
			_confirm_cursor()
		InputHandler.INTENT_CANCEL:
			_cancel_or_wait()
		InputHandler.INTENT_STABILIZE:
			_try_stabilize_order(true)
		InputHandler.INTENT_TOGGLE_TILEMAP_PREVIEW:
			_toggle_tilemap_preview()

func _handle_mouse_motion(event: InputEventMouseMotion) -> void:
	if dialogue_active or phase == "enemy" or phase == "victory" or phase == "defeat":
		return

	var cell := _screen_to_board_cell(event.position)
	if cell == Vector2i(-1, -1) or cell == cursor_cell:
		return

	cursor_cell = cell
	_update_ui()
	queue_redraw()

func _handle_mouse_button(event: InputEventMouseButton) -> void:
	if not event.pressed:
		return

	if event.button_index == MOUSE_BUTTON_RIGHT:
		if action_menu_panel.visible:
			_hide_action_menu()
			selected_unit_id = -1
			status_text = "已取消行动菜单。"
			_update_ui()
			queue_redraw()
			return
		if global_menu_panel != null and global_menu_panel.visible:
			_hide_global_menu()
			return
		if phase != "enemy" and phase != "victory" and phase != "defeat":
			if phase == "player_select" and _screen_to_board_cell(event.position) == Vector2i(-1, -1):
				_show_global_menu(event.position)
				return
			_cancel_or_wait()
		return

	if event.button_index != MOUSE_BUTTON_LEFT:
		return

	if dialogue_active or phase == "enemy" or phase == "victory" or phase == "defeat":
		return

	var cell := _screen_to_board_cell(event.position)
	if cell == Vector2i(-1, -1):
		_hide_action_menu()
		_show_global_menu(event.position)
		return

	cursor_cell = cell
	last_mouse_click_position = event.position
	if phase == "player_select":
		var unit_index := _find_unit_index_at(cursor_cell, "player")
		if unit_index != -1 and not bool(units[unit_index]["acted"]):
			_open_unit_action_menu(unit_index, event.position)
			return

	_hide_action_menu()
	_confirm_cursor()
	queue_redraw()

func _draw() -> void:
	draw_set_transform(screen_shake_offset, 0.0, Vector2.ONE)
	_draw_map()
	_draw_objectives()
	_draw_overlays()
	_draw_units()
	_draw_cursor()
	_draw_combat_feedback()
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _setup_tilemap_preview_layer() -> void:
	if not tilemap_layer_adapter.is_tilemap_layer_available():
		return
	terrain_tilemap_layer = ClassDB.instantiate("TileMapLayer")
	terrain_tilemap_layer.visible = false
	terrain_tilemap_layer.z_index = -10
	tilemap_layer_adapter.ensure_asset_tileset(terrain_tilemap_layer, TILE_SIZE, TERRAIN_COLORS, _terrain_preview_tile_paths())
	add_child(terrain_tilemap_layer)

func _refresh_tilemap_preview_layer() -> Dictionary:
	if terrain_tilemap_layer == null:
		return {"success": false, "message": "TileMapLayer 预览层未创建。"}
	tilemap_layer_adapter.ensure_asset_tileset(terrain_tilemap_layer, TILE_SIZE, TERRAIN_COLORS, _terrain_preview_tile_paths())
	var result: Dictionary = tilemap_layer_adapter.apply_to_layer(terrain_tilemap_layer, terrain_grid, TILE_SIZE, MAP_ORIGIN)
	terrain_tilemap_layer.visible = tilemap_preview_enabled
	return result

func _terrain_preview_tile_paths() -> Dictionary:
	return tilemap_layer_adapter.terrain_asset_paths()

func _set_tilemap_preview_enabled(enabled: bool) -> Dictionary:
	tilemap_preview_enabled = enabled and terrain_tilemap_layer != null
	var result := _refresh_tilemap_preview_layer()
	if terrain_tilemap_layer != null:
		terrain_tilemap_layer.visible = tilemap_preview_enabled
	return result

func _toggle_tilemap_preview() -> void:
	var result := _set_tilemap_preview_enabled(not tilemap_preview_enabled)
	var mode_text := "开启" if tilemap_preview_enabled else "关闭"
	status_text = "TileMapLayer 预览已" + mode_text + "。"
	if not bool(result.get("success", false)):
		status_text += str(result.get("message", ""))
	elif tilemap_preview_enabled:
		var alignment := _tilemap_preview_alignment_report()
		status_text += str(alignment.get("message", ""))
		status_text += _tilemap_readiness_summary_text()
	_update_ui()
	queue_redraw()

func _tilemap_preview_alignment_report() -> Dictionary:
	return tilemap_layer_adapter.preview_alignment_report(terrain_tilemap_layer, terrain_grid, TILE_SIZE, MAP_ORIGIN)

func _tilemap_default_render_readiness_report() -> Dictionary:
	return tilemap_layer_adapter.default_render_readiness_report(
		terrain_tilemap_layer,
		terrain_grid,
		TILE_SIZE,
		MAP_ORIGIN,
		_terrain_preview_tile_paths()
	)

func _tilemap_readiness_summary_text() -> String:
	var report := _tilemap_default_render_readiness_report()
	if not bool(report.get("tilemap_available", false)):
		return " 当前运行环境不支持 TileMapLayer。"
	if not bool(report.get("success", false)):
		return " 资源或对齐仍需继续验收。"
	return " 资源齐全、对齐通过，可继续肉眼验收。"

func _tilemap_batch_readiness_report(from_mission := 1, to_mission := -1) -> Dictionary:
	if terrain_tilemap_layer == null:
		_setup_tilemap_preview_layer()
	var mission_end: int = to_mission if to_mission > 0 else mission_rules.max_mission_id()
	var passed_missions: Array[int] = []
	var failed_missions: Array[int] = []
	var mission_reports: Dictionary = {}
	for mission_id in range(from_mission, mission_end + 1):
		_build_mission_terrain(mission_id)
		_refresh_tilemap_preview_layer()
		var report := _tilemap_default_render_readiness_report()
		mission_reports[mission_id] = report
		if bool(report.get("success", false)):
			passed_missions.append(mission_id)
		else:
			failed_missions.append(mission_id)
	return {
		"success": failed_missions.is_empty(),
		"from_mission": from_mission,
		"to_mission": mission_end,
		"passed_missions": passed_missions,
		"failed_missions": failed_missions,
		"mission_reports": mission_reports,
		"message": "TileMapLayer 批量体检通过。" if failed_missions.is_empty() else "TileMapLayer 批量体检仍有未过关卡。",
	}

func _map_terrain_contract_report() -> Dictionary:
	var terrain_specs: Dictionary = {}
	for mission_id in range(1, mission_rules.max_mission_id() + 1):
		terrain_specs[mission_id] = mission_rules.get_terrain_spec(mission_id)
	return map_art_rules.default_formal_terrain_contract_report(
		terrain_specs,
		Vector2i(BOARD_WIDTH, BOARD_HEIGHT),
		TerrainRules.TERRAIN_NAME_TO_ID.keys()
	)

func _tilemap_default_render_decision_report() -> Dictionary:
	var batch_report := _tilemap_batch_readiness_report(1, mission_rules.max_mission_id())
	var contract_report := _map_terrain_contract_report()
	var rules_ready := bool(batch_report.get("success", false)) and bool(contract_report.get("success", false))
	var manual_visual_qa_required := true
	var recommendation := "keep_fallback_until_manual_qa"
	var message := "TileMapLayer 规则侧已具备默认底图条件，但仍需肉眼验收后再转正。"
	if not rules_ready:
		recommendation = "keep_fallback_until_map_terrain_contract"
		message = "地图-地形合同或 TileMapLayer 规则侧仍未完全通过，继续保留手绘/当前默认底图。"
	return {
		"success": rules_ready and not manual_visual_qa_required,
		"rules_ready": rules_ready,
		"manual_visual_qa_required": manual_visual_qa_required,
		"recommendation": recommendation,
		"batch_report": batch_report,
		"map_terrain_contract_report": contract_report,
		"message": message,
	}

func _setup_ui() -> void:
	_setup_music_player()

	status_label = Label.new()
	status_label.position = Vector2(780, 32)
	status_label.size = Vector2(440, 150)
	add_child(status_label)

	roster_label = Label.new()
	roster_label.position = Vector2(780, 220)
	roster_label.size = Vector2(440, 180)
	add_child(roster_label)

	command_button = Button.new()
	command_button.position = Vector2(780, 182)
	command_button.size = Vector2(210, 34)
	command_button.pressed.connect(_try_stabilize_order)
	add_child(command_button)

	skill_button = Button.new()
	skill_button.position = Vector2(1000, 182)
	skill_button.size = Vector2(210, 34)
	skill_button.pressed.connect(_open_skill_menu)
	add_child(skill_button)

	global_menu_button = Button.new()
	global_menu_button.position = Vector2(780, 660)
	global_menu_button.size = Vector2(210, 34)
	global_menu_button.text = "菜单"
	global_menu_button.pressed.connect(_open_global_menu_from_button)
	add_child(global_menu_button)

	log_label = Label.new()
	log_label.position = Vector2(780, 400)
	log_label.size = Vector2(440, 260)
	add_child(log_label)

	action_menu_panel = PanelContainer.new()
	action_menu_panel.visible = false
	action_menu_panel.z_index = 50
	action_menu_box = VBoxContainer.new()
	action_menu_box.custom_minimum_size = Vector2(176, 0)
	action_menu_panel.add_child(action_menu_box)
	add_child(action_menu_panel)

	global_menu_panel = PanelContainer.new()
	global_menu_panel.visible = false
	global_menu_panel.z_index = 55
	global_menu_box = VBoxContainer.new()
	global_menu_box.custom_minimum_size = Vector2(176, 0)
	global_menu_panel.add_child(global_menu_box)
	add_child(global_menu_panel)

	dialogue_panel = PanelContainer.new()
	dialogue_panel.visible = false
	dialogue_panel.position = Vector2(56, 530)
	dialogue_panel.size = Vector2(680, 150)
	dialogue_panel.z_index = 45
	dialogue_content_row = HBoxContainer.new()
	dialogue_content_row.custom_minimum_size = Vector2(640, 118)
	dialogue_portrait = TextureRect.new()
	dialogue_portrait.custom_minimum_size = Vector2(96, 96)
	dialogue_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	dialogue_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	dialogue_portrait.visible = false
	dialogue_box = VBoxContainer.new()
	dialogue_box.custom_minimum_size = Vector2(520, 118)
	dialogue_speaker_label = Label.new()
	dialogue_text_label = Label.new()
	dialogue_text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialogue_hint_label = Label.new()
	dialogue_box.add_child(dialogue_speaker_label)
	dialogue_box.add_child(dialogue_text_label)
	dialogue_box.add_child(dialogue_hint_label)
	dialogue_content_row.add_child(dialogue_portrait)
	dialogue_content_row.add_child(dialogue_box)
	dialogue_panel.add_child(dialogue_content_row)
	add_child(dialogue_panel)

	camp_panel = PanelContainer.new()
	camp_panel.visible = false
	camp_panel.position = Vector2(92, 58)
	camp_panel.size = Vector2(600, 500)
	camp_panel.z_index = 60
	var camp_box := VBoxContainer.new()
	camp_box.custom_minimum_size = Vector2(560, 456)
	camp_portrait_row = HBoxContainer.new()
	camp_portrait_row.custom_minimum_size = Vector2(560, 76)
	camp_label = Label.new()
	camp_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	camp_label.custom_minimum_size = Vector2(560, 324)
	camp_close_button = Button.new()
	camp_close_button.text = "关闭营帐"
	camp_close_button.custom_minimum_size = Vector2(140, 34)
	camp_close_button.pressed.connect(_close_camp_panel)
	camp_box.add_child(camp_portrait_row)
	camp_box.add_child(camp_label)
	camp_box.add_child(camp_close_button)
	camp_panel.add_child(camp_box)
	add_child(camp_panel)

func _setup_music_player() -> void:
	ui_music_player = AudioStreamPlayer.new()
	ui_music_player.stream = _load_audio_stream(CAMP_MUSIC_PATH, true)
	ui_music_player.volume_db = -12.0
	add_child(ui_music_player)
	combat_voice_player = AudioStreamPlayer.new()
	combat_voice_player.volume_db = -4.0
	add_child(combat_voice_player)

func _load_mp3_stream(path: String) -> AudioStream:
	return _load_audio_stream(path, true)

func _load_audio_stream(path: String, loop: bool) -> AudioStream:
	if not FileAccess.file_exists(path):
		return null
	var bytes := FileAccess.get_file_as_bytes(path)
	if bytes.is_empty():
		return null
	var stream := AudioStreamMP3.new()
	stream.data = bytes
	stream.loop = loop
	return stream

func _open_unit_action_menu(unit_index: int, anchor_position: Vector2) -> void:
	var unit := units[unit_index]
	selected_unit_id = int(unit["id"])
	reachable_cells = _movement_for_unit(unit)
	attack_target_cells = _enemy_cells_in_attack_range(unit, unit["pos"] as Vector2i, "enemy")
	command_range_cells = _command_range_for_unit(unit) if int(unit["id"]) == ZHU_UNIT_ID and command_points >= STABILIZE_COMMAND_COST else _empty_vector2i_cells()
	phase = "move_target"
	status_text = "选择" + str(unit["name"]) + "的行动。蓝色格可移动；绿色格为稳住阵脚范围；红色格为可攻击目标。"

	var has_adjacent_enemy := not attack_target_cells.is_empty()
	var command_available := int(unit["id"]) == ZHU_UNIT_ID and command_points >= STABILIZE_COMMAND_COST
	var skill_available: bool = not skill_rules.active_skill_labels(unit, command_points).is_empty()
	var item_available: bool = item_rules.can_use_item(unit, "dry_ration")
	var actions := _unit_menu_actions(menu_rules.unit_action_labels(has_adjacent_enemy, command_available, item_available, skill_available), false)

	_show_action_menu(anchor_position, actions)
	_update_ui()
	queue_redraw()

func _open_post_move_action_menu(anchor_position: Vector2) -> void:
	var unit_index := _find_unit_index_by_id(selected_unit_id)
	if unit_index == -1:
		return
	var labels := _post_move_action_labels(units[unit_index])
	var actions := _unit_menu_actions(labels, true)
	_show_action_menu(anchor_position, actions)

func _post_move_action_labels(unit: Dictionary) -> Array[String]:
	var labels: Array[String] = []
	if not attack_target_cells.is_empty():
		labels.append("攻击")
	if not skill_rules.active_skill_labels(unit, command_points).is_empty():
		labels.append("技能")
	if item_rules.can_use_item(unit, "dry_ration"):
		labels.append("道具：干粮")
	if int(unit.get("id", -1)) == ZHU_UNIT_ID and command_points >= STABILIZE_COMMAND_COST:
		labels.append("军令：稳住阵脚")
	labels.append("待机")
	return labels

func _has_post_move_action(unit: Dictionary) -> bool:
	var labels := _post_move_action_labels(unit)
	return labels.size() > 1 or labels[0] != "待机"

func _show_action_menu(anchor_position: Vector2, actions: Array[Dictionary]) -> void:
	for child in action_menu_box.get_children():
		action_menu_box.remove_child(child)
		child.queue_free()

	var title := Label.new()
	title.text = _action_menu_title()
	title.custom_minimum_size = Vector2(176, 24)
	action_menu_box.add_child(title)

	for action in actions:
		var button := Button.new()
		button.text = str(action["label"])
		button.tooltip_text = str(action.get("help", ""))
		button.custom_minimum_size = Vector2(176, 32)
		button.pressed.connect(action["callback"] as Callable)
		action_menu_box.add_child(button)

	var menu_size := Vector2(188, actions.size() * 36 + 36)
	action_menu_panel.custom_minimum_size = menu_size
	action_menu_panel.position = menu_rules.clamp_menu_position(
		anchor_position + Vector2(12, 12),
		menu_size,
		get_viewport_rect().size,
		8
	)
	action_menu_panel.visible = true

func _action_menu_title() -> String:
	var unit_index := _find_unit_index_by_id(selected_unit_id)
	if unit_index == -1:
		return "行动"
	return str(units[unit_index].get("name", "")) + " 行动"

func _unit_menu_actions(labels: Array[String], after_move := false) -> Array[Dictionary]:
	var actions: Array[Dictionary] = []
	for label in labels:
		var action := {
			"label": label,
			"help": menu_rules.action_help_text(label, after_move),
		}
		match label:
			"攻击":
				action["callback"] = Callable(self, "_menu_choose_attack")
			"移动":
				action["callback"] = Callable(self, "_menu_start_move")
			"军令：稳住阵脚":
				action["callback"] = Callable(self, "_menu_use_stabilize_order")
			"技能":
				action["callback"] = Callable(self, "_menu_open_selected_skill_menu")
			"技能：安众号令":
				action["callback"] = Callable(self, "_menu_use_anzhong_order")
			"技能：破阵摧坚":
				action["callback"] = Callable(self, "_menu_use_break_array")
			"道具：干粮":
				action["callback"] = Callable(self, "_menu_use_dry_ration")
			"待机":
				action["callback"] = Callable(self, "_menu_wait_selected")
		if action.has("callback"):
			actions.append(action)
	return actions

func _hide_action_menu() -> void:
	if action_menu_panel != null:
		action_menu_panel.visible = false

func _open_global_menu_from_button() -> void:
	_show_global_menu(global_menu_button.position + Vector2(0, global_menu_button.size.y))

func _show_global_menu(anchor_position: Vector2) -> void:
	if phase == "enemy" or dialogue_active:
		return
	_hide_action_menu()
	for child in global_menu_box.get_children():
		global_menu_box.remove_child(child)
		child.queue_free()

	var title := Label.new()
	title.text = "战场菜单"
	title.custom_minimum_size = Vector2(176, 24)
	global_menu_box.add_child(title)

	for label in menu_rules.global_action_labels():
		var button := Button.new()
		button.text = str(label)
		button.tooltip_text = menu_rules.global_action_help_text(str(label))
		button.custom_minimum_size = Vector2(176, 32)
		button.pressed.connect(_global_menu_callback(str(label)))
		global_menu_box.add_child(button)

	var menu_size := Vector2(188, menu_rules.global_action_labels().size() * 36 + 36)
	global_menu_panel.custom_minimum_size = menu_size
	global_menu_panel.position = menu_rules.clamp_menu_position(
		anchor_position + Vector2(12, 12),
		menu_size,
		get_viewport_rect().size,
		8
	)
	global_menu_panel.visible = true

func _global_menu_callback(label: String) -> Callable:
	match label:
		"结束回合":
			return Callable(self, "_global_end_turn")
		"部队":
			return Callable(self, "_global_open_roster")
		"目标":
			return Callable(self, "_global_show_objectives")
		"道具":
			return Callable(self, "_global_show_inventory")
		"保存":
			return Callable(self, "_global_save")
		"读取":
			return Callable(self, "_global_load")
		"重开":
			return Callable(self, "_global_restart")
	return Callable(self, "_hide_global_menu")

func _hide_global_menu() -> void:
	if global_menu_panel != null:
		global_menu_panel.visible = false

func _global_end_turn() -> void:
	_hide_global_menu()
	if phase != "player_select":
		status_text = "请先完成当前单位行动，再结束回合。"
		_update_ui()
		queue_redraw()
		return
	var turn_state: Dictionary = battle_flow.force_end_player_turn_state(units)
	units = turn_state["units"] as Array[Dictionary]
	selected_unit_id = int(turn_state["selected_unit_id"])
	reachable_cells.clear()
	attack_target_cells.clear()
	command_range_cells.clear()
	phase = str(turn_state["phase"])
	status_text = str(turn_state["status_text"])
	_update_ui()
	queue_redraw()
	call_deferred("_run_friendly_npc_turn_then_enemy")

func _global_open_roster() -> void:
	_hide_global_menu()
	_open_camp_panel()

func _global_show_objectives() -> void:
	_hide_global_menu()
	status_text = _objective_text()
	_update_ui()
	queue_redraw()

func _global_show_inventory() -> void:
	_hide_global_menu()
	status_text = campaign_rules.inventory_text(campaign_state)
	_update_ui()
	queue_redraw()

func _global_save() -> void:
	_hide_global_menu()
	_save_campaign_file()

func _global_load() -> void:
	_hide_global_menu()
	_load_campaign_file()

func _global_restart() -> void:
	_hide_global_menu()
	_reset_battle()

func _open_skill_menu() -> void:
	if phase != "player_select":
		status_text = "请先完成或取消当前行动，再使用技能。"
		_update_ui()
		queue_redraw()
		return

	var zhu_index := _find_unit_index_by_id(ZHU_UNIT_ID)
	if zhu_index == -1:
		status_text = "朱元璋已撤退，无法使用技能。"
		_update_ui()
		queue_redraw()
		return

	var labels: Array[String] = skill_rules.active_skill_labels(units[zhu_index], command_points)
	if labels.is_empty():
		status_text = "当前没有可用技能。"
		_update_ui()
		queue_redraw()
		return

	selected_unit_id = ZHU_UNIT_ID
	command_range_cells = _command_range_for_cell(units[zhu_index]["pos"] as Vector2i)
	var skill_labels: Array[String] = []
	for label in labels:
		skill_labels.append("技能：" + label)
	skill_labels.append("待机")
	var actions := _unit_menu_actions(skill_labels)
	_show_action_menu(skill_button.position + Vector2(0, skill_button.size.y), actions)
	status_text = "选择朱元璋的技能。绿色格为安众号令范围。"
	_update_ui()
	queue_redraw()

func _handle_camp_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mouse_event := event as InputEventMouseButton
		if mouse_event.pressed and mouse_event.button_index == MOUSE_BUTTON_RIGHT:
			_close_camp_panel()
		return

	if not event is InputEventKey:
		return

	var key_event := event as InputEventKey
	if not key_event.pressed or key_event.echo:
		return
	match input_handler.camp_key_intent(key_event.keycode):
		InputHandler.INTENT_CLOSE:
			_close_camp_panel()
		InputHandler.INTENT_SAVE:
			_save_campaign_file()
		InputHandler.INTENT_LOAD:
			_load_campaign_file()
		InputHandler.INTENT_TOGGLE_DEPLOYMENT:
			var slot := _camp_slot_for_key(key_event.keycode)
			if slot != -1:
				_try_toggle_camp_deployment(slot)

func _open_camp_panel() -> void:
	_hide_action_menu()
	_refresh_camp_text()
	camp_active = true
	camp_panel.visible = true
	command_button.disabled = true
	_play_ui_music()

func _refresh_camp_text() -> void:
	_refresh_camp_portraits()
	camp_label.text = camp_rules.build_camp_text(
		mission_rules.get_mission_brief(current_mission),
		units,
		_class_labels_for_units(),
		command_points,
		MAX_COMMAND_POINTS,
		campaign_rules.inventory_text(campaign_state),
		campaign_rules.roster_archive_text(campaign_state),
		reserve_units,
		deployment_limit,
		settlement_rules.perfect_reward_preview_text(current_mission)
	) + "\n\n" + WeatherRules.weather_summary(current_weather) + "\n" + WeatherRules.weather_description(current_weather)

func _refresh_camp_portraits() -> void:
	if camp_portrait_row == null:
		return
	for child in camp_portrait_row.get_children():
		camp_portrait_row.remove_child(child)
		child.queue_free()

	var roster_units: Array[Dictionary] = []
	for unit_index in _active_player_unit_indexes():
		roster_units.append(units[unit_index])
	for unit in reserve_units:
		roster_units.append(unit)

	for unit in roster_units.slice(0, 8):
		var thumb_path: String = portrait_rules.thumb_path(str(unit.get("name", "")))
		if thumb_path == "":
			continue
		var portrait_texture := _load_portrait_texture(thumb_path)
		if portrait_texture == null:
			continue
		var portrait_rect := TextureRect.new()
		portrait_rect.custom_minimum_size = Vector2(64, 64)
		portrait_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		portrait_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		portrait_rect.tooltip_text = str(unit.get("name", ""))
		portrait_rect.texture = portrait_texture
		camp_portrait_row.add_child(portrait_rect)

func _close_camp_panel() -> void:
	camp_active = false
	camp_panel.visible = false
	_stop_ui_music()
	_update_ui()

func _play_ui_music() -> void:
	if ui_music_player == null or ui_music_player.stream == null:
		return
	if not ui_music_player.playing:
		ui_music_player.play()

func _stop_ui_music() -> void:
	if ui_music_player != null and ui_music_player.playing:
		ui_music_player.stop()

func _camp_slot_for_key(keycode: Key) -> int:
	return input_handler.camp_slot_for_key(keycode)

func _try_toggle_camp_deployment(slot: int) -> void:
	var result: Dictionary = _toggle_deployment_slot(slot)
	status_text = str(result["message"])
	_refresh_camp_text()
	_update_ui()
	queue_redraw()

func _save_campaign_file() -> void:
	campaign_state = campaign_rules.save_roster(campaign_state, units)
	var file := FileAccess.open(CAMPAIGN_SAVE_PATH, FileAccess.WRITE)
	if file == null:
		status_text = "存档失败：" + error_string(FileAccess.get_open_error())
	else:
		file.store_string(campaign_rules.save_text(campaign_state))
		status_text = "战役进度已保存。"
	_refresh_camp_text()
	_update_ui()
	queue_redraw()

func _load_campaign_file() -> void:
	if not FileAccess.file_exists(CAMPAIGN_SAVE_PATH):
		status_text = "尚无战役存档。"
		_refresh_camp_text()
		_update_ui()
		queue_redraw()
		return
	var file := FileAccess.open(CAMPAIGN_SAVE_PATH, FileAccess.READ)
	if file == null:
		status_text = "读档失败：" + error_string(FileAccess.get_open_error())
	else:
		campaign_state = campaign_rules.load_text(file.get_as_text())
		_load_mission(current_mission)
		dialogue_active = false
		active_dialogue.clear()
		camp_active = true
		camp_panel.visible = true
		status_text = "战役进度已读取。"
	_refresh_camp_text()
	_update_ui()
	queue_redraw()

func _toggle_deployment_slot(slot: int) -> Dictionary:
	if not _can_change_deployment():
		return {"success": false, "message": "只能在第 1 回合未行动前调整出战。"}

	var active_player_indexes := _active_player_unit_indexes()
	var active_count := active_player_indexes.size()
	if slot < 0 or slot >= active_count + reserve_units.size():
		return {"success": false, "message": "没有这个编成位置。"}

	if slot < active_count:
		return _send_active_unit_to_reserve(active_player_indexes[slot])
	return _bring_reserve_unit_to_battle(slot - active_count)

func _can_change_deployment() -> bool:
	if current_mission == 1:
		return false
	if turn_number != 1 or phase != "player_select":
		return false
	for unit in units:
		if _is_player_controlled_unit(unit) and bool(unit.get("acted", false)):
			return false
	return true

func _active_player_unit_indexes() -> Array[int]:
	var indexes: Array[int] = []
	for i in range(units.size()):
		var unit := units[i]
		if _is_player_controlled_unit(unit) and bool(unit.get("alive", true)):
			indexes.append(i)
	return indexes

func _send_active_unit_to_reserve(unit_index: int) -> Dictionary:
	var unit := units[unit_index]
	if bool(unit.get("leader", false)):
		return {"success": false, "message": "主将必须出战。"}
	if _active_player_unit_indexes().size() <= 1:
		return {"success": false, "message": "至少保留 1 名出战单位。"}
	reserve_units.append(unit.duplicate(true))
	units.remove_at(unit_index)
	selected_unit_id = -1
	reachable_cells.clear()
	attack_target_cells.clear()
	command_range_cells.clear()
	return {"success": true, "message": str(unit["name"]) + "转为候补。"}

func _bring_reserve_unit_to_battle(reserve_index: int) -> Dictionary:
	if deployment_limit > 0 and _active_player_unit_indexes().size() >= deployment_limit:
		return {"success": false, "message": "出战人数已达上限 " + str(deployment_limit) + "。"}
	var unit := reserve_units[reserve_index].duplicate(true)
	var target_cell := unit["pos"] as Vector2i
	if _find_unit_index_at(target_cell) != -1:
		return {"success": false, "message": str(unit["name"]) + "的出战格被占用。"}
	unit["alive"] = true
	unit["acted"] = false
	units.append(unit)
	reserve_units.remove_at(reserve_index)
	return {"success": true, "message": str(unit["name"]) + "恢复出战。"}

func _class_labels_for_units() -> Dictionary:
	var labels := {}
	for unit in units:
		var class_id := str(unit.get("class_id", ""))
		if class_id != "" and not labels.has(class_id):
			labels[class_id] = progression_rules.class_label(class_id)
	for unit in reserve_units:
		var class_id := str(unit.get("class_id", ""))
		if class_id != "" and not labels.has(class_id):
			labels[class_id] = progression_rules.class_label(class_id)
	return labels

func _menu_start_move() -> void:
	_hide_action_menu()
	var unit_index := _find_unit_index_by_id(selected_unit_id)
	if unit_index == -1:
		_clear_selection("选中单位已不存在。")
		return
	status_text = "选择" + str(units[unit_index]["name"]) + "的移动位置。蓝色格可移动；绿色格为稳住阵脚范围。"
	_update_ui()
	queue_redraw()

func _menu_use_stabilize_order() -> void:
	_hide_action_menu()
	_try_stabilize_order(true)

func _menu_use_anzhong_order() -> void:
	_hide_action_menu()
	var unit_index := _find_unit_index_by_id(selected_unit_id)
	if unit_index == -1:
		_clear_selection("选中单位已不存在。")
		return

	var result: Dictionary = skill_rules.apply_anzhong_order(units, selected_unit_id, command_points)
	if not bool(result["success"]):
		status_text = "安众号令现在无法使用。"
		_update_ui()
		queue_redraw()
		return

	units.clear()
	for unit in result["units"]:
		units.append(unit)
	command_points = int(result["command_points"])
	command_range_cells.clear()
	_push_log("朱元璋使用技能：安众号令，治疗 " + str(result["affected_count"]) + " 名友军。")
	_finish_selected_unit("技能已生效：安众号令。")

func _menu_open_selected_skill_menu() -> void:
	var unit_index := _find_unit_index_by_id(selected_unit_id)
	if unit_index == -1:
		_clear_selection("选中单位已不存在。")
		return

	var labels: Array[String] = []
	for label in skill_rules.active_skill_labels(units[unit_index], command_points):
		labels.append("技能：" + label)
	labels.append("待机")
	_show_action_menu(_menu_anchor_for_cursor(), _unit_menu_actions(labels, phase == "move_target"))

func _menu_use_break_array() -> void:
	_hide_action_menu()
	var unit_index := _find_unit_index_by_id(selected_unit_id)
	if unit_index == -1:
		_clear_selection("选中单位已不存在。")
		return

	var result: Dictionary = skill_rules.apply_break_array(units[unit_index], command_points)
	if not bool(result["success"]):
		status_text = "破阵摧坚现在无法使用。"
		_update_ui()
		queue_redraw()
		return

	units[unit_index] = result["unit"] as Dictionary
	command_points = int(result["command_points"])
	_push_log(str(units[unit_index]["name"]) + "使用技能：破阵摧坚，下一次攻击伤害翻倍。")
	status_text = str(units[unit_index]["name"]) + "已蓄势破阵，可继续移动或攻击。"
	_update_ui()
	queue_redraw()

func _menu_use_dry_ration() -> void:
	_hide_action_menu()
	var unit_index := _find_unit_index_by_id(selected_unit_id)
	if unit_index == -1:
		_clear_selection("选中单位已不存在。")
		return

	var unit := units[unit_index]
	var result: Dictionary = item_rules.apply_item(unit, "dry_ration")
	if not bool(result["success"]):
		status_text = str(unit["name"]) + "现在不能使用" + item_rules.item_label("dry_ration") + "。"
		_update_ui()
		queue_redraw()
		return

	var updated_unit := result["unit"] as Dictionary
	units[unit_index] = updated_unit
	reachable_cells.clear()
	attack_target_cells.clear()
	command_range_cells.clear()
	_push_log(str(updated_unit["name"]) + "使用" + str(result["label"]) + "，回复 " + str(result["healed"]) + " HP。")
	_finish_selected_unit(str(updated_unit["name"]) + "使用" + str(result["label"]) + "。")

func _menu_wait_selected() -> void:
	_hide_action_menu()
	var unit_index := _find_unit_index_by_id(selected_unit_id)
	if unit_index == -1:
		_clear_selection("选中单位已不存在。")
		return
	_finish_selected_unit(str(units[unit_index]["name"]) + "待机。")

func _menu_choose_attack() -> void:
	_hide_action_menu()
	phase = "attack_target"
	reachable_cells.clear()
	command_range_cells.clear()
	status_text = "选择相邻敌人攻击，或右键待机。"
	_update_ui()
	queue_redraw()

func _menu_anchor_for_cursor() -> Vector2:
	if last_mouse_click_position != Vector2.ZERO:
		return last_mouse_click_position
	return _cell_to_screen(cursor_cell) + Vector2(TILE_SIZE, TILE_SIZE * 0.5)

func _reset_battle() -> void:
	_load_mission(current_mission)

func _load_mission(mission_id: int) -> void:
	_hide_action_menu()
	_hide_global_menu()
	current_mission = mission_id if mission_id >= 1 and mission_id <= mission_rules.max_mission_id() else 1
	current_weather = WeatherRules.mission_weather(current_mission)
	_build_mission_terrain(current_mission)
	_apply_mission_setup(current_mission)

func _next_mission_id() -> int:
	return 1 if current_mission >= mission_rules.max_mission_id() else current_mission + 1

func _apply_mission_setup(mission_id: int) -> void:
	var setup: Dictionary = mission_rules.get_mission_setup(mission_id)
	mission_title = str(mission_rules.get_mission_brief(mission_id)["title"])
	has_flags = bool(setup["has_flags"])
	player_flag_cell = setup["player_flag_cell"] as Vector2i
	enemy_flag_cell = setup["enemy_flag_cell"] as Vector2i
	optional_survivor_goal = int(setup["optional_survivor_goal"])
	deployment_limit = int(setup.get("deployment_limit", 0))
	units = campaign_rules.apply_roster(campaign_state, _units_from_specs(setup["units"] as Array))
	reserve_units = campaign_rules.apply_roster(campaign_state, _units_from_specs(setup.get("reserve_units", []) as Array))
	cursor_cell = setup["cursor_cell"] as Vector2i
	selected_unit_id = -1
	reachable_cells.clear()
	attack_target_cells.clear()
	command_range_cells.clear()
	phase = "player_select"
	turn_number = 1
	command_points = STARTING_COMMAND_POINTS
	status_text = _with_mission_status_hint(str(setup["status_text"]))
	combat_log = [str(setup["opening_log"])]
	settlement_text = ""
	screen_shake_time_left = 0.0
	screen_shake_phase = 0.0
	screen_shake_offset = Vector2.ZERO
	critical_flash_effects.clear()
	floating_combat_texts.clear()
	camp_active = false
	if camp_panel != null:
		camp_panel.visible = false
	triggered_dialogue_events.clear()
	spawned_reinforcement_events.clear()
	_refresh_tilemap_preview_layer()
	_start_dialogue(mission_rules.get_intro_dialogue(mission_id))
	_update_ui()
	queue_redraw()

func _dialogue_from_specs(dialogue_specs: Array) -> Array[Dictionary]:
	var dialogue: Array[Dictionary] = []
	for spec in dialogue_specs:
		dialogue.append((spec as Dictionary).duplicate())
	return dialogue

func _start_dialogue(dialogue_specs: Array) -> void:
	active_dialogue = _dialogue_from_specs(dialogue_specs)
	dialogue_index = 0
	dialogue_active = not active_dialogue.is_empty()

func _handle_dialogue_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mouse_event := event as InputEventMouseButton
		if not mouse_event.pressed:
			return
		if mouse_event.button_index == MOUSE_BUTTON_LEFT:
			_advance_dialogue()
		elif mouse_event.button_index == MOUSE_BUTTON_RIGHT:
			_finish_dialogue()
		return

	if not event is InputEventKey:
		return

	var key_event := event as InputEventKey
	if not key_event.pressed or key_event.echo:
		return

	match input_handler.dialogue_key_intent(key_event.keycode):
		InputHandler.INTENT_RESET:
			_reset_battle()
		InputHandler.INTENT_NEXT_MISSION:
			_load_mission(_next_mission_id())
		InputHandler.INTENT_CONFIRM:
			_advance_dialogue()
		InputHandler.INTENT_CANCEL:
			_finish_dialogue()

func _advance_dialogue() -> void:
	dialogue_index = dialogue_rules.next_index(dialogue_index, active_dialogue.size())
	if dialogue_rules.is_finished(dialogue_index, active_dialogue.size()):
		_finish_dialogue()
	else:
		_update_dialogue_ui()

func _finish_dialogue() -> void:
	dialogue_active = false
	active_dialogue.clear()
	_update_ui()
	queue_redraw()

func _update_dialogue_ui() -> void:
	if dialogue_panel == null:
		return

	if not dialogue_active or active_dialogue.is_empty():
		dialogue_panel.visible = false
		return

	var line: Dictionary = dialogue_rules.current_line(active_dialogue, dialogue_index)
	var speaker := str(line.get("speaker", ""))
	dialogue_speaker_label.text = speaker
	dialogue_text_label.text = str(line.get("text", ""))
	dialogue_hint_label.text = "左键 / Enter 继续    右键 / Esc 跳过"
	_update_dialogue_portrait(speaker)
	dialogue_panel.visible = true

func _update_dialogue_portrait(speaker: String) -> void:
	if dialogue_portrait == null:
		return
	var thumb_path: String = portrait_rules.thumb_path(speaker)
	if thumb_path == "" or not ResourceLoader.exists(thumb_path):
		dialogue_portrait.texture = null
		dialogue_portrait.visible = false
		return
	var portrait_texture := _load_portrait_texture(thumb_path)
	dialogue_portrait.texture = portrait_texture
	dialogue_portrait.visible = portrait_texture != null

func _load_portrait_texture(portrait_path: String) -> Texture2D:
	if FileAccess.file_exists(portrait_path):
		var image := Image.new()
		var error := image.load(ProjectSettings.globalize_path(portrait_path))
		if error == OK:
			return ImageTexture.create_from_image(image)

	return load(portrait_path) as Texture2D

func _build_mission_terrain(mission_id: int) -> void:
	terrain_grid.clear()
	for y in range(BOARD_HEIGHT):
		var row: Array[int] = []
		for x in range(BOARD_WIDTH):
			var terrain_name: String = mission_rules.terrain_name_at(mission_id, Vector2i(x, y))
			row.append(_terrain_id_for_name(terrain_name))
		terrain_grid.append(row)

func _terrain_id_for_name(terrain_name: String) -> int:
	return terrain_rules.terrain_id_for_name(terrain_name)

func _units_from_specs(unit_specs: Array) -> Array[Dictionary]:
	var built_units: Array[Dictionary] = []
	for spec in unit_specs:
		built_units.append(_unit_from_spec(spec as Dictionary))
	return built_units

func _unit_from_spec(unit_spec: Dictionary) -> Dictionary:
	return {
		"id": int(unit_spec["id"]),
		"name": str(unit_spec["name"]),
		"faction": str(unit_spec["faction"]),
		"class_id": str(unit_spec["class_id"]),
		"innate_skill": str(unit_spec.get("innate_skill", "")),
		"level": int(unit_spec["level"]),
		"exp": int(unit_spec["exp"]),
		"pos": unit_spec["pos"] as Vector2i,
		"hp": int(unit_spec["hp"]),
		"max_hp": int(unit_spec["max_hp"]),
		"attack": int(unit_spec["attack"]),
		"defense": int(unit_spec["defense"]),
		"move": int(unit_spec["move"]),
		"items": (unit_spec.get("items", {}) as Dictionary).duplicate(true),
		"equipment": (unit_spec.get("equipment", {}) as Dictionary).duplicate(true),
		"leader": bool(unit_spec["leader"]),
		"boss": bool(unit_spec["boss"]),
		"npc": bool(unit_spec.get("npc", false)),
		"evacuated": bool(unit_spec.get("evacuated", false)),
		"alive": true,
		"acted": false,
	}

func _move_cursor(delta: Vector2i) -> void:
	var next := cursor_cell + delta
	cursor_cell = Vector2i(clampi(next.x, 0, BOARD_WIDTH - 1), clampi(next.y, 0, BOARD_HEIGHT - 1))
	_update_ui()
	queue_redraw()

func _confirm_cursor() -> void:
	match phase:
		"player_select":
			_select_player_unit()
		"move_target":
			if attack_target_cells.has(cursor_cell):
				phase = "attack_target"
				reachable_cells.clear()
				command_range_cells.clear()
				_confirm_attack()
				return
			_confirm_move()
		"attack_target":
			_confirm_attack()

func _cancel_or_wait() -> void:
	_hide_action_menu()
	if phase == "player_select":
		status_text = "没有选中单位。请选择一名未行动的我方单位。"
	elif phase == "move_target":
		_clear_selection("已取消选择。")
	elif phase == "attack_target":
		_finish_selected_unit("选择待机。")
	_update_ui()
	queue_redraw()

func _select_player_unit() -> void:
	var unit_index := _find_unit_index_at(cursor_cell, "player")
	if unit_index == -1:
		status_text = "这里没有可行动的我方单位。"
		_update_ui()
		return

	var unit := units[unit_index]
	if _is_npc_unit(unit):
		status_text = str(unit["name"]) + "是友军 NPC，会自行坚守岗位。"
		_update_ui()
		return
	if bool(unit["acted"]):
		status_text = str(unit["name"]) + "已经行动过。"
		_update_ui()
		return

	_begin_move_for_unit_index(unit_index)

func _begin_move_for_unit_index(unit_index: int) -> void:
	var unit := units[unit_index]
	selected_unit_id = int(unit["id"])
	reachable_cells = _movement_for_unit(unit)
	attack_target_cells = _enemy_cells_in_attack_range(unit, unit["pos"] as Vector2i, "enemy")
	command_range_cells = _command_range_for_unit(unit) if int(unit["id"]) == ZHU_UNIT_ID and command_points >= STABILIZE_COMMAND_COST else _empty_vector2i_cells()
	phase = "move_target"
	status_text = "选择" + str(unit["name"]) + "的移动位置。蓝色格可移动；绿色格为稳住阵脚范围。"
	_update_ui()
	queue_redraw()

func _confirm_move() -> void:
	var unit_index := _find_unit_index_by_id(selected_unit_id)
	if unit_index == -1:
		_clear_selection("选中单位已不存在。")
		return

	var unit := units[unit_index]
	var current_pos := unit["pos"] as Vector2i
	if cursor_cell != current_pos and not reachable_cells.has(cursor_cell):
		status_text = "该位置不在移动范围内。"
		_update_ui()
		return
	if _find_unit_index_at(cursor_cell) != -1 and cursor_cell != current_pos:
		status_text = "该位置已有单位。"
		_update_ui()
		return

	unit["pos"] = cursor_cell
	units[unit_index] = unit
	attack_target_cells = _enemy_cells_in_attack_range(unit, cursor_cell, "enemy")
	reachable_cells.clear()
	command_range_cells.clear()

	if not _has_post_move_action(unit):
		_finish_selected_unit(str(unit["name"]) + "移动并待机。")
	else:
		phase = "attack_target"
		status_text = "移动完成，可选择攻击、技能、道具、军令或待机。"
		_open_post_move_action_menu(_menu_anchor_for_cursor())
		_update_ui()
		queue_redraw()

func _confirm_attack() -> void:
	_hide_action_menu()
	var attacker_index := _find_unit_index_by_id(selected_unit_id)
	var defender_index := _find_unit_index_at(cursor_cell, "enemy")
	if attacker_index == -1 or defender_index == -1:
		status_text = "请选择相邻敌人作为攻击目标。"
		_update_ui()
		return

	var attacker := units[attacker_index]
	var defender := units[defender_index]
	var attacker_pos := attacker["pos"] as Vector2i
	var defender_pos := defender["pos"] as Vector2i
	if not range_rules.can_attack_cell(attacker, attacker_pos, defender_pos, current_weather):
		status_text = "目标不在攻击范围内。"
		_update_ui()
		return

	_perform_attack(attacker_index, defender_index)
	if phase != "victory" and phase != "defeat":
		_finish_selected_unit(str(attacker["name"]) + "完成攻击。")

func _perform_attack(attacker_index: int, defender_index: int) -> void:
	var attacker := units[attacker_index]
	var defender := units[defender_index]
	var result: Dictionary = battle_flow.resolve_attack_action(
		units,
		attacker_index,
		defender_index,
		terrain_grid,
		TERRAIN_STATS,
		command_points,
		MAX_COMMAND_POINTS,
		combat_rules,
		range_rules,
		skill_rules,
		equipment_rules,
		progression_rules,
		randi_range(1, 100),
		randi_range(1, 100),
		current_weather,
		randi_range(1, 100),
		randi_range(1, 100)
	)
	units = result["units"] as Array[Dictionary]
	command_points = int(result["command_points"])
	_push_log(str(result["log_line"]))
	for line in result.get("reaction_lines", []):
		_push_log(str(line))
	if bool(defender.get("boss", false)) and bool((result["combat_result"] as Dictionary).get("defender_defeated", false)):
		_push_log(mission_rules.boss_defeat_report_line(current_mission, str(defender["name"])))
		_push_log(mission_rules.boss_defeat_aftermath_line(current_mission, str(defender["name"])))
	if bool((result["combat_result"] as Dictionary).get("critical", false)):
		_trigger_critical_visual_feedback(attacker["pos"] as Vector2i, defender["pos"] as Vector2i, int((result["combat_result"] as Dictionary).get("damage", 0)))
	_play_critical_feedback(result.get("critical_feedback", {}))
	_check_battle_end()
	_update_ui()
	queue_redraw()

func _play_critical_feedback(feedback: Variant) -> void:
	var feedback_dict := feedback as Dictionary
	if feedback_dict.is_empty():
		return
	var quote := str(feedback_dict.get("quote", ""))
	var voice_path := str(feedback_dict.get("voice_path", ""))
	if quote != "":
		_push_log("暴喝：" + quote)
	if combat_voice_player == null or voice_path == "":
		return
	var stream := _load_audio_stream(voice_path, false)
	if stream == null:
		return
	combat_voice_player.stop()
	combat_voice_player.stream = stream
	if not combat_voice_player.is_inside_tree():
		return
	combat_voice_player.play()

func _trigger_critical_visual_feedback(attacker_cell: Vector2i, defender_cell: Vector2i, damage: int) -> void:
	screen_shake_time_left = CRITICAL_SHAKE_DURATION
	screen_shake_phase = 0.0
	screen_shake_offset = Vector2(CRITICAL_SHAKE_STRENGTH, -CRITICAL_SHAKE_STRENGTH * 0.5)
	critical_flash_effects = [
		{
			"cell": attacker_cell,
			"time_left": CRITICAL_FLASH_DURATION,
			"duration": CRITICAL_FLASH_DURATION,
			"kind": "attacker",
		},
		{
			"cell": defender_cell,
			"time_left": CRITICAL_FLASH_DURATION,
			"duration": CRITICAL_FLASH_DURATION,
			"kind": "defender",
		},
	]
	floating_combat_texts.append(
		{
			"cell": defender_cell,
			"text": "暴击 " + str(damage),
			"time_left": CRITICAL_TEXT_DURATION,
			"duration": CRITICAL_TEXT_DURATION,
		}
	)

func _advance_visual_effects(delta: float) -> void:
	var needs_redraw := false
	if screen_shake_time_left > 0.0:
		screen_shake_time_left = maxf(0.0, screen_shake_time_left - delta)
		screen_shake_phase += delta * 28.0
		var intensity := CRITICAL_SHAKE_STRENGTH * (screen_shake_time_left / CRITICAL_SHAKE_DURATION)
		screen_shake_offset = Vector2(cos(screen_shake_phase * 1.7), sin(screen_shake_phase * 2.3)) * intensity
		needs_redraw = true
	else:
		screen_shake_offset = Vector2.ZERO

	if not critical_flash_effects.is_empty():
		var next_flash_effects: Array[Dictionary] = []
		for effect in critical_flash_effects:
			var next_effect := effect.duplicate(true)
			next_effect["time_left"] = maxf(0.0, float(next_effect.get("time_left", 0.0)) - delta)
			if float(next_effect["time_left"]) > 0.0:
				next_flash_effects.append(next_effect)
		critical_flash_effects = next_flash_effects
		needs_redraw = true

	if not floating_combat_texts.is_empty():
		var next_texts: Array[Dictionary] = []
		for effect in floating_combat_texts:
			var next_effect := effect.duplicate(true)
			next_effect["time_left"] = maxf(0.0, float(next_effect.get("time_left", 0.0)) - delta)
			if float(next_effect["time_left"]) > 0.0:
				next_texts.append(next_effect)
		floating_combat_texts = next_texts
		needs_redraw = true

	if needs_redraw:
		queue_redraw()

func _draw_combat_feedback() -> void:
	for effect in critical_flash_effects:
		_draw_critical_flash_effect(effect)
	for effect in floating_combat_texts:
		_draw_floating_combat_text(effect)

func _draw_critical_flash_effect(effect: Dictionary) -> void:
	var duration := maxf(0.01, float(effect.get("duration", CRITICAL_FLASH_DURATION)))
	var progress := clampf(float(effect.get("time_left", 0.0)) / duration, 0.0, 1.0)
	var pulse := 1.0 - progress
	var cell := effect.get("cell", Vector2i.ZERO) as Vector2i
	var center := _cell_to_screen(cell) + Vector2(TILE_SIZE * 0.5, TILE_SIZE * 0.5)
	var is_attacker := str(effect.get("kind", "")) == "attacker"
	var fill := Color(1.0, 0.95, 0.32, 0.18 + pulse * 0.25) if is_attacker else Color(1.0, 0.28, 0.12, 0.15 + pulse * 0.3)
	var ring := Color(1.0, 0.96, 0.64, 0.45 + pulse * 0.35) if is_attacker else Color(1.0, 0.72, 0.42, 0.4 + pulse * 0.35)
	var radius := 12.0 + pulse * (7.0 if is_attacker else 9.0)
	draw_circle(center, radius, fill)
	draw_circle(center, radius + 4.0, ring, false, 2.0)
	draw_line(center + Vector2(-radius, 0), center + Vector2(radius, 0), ring, 2.0)
	draw_line(center + Vector2(0, -radius), center + Vector2(0, radius), ring, 2.0)

func _draw_floating_combat_text(effect: Dictionary) -> void:
	var duration := maxf(0.01, float(effect.get("duration", CRITICAL_TEXT_DURATION)))
	var progress := 1.0 - clampf(float(effect.get("time_left", 0.0)) / duration, 0.0, 1.0)
	var cell := effect.get("cell", Vector2i.ZERO) as Vector2i
	var base_center := _cell_to_screen(cell) + Vector2(TILE_SIZE * 0.5, -6.0)
	var offset := Vector2(0.0, -20.0 * progress)
	var alpha := 1.0 - progress * 0.85
	_draw_centered_marker(str(effect.get("text", "")), base_center + offset, 18, Color(1.0, 0.95, 0.55, alpha))

func _critical_feedback_snapshot() -> Dictionary:
	return {
		"screen_shake_time_left": screen_shake_time_left,
		"screen_shake_offset": screen_shake_offset,
		"flash_count": critical_flash_effects.size(),
		"floating_text_count": floating_combat_texts.size(),
		"floating_text": "" if floating_combat_texts.is_empty() else str(floating_combat_texts[0].get("text", "")),
	}

func _try_stabilize_order(allow_selected_zhu := false) -> void:
	_hide_action_menu()
	if phase == "enemy" or phase == "victory" or phase == "defeat":
		return

	if not _can_issue_stabilize_order_from_phase(phase, selected_unit_id, allow_selected_zhu):
		status_text = "请先完成或取消当前行动，再发布军令。"
		_update_ui()
		queue_redraw()
		return

	var zhu_index := _find_unit_index_by_id(ZHU_UNIT_ID)
	if zhu_index == -1:
		status_text = "朱元璋已撤退，无法发布军令。"
		_update_ui()
		queue_redraw()
		return

	var zhu := units[zhu_index]
	if bool(zhu["acted"]):
		status_text = "朱元璋已经行动过，本回合不能再发布军令。"
		_update_ui()
		queue_redraw()
		return

	if command_points < STABILIZE_COMMAND_COST:
		status_text = "军心不足，需要 " + str(STABILIZE_COMMAND_COST) + " 点军心。"
		_update_ui()
		queue_redraw()
		return

	var result: Dictionary = command_rules.apply_stabilize_order(
		units,
		zhu["pos"] as Vector2i,
		STABILIZE_RANGE,
		STABILIZE_HEAL,
		command_points,
		STABILIZE_COMMAND_COST
	)

	if int(result["affected_count"]) == 0:
		status_text = "稳住阵脚以朱元璋为中心 " + str(STABILIZE_RANGE) + " 格内生效；范围内没有受伤友军。"
		_update_ui()
		queue_redraw()
		return

	units.clear()
	for unit in result["units"]:
		units.append(unit)
	command_points = int(result["command_points"])
	selected_unit_id = ZHU_UNIT_ID
	reachable_cells.clear()
	attack_target_cells.clear()
	command_range_cells.clear()
	_push_log("朱元璋发布军令：稳住阵脚，治疗 " + str(result["affected_count"]) + " 名友军。")
	_finish_selected_unit("军令已生效：稳住阵脚。")

func _can_issue_stabilize_order_from_phase(current_phase: String, current_selected_unit_id: int, allow_selected_zhu: bool) -> bool:
	if current_phase == "player_select":
		return true
	return allow_selected_zhu and current_phase == "move_target" and current_selected_unit_id == ZHU_UNIT_ID

func _finish_selected_unit(message: String) -> void:
	_hide_action_menu()
	var finish_state: Dictionary = battle_flow.finish_selected_unit_state(units, selected_unit_id, message)
	units = finish_state["units"] as Array[Dictionary]
	selected_unit_id = int(finish_state["selected_unit_id"])
	reachable_cells.clear()
	attack_target_cells.clear()
	command_range_cells.clear()
	phase = str(finish_state["phase"])
	status_text = str(finish_state["status_text"])

	if _check_battle_end():
		_update_ui()
		queue_redraw()
		return

	if bool(finish_state["should_start_enemy_turn"]):
		call_deferred("_run_friendly_npc_turn_then_enemy")
	else:
		_update_ui()
		queue_redraw()

func _run_friendly_npc_turn_then_enemy() -> void:
	var civilian_escape_text := _advance_mission_civilians()
	if civilian_escape_text != "":
		status_text = "友方 NPC 行动。" + civilian_escape_text
		_update_ui()
		queue_redraw()
		await get_tree().create_timer(0.25).timeout
	if _check_battle_end():
		_update_ui()
		queue_redraw()
		return
	await _run_enemy_turn()

func _run_enemy_turn() -> void:
	await get_tree().create_timer(0.25).timeout
	_spawn_mission_reinforcements_for_turn()
	for i in range(units.size()):
		if phase == "victory" or phase == "defeat":
			return

		var enemy := units[i]
		if not bool(enemy["alive"]) or str(enemy["faction"]) != "enemy":
			continue

		if _nearest_player_index(enemy["pos"] as Vector2i) == -1:
			_set_defeat("我方全员撤退。")
			return

		var step: Dictionary = ai_controller.plan_enemy_turn_step(
			i,
			units,
			player_flag_cell,
			_mission_has_defense_flag_pressure(),
			mission_rules.civilian_escape_goal(current_mission) > 0,
			terrain_grid,
			terrain_rules.movement_costs_for_unit(enemy, current_weather),
			grid_rules,
			range_rules,
			objective_rules,
			current_weather
		)
		units = step["units"] as Array[Dictionary]
		var target_index := int(step["target_index"])
		if bool(step["moved"]):
			cursor_cell = step["cursor_cell"] as Vector2i
			_push_log(str(step["log_line"]))
			_update_ui()
			queue_redraw()
			await get_tree().create_timer(0.2).timeout

		if target_index != -1:
			_perform_attack(i, target_index)
			await get_tree().create_timer(0.2).timeout

	var turn_state: Dictionary = battle_flow.finish_enemy_turn_state(units, turn_number)
	units = turn_state["units"] as Array[Dictionary]
	turn_number = int(turn_state["turn_number"])
	phase = str(turn_state["phase"])
	selected_unit_id = int(turn_state["selected_unit_id"])
	reachable_cells.clear()
	attack_target_cells.clear()
	command_range_cells.clear()
	if _check_battle_end():
		_update_ui()
		queue_redraw()
		return
	var skill_recovery_text := _apply_player_turn_start_skill_healing()
	var terrain_recovery_text := _apply_player_turn_start_terrain_healing()
	status_text = _with_mission_status_hint(str(turn_state["status_text"]) + skill_recovery_text + terrain_recovery_text)
	_try_start_turn_dialogue_event()
	_update_ui()
	queue_redraw()

func _spawn_mission_reinforcements_for_turn() -> void:
	for event in mission_rules.reinforcement_events(current_mission, turn_number):
		var event_dict := event as Dictionary
		var event_id := str(event_dict.get("id", ""))
		if spawned_reinforcement_events.has(event_id):
			continue
		spawned_reinforcement_events.append(event_id)
		for unit_data in event_dict.get("units", []):
			var unit := _unit_from_spec(unit_data as Dictionary)
			if _find_unit_index_by_id(int(unit.get("id", -1))) != -1:
				continue
			var spawn_origin := unit.get("pos", Vector2i(-1, -1)) as Vector2i
			if not _can_spawn_unit_at(unit, spawn_origin):
				var fallback_cell := _nearest_free_spawn_cell(spawn_origin, unit)
				if fallback_cell == Vector2i(-1, -1):
					continue
				unit["pos"] = fallback_cell
			units.append(unit)
		if str(event_dict.get("log", "")) != "":
			_push_log(str(event_dict.get("log", "")))

func _nearest_free_spawn_cell(origin: Vector2i, unit: Dictionary) -> Vector2i:
	var best_cell := Vector2i(-1, -1)
	var best_distance := 99999
	for y in range(BOARD_HEIGHT):
		for x in range(BOARD_WIDTH):
			var cell := Vector2i(x, y)
			if not _can_spawn_unit_at(unit, cell):
				continue
			var distance: int = grid_rules.manhattan_distance(origin, cell)
			if distance < best_distance:
				best_distance = distance
				best_cell = cell
	return best_cell

func _can_spawn_unit_at(unit: Dictionary, cell: Vector2i) -> bool:
	if cell.x < 0 or cell.y < 0 or cell.x >= BOARD_WIDTH or cell.y >= BOARD_HEIGHT:
		return false
	if objective_rules.is_cell_blocked_for_evacuation(units, cell, int(unit.get("id", -1))):
		return false
	return terrain_rules.movement_cost_for_unit(unit, _terrain_at(cell), current_weather) < TerrainRules.BLOCKED_COST

func _advance_mission_civilians() -> String:
	var escape_path: Array[Vector2i] = mission_rules.civilian_escape_path(current_mission)
	if escape_path.is_empty():
		return ""

	var result: Dictionary = objective_rules.advance_civilian_evacuation(units, escape_path)
	units = result["units"] as Array[Dictionary]

	var events := result["events"] as Array
	for event in events:
		var event_dict := event as Dictionary
		if str(event_dict.get("type", "")) == "evacuated":
			_push_log(str(event_dict.get("name", "乡民")) + "抵达溪桥，已撤离。")
		elif str(event_dict.get("type", "")) == "moved":
			_push_log(str(event_dict.get("name", "乡民")) + "沿田埂撤离。")
		elif str(event_dict.get("type", "")) == "blocked_by_enemy":
			_push_log(str(event_dict.get("name", "乡民")) + "被追兵逼住，无法撤离。")

	var moved_count := int(result.get("moved_count", 0))
	var evacuated_count := int(result.get("evacuated_count", 0))
	if evacuated_count > 0:
		return " 乡民撤离 " + str(evacuated_count) + " 人。"
	if int(result.get("blocked_count", 0)) > 0:
		return " 乡民被追兵逼住。"
	if moved_count > 0:
		return " 乡民沿田埂前进。"
	return ""

func _apply_player_turn_start_skill_healing() -> String:
	var result: Dictionary = skill_rules.apply_turn_start_passive_healing(units, "player")
	units.clear()
	for unit in result["units"]:
		units.append(unit)

	var events := result["events"] as Array
	for event in events:
		var event_dict := event as Dictionary
		_push_log(
			str(event_dict["name"])
			+ "发动"
			+ str(event_dict["skill"])
			+ "，回复 "
			+ str(event_dict["healed"])
			+ " HP。"
		)

	if events.is_empty():
		return ""
	return " 天赋回复 " + str(events.size()) + " 人。"

func _apply_player_turn_start_terrain_healing() -> String:
	var result: Dictionary = terrain_effect_rules.apply_turn_start_healing(
		units,
		terrain_grid,
		[TERRAIN_VILLAGE],
		VILLAGE_TURN_HEAL,
		"player"
	)
	units.clear()
	for unit in result["units"]:
		units.append(unit)

	var events := result["events"] as Array
	for event in events:
		var event_dict := event as Dictionary
		_push_log(
			str(event_dict["name"])
			+ "据守村庄，回复 "
			+ str(event_dict["healed"])
			+ " HP。"
		)

	if events.is_empty():
		return ""
	return " 村庄为我方回复 " + str(events.size()) + " 人。"

func _try_start_turn_dialogue_event() -> void:
	var event: Dictionary = mission_rules.get_turn_dialogue_event(current_mission, turn_number)
	if event.is_empty():
		return

	var event_id := str(event["id"])
	if triggered_dialogue_events.has(event_id):
		return

	triggered_dialogue_events.append(event_id)
	_start_dialogue(event["dialogue"] as Array)

func _movement_for_unit(unit: Dictionary) -> Array[Vector2i]:
	return grid_rules.get_reachable_cells(
		unit["pos"] as Vector2i,
		int(unit["move"]),
		terrain_grid,
		_occupied_cells(int(unit["id"])),
		terrain_rules.movement_costs_for_unit(unit, current_weather)
	)

func _can_use_dry_ration_for_selected_unit() -> bool:
	var unit_index := _find_unit_index_by_id(selected_unit_id)
	if unit_index == -1:
		return false
	return item_rules.can_use_item(units[unit_index], "dry_ration")

func _command_range_for_unit(unit: Dictionary) -> Array[Vector2i]:
	return _command_range_for_cell(unit["pos"] as Vector2i)

func _empty_vector2i_cells() -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	return cells

func _command_range_for_cell(origin: Vector2i) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for y in range(BOARD_HEIGHT):
		for x in range(BOARD_WIDTH):
			var cell := Vector2i(x, y)
			if grid_rules.manhattan_distance(origin, cell) <= STABILIZE_RANGE:
				cells.append(cell)
	return cells

func _best_enemy_move_toward(enemy: Dictionary, target_pos: Vector2i) -> Vector2i:
	return ai_controller.best_enemy_move_toward(
		enemy,
		target_pos,
		units,
		terrain_grid,
		terrain_rules.movement_costs_for_unit(enemy, current_weather),
		grid_rules
	)

func _occupied_cells(except_unit_id: int = -1) -> Array[Vector2i]:
	return ai_controller.occupied_cells(units, except_unit_id)

func _enemy_cells_in_attack_range(attacker: Dictionary, origin: Vector2i, faction: String) -> Array[Vector2i]:
	return range_rules.enemy_cells_in_range(units, origin, faction, range_rules.attack_range(attacker, current_weather))

func _player_target_index_in_attack_range(enemy: Dictionary) -> int:
	return ai_controller.player_target_index_in_attack_range(enemy, units, range_rules, current_weather)

func _nearest_player_index(from_cell: Vector2i) -> int:
	return ai_controller.nearest_player_index(from_cell, units, grid_rules)

func _adjacent_player_index(from_cell: Vector2i) -> int:
	return ai_controller.adjacent_player_index(from_cell, units, grid_rules)

func _distance_between_units(first_index: int, second_index: int) -> int:
	return ai_controller.distance_between_units(first_index, second_index, units, grid_rules)

func _check_battle_end() -> bool:
	if mission_rules.civilian_escape_goal(current_mission) > 0 and objective_rules.are_all_civilians_lost_before_escape(units):
		_set_defeat("乡民全数遇害，战斗失败。按 R 重开。")
		return true
	for unit in units:
		if bool(unit.get("leader", false)) and not bool(unit.get("alive", true)):
			_set_defeat(mission_rules.leader_defeat_message(current_mission, str(unit["name"])))
			return true
		if bool(unit.get("boss", false)) and not bool(unit.get("alive", true)):
			_set_victory(mission_rules.boss_victory_message(current_mission, str(unit["name"])))
			return true
	if _mission_allows_enemy_flag_capture_victory():
		if objective_rules.is_cell_occupied_by_faction(units, enemy_flag_cell, "player"):
			_set_victory(mission_rules.enemy_flag_victory_message(current_mission))
			return true
	if _mission_has_player_flag_defeat():
		if objective_rules.is_cell_occupied_by_faction(units, player_flag_cell, "enemy"):
			_set_defeat(mission_rules.player_flag_defeat_message(current_mission))
			return true
	if _mission_has_holdout_victory() and turn_number >= 5:
		_set_victory(mission_rules.holdout_victory_message(current_mission))
		return true
	return false

func _mission_allows_enemy_flag_capture_victory() -> bool:
	return mission_rules.allows_enemy_flag_capture_victory(current_mission)

func _mission_has_player_flag_defeat() -> bool:
	return mission_rules.player_flag_defeat_message(current_mission) != ""

func _mission_has_holdout_victory() -> bool:
	return mission_rules.holdout_victory_message(current_mission) != ""

func _mission_has_defense_flag_pressure() -> bool:
	return mission_rules.has_defense_flag_pressure(current_mission)

func _set_victory(message: String) -> void:
	phase = "victory"
	selected_unit_id = -1
	reachable_cells.clear()
	attack_target_cells.clear()
	command_range_cells.clear()
	var settlement_report: Dictionary = settlement_rules.build_victory_report(
		current_mission,
		turn_number,
		units,
		_optional_objective_goal(),
		_optional_objective_progress(),
		_optional_objective_label()
	)
	var reward := settlement_report["reward"] as Dictionary
	_apply_settlement_exp(int(reward["exp"]))
	campaign_state = campaign_rules.save_roster(campaign_state, units)
	campaign_state = campaign_rules.apply_reward(campaign_state, current_mission, reward)
	settlement_text = str(settlement_report["summary"]) + "\n" + str(settlement_report["detail"]) + "\n" + campaign_rules.inventory_text(campaign_state)
	status_text = message + "\n" + settlement_text
	_push_log(mission_rules.victory_log_line(current_mission))
	var optional_goal := _optional_objective_goal()
	if optional_goal > 0:
		var optional_progress := _optional_objective_progress()
		if optional_progress >= optional_goal:
			_push_log("胜利：" + _optional_objective_label() + " " + str(optional_progress) + "/" + str(optional_goal) + "，额外目标达成。")
		else:
			_push_log("胜利：" + _optional_objective_label() + " " + str(optional_progress) + "/" + str(optional_goal) + "，额外目标未达成。")
	else:
		_push_log("胜利：乡亲们过了溪桥。")
	_push_log(str(settlement_report["reward_note"]))
	_push_log(str(settlement_report["detail"]))
	_push_log(str(settlement_report["summary"]))
	_start_dialogue(mission_rules.get_result_dialogue(current_mission, "victory"))

func _apply_settlement_exp(exp_amount: int) -> void:
	if exp_amount <= 0:
		return

	for i in range(units.size()):
		var unit := units[i]
		if not _is_player_controlled_unit(unit):
			continue

		var result: Dictionary = progression_rules.grant_flat_exp(unit, exp_amount)
		var updated_unit := result["unit"] as Dictionary
		units[i] = updated_unit
		if bool(result["leveled_up"]):
			_push_log(str(updated_unit["name"]) + "战后成长，升至 Lv" + str(updated_unit["level"]) + "！")

func _set_defeat(message: String) -> void:
	phase = "defeat"
	selected_unit_id = -1
	reachable_cells.clear()
	attack_target_cells.clear()
	command_range_cells.clear()
	status_text = message
	settlement_text = ""
	_push_log(mission_rules.defeat_log_line(current_mission))
	_start_dialogue(mission_rules.get_result_dialogue(current_mission, "defeat"))

func _all_player_units_acted() -> bool:
	return battle_flow.all_player_units_acted(units)

func _is_npc_unit(unit: Dictionary) -> bool:
	return bool(unit.get("npc", false))

func _is_player_controlled_unit(unit: Dictionary) -> bool:
	return battle_flow.is_player_controlled_unit(unit)

func _clear_selection(message: String) -> void:
	selected_unit_id = -1
	reachable_cells.clear()
	attack_target_cells.clear()
	command_range_cells.clear()
	phase = "player_select"
	status_text = message
	_update_ui()
	queue_redraw()

func _find_unit_index_by_id(id: int) -> int:
	for i in range(units.size()):
		if int(units[i].get("id", -1)) == id and bool(units[i].get("alive", true)):
			return i
	return -1

func _find_unit_index_at(cell: Vector2i, faction: String = "") -> int:
	for i in range(units.size()):
		var unit := units[i]
		if not bool(unit.get("alive", true)):
			continue
		if faction != "" and str(unit["faction"]) != faction:
			continue
		if (unit["pos"] as Vector2i) == cell:
			return i
	return -1

func _terrain_at(cell: Vector2i) -> int:
	if terrain_grid.is_empty():
		return TERRAIN_GRASS
	if cell.y < 0 or cell.y >= terrain_grid.size():
		return TERRAIN_GRASS
	var row := terrain_grid[cell.y] as Array
	if cell.x < 0 or cell.x >= row.size():
		return TERRAIN_GRASS
	return int((terrain_grid[cell.y] as Array)[cell.x])

func _push_log(line: String) -> void:
	combat_log.push_front(_format_log_line(line))
	while combat_log.size() > 8:
		combat_log.pop_back()

func _format_log_line(line: String) -> String:
	if line.begins_with("["):
		return line
	if line.contains("使用技能") or line.contains("发动"):
		return "[技] " + line
	if line.contains("奖励") or line.contains("银两") or line.contains("宝物"):
		return "[赏] " + line
	if line.contains("升至") or line.contains("攻击 +"):
		return "[成长] " + line
	if line.begins_with("胜利") or line.begins_with("失败"):
		return "[战] " + line
	return "[况] " + line

func _update_ui() -> void:
	if status_label == null or roster_label == null or command_button == null or skill_button == null:
		return
	var terrain_id := _terrain_at(cursor_cell)
	var zhu_index := _find_unit_index_by_id(ZHU_UNIT_ID)
	var command_disabled := camp_active or dialogue_active or phase != "player_select" or zhu_index == -1 or command_points < STABILIZE_COMMAND_COST
	if zhu_index != -1 and bool(units[zhu_index].get("acted", false)):
		command_disabled = true
	command_button.text = "军令：稳住阵脚 (E)  " + str(command_points) + "/" + str(STABILIZE_COMMAND_COST)
	command_button.disabled = command_disabled
	var skill_disabled := camp_active or dialogue_active or phase != "player_select" or zhu_index == -1
	if zhu_index != -1 and skill_rules.active_skill_labels(units[zhu_index], command_points).is_empty():
		skill_disabled = true
	skill_button.text = "技能：安众号令  " + str(command_points) + "/" + str(skill_rules.anzhong_order_cost())
	skill_button.disabled = skill_disabled

	status_label.text = (
		_status_title_line() + "\n"
		+ _mission_progress_text() + "  " + mission_title + "\n"
		+ _weather_display() + "\n"
		+ "回合：" + str(turn_number) + "    阶段：" + _phase_name() + "    军心：" + str(command_points) + "/" + str(MAX_COMMAND_POINTS) + "\n"
		+ "光标：" + str(cursor_cell.x) + "," + str(cursor_cell.y)
		+ "    地形：" + _terrain_summary(terrain_id) + "\n"
		+ status_text + "\n"
		+ _attack_preview_text()
		+ _objective_text() + "\n"
		+ (_threat_forecast_text() + "\n" if _threat_forecast_text() != "" else "")
		+ "操作：左键点单位弹菜单，右键取消/待机，C营帐，E军令，T瓦片预览，R重开，N切关\n"
		+ "标识：金环=主将，橙环=敌将，角标=技能状态"
	)

	var roster := "我方\n"
	for unit in units:
		if str(unit["faction"]) == "player":
			roster += _unit_line(unit) + "\n"
	roster += "\n敌军\n"
	for enemy in units:
		if str(enemy["faction"]) == "enemy" and bool(enemy["alive"]):
			roster += _unit_line(enemy) + "\n"
	roster_label.text = roster

	var log_text := "战况\n"
	for line in combat_log:
		log_text += line + "\n"
	log_label.text = log_text
	_update_dialogue_ui()

func _project_version_text() -> String:
	if map_art_rules != null and map_art_rules.has_method("project_version"):
		return str(map_art_rules.project_version())
	return "Prototype Unknown"

func _status_title_line() -> String:
	return "濠州烽起 " + _project_version_text()

func _terrain_summary(terrain_id: int) -> String:
	var selected_unit: Dictionary = {}
	var selected_index := _find_unit_index_by_id(selected_unit_id)
	if selected_index != -1:
		selected_unit = units[selected_index]
	return terrain_rules.terrain_summary(terrain_id, selected_unit, current_weather)

func _unit_line(unit: Dictionary) -> String:
	var state := ""
	if not bool(unit["alive"]):
		state = " 撤退"
	elif bool(unit["acted"]):
		state = " 已行动"
	var effective: Dictionary = equipment_rules.effective_unit(unit)
	return (
		str(unit["name"])
		+ " " + progression_rules.class_label(str(unit.get("class_id", "")))
		+ " Lv" + str(unit.get("level", 1))
		+ " EXP " + str(unit.get("exp", 0)) + "/100"
		+ " HP " + str(unit["hp"]) + "/" + str(unit["max_hp"])
		+ " ATK " + str(effective["attack"])
		+ " DEF " + str(effective["defense"])
		+ " RNG " + str(range_rules.attack_range(unit, current_weather))
		+ _item_summary(unit)
		+ " 技" + skill_rules.skill_label(str(unit.get("innate_skill", "")))
		+ " 装" + equipment_rules.equipment_summary(unit)
		+ state
	)

func _item_summary(unit: Dictionary) -> String:
	var items := unit.get("items", {}) as Dictionary
	var dry_ration_count := int(items.get("dry_ration", 0))
	if dry_ration_count <= 0:
		return ""
	return " 干粮x" + str(dry_ration_count)

func _phase_name() -> String:
	if dialogue_active:
		return "剧情"
	match phase:
		"player_select":
			return "我方选人"
		"move_target":
			return "选择移动"
		"attack_target":
			return "选择攻击"
		"enemy":
			return "敌军"
		"victory":
			return "胜利"
		"defeat":
			return "失败"
	return phase

func _mission_progress_text() -> String:
	return "关卡 " + str(current_mission) + "/" + str(mission_rules.max_mission_id())

func _weather_display() -> String:
	return WeatherRules.weather_summary(current_weather)

func _objective_text() -> String:
	return "目标：" + mission_rules.objective_summary(current_mission, _optional_objective_progress(), _optional_objective_goal())

func _threat_forecast_text() -> String:
	return mission_rules.threat_forecast_text(current_mission, turn_number)

func _optional_objective_goal() -> int:
	var civilian_goal: int = mission_rules.civilian_escape_goal(current_mission)
	if civilian_goal > 0:
		return civilian_goal
	return optional_survivor_goal

func _optional_objective_progress() -> int:
	if mission_rules.civilian_escape_goal(current_mission) > 0:
		return objective_rules.count_evacuated_civilians(units)
	if optional_survivor_goal > 0:
		return objective_rules.count_living_faction(units, "player")
	return 0

func _optional_objective_label() -> String:
	if mission_rules.civilian_escape_goal(current_mission) > 0:
		return "乡民撤离"
	return "友军存活"

func _attack_preview_text() -> String:
	if phase != "attack_target":
		return ""
	if not attack_target_cells.has(cursor_cell):
		return "预览：将光标移到红色目标格查看伤害。\n"

	var attacker_index := _find_unit_index_by_id(selected_unit_id)
	var defender_index := _find_unit_index_at(cursor_cell, "enemy")
	if attacker_index == -1 or defender_index == -1:
		return "预览：请选择相邻敌人。\n"

	var defender := units[defender_index]
	var defender_pos := defender["pos"] as Vector2i
	var attacker := units[attacker_index]
	var attacker_pos := attacker["pos"] as Vector2i
	var terrain_id := _terrain_at(defender_pos)
	var attacker_terrain_id := _terrain_at(attacker_pos)
	var preview: Dictionary = combat_rules.resolve_exchange(
		skill_rules.apply_defense_passives(equipment_rules.effective_unit(attacker)),
		skill_rules.apply_defense_passives(equipment_rules.effective_unit(defender)),
		TERRAIN_STATS[terrain_id],
		TERRAIN_STATS[attacker_terrain_id],
		range_rules.can_attack_cell(defender, defender_pos, attacker_pos, current_weather),
		1,
		1,
		current_weather
	)
	var defeat_text := "，可使其撤退" if bool(preview["defender_defeated"]) else ""
	var counter_text := ""
	if bool(preview["countered"]):
		counter_text = "；反击命中 " + str(preview["counter_hit_rate"]) + "%，伤害 " + str(preview["counter_damage"]) + "，我方 HP " + str(preview["attacker_hp"]) + "/" + str(attacker["max_hp"])
	var preview_status_text := _attack_preview_status_text(attacker, defender, preview)
	return (
		"预览："
		+ str(attacker["name"]) + " -> " + str(defender["name"])
		+ "  命中 " + str(preview["hit_rate"]) + "%"
		+ "  暴击 " + str(preview.get("crit_rate", 0)) + "%"
		+ "，伤害 " + str(preview["damage"])
		+ "，目标 HP " + str(preview["defender_hp"]) + "/" + str(defender["max_hp"])
		+ defeat_text
		+ counter_text
		+ preview_status_text
		+ "\n"
	)

func _attack_preview_status_text(attacker: Dictionary, defender: Dictionary, preview: Dictionary) -> String:
	var parts: Array[String] = []
	if attacker.has("next_attack_damage_percent"):
		parts.append("破阵摧坚：本次伤害翻倍")
	if str(defender.get("innate_skill", "")) == "iron_wall":
		parts.append("铁壁：承伤减半")
	if (
		str(attacker.get("innate_skill", "")) == "wanren_enemy"
		and bool(preview.get("defender_defeated", false))
		and int(attacker.get("wanren_attack_bonus", 0)) < 20
	):
		parts.append("万人敌：击破后攻击提升")
	if parts.is_empty():
		return ""
	return "；" + "；".join(parts)

func _draw_map() -> void:
	if tilemap_preview_enabled:
		return
	if _draw_layered_map_for_current_mission():
		return
	if _draw_runtime_base_for_current_mission():
		return
	map_renderer.draw_map(self, terrain_grid, Vector2i(BOARD_WIDTH, BOARD_HEIGHT), MAP_ORIGIN, TILE_SIZE, TERRAIN_COLORS)

func _draw_layered_map_for_current_mission() -> bool:
	var layer_paths: Array[String] = map_art_rules.mission_layer_paths(current_mission)
	if layer_paths.is_empty():
		return false
	var textures: Array[Texture2D] = []
	for path in layer_paths:
		var texture := _load_map_layer_texture(path)
		if texture != null:
			textures.append(texture)
	return map_renderer.draw_layered_map(self, textures, Vector2i(BOARD_WIDTH, BOARD_HEIGHT), MAP_ORIGIN, TILE_SIZE) > 0

func _draw_runtime_base_for_current_mission() -> bool:
	if not map_art_rules.has_enabled_runtime_base(current_mission):
		return false
	var path: String = map_art_rules.scaled_base_path(current_mission)
	if path == "":
		return false
	var texture := _load_map_layer_texture(path)
	if texture == null:
		return false
	var textures: Array[Texture2D] = []
	textures.append(texture)
	return map_renderer.draw_layered_map(self, textures, Vector2i(BOARD_WIDTH, BOARD_HEIGHT), MAP_ORIGIN, TILE_SIZE) > 0

func _load_map_layer_texture(path: String) -> Texture2D:
	if path == "":
		return null
	if map_layer_texture_cache.has(path):
		return map_layer_texture_cache[path] as Texture2D
	if not FileAccess.file_exists(path):
		return null
	var image := Image.new()
	if image.load(ProjectSettings.globalize_path(path)) != OK:
		return null
	var texture := ImageTexture.create_from_image(image)
	map_layer_texture_cache[path] = texture
	return texture

func _draw_objectives() -> void:
	map_renderer.draw_objectives(self, has_flags, player_flag_cell, enemy_flag_cell, MAP_ORIGIN, TILE_SIZE)
	map_renderer.draw_evacuation_cell(self, mission_rules.civilian_escape_cell(current_mission), MAP_ORIGIN, TILE_SIZE)

func _draw_flag_cell(cell: Vector2i, fill_color: Color, border_color: Color, marker_text: String) -> void:
	map_renderer.draw_flag_cell(self, cell, MAP_ORIGIN, TILE_SIZE, fill_color, border_color, marker_text)

func _draw_overlays() -> void:
	map_renderer.draw_overlays(self, reachable_cells, command_range_cells, attack_target_cells, MAP_ORIGIN, TILE_SIZE)

func _draw_units() -> void:
	unit_renderer.draw_units(self, units, selected_unit_id, MAP_ORIGIN, TILE_SIZE)

func _unit_marker_text(unit: Dictionary) -> String:
	return unit_renderer.unit_marker_text(unit)

func _unit_marker_style(unit: Dictionary) -> Dictionary:
	return unit_renderer.unit_marker_style(unit)

func _draw_unit_badge(center: Vector2, marker_style: Dictionary) -> void:
	unit_renderer.draw_unit_badge(self, center, marker_style)

func _draw_centered_marker(text: String, center: Vector2, font_size: int, color: Color) -> void:
	map_renderer.draw_centered_marker(self, text, center, font_size, color)

func _draw_cursor() -> void:
	map_renderer.draw_cursor(self, cursor_cell, MAP_ORIGIN, TILE_SIZE)

func _cell_to_screen(cell: Vector2i) -> Vector2:
	return MAP_ORIGIN + Vector2(cell.x * TILE_SIZE, cell.y * TILE_SIZE)

func _screen_to_board_cell(screen_position: Vector2) -> Vector2i:
	return grid_rules.screen_to_cell(screen_position, MAP_ORIGIN, TILE_SIZE, Vector2i(BOARD_WIDTH, BOARD_HEIGHT))
