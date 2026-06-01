extends SceneTree

const GridRules = preload("res://scripts/grid_rules.gd")
const CombatRules = preload("res://scripts/combat_rules.gd")
const CommandRules = preload("res://scripts/command_rules.gd")
const ObjectiveRules = preload("res://scripts/objective_rules.gd")
const MenuRules = preload("res://scripts/menu_rules.gd")
const MissionRules = preload("res://scripts/mission_rules.gd")
const DialogueRules = preload("res://scripts/dialogue_rules.gd")
const SettlementRules = preload("res://scripts/settlement_rules.gd")
const ProgressionRules = preload("res://scripts/progression_rules.gd")
const CampRules = preload("res://scripts/camp_rules.gd")
const ItemRules = preload("res://scripts/item_rules.gd")
const EquipmentRules = preload("res://scripts/equipment_rules.gd")
const RangeRules = preload("res://scripts/range_rules.gd")
const WeatherRules = preload("res://scripts/weather_rules.gd")
const TerrainEffectRules = preload("res://scripts/terrain_effect_rules.gd")
const TerrainRules = preload("res://scripts/terrain_rules.gd")
const SkillRules = preload("res://scripts/skill_rules.gd")
const CampaignRules = preload("res://scripts/campaign_rules.gd")
const StatRules = preload("res://scripts/stat_rules.gd")
const AIController = preload("res://scripts/ai_controller.gd")
const InputHandler = preload("res://scripts/input_handler.gd")
const BattleFlow = preload("res://scripts/battle_flow.gd")
const TileMapLayerAdapter = preload("res://scripts/tilemap_layer_adapter.gd")
const MissionDataLoader = preload("res://scripts/mission_data_loader.gd")
const PortraitRules = preload("res://scripts/portrait_rules.gd")
const TileArtRules = preload("res://scripts/tile_art_rules.gd")
const MapArtRules = preload("res://scripts/map_art_rules.gd")
const MapDesignRules = preload("res://scripts/map_design_rules.gd")
const BattleBarkRules = preload("res://scripts/battle_bark_rules.gd")
const MainSceneScript = preload("res://scripts/main.gd")

class RuntimeBaseMapArtRulesStub:
	extends RefCounted

	var runtime_path := "res://fake_runtime_base.png"

	func has_enabled_runtime_base(_mission_id: int) -> bool:
		return true

	func scaled_base_path(_mission_id: int) -> String:
		return runtime_path

class RecordingMapRendererStub:
	extends RefCounted

	var received_layers: Array[Texture2D] = []

	func draw_layered_map(
		_canvas: CanvasItem,
		layer_textures: Array[Texture2D],
		_board_size: Vector2i,
		_map_origin: Vector2,
		_tile_size: int
	) -> int:
		received_layers = layer_textures
		return layer_textures.size()

var failures: Array[String] = []

func _init() -> void:
	_test_movement_range_blocks_units_and_water()
	_test_terrain_rules_assign_movement_profiles()
	_test_terrain_rules_apply_passability_and_weather()
	_test_navy_movement_range_crosses_water()
	_test_screen_position_to_board_cell()
	_test_combat_damage_uses_terrain_defense()
	_test_combat_damage_taken_percent_reduces_damage()
	_test_combat_next_attack_damage_percent_increases_damage()
	_test_combat_critical_hit_multiplies_damage_and_reports_flags()
	_test_combat_hit_rate_can_miss_with_terrain_evasion()
	_test_combat_hit_rate_uses_weather_evasion_modifier()
	_test_defeat_detection()
	_test_attack_preview_matches_resolution_and_names_units()
	_test_combat_exchange_counters_only_when_allowed()
	_test_stabilize_order_heals_nearby_player_units_and_spends_command()
	_test_stabilize_order_fails_without_enough_command()
	_test_stabilize_order_can_be_issued_from_zhu_action_menu_phase()
	_test_unit_marker_text_identifies_key_units_and_enemies()
	_test_unit_marker_style_identifies_special_states()
	_test_attack_preview_status_text_explains_skill_states()
	_test_log_line_format_tags_key_events()
	_test_capture_objective_detects_flag_ownership()
	_test_living_faction_count_ignores_defeated_units()
	_test_civilian_evacuation_advances_and_counts_progress()
	_test_civilian_evacuation_stops_when_threatened()
	_test_enemy_objective_target_prefers_player_flag()
	_test_ai_controller_moves_toward_target_and_finds_attack_target()
	_test_ai_controller_plans_enemy_turn_step_with_flag_pressure()
	_test_input_handler_maps_keyboard_intents()
	_test_battle_flow_marks_and_resets_turn_state()
	_test_battle_flow_handles_manual_end_turn_and_enemy_turn_wrap_up()
	_test_battle_flow_resolves_attack_rewards_and_logs()
	_test_battle_flow_critical_hit_triggers_quote_feedback()
	_test_battle_flow_boss_defeat_triggers_reaction_line()
	_test_battle_bark_rules_low_hp_reaction_for_core_generals()
	_test_battle_bark_rules_cover_second_core_officers()
	_test_battle_bark_rules_register_second_core_voice_paths()
	_test_battle_bark_rules_cover_story_boss_reactions()
	_test_battle_bark_rules_named_enemy_officer_reacts()
	_test_tilemap_layer_adapter_maps_terrain_grid_cells()
	_test_tilemap_layer_adapter_builds_graybox_tileset()
	_test_tilemap_layer_adapter_builds_asset_tileset_from_existing_tiles()
	_test_tile_art_rules_load_ai_pipeline_assets()
	_test_map_art_rules_register_mission_one_layered_candidate()
	_test_map_art_rules_register_mission_two_layered_candidate()
	_test_map_art_rules_register_mission_three_layered_candidate()
	_test_map_art_rules_register_mission_ten_candidate()
	_test_map_art_rules_register_mission_eleven_default_formal_base()
	_test_map_art_rules_expose_project_version()
	_test_map_art_rules_expose_mission_season_prompts()
	_test_map_art_rules_list_pending_visual_qc_missions()
	_test_map_art_rules_contracts_default_formal_bases_to_terrain_specs()
	_test_map_art_rules_contract_tracks_reinforcement_escape_and_cursor_points()
	_test_map_art_rules_contract_tracks_early_formal_base_anchor_links()
	_test_map_art_rules_contract_tracks_defense_anchor_links()
	_test_map_art_rules_contract_tracks_late_campaign_anchor_links()
	_test_map_art_rules_contract_tracks_turn_dialogue_anchor_links()
	_test_map_art_rules_contract_tracks_hint_anchor_links()
	_test_map_art_rules_contract_tracks_setup_text_anchor_links()
	_test_map_art_rules_contract_tracks_result_dialogue_anchor_links()
	_test_map_design_rules_define_distinct_mission_identities()
	_test_main_tilemap_preview_layer_can_toggle_without_replacing_draw_default()
	_test_main_tilemap_preview_uses_stable_tiles_after_layered_map_decision()
	_test_main_runtime_base_draw_uses_typed_texture_array()
	_test_main_status_title_uses_project_version()
	_test_main_terrain_summary_reports_passability()
	_test_tilemap_layer_preview_alignment_matches_hand_drawn_map()
	_test_main_update_ui_tolerates_missing_controls_in_headless_state()
	_test_main_tilemap_batch_readiness_report_covers_all_missions()
	_test_main_map_terrain_contract_report_covers_default_formal_bases()
	_test_main_tilemap_default_render_decision_report_waits_for_manual_qa()
	_test_action_menu_position_stays_near_click_and_inside_viewport()
	_test_player_npc_units_are_not_player_controlled()
	_test_unit_action_menu_includes_attack_when_adjacent_enemy_exists()
	_test_unit_action_menu_can_include_skill_entry()
	_test_post_move_menu_keeps_zhu_command_available()
	_test_global_menu_labels_and_end_turn()
	_test_dry_ration_heals_self_and_consumes_one_item()
	_test_dry_ration_requires_wounded_unit_and_available_item()
	_test_equipment_labels_and_effective_stats()
	_test_portrait_rules_map_character_faces_and_aliases()
	_test_attack_range_uses_class_and_weapon()
	_test_main_attack_targeting_uses_current_weather()
	_test_main_attack_preview_uses_current_weather()
	_test_attack_target_index_uses_current_range()
	_test_turn_start_terrain_healing_restores_wounded_player_on_village()
	_test_innate_skill_turn_start_healing_and_iron_wall()
	_test_anzhong_order_heals_nearby_allies_and_spends_command()
	_test_anzhong_order_requires_available_hongwu_user()
	_test_wanren_enemy_gains_attack_on_defeat_with_cap()
	_test_break_array_sets_next_attack_bonus_and_spends_command()
	_test_mission_briefs_load_from_json_with_fallback()
	_test_mission_data_loader_converts_vector2i_fields()
	_test_mission_setup_base_loads_from_json_and_preserves_units()
	_test_mission_briefs_include_project_book_objectives()
	_test_mission_objective_summary_uses_brief_and_runtime_progress()
	_test_mission_status_hints_explain_escape_pressure()
	_test_mission_threat_forecast_texts_preview_incoming_pressure()
	_test_mission_setup_contains_units_flags_and_opening_text()
	_test_mission_one_defines_civilian_escape_route()
	_test_mission_one_reinforcements_raise_escape_pressure()
	_test_mission_reinforcements_reset_after_reload()
	_test_blocked_reinforcement_finds_non_overlapping_spawn()
	_test_mission_three_introduces_xuda_with_archer_support()
	_test_mission_four_adds_chuzhou_defense()
	_test_mission_five_adds_hezhou_grain_objective()
	_test_mission_six_adds_caishi_crossing_objective()
	_test_mission_seven_adds_jiqing_gate_objective()
	_test_mission_eight_adds_yingtian_order_objective()
	_test_mission_nine_adds_yingtian_drill_defense()
	_test_mission_ten_adds_longwan_ambush()
	_test_mission_eleven_adds_hongdu_relief()
	_test_mission_thirteen_stages_pingjiang_layers()
	_test_mission_fourteen_stages_northern_breakthrough()
	_test_mission_fifteen_stages_palace_push()
	_test_named_generals_follow_current_history_audit()
	_test_officer_control_policy_examples()
	_test_mission_terrain_data_matches_current_maps()
	_test_mission_intro_dialogue_data_exists()
	_test_mission_result_dialogue_data_exists()
	_test_mission_turn_dialogue_events_exist()
	_test_mission_boss_victory_messages_are_data_driven()
	_test_mission_enemy_flag_victory_messages_match_campaign_identity()
	_test_mission_victory_log_lines_match_campaign_identity()
	_test_mission_boss_defeat_report_lines_match_campaign_identity()
	_test_mission_boss_defeat_aftermath_lines_match_campaign_identity()
	_test_mission_defeat_log_lines_match_campaign_identity()
	_test_main_mission_cycle_supports_five_missions()
	_test_main_mission_objective_helpers_match_current_missions()
	_test_main_dialogue_portrait_uses_index_and_hides_missing_faces()
	_test_main_camp_portraits_show_indexed_roster_members()
	_test_main_camp_music_loads_with_quiet_fallback()
	_test_main_critical_voice_loads_with_quiet_fallback()
	_test_main_critical_visual_feedback_starts_and_expires()
	_test_main_boss_defeat_pushes_battle_report_line()
	_test_main_boss_defeat_pushes_aftermath_line()
	_test_main_victory_pushes_campaign_finish_log_line()
	_test_dialogue_rules_advance_and_format_lines()
	_test_settlement_report_rewards_fast_clean_victory()
	_test_settlement_perfect_reward_preview_text()
	_test_settlement_report_penalizes_losses_and_slow_clear()
	_test_settlement_report_calculates_grade_rewards()
	_test_settlement_report_has_mission_three_rewards()
	_test_settlement_report_has_mission_four_rewards()
	_test_settlement_report_has_mission_five_rewards()
	_test_settlement_report_has_mission_six_rewards()
	_test_settlement_report_has_mission_seven_rewards()
	_test_settlement_report_has_mission_eight_rewards()
	_test_settlement_report_has_mission_nine_rewards()
	_test_settlement_report_has_mission_ten_rewards()
	_test_settlement_report_has_mission_eleven_rewards()
	_test_campaign_inventory_applies_rewards_and_dedupes_treasure()
	_test_campaign_roster_saves_and_applies_player_growth()
	_test_campaign_roster_ignores_friendly_npcs()
	_test_campaign_roster_archive_text_summarizes_saved_units()
	_test_campaign_save_text_round_trips_state()
	_test_campaign_load_text_sanitizes_bad_data()
	_test_progression_class_labels_and_attack_exp()
	_test_progression_promotion_requirements_use_level_story_merit_and_routes()
	_test_progression_generic_promotion_lines()
	_test_progression_level_up_on_defeat_reward()
	_test_progression_flat_exp_reuses_level_up_rules()
	_test_stat_rules_define_class_and_person_growth()
	_test_stat_rules_apply_recommended_stats()
	_test_camp_text_includes_mission_brief_and_roster()
	_test_camp_text_includes_deployment_plan_and_archive()
	_test_camp_text_lists_friendly_npcs_outside_deployment()
	_test_camp_text_includes_mission_one_advice()
	_test_camp_text_includes_mission_two_advice()
	_test_camp_text_includes_mission_three_advice()
	_test_camp_text_includes_mission_four_advice()
	_test_camp_text_includes_mission_five_advice()
	_test_camp_text_includes_mission_six_advice()
	_test_camp_text_includes_mission_seven_advice()
	_test_camp_text_includes_mission_eight_advice()
	_test_camp_text_includes_mission_nine_advice()
	_test_camp_text_includes_mission_ten_advice()
	_test_camp_text_includes_mission_eleven_advice()
	_test_camp_text_includes_mission_twelve_advice()
	_test_camp_text_includes_mission_thirteen_advice()
	_test_camp_text_includes_mission_fourteen_advice()
	_test_camp_text_includes_mission_fifteen_advice()
	_test_camp_deployment_toggle_moves_units_between_active_and_reserve()
	_test_camp_deployment_limit_blocks_extra_reserve_unit()
	_test_camp_text_includes_campaign_inventory()

	if failures.is_empty():
		print("All prototype rule tests passed.")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)

func _test_movement_range_blocks_units_and_water() -> void:
	var terrain := [
		[0, 0, 0, 0],
		[0, 1, 2, 0],
		[0, 0, 0, 0],
		[0, 0, 0, 0],
	]
	var rules = GridRules.new()
	var reachable = rules.get_reachable_cells(
		Vector2i(0, 0),
		3,
		terrain,
		[Vector2i(1, 0)],
		{0: 1, 1: 2, 2: 99}
	)

	_expect(reachable.has(Vector2i(0, 1)), "grass within range should be reachable")
	_expect(reachable.has(Vector2i(1, 1)), "forest should be reachable with terrain cost 2")
	_expect(not reachable.has(Vector2i(1, 0)), "occupied cell should not be reachable")
	_expect(not reachable.has(Vector2i(2, 1)), "water with blocked cost should not be reachable")

func _test_terrain_rules_assign_movement_profiles() -> void:
	var rules = TerrainRules.new()

	_expect(rules.movement_profile_for_class("infantry") == "foot", "infantry should use the foot movement profile")
	_expect(rules.movement_profile_for_class("cavalry") == "mounted", "cavalry should use the mounted movement profile")
	_expect(rules.movement_profile_for_class("advisor") == "advisor", "advisors should use the advisor movement profile")
	_expect(rules.movement_profile_for_class("navy") == "navy", "navy should use the navy movement profile")
	_expect(rules.movement_profile_for_class("cannon") == "siege", "cannon should use the siege movement profile")
	_expect(rules.movement_profile_for_class("civilian") == "civilian", "civilians should use the civilian movement profile")

func _test_terrain_rules_apply_passability_and_weather() -> void:
	var rules = TerrainRules.new()

	_expect(rules.movement_cost_for_profile("foot", TerrainRules.TERRAIN_FOREST) == 2, "foot units should treat forest as half movement")
	_expect(rules.movement_cost_for_profile("mounted", TerrainRules.TERRAIN_FOREST) == 3, "mounted units should slow down harder in forest")
	_expect(rules.movement_cost_for_profile("civilian", TerrainRules.TERRAIN_FOREST) == 3, "civilians should struggle in forest")
	_expect(rules.movement_cost_for_profile("navy", TerrainRules.TERRAIN_WATER) == 1, "navy should treat water as normal movement")
	_expect(rules.movement_cost_for_profile("foot", TerrainRules.TERRAIN_WATER) >= TerrainRules.BLOCKED_COST, "foot units should be blocked by water")
	_expect(rules.movement_cost_for_profile("mounted", TerrainRules.TERRAIN_OBSTACLE) >= TerrainRules.BLOCKED_COST, "obstacle terrain should block mounted units")
	_expect(rules.movement_cost_for_profile("foot", TerrainRules.TERRAIN_GRASS, 1) == 2, "rain should increase passable terrain cost by one")

func _test_navy_movement_range_crosses_water() -> void:
	var terrain := [
		[2, 2, 2],
		[0, 1, 0],
	]
	var grid_rules := GridRules.new()
	var terrain_rules := TerrainRules.new()
	var navy := {"class_id": "navy", "move": 3}
	var foot := {"class_id": "infantry", "move": 3}

	var navy_reachable = grid_rules.get_reachable_cells(
		Vector2i(0, 0),
		3,
		terrain,
		[],
		terrain_rules.movement_costs_for_unit(navy)
	)
	var foot_reachable = grid_rules.get_reachable_cells(
		Vector2i(0, 0),
		3,
		terrain,
		[],
		terrain_rules.movement_costs_for_unit(foot)
	)

	_expect(navy_reachable.has(Vector2i(2, 0)), "navy should be able to move through continuous water")
	_expect(not foot_reachable.has(Vector2i(1, 0)), "foot units should not move into water cells")

func _test_screen_position_to_board_cell() -> void:
	var rules = GridRules.new()
	var origin := Vector2(32, 32)
	var tile_size := 32
	var board_size := Vector2i(22, 18)

	_expect(
		rules.screen_to_cell(Vector2(33, 33), origin, tile_size, board_size) == Vector2i(0, 0),
		"top-left map click should resolve to board cell 0,0"
	)
	_expect(
		rules.screen_to_cell(Vector2(112, 304), origin, tile_size, board_size) == Vector2i(2, 8),
		"click near Zhu Yuanzhang's initial tile should resolve to board cell 2,8"
	)
	_expect(
		rules.screen_to_cell(Vector2(31, 304), origin, tile_size, board_size) == Vector2i(-1, -1),
		"click outside the board should return invalid cell"
	)

func _test_combat_damage_uses_terrain_defense() -> void:
	var rules = CombatRules.new()
	var attacker := {"attack": 8, "hp": 20, "name": "Zhu"}
	var defender := {"defense": 3, "hp": 11, "name": "Bandit"}
	var result = rules.resolve_attack(attacker, defender, {"defense_bonus": 1})

	_expect(result.damage == 4, "damage should be attack minus defense and terrain")
	_expect(result.defender_hp == 7, "defender hp should be reduced by damage")
	_expect(not result.defender_defeated, "defender should survive at 7 hp")

func _test_combat_damage_taken_percent_reduces_damage() -> void:
	var rules = CombatRules.new()
	var attacker := {"attack": 10, "hp": 20, "name": "Bandit"}
	var defender := {"defense": 2, "hp": 18, "name": "Tang", "damage_taken_percent": 50}
	var result = rules.resolve_attack(attacker, defender, {"defense_bonus": 2})

	_expect(result.damage == 3, "damage taken percent should reduce final hit damage")
	_expect(result.defender_hp == 15, "reduced damage should be applied to defender hp")

func _test_combat_next_attack_damage_percent_increases_damage() -> void:
	var rules = CombatRules.new()
	var attacker := {"attack": 10, "hp": 20, "name": "Xu Da", "next_attack_damage_percent": 200}
	var defender := {"defense": 3, "hp": 18, "name": "Yuan Guard"}
	var result = rules.resolve_attack(attacker, defender, {"defense_bonus": 1})

	_expect(result.damage == 12, "next attack damage percent should multiply outgoing damage")
	_expect(result.defender_hp == 6, "multiplied damage should be applied to defender hp")

func _test_combat_critical_hit_multiplies_damage_and_reports_flags() -> void:
	var rules = CombatRules.new()
	var attacker := {"attack": 10, "hp": 20, "name": "朱元璋", "crit": 100}
	var defender := {"defense": 4, "hp": 18, "name": "流寇"}
	var crit_result = rules.resolve_attack(attacker, defender, {"defense_bonus": 0}, 1, 0, 1)
	var normal_result = rules.resolve_attack(attacker, defender, {"defense_bonus": 0}, 1, 0, 101)
	var preview = rules.preview_attack(attacker, defender, {"defense_bonus": 0})

	_expect(bool(crit_result["critical"]), "critical roll inside crit rate should flag a critical hit")
	_expect(int(crit_result["crit_rate"]) == 100, "crit rate should surface on attack results")
	_expect(int(crit_result["damage"]) == 9, "critical hit should multiply damage by one and a half rounded up")
	_expect(int(normal_result["damage"]) == 6, "non-critical hit should keep the base damage")
	_expect(int(preview["crit_rate"]) == 100, "attack preview should expose crit rate")
	_expect(not bool(preview["critical"]), "attack preview should not assume a critical hit")

func _test_combat_hit_rate_can_miss_with_terrain_evasion() -> void:
	var rules = CombatRules.new()
	var attacker := {"attack": 8, "hp": 20, "name": "Zhu", "hit": 90}
	var defender := {"defense": 3, "hp": 11, "name": "Bandit", "evasion": 0}
	var hit_result = rules.resolve_attack(attacker, defender, {"defense_bonus": 1, "evade_bonus": 20}, 70)
	var miss_result = rules.resolve_attack(attacker, defender, {"defense_bonus": 1, "evade_bonus": 20}, 71)

	_expect(int(hit_result["hit_rate"]) == 70, "terrain evasion should reduce hit rate")
	_expect(bool(hit_result["hit"]), "roll equal to hit rate should hit")
	_expect(int(hit_result["defender_hp"]) == 7, "hit should apply damage")
	_expect(not bool(miss_result["hit"]), "roll above hit rate should miss")
	_expect(int(miss_result["damage"]) == 0, "miss should deal no damage")
	_expect(int(miss_result["defender_hp"]) == 11, "miss should keep defender hp")

func _test_combat_hit_rate_uses_weather_evasion_modifier() -> void:
	var rules = CombatRules.new()
	var attacker := {"attack": 8, "hp": 20, "name": "Zhu", "hit": 90}
	var defender := {"defense": 3, "hp": 11, "name": "Bandit", "evasion": 0}

	_expect(
		rules.hit_rate(attacker, defender, {"defense_bonus": 0, "evade_bonus": 0}, WeatherRules.CLEAR) == 90,
		"clear weather should keep the default hit rate when no other modifiers apply"
	)
	_expect(
		rules.hit_rate(attacker, defender, {"defense_bonus": 0, "evade_bonus": 0}, WeatherRules.SNOW) == 65,
		"snow should apply both its hit penalty and weather evasion bonus"
	)

func _test_defeat_detection() -> void:
	var rules = CombatRules.new()
	var attacker := {"attack": 12, "hp": 20, "name": "Tang"}
	var defender := {"defense": 2, "hp": 5, "name": "Bandit Chief"}
	var result = rules.resolve_attack(attacker, defender, {"defense_bonus": 0})

	_expect(result.damage == 10, "damage should not be capped by defender hp")
	_expect(result.defender_hp == 0, "defender hp should not go below zero")
	_expect(result.defender_defeated, "defender should be marked defeated")

func _test_attack_preview_matches_resolution_and_names_units() -> void:
	var rules = CombatRules.new()
	var attacker := {"attack": 9, "hp": 22, "name": "Zhu Yuanzhang"}
	var defender := {"defense": 4, "hp": 6, "max_hp": 14, "name": "Bandit"}
	var preview = rules.preview_attack(attacker, defender, {"defense_bonus": 1})

	_expect(preview.attacker_name == "Zhu Yuanzhang", "attack preview should include attacker name")
	_expect(preview.defender_name == "Bandit", "attack preview should include defender name")
	_expect(preview.damage == 4, "attack preview should use the same damage formula")
	_expect(preview.defender_hp == 2, "attack preview should show defender remaining hp")
	_expect(preview.defender_max_hp == 14, "attack preview should include defender max hp")
	_expect(not preview.defender_defeated, "attack preview should show whether the defender is defeated")

func _test_combat_exchange_counters_only_when_allowed() -> void:
	var rules = CombatRules.new()
	var attacker := {"attack": 9, "defense": 4, "hp": 20, "name": "Zhu Yuanzhang"}
	var defender := {"attack": 7, "defense": 3, "hp": 14, "name": "Bandit"}
	var exchange: Dictionary = rules.resolve_exchange(
		attacker,
		defender,
		{"defense_bonus": 0},
		{"defense_bonus": 1},
		true
	)
	var ranged_exchange: Dictionary = rules.resolve_exchange(
		attacker,
		defender,
		{"defense_bonus": 0},
		{"defense_bonus": 1},
		false
	)

	_expect(int(exchange["damage"]) == 6, "exchange should apply the opening attack damage")
	_expect(int(exchange["defender_hp"]) == 8, "exchange should reduce defender hp")
	_expect(bool(exchange["countered"]), "exchange should counter when allowed and defender survives")
	_expect(int(exchange["counter_damage"]) == 2, "counter should use defender attack, attacker defense, and terrain")
	_expect(int(exchange["attacker_hp"]) == 18, "counter should reduce attacker hp")
	_expect(not bool(ranged_exchange["countered"]), "exchange should not counter when counter is not allowed")
	_expect(int(ranged_exchange["attacker_hp"]) == 20, "no-counter exchange should keep attacker hp")

func _test_stabilize_order_heals_nearby_player_units_and_spends_command() -> void:
	var rules = CommandRules.new()
	var units: Array[Dictionary] = [
		{"name": "Zhu", "faction": "player", "pos": Vector2i(2, 8), "hp": 18, "max_hp": 24, "alive": true},
		{"name": "Tang", "faction": "player", "pos": Vector2i(2, 10), "hp": 20, "max_hp": 26, "alive": true},
		{"name": "Distant Ally", "faction": "player", "pos": Vector2i(8, 8), "hp": 10, "max_hp": 20, "alive": true},
		{"name": "Bandit", "faction": "enemy", "pos": Vector2i(3, 8), "hp": 5, "max_hp": 14, "alive": true},
	]

	var result = rules.apply_stabilize_order(units, Vector2i(2, 8), 2, 6, 2, 2)

	_expect(result.success, "stabilize order should succeed when command points are enough")
	_expect(result.command_points == 0, "stabilize order should spend command points")
	_expect(result.affected_count == 2, "stabilize order should affect nearby living player units")
	_expect(result.units[0].hp == 24, "stabilize order should heal Zhu up to max hp")
	_expect(result.units[1].hp == 26, "stabilize order should heal Tang up to max hp")
	_expect(result.units[2].hp == 10, "stabilize order should not heal distant allies")
	_expect(result.units[3].hp == 5, "stabilize order should not heal enemies")

func _test_stabilize_order_fails_without_enough_command() -> void:
	var rules = CommandRules.new()
	var units: Array[Dictionary] = [
		{"name": "Zhu", "faction": "player", "pos": Vector2i(2, 8), "hp": 18, "max_hp": 24, "alive": true},
	]

	var result = rules.apply_stabilize_order(units, Vector2i(2, 8), 2, 6, 1, 2)

	_expect(not result.success, "stabilize order should fail without enough command points")
	_expect(result.command_points == 1, "failed stabilize order should keep command points")
	_expect(result.units[0].hp == 18, "failed stabilize order should not heal units")

func _test_stabilize_order_can_be_issued_from_zhu_action_menu_phase() -> void:
	var main_scene := MainSceneScript.new()

	_expect(
		main_scene._can_issue_stabilize_order_from_phase("player_select", -1, false),
		"stabilize order button should work from normal player select phase"
	)
	_expect(
		main_scene._can_issue_stabilize_order_from_phase("move_target", 1, true),
		"stabilize order menu item should work while Zhu's action menu is open"
	)
	_expect(
		not main_scene._can_issue_stabilize_order_from_phase("move_target", 2, true),
		"stabilize order should not work from another unit's action menu"
	)
	_expect(
		not main_scene._can_issue_stabilize_order_from_phase("attack_target", 1, true),
		"stabilize order should not interrupt attack target selection"
	)
	main_scene.free()

func _test_unit_marker_text_identifies_key_units_and_enemies() -> void:
	var main_scene := MainSceneScript.new()

	_expect(main_scene._unit_marker_text({"name": "朱元璋", "faction": "player"}) == "朱", "unit marker should identify Zhu Yuanzhang")
	_expect(main_scene._unit_marker_text({"name": "朱文正", "faction": "player"}) == "文", "unit marker should identify Zhu Wenzheng")
	_expect(main_scene._unit_marker_text({"name": "汤和", "faction": "player"}) == "汤", "unit marker should identify Tang He")
	_expect(main_scene._unit_marker_text({"name": "徐达", "faction": "player"}) == "徐", "unit marker should identify Xu Da")
	_expect(main_scene._unit_marker_text({"name": "常遇春", "faction": "player"}) == "常", "unit marker should identify Chang Yuchun")
	_expect(main_scene._unit_marker_text({"name": "邓愈", "faction": "player"}) == "邓", "unit marker should identify Deng Yu")
	_expect(main_scene._unit_marker_text({"name": "赵德胜", "faction": "player"}) == "赵", "unit marker should identify Zhao Desheng")
	_expect(main_scene._unit_marker_text({"name": "薛显", "faction": "player"}) == "薛", "unit marker should identify Xue Xian")
	_expect(main_scene._unit_marker_text({"name": "乡民", "faction": "player", "class_id": "civilian", "npc": true}) == "民", "unit marker should identify protected civilians")
	_expect(main_scene._unit_marker_text({"name": "义军", "faction": "player"}) == "义", "unit marker should identify generic allies")
	_expect(main_scene._unit_marker_text({"name": "元兵", "faction": "enemy", "boss": false}) == "敌", "unit marker should identify generic enemies")
	_expect(main_scene._unit_marker_text({"name": "元军压阵官", "faction": "enemy", "boss": true}) == "将", "unit marker should identify enemy commanders")
	main_scene.free()

func _test_unit_marker_style_identifies_special_states() -> void:
	var main_scene := MainSceneScript.new()
	var leader_style: Dictionary = main_scene._unit_marker_style({"leader": true, "boss": false})
	var boss_style: Dictionary = main_scene._unit_marker_style({"leader": false, "boss": true})
	var charged_style: Dictionary = main_scene._unit_marker_style({"next_attack_damage_percent": 200})
	var growth_style: Dictionary = main_scene._unit_marker_style({"wanren_attack_bonus": 2})

	_expect(bool(leader_style["leader_ring"]), "unit marker style should flag leader ring")
	_expect(bool(boss_style["boss_ring"]), "unit marker style should flag boss ring")
	_expect(bool(charged_style["charged_badge"]), "unit marker style should flag charged skill badge")
	_expect(bool(growth_style["growth_badge"]), "unit marker style should flag growth badge")
	main_scene.free()

func _test_attack_preview_status_text_explains_skill_states() -> void:
	var main_scene := MainSceneScript.new()
	var charged_text: String = main_scene._attack_preview_status_text(
		{"name": "徐达", "innate_skill": "break_array", "next_attack_damage_percent": 200},
		{"name": "元兵"},
		{"defender_defeated": false}
	)
	var iron_wall_text: String = main_scene._attack_preview_status_text(
		{"name": "元兵"},
		{"name": "汤和", "innate_skill": "iron_wall"},
		{"defender_defeated": false}
	)
	var wanren_text: String = main_scene._attack_preview_status_text(
		{"name": "常遇春", "innate_skill": "wanren_enemy", "wanren_attack_bonus": 0},
		{"name": "元兵"},
		{"defender_defeated": true}
	)
	var capped_wanren_text: String = main_scene._attack_preview_status_text(
		{"name": "常遇春", "innate_skill": "wanren_enemy", "wanren_attack_bonus": 20},
		{"name": "元兵"},
		{"defender_defeated": true}
	)

	_expect(charged_text.contains("破阵摧坚"), "attack preview should explain charged damage bonus")
	_expect(iron_wall_text.contains("铁壁"), "attack preview should explain Iron Wall damage reduction")
	_expect(wanren_text.contains("万人敌"), "attack preview should explain Wanren Enemy defeat growth")
	_expect(not capped_wanren_text.contains("万人敌"), "attack preview should hide capped Wanren Enemy growth")
	main_scene.free()

func _test_log_line_format_tags_key_events() -> void:
	var main_scene := MainSceneScript.new()

	_expect(main_scene._format_log_line("徐达使用技能：破阵摧坚。").begins_with("[技]"), "log formatter should tag skill events")
	_expect(main_scene._format_log_line("奖励：全员经验 +20；银两 +140").begins_with("[赏]"), "log formatter should tag rewards")
	_expect(main_scene._format_log_line("常遇春升至 Lv2！").begins_with("[成长]"), "log formatter should tag growth")
	_expect(main_scene._format_log_line("胜利：乡亲们过了溪桥。").begins_with("[战]"), "log formatter should tag battle results")
	_expect(main_scene._format_log_line("元兵向我方逼近。").begins_with("[况]"), "log formatter should tag normal battle events")
	_expect(main_scene._format_log_line("[技] 已有标签") == "[技] 已有标签", "log formatter should not double-tag")
	main_scene.free()

func _test_capture_objective_detects_flag_ownership() -> void:
	var rules = ObjectiveRules.new()
	var units: Array[Dictionary] = [
		{"name": "Zhu", "faction": "player", "pos": Vector2i(17, 8), "alive": true},
		{"name": "Bandit", "faction": "enemy", "pos": Vector2i(4, 8), "alive": true},
		{"name": "Defeated Enemy", "faction": "enemy", "pos": Vector2i(17, 8), "alive": false},
	]

	_expect(
		rules.is_cell_occupied_by_faction(units, Vector2i(17, 8), "player"),
		"player standing on enemy flag should capture it"
	)
	_expect(
		rules.is_cell_occupied_by_faction(units, Vector2i(4, 8), "enemy"),
		"enemy standing on player flag should capture it"
	)
	_expect(
		not rules.is_cell_occupied_by_faction(units, Vector2i(17, 8), "enemy"),
		"defeated enemy on a flag should not count as occupying it"
	)

func _test_living_faction_count_ignores_defeated_units() -> void:
	var rules = ObjectiveRules.new()
	var units: Array[Dictionary] = [
		{"name": "Zhu", "faction": "player", "alive": true},
		{"name": "Tang", "faction": "player", "alive": true},
		{"name": "Militia", "faction": "player", "alive": false},
		{"name": "乡民", "faction": "player", "alive": true, "npc": true, "class_id": "civilian", "evacuated": true},
		{"name": "Bandit", "faction": "enemy", "alive": true},
	]

	_expect(rules.count_living_faction(units, "player") == 2, "living player count should ignore defeated player units")
	_expect(rules.count_living_faction(units, "enemy") == 1, "living enemy count should count only alive enemies")

func _test_civilian_evacuation_advances_and_counts_progress() -> void:
	var rules = ObjectiveRules.new()
	var path: Array[Vector2i] = [Vector2i(5, 8), Vector2i(6, 8), Vector2i(7, 8)]
	var units: Array[Dictionary] = [
		{"id": 20, "name": "乡民", "faction": "player", "class_id": "civilian", "npc": true, "pos": Vector2i(5, 8), "alive": true},
		{"id": 21, "name": "乡民", "faction": "player", "class_id": "civilian", "npc": true, "pos": Vector2i(6, 8), "alive": true},
		{"id": 101, "name": "流寇", "faction": "enemy", "pos": Vector2i(9, 8), "alive": true},
	]

	var first_step: Dictionary = rules.advance_civilian_evacuation(units, path)
	var first_units := first_step["units"] as Array[Dictionary]
	_expect((first_units[0]["pos"] as Vector2i) == Vector2i(6, 8), "rear civilian should move into the space opened by the front civilian")
	_expect(bool(first_units[1]["evacuated"]), "front civilian should evacuate at the end of the path")
	_expect(rules.count_evacuated_civilians(first_units) == 1, "evacuation count should include escaped civilians")

	var second_step: Dictionary = rules.advance_civilian_evacuation(first_units, path)
	var second_units := second_step["units"] as Array[Dictionary]
	_expect(bool(second_units[0]["evacuated"]), "remaining civilian should evacuate on the next advance")
	_expect(rules.count_evacuated_civilians(second_units) == 2, "evacuation count should track all escaped civilians")

func _test_civilian_evacuation_stops_when_threatened() -> void:
	var rules = ObjectiveRules.new()
	var path: Array[Vector2i] = [Vector2i(5, 8), Vector2i(6, 8), Vector2i(7, 8)]
	var units: Array[Dictionary] = [
		{"id": 20, "name": "乡民", "faction": "player", "class_id": "civilian", "npc": true, "pos": Vector2i(5, 8), "alive": true},
		{"id": 101, "name": "追兵", "faction": "enemy", "pos": Vector2i(5, 7), "alive": true},
	]

	var result: Dictionary = rules.advance_civilian_evacuation(units, path)
	var updated := result["units"] as Array[Dictionary]
	_expect((updated[0]["pos"] as Vector2i) == Vector2i(5, 8), "threatened civilian should not move")
	_expect(int(result["blocked_count"]) == 1, "threatened civilian should report blocked progress")
	_expect(str(((result["events"] as Array)[0] as Dictionary)["type"]) == "blocked_by_enemy", "threatened civilian should report a panic event")
	_expect(rules.choose_enemy_target_cell(Vector2i(0, 0), units, Vector2i(-1, -1), false, true) == Vector2i(5, 8), "mission 1 enemies should prefer civilian targets")
	updated[0]["alive"] = false
	_expect(rules.are_all_civilians_lost_before_escape(updated), "mission 1 should detect all civilians lost before any escape")

func _test_enemy_objective_target_prefers_player_flag() -> void:
	var rules = ObjectiveRules.new()
	var units: Array[Dictionary] = [
		{"name": "Zhu", "faction": "player", "pos": Vector2i(12, 8), "alive": true},
		{"name": "Tang", "faction": "player", "pos": Vector2i(14, 8), "alive": true},
	]

	_expect(
		rules.choose_enemy_target_cell(Vector2i(18, 8), units, Vector2i(3, 8), true) == Vector2i(3, 8),
		"mission 2 enemy should prioritize the player flag"
	)
	_expect(
		rules.choose_enemy_target_cell(Vector2i(18, 8), units, Vector2i(3, 8), false) == Vector2i(14, 8),
		"non-objective enemy should target nearest living player"
	)

func _test_ai_controller_moves_toward_target_and_finds_attack_target() -> void:
	var ai = AIController.new()
	var grid = GridRules.new()
	var range = RangeRules.new()
	var terrain := [
		[0, 0, 0, 0],
		[0, 2, 0, 0],
		[0, 0, 0, 0],
	]
	var units: Array[Dictionary] = [
		{"id": 1, "faction": "enemy", "alive": true, "pos": Vector2i(0, 0), "move": 2},
		{"id": 2, "faction": "player", "alive": true, "pos": Vector2i(3, 0), "hp": 10},
		{"id": 3, "faction": "player", "alive": true, "pos": Vector2i(0, 1), "hp": 4},
	]

	var destination: Vector2i = ai.best_enemy_move_toward(units[0], Vector2i(3, 0), units, terrain, {0: 1, 2: 99}, grid)
	_expect(destination == Vector2i(2, 0), "enemy AI should move along reachable cells toward target")
	_expect(ai.player_target_index_in_attack_range(units[0], units, range) == 2, "enemy AI should find adjacent player target")
	_expect(ai.nearest_player_index(Vector2i(0, 0), units, grid) == 2, "enemy AI should find nearest living player")

func _test_ai_controller_plans_enemy_turn_step_with_flag_pressure() -> void:
	var ai = AIController.new()
	var grid = GridRules.new()
	var range = RangeRules.new()
	var objectives = ObjectiveRules.new()
	var terrain := [[0, 0, 0, 0, 0]]
	var units: Array[Dictionary] = [
		{"id": 101, "name": "元军先锋", "faction": "enemy", "alive": true, "pos": Vector2i(0, 0), "move": 2},
		{"id": 1, "name": "朱元璋", "faction": "player", "alive": true, "pos": Vector2i(4, 0), "hp": 12},
	]

	var step: Dictionary = ai.plan_enemy_turn_step(
		0,
		units,
		Vector2i(3, 0),
		true,
		false,
		terrain,
		{0: 1},
		grid,
		range,
		objectives
	)
	var updated_units := step["units"] as Array[Dictionary]

	_expect(bool(step["moved"]), "enemy turn step should report movement when no player is yet in range")
	_expect((updated_units[0] as Dictionary)["pos"] == Vector2i(2, 0), "enemy turn step should move toward the pressured player flag")
	_expect((step["cursor_cell"] as Vector2i) == Vector2i(2, 0), "enemy turn step should expose the moved destination as cursor feedback")
	_expect(str(step["log_line"]) == "元军先锋直扑我方营旗。", "enemy turn step should expose the correct pressure log text")
	_expect(int(step["target_index"]) == -1, "enemy turn step should not invent an attack target when movement still leaves no target in range")

func _test_input_handler_maps_keyboard_intents() -> void:
	var input = InputHandler.new()

	_expect(input.battle_key_intent(KEY_R) == InputHandler.INTENT_RESET, "R should reset battle")
	_expect(input.battle_key_intent(KEY_SPACE) == InputHandler.INTENT_CONFIRM, "space should confirm battle cursor")
	_expect(input.battle_key_intent(KEY_E) == InputHandler.INTENT_STABILIZE, "E should issue stabilize order")
	_expect(input.battle_key_intent(KEY_T) == InputHandler.INTENT_TOGGLE_TILEMAP_PREVIEW, "T should toggle TileMapLayer preview")
	_expect(input.movement_delta(KEY_W) == Vector2i(0, -1), "W should move cursor up")
	_expect(input.movement_delta(KEY_D) == Vector2i(1, 0), "D should move cursor right")
	_expect(input.camp_key_intent(KEY_S) == InputHandler.INTENT_SAVE, "S should save in camp")
	_expect(input.camp_key_intent(KEY_3) == InputHandler.INTENT_TOGGLE_DEPLOYMENT, "number keys should toggle deployment slots in camp")
	_expect(input.camp_slot_for_key(KEY_3) == 2, "camp slots should be zero-indexed")
	_expect(input.dialogue_key_intent(KEY_ESCAPE) == InputHandler.INTENT_CANCEL, "escape should finish dialogue")

func _test_battle_flow_marks_and_resets_turn_state() -> void:
	var flow = BattleFlow.new()
	var units: Array[Dictionary] = [
		{"id": 1, "faction": "player", "alive": true, "acted": false},
		{"id": 2, "faction": "player", "alive": true, "acted": true, "used_skills": {"break_array": true}, "npc": true},
		{"id": 101, "faction": "enemy", "alive": true, "acted": false},
	]

	var marked: Array[Dictionary] = flow.mark_unit_acted(units, 1)
	_expect(bool(marked[0]["acted"]), "battle flow should mark selected unit acted")
	_expect(not flow.all_player_units_acted(units), "unacted controlled player should keep player phase active")
	_expect(flow.all_player_units_acted(marked), "friendly NPCs should not block ending player phase")

	var finish_state: Dictionary = flow.finish_selected_unit_state(units, 1, "行动完成。")
	_expect(str(finish_state["phase"]) == "enemy", "finishing the last controlled player should enter enemy phase")
	_expect(bool(finish_state["should_start_enemy_turn"]), "finish state should request enemy turn when all controlled players acted")
	_expect(int(finish_state["selected_unit_id"]) == -1, "finish state should clear selected unit")

	var reset: Array[Dictionary] = flow.reset_player_turn_units(marked)
	_expect(not bool(reset[0]["acted"]), "player turn reset should clear acted flag")
	_expect(((reset[1] as Dictionary)["used_skills"] as Dictionary).is_empty(), "player turn reset should clear used skills")
	_expect(not bool(reset[2]["acted"]), "enemy acted state should not be changed by player reset")

	var begin_state: Dictionary = flow.begin_player_turn_state(marked, 3)
	_expect(int(begin_state["turn_number"]) == 4, "begin player turn state should advance turn number")
	_expect(str(begin_state["phase"]) == "player_select", "begin player turn state should return to player select")
	_expect(int(begin_state["selected_unit_id"]) == -1, "begin player turn state should clear selected unit")

func _test_battle_flow_handles_manual_end_turn_and_enemy_turn_wrap_up() -> void:
	var flow = BattleFlow.new()
	var units: Array[Dictionary] = [
		{"id": 1, "faction": "player", "alive": true, "acted": false},
		{"id": 2, "faction": "player", "alive": true, "acted": false, "npc": true},
		{"id": 101, "faction": "enemy", "alive": true, "acted": true},
	]

	var enemy_phase_state: Dictionary = flow.force_end_player_turn_state(units)
	var ended_units := enemy_phase_state["units"] as Array[Dictionary]
	_expect(str(enemy_phase_state["phase"]) == "enemy", "manual end turn should enter enemy phase")
	_expect(str(enemy_phase_state["status_text"]) == "我方结束回合。", "manual end turn should expose player-facing status")
	_expect(bool(enemy_phase_state["should_start_enemy_turn"]), "manual end turn should request enemy turn")
	_expect(bool((ended_units[0] as Dictionary)["acted"]), "manual end turn should mark controlled players acted")
	_expect(not bool((ended_units[1] as Dictionary)["acted"]), "manual end turn should not mark friendly NPCs acted")
	_expect(bool((ended_units[2] as Dictionary)["acted"]), "manual end turn should keep enemy acted flags unchanged")

	var player_phase_state: Dictionary = flow.finish_enemy_turn_state(ended_units, 4)
	var next_turn_units := player_phase_state["units"] as Array[Dictionary]
	_expect(int(player_phase_state["turn_number"]) == 5, "enemy turn wrap-up should advance the turn number")
	_expect(str(player_phase_state["phase"]) == "player_select", "enemy turn wrap-up should return to player select")
	_expect(str(player_phase_state["status_text"]) == "第 5 回合。我方行动。", "enemy turn wrap-up should expose next player turn status")
	_expect(not bool((next_turn_units[0] as Dictionary)["acted"]), "enemy turn wrap-up should reset controlled player acted flags")
	_expect(not bool((next_turn_units[1] as Dictionary)["acted"]), "enemy turn wrap-up should clear friendly NPC acted flags with player reset")
	_expect(bool((next_turn_units[2] as Dictionary)["acted"]), "enemy turn wrap-up should keep enemy acted flags unchanged")

func _test_battle_flow_resolves_attack_rewards_and_logs() -> void:
	var flow = BattleFlow.new()
	var units: Array[Dictionary] = [
		{
			"id": 4,
			"name": "常遇春",
			"faction": "player",
			"alive": true,
			"pos": Vector2i(0, 0),
			"hp": 20,
			"max_hp": 20,
			"attack": 12,
			"defense": 2,
			"hit": 100,
			"evasion": 0,
			"level": 1,
			"exp": 0,
			"innate_skill": "wanren_enemy",
			"next_attack_damage_percent": 200,
		},
		{
			"id": 101,
			"name": "元军",
			"faction": "enemy",
			"alive": true,
			"pos": Vector2i(1, 0),
			"hp": 6,
			"max_hp": 6,
			"attack": 4,
			"defense": 1,
			"hit": 100,
			"evasion": 0,
		},
	]
	var terrain := [[0, 0]]
	var terrain_stats := {0: {"defense_bonus": 0, "evade_bonus": 0, "turn_heal": 0}}
	var result: Dictionary = flow.resolve_attack_action(
		units,
		0,
		1,
		terrain,
		terrain_stats,
		1,
		5,
		CombatRules.new(),
		RangeRules.new(),
		SkillRules.new(),
		EquipmentRules.new(),
		ProgressionRules.new(),
		1,
		1,
		0
	)
	var updated_units := result["units"] as Array[Dictionary]
	var updated_chang := updated_units[0]
	var defeated_enemy := updated_units[1]

	_expect(not bool(defeated_enemy["alive"]), "battle flow attack should defeat target when damage is lethal")
	_expect(not updated_chang.has("next_attack_damage_percent"), "battle flow attack should consume charged attack state")
	_expect(int(result["command_points"]) == 2, "defeating an enemy should grant one command point under the cap")
	_expect(int(updated_chang.get("wanren_attack_bonus", 0)) > 0, "Chang Yuchun should gain Wanren Enemy attack on defeat")
	_expect(str(result["log_line"]).contains("军心 +1"), "battle flow attack log should mention command gain")
	_expect(str(result["log_line"]).contains("经验 +"), "battle flow attack log should mention combat exp")

func _test_battle_flow_critical_hit_triggers_quote_feedback() -> void:
	var flow = BattleFlow.new()
	var units: Array[Dictionary] = [
		{
			"id": 1,
			"name": "朱元璋",
			"faction": "player",
			"alive": true,
			"pos": Vector2i(0, 0),
			"hp": 20,
			"max_hp": 20,
			"attack": 10,
			"defense": 2,
			"hit": 100,
			"crit": 100,
			"evasion": 0,
			"level": 1,
			"exp": 0,
		},
		{
			"id": 101,
			"name": "元军",
			"faction": "enemy",
			"alive": true,
			"pos": Vector2i(1, 0),
			"hp": 18,
			"max_hp": 18,
			"attack": 4,
			"defense": 4,
			"hit": 100,
			"evasion": 0,
		},
	]
	var terrain := [[0, 0]]
	var terrain_stats := {0: {"defense_bonus": 0, "evade_bonus": 0, "turn_heal": 0}}
	var result: Dictionary = flow.resolve_attack_action(
		units,
		0,
		1,
		terrain,
		terrain_stats,
		1,
		5,
		CombatRules.new(),
		RangeRules.new(),
		SkillRules.new(),
		EquipmentRules.new(),
		ProgressionRules.new(),
		1,
		1,
		0,
		1,
		101
	)
	var feedback: Dictionary = result["critical_feedback"]

	_expect(bool(result["combat_result"]["critical"]), "critical hit should be exposed through battle flow combat result")
	_expect(str(result["log_line"]).contains("暴击"), "battle flow log should mention critical hits")
	_expect(str(feedback["quote"]).length() > 0, "critical hit should surface a special character quote")
	_expect(str(feedback["voice_path"]).contains("zhu_yuanzhang_crit_01.mp3"), "critical feedback should expose the voice path for Zhu Yuanzhang")

func _test_battle_flow_boss_defeat_triggers_reaction_line() -> void:
	var flow = BattleFlow.new()
	var units: Array[Dictionary] = [
		{
			"id": 1,
			"name": "朱元璋",
			"faction": "player",
			"alive": true,
			"pos": Vector2i(0, 0),
			"hp": 20,
			"max_hp": 20,
			"attack": 14,
			"defense": 2,
			"hit": 100,
			"evasion": 0,
			"level": 1,
			"exp": 0,
		},
		{
			"id": 199,
			"name": "流寇头目",
			"faction": "enemy",
			"alive": true,
			"boss": true,
			"pos": Vector2i(1, 0),
			"hp": 8,
			"max_hp": 22,
			"attack": 4,
			"defense": 2,
			"hit": 100,
			"evasion": 0,
		},
	]
	var terrain := [[0, 0]]
	var terrain_stats := {0: {"defense_bonus": 0, "evade_bonus": 0, "turn_heal": 0}}
	var result: Dictionary = flow.resolve_attack_action(
		units,
		0,
		1,
		terrain,
		terrain_stats,
		1,
		5,
		CombatRules.new(),
		RangeRules.new(),
		SkillRules.new(),
		EquipmentRules.new(),
		ProgressionRules.new(),
		1,
		1,
		0
	)
	var reactions := result["reaction_lines"] as Array[String]

	_expect(bool(result["combat_result"]["defender_defeated"]), "boss defeat test should actually defeat the boss")
	_expect(reactions.size() > 0, "boss defeat should add at least one reaction line")
	_expect(reactions[0].contains("流寇头目："), "boss defeat reaction should be attributed to the defeated boss")

func _test_battle_bark_rules_low_hp_reaction_for_core_generals() -> void:
	var bark_rules = BattleBarkRules.new()
	var lines: Array[String] = bark_rules.reaction_lines(
		{"name": "元兵", "faction": "enemy", "hp": 20, "max_hp": 20},
		{"name": "朱元璋", "faction": "player", "leader": true, "hp": 24, "max_hp": 24},
		{"defender_hp": 7, "defender_defeated": false, "critical": false, "countered": false}
	)

	_expect(lines.size() > 0, "core generals should speak when reduced to low hp")
	_expect(lines[0].contains("朱元璋："), "low hp reaction should be attributed to the wounded general")

func _test_battle_bark_rules_cover_second_core_officers() -> void:
	var bark_rules = BattleBarkRules.new()

	_expect(str(bark_rules.critical_quote({"name": "邓愈"})).length() > 0, "Deng Yu should have a critical quote")
	_expect(str(bark_rules.critical_quote({"name": "朱文正"})).length() > 0, "Zhu Wenzheng should have a critical quote")
	_expect(str(bark_rules.critical_quote({"name": "李文忠"})).length() > 0, "Li Wenzhong should have a critical quote")
	_expect(str(bark_rules.critical_quote({"name": "沐英"})).length() > 0, "Mu Ying should have a critical quote")
	_expect(str(bark_rules.critical_quote({"name": "蓝玉"})).length() > 0, "Lan Yu should have a critical quote")

	var low_hp_lines: Array[String] = bark_rules.reaction_lines(
		{"name": "元兵", "faction": "enemy", "hp": 20, "max_hp": 20},
		{"name": "沐英", "faction": "player", "hp": 32, "max_hp": 32},
		{"defender_hp": 8, "defender_defeated": false, "critical": false, "countered": false}
	)
	_expect(low_hp_lines.size() > 0, "second core officers should also react at low hp")
	_expect(low_hp_lines[0].contains("沐英："), "low hp reaction should attribute to the added officer")

func _test_battle_bark_rules_register_second_core_voice_paths() -> void:
	var bark_rules = BattleBarkRules.new()

	_expect(str(bark_rules.critical_voice_path({"name": "邓愈"})).contains("deng_yu_crit_01.mp3"), "Deng Yu should have a registered critical voice path")
	_expect(str(bark_rules.critical_voice_path({"name": "朱文正"})).contains("zhu_wenzheng_crit_01.mp3"), "Zhu Wenzheng should have a registered critical voice path")
	_expect(str(bark_rules.critical_voice_path({"name": "李文忠"})).contains("li_wenzhong_crit_01.mp3"), "Li Wenzhong should have a registered critical voice path")
	_expect(str(bark_rules.critical_voice_path({"name": "沐英"})).contains("mu_ying_crit_01.mp3"), "Mu Ying should have a registered critical voice path")

func _test_battle_bark_rules_cover_story_boss_reactions() -> void:
	var bark_rules = BattleBarkRules.new()

	var early_reaction_lines: Array[String] = bark_rules.reaction_lines(
		{"name": "朱元璋", "faction": "player", "hp": 24, "max_hp": 24},
		{"name": "元军先锋", "faction": "enemy", "boss": true, "hp": 30, "max_hp": 30},
		{"critical": true, "defender_defeated": false, "defender_hp": 18, "countered": false}
	)
	_expect(early_reaction_lines.size() > 0, "story bosses should have critical hit reactions beyond the finale bosses")
	_expect(early_reaction_lines[0].contains("元军先锋："), "story boss reaction should be attributed to the specific boss")

	var mid_defeat_lines: Array[String] = bark_rules.reaction_lines(
		{"name": "朱元璋", "faction": "player", "hp": 30, "max_hp": 30},
		{"name": "陈军都督", "faction": "enemy", "boss": true, "hp": 44, "max_hp": 44},
		{"critical": false, "defender_defeated": true, "defender_hp": 0, "countered": false}
	)
	_expect(mid_defeat_lines.size() > 0, "mid-campaign bosses should have defeat reactions")
	_expect(mid_defeat_lines[0].contains("陈军都督："), "mid-campaign defeat reaction should keep the boss identity")

func _test_battle_bark_rules_named_enemy_officer_reacts() -> void:
	var bark_rules = BattleBarkRules.new()
	var officer_lines: Array[String] = bark_rules.reaction_lines(
		{"name": "徐达", "faction": "player", "hp": 28, "max_hp": 28},
		{"name": "陈友仁", "faction": "enemy", "boss": false, "hp": 38, "max_hp": 38},
		{"critical": true, "defender_defeated": false, "defender_hp": 12, "countered": false}
	)
	var low_hp_lines: Array[String] = bark_rules.reaction_lines(
		{"name": "徐达", "faction": "player", "hp": 28, "max_hp": 28},
		{"name": "张士信", "faction": "enemy", "boss": false, "hp": 42, "max_hp": 42},
		{"critical": false, "defender_defeated": false, "defender_hp": 10, "countered": false}
	)

	_expect(officer_lines.size() > 0, "named enemy officers should react to critical hits")
	_expect(officer_lines[0].contains("陈友仁："), "critical officer reaction should keep the named officer attribution")
	_expect(low_hp_lines.size() > 0, "named enemy officers should react when pushed to low hp")
	_expect(low_hp_lines[0].contains("张士信："), "low hp officer reaction should keep the named officer attribution")

func _test_tilemap_layer_adapter_maps_terrain_grid_cells() -> void:
	var adapter = TileMapLayerAdapter.new()
	var terrain := [
		[0, 1, 2],
		[3, 4, 99],
	]
	var updates: Array[Dictionary] = adapter.build_cell_updates(terrain)

	_expect(adapter.is_tilemap_layer_available(), "Godot runtime should provide TileMapLayer")
	_expect(updates.size() == 6, "TileMapLayer adapter should produce one update per terrain cell")
	_expect((updates[0]["cell"] as Vector2i) == Vector2i(0, 0), "first tile update should map to 0,0")
	_expect((updates[4]["cell"] as Vector2i) == Vector2i(1, 1), "tile update should preserve grid coordinates")
	_expect((updates[4]["atlas_coords"] as Vector2i) == Vector2i(4, 0), "village terrain should map to atlas x4")
	_expect((updates[5]["atlas_coords"] as Vector2i) == TileMapLayerAdapter.EMPTY_ATLAS_COORDS, "unknown terrain should map to empty atlas coords")

func _test_tilemap_layer_adapter_builds_graybox_tileset() -> void:
	var adapter = TileMapLayerAdapter.new()
	var colors := {
		0: Color(0.34, 0.53, 0.31),
		1: Color(0.16, 0.36, 0.22),
		2: Color(0.17, 0.35, 0.59),
		3: Color(0.55, 0.46, 0.33),
		4: Color(0.57, 0.43, 0.29),
		5: Color(0.24, 0.22, 0.18),
	}
	var tile_size := 32
	var image: Image = adapter.create_terrain_atlas_image(tile_size, colors)
	var tile_set: TileSet = adapter.create_graybox_tileset(tile_size, colors)

	_expect(image.get_size() == Vector2i(tile_size * 6, tile_size), "graybox terrain atlas should be six tiles wide")
	_expect(tile_set.tile_size == Vector2i(tile_size, tile_size), "graybox TileSet should preserve tile size")
	_expect(tile_set.get_source_count() == 1, "graybox TileSet should contain one atlas source")
	_expect(tile_set.get_source(0).has_tile(Vector2i(4, 0)), "graybox TileSet should create village tile")
	_expect(tile_set.get_source(0).has_tile(Vector2i(5, 0)), "graybox TileSet should create obstacle tile")

	var tilemap_layer = ClassDB.instantiate("TileMapLayer")
	var ensure_result: Dictionary = adapter.ensure_graybox_tileset(tilemap_layer, tile_size, colors)
	var apply_result: Dictionary = adapter.apply_to_layer(tilemap_layer, [[0, 1], [3, 4]], tile_size, Vector2(32, 32))
	_expect(bool(ensure_result["success"]), "adapter should attach generated TileSet to TileMapLayer")
	_expect(tilemap_layer.get("tile_set") != null, "TileMapLayer should receive generated TileSet")
	_expect(bool(apply_result["success"]), "adapter should apply terrain cells to TileMapLayer")
	_expect(int(apply_result["updated_cells"]) == 4, "adapter should update each terrain cell")
	tilemap_layer.free()

func _test_tilemap_layer_adapter_builds_asset_tileset_from_existing_tiles() -> void:
	var adapter = TileMapLayerAdapter.new()
	var colors := {
		0: Color(0.34, 0.53, 0.31),
		1: Color(0.16, 0.36, 0.22),
		2: Color(0.17, 0.35, 0.59),
		3: Color(0.55, 0.46, 0.33),
		4: Color(0.57, 0.43, 0.29),
		5: Color(0.24, 0.22, 0.18),
	}
	var tile_size := 32
	var paths: Dictionary = adapter.terrain_asset_paths()
	_expect(paths[0] == "res://assets/tiles/plain.png", "asset terrain paths should map plain terrain")
	_expect(paths[4] == "res://assets/tiles/camp.png", "asset terrain paths should map village terrain to camp tile")
	_expect(paths[5] == "res://assets/tiles/gate.png", "asset terrain paths should map obstacle terrain to gate tile")

	var image: Image = adapter.create_asset_terrain_atlas_image(tile_size, colors, paths)
	_expect(image.get_size() == Vector2i(tile_size * 6, tile_size), "asset terrain atlas should be six tiles wide")
	var asset_report: Dictionary = adapter.terrain_asset_health_report(paths)
	_expect(bool(asset_report["success"]), "default terrain tile assets should all exist")
	_expect(int(asset_report["existing_count"]) == 6, "default terrain tile assets should cover all six terrain ids")
	_expect((asset_report["missing_terrain_ids"] as Array).is_empty(), "default terrain tile asset report should not miss any terrain id")

	var tilemap_layer = ClassDB.instantiate("TileMapLayer")
	var ensure_result: Dictionary = adapter.ensure_asset_tileset(tilemap_layer, tile_size, colors, paths)
	_expect(bool(ensure_result["success"]), "adapter should attach asset TileSet to TileMapLayer")
	_expect(tilemap_layer.get("tile_set") != null, "TileMapLayer should receive asset TileSet")
	adapter.apply_to_layer(tilemap_layer, [[0, 1], [3, 4]], tile_size, Vector2(32, 32))
	var readiness_report: Dictionary = adapter.default_render_readiness_report(tilemap_layer, [[0, 1], [3, 4]], tile_size, Vector2(32, 32), paths)
	_expect(bool(readiness_report["success"]), "TileMapLayer should be ready for default-render consideration when assets and alignment both pass")
	tilemap_layer.free()

func _test_tile_art_rules_load_ai_pipeline_assets() -> void:
	var rules = TileArtRules.new()
	_expect(rules.style_reference_path().ends_with("hongdu_battlefield_style_reference_v1.png"), "tile art rules should expose the AI battlefield style reference")
	_expect(rules.reference_crop_path("water").ends_with("water_reference_128.png"), "tile art rules should expose reference crop paths")
	_expect(rules.experimental_tile_path("road").ends_with("road_ai_v1.png"), "tile art rules should expose experimental tile paths")
	var terrain_paths: Dictionary = rules.experimental_terrain_tile_paths()
	_expect(terrain_paths[0] == rules.experimental_tile_path("plain"), "experimental terrain paths should map plain terrain")
	_expect(terrain_paths[4] == rules.experimental_tile_path("village"), "experimental terrain paths should map village terrain")
	_expect(rules.has_experimental_tiles(), "all experimental AI tile files should exist")

func _test_map_art_rules_register_mission_one_layered_candidate() -> void:
	var rules = MapArtRules.new()
	_expect(rules.target_pixel_size() == Vector2i(704, 576), "legacy target pixel size should continue to expose the runtime board size")
	_expect(rules.runtime_pixel_size() == Vector2i(704, 576), "runtime art size should match the current 22x18 board")
	_expect(rules.master_pixel_size() == Vector2i(1408, 1152), "master art size should expose the new 2x battlefield painting standard")
	_expect(rules.concept_reference(1).ends_with("mission_01_full_ai_v4.png"), "mission one should point to the latest V4 concept")
	_expect(rules.has_enabled_layers(1), "mission one layered map should be enabled for in-game visual QA")
	_expect(rules.mission_layer_paths(1)[0].ends_with("layers_v4/base.png"), "mission one should load the V4 base layer in game")
	var entry := rules.mission_entry(1)
	_expect(str(entry.get("redesign_status", "")) == "candidate_after_logic_redesign", "mission one should register a post-redesign candidate")
	_expect(str(entry.get("scaled_base", "")).ends_with("mission_01_full_ai_v4_704.png"), "mission one should register the scaled V4 base")
	_expect(str(entry.get("alignment_check", "")).ends_with("mission_01_alignment_check_v4.png"), "mission one should register the V4 alignment check")
	var layers := entry.get("layers", []) as Array
	_expect(layers.size() == 6, "mission one should register the first layered PNG set")
	_expect(str((layers[0] as Dictionary).get("path", "")).ends_with("layers_v4/base.png"), "mission one base layer should use the V4 layered directory")

func _test_map_art_rules_register_mission_two_layered_candidate() -> void:
	var rules = MapArtRules.new()
	_expect(rules.concept_reference(2).ends_with("mission_02_fullbase_master_v1.png"), "mission two should point to the locked master art")
	_expect(not rules.has_enabled_layers(2), "mission two layered map should remain disabled until visual QA passes")
	_expect(rules.has_enabled_runtime_base(2), "mission two runtime base should be enabled as part of the current default formal map batch")
	var entry := rules.mission_entry(2)
	_expect(str(entry.get("redesign_status", "")) == "default_runtime_base_enabled", "mission two should register the default runtime-base state")
	_expect(str(entry.get("scaled_base", "")).ends_with("mission_02_fullbase_runtime_v1_704.png"), "mission two should register the locked runtime base")
	_expect(str(entry.get("alignment_check", "")).ends_with("mission_02_alignment_check_v2.png"), "mission two should register the updated alignment check")
	var layers := entry.get("layers", []) as Array
	_expect(layers.is_empty(), "mission two should not require auxiliary layers after the locked fullbase pass")

func _test_map_art_rules_register_mission_three_layered_candidate() -> void:
	var rules = MapArtRules.new()
	_expect(rules.concept_reference(3).ends_with("mission_03_fullbase_master_v1.png"), "mission three should point to the locked master v1")
	_expect(not rules.has_enabled_layers(3), "mission three should still use the runtime-base path instead of auxiliary layers")
	_expect(rules.has_enabled_runtime_base(3), "mission three runtime base should be enabled as part of the current default formal map batch")
	var entry := rules.mission_entry(3)
	_expect(str(entry.get("redesign_status", "")) == "default_runtime_base_enabled", "mission three should register the default runtime-base state")
	_expect(str(entry.get("scaled_base", "")).ends_with("mission_03_fullbase_runtime_v2_704.png"), "mission three should register the locked runtime base")
	_expect(str(entry.get("alignment_check", "")).ends_with("mission_03_alignment_check_v3.png"), "mission three should register the V3 alignment check")
	var layers := entry.get("layers", []) as Array
	_expect(layers.is_empty(), "mission three should not require auxiliary layers while the locked fullbase remains disabled for visual QA")

func _test_map_art_rules_register_mission_five_layered_candidate() -> void:
	var rules = MapArtRules.new()
	_expect(rules.concept_reference(5).ends_with("mission_05_fullbase_master_v1.png"), "mission five should point to the locked master v1")
	_expect(not rules.has_enabled_layers(5), "mission five should still use the runtime-base path instead of auxiliary layers")
	_expect(rules.has_enabled_runtime_base(5), "mission five runtime base should be enabled as part of the current default formal map batch")
	var entry := rules.mission_entry(5)
	_expect(str(entry.get("redesign_status", "")) == "default_runtime_base_enabled", "mission five should register the default runtime-base state")
	_expect(str(entry.get("scaled_base", "")).ends_with("mission_05_fullbase_runtime_v1_704.png"), "mission five should register the locked runtime base")
	_expect(str(entry.get("alignment_check", "")).ends_with("mission_05_alignment_check_v2.png"), "mission five should register the updated alignment check")
	var layers := entry.get("layers", []) as Array
	_expect(layers.is_empty(), "mission five should not require auxiliary layers after the locked fullbase pass")

func _test_map_art_rules_register_mission_six_layered_candidate() -> void:
	var rules = MapArtRules.new()
	_expect(rules.concept_reference(6).ends_with("mission_06_fullbase_master_v1.png"), "mission six should point to the locked master v1")
	_expect(not rules.has_enabled_layers(6), "mission six layered map should remain disabled until visual QA passes")
	_expect(rules.has_enabled_runtime_base(6), "mission six runtime base should be enabled as part of the current default formal map batch")
	var entry := rules.mission_entry(6)
	_expect(str(entry.get("redesign_status", "")) == "default_runtime_base_enabled", "mission six should register the default runtime-base state")
	_expect(str(entry.get("scaled_base", "")).ends_with("mission_06_fullbase_runtime_v1_704.png"), "mission six should register the locked runtime base")
	_expect(str(entry.get("alignment_check", "")).ends_with("mission_06_alignment_check_v2.png"), "mission six should register the updated alignment check")
	var layers := entry.get("layers", []) as Array
	_expect(layers.is_empty(), "mission six should not require auxiliary layers after the locked fullbase pass")

func _test_map_art_rules_register_mission_seven_layered_candidate() -> void:
	var rules = MapArtRules.new()
	_expect(rules.concept_reference(7).ends_with("mission_07_fullbase_master_v1.png"), "mission seven should point to the locked master v1")
	_expect(not rules.has_enabled_layers(7), "mission seven layered map should remain disabled until visual QA passes")
	_expect(rules.has_enabled_runtime_base(7), "mission seven runtime base should be enabled as part of the current default formal map batch")
	var entry := rules.mission_entry(7)
	_expect(str(entry.get("redesign_status", "")) == "default_runtime_base_enabled", "mission seven should register the default runtime-base state")
	_expect(str(entry.get("scaled_base", "")).ends_with("mission_07_fullbase_runtime_v1_704.png"), "mission seven should register the locked runtime base")
	_expect(str(entry.get("alignment_check", "")).ends_with("mission_07_alignment_check_v2.png"), "mission seven should register the updated alignment check")
	var layers := entry.get("layers", []) as Array
	_expect(layers.is_empty(), "mission seven should not require auxiliary layers after the locked fullbase pass")

func _test_map_art_rules_register_mission_eight_locked_candidate() -> void:
	var rules = MapArtRules.new()
	_expect(rules.concept_reference(8).ends_with("mission_08_fullbase_master_v1.png"), "mission eight should point to the locked master v1")
	_expect(not rules.has_enabled_layers(8), "mission eight should still use the runtime-base path instead of auxiliary layers")
	_expect(rules.has_enabled_runtime_base(8), "mission eight runtime base should be enabled as part of the current default formal map batch")
	var entry := rules.mission_entry(8)
	_expect(str(entry.get("redesign_status", "")) == "default_runtime_base_enabled", "mission eight should register the default runtime-base state")
	_expect(str(entry.get("visual_qc_recommendation", "")) == "enabled_as_default_formal_base", "mission eight should be marked as part of the default formal-base batch")
	_expect(str(entry.get("scaled_base", "")).ends_with("mission_08_fullbase_runtime_v1_704.png"), "mission eight should register the locked runtime base")
	_expect(str(entry.get("alignment_check", "")).ends_with("mission_08_alignment_check_v1.png"), "mission eight should register the V1 alignment check")
	var layers := entry.get("layers", []) as Array
	_expect(layers.is_empty(), "mission eight should not require auxiliary layers after the locked fullbase pass")

func _test_map_art_rules_register_mission_ten_candidate() -> void:
	var rules = MapArtRules.new()
	_expect(rules.concept_reference(10).ends_with("mission_10_fullbase_master_v1.png"), "mission ten should point to the locked master v1")
	_expect(not rules.has_enabled_layers(10), "mission ten should still use the runtime-base path instead of auxiliary layers")
	_expect(rules.has_enabled_runtime_base(10), "mission ten runtime base should be enabled as part of the current default formal map batch")
	var entry := rules.mission_entry(10)
	_expect(str(entry.get("redesign_status", "")) == "default_runtime_base_enabled", "mission ten should register the default runtime-base state")
	_expect(str(entry.get("visual_qc_recommendation", "")) == "enabled_as_default_formal_base", "mission ten should be marked as part of the default formal-base batch")
	_expect(str(entry.get("scaled_base", "")).ends_with("mission_10_fullbase_runtime_v1_704.png"), "mission ten should register the locked runtime base")
	_expect(str(entry.get("alignment_check", "")).ends_with("mission_10_alignment_check_v2.png"), "mission ten should register the V2 alignment check")
	var layers := entry.get("layers", []) as Array
	_expect(layers.is_empty(), "mission ten should not require auxiliary layers after the locked fullbase pass")

func _test_map_art_rules_register_mission_eleven_default_formal_base() -> void:
	var rules = MapArtRules.new()
	_expect(rules.concept_reference(11).ends_with("mission_11_fullbase_master_v1.png"), "mission eleven should point to the locked master v1")
	_expect(not rules.has_enabled_layers(11), "mission eleven should still use the runtime-base path instead of auxiliary layers")
	_expect(rules.has_enabled_runtime_base(11), "mission eleven runtime base should be enabled as part of the current default formal map batch")
	var entry := rules.mission_entry(11)
	_expect(str(entry.get("redesign_status", "")) == "default_runtime_base_enabled", "mission eleven should register the default runtime-base state")
	_expect(str(entry.get("visual_qc_recommendation", "")) == "enabled_as_default_formal_base", "mission eleven should be marked as part of the default formal-base batch")
	_expect(str(entry.get("scaled_base", "")).ends_with("mission_11_fullbase_runtime_v1_704.png"), "mission eleven should register the locked runtime base")
	_expect(str(entry.get("alignment_check", "")).ends_with("mission_11_alignment_check_v2.png"), "mission eleven should register the updated alignment check")
	var layers := entry.get("layers", []) as Array
	_expect(layers.is_empty(), "mission eleven should not require auxiliary layers after the locked fullbase pass")

func _test_map_art_rules_expose_project_version() -> void:
	var rules = MapArtRules.new()
	_expect(rules.has_method("project_version"), "map art rules should expose the project version from mission map layers")
	if rules.has_method("project_version"):
		_expect(rules.project_version() == "Prototype 2.14", "map art rules should read the current project version from mission map layers")

func _test_map_art_rules_expose_mission_season_prompts() -> void:
	var rules = MapArtRules.new()
	_expect(rules.season_id(1) == "late_summer", "mission one should use late summer")
	_expect(rules.season_id(2) == "early_autumn", "mission two should use early autumn")
	_expect(rules.season_id(3) == "early_autumn", "mission three should use early autumn")
	_expect(rules.season_id(5) == "late_autumn", "mission five should use late autumn")
	_expect(rules.season_id(6) == "rainy", "mission six should use rainy season")
	_expect(rules.season_id(7) == "winter", "mission seven should use winter")
	_expect(rules.season_id(8) == "late_autumn", "mission eight should use late autumn")
	_expect(rules.season_id(10) == "rainy", "mission ten should use rainy season")
	_expect(rules.season_id(11) == "rainy", "mission eleven should use rainy season")
	_expect(str(rules.season_profile(1).get("label", "")) == "夏末", "season profile should expose localized labels")
	_expect(rules.season_prompt_text(2).contains("初秋"), "season prompt should include the mission season label")
	_expect(rules.season_prompt_text(11).contains("水位上涨"), "rainy season prompt should include water and mud guidance")

func _test_map_art_rules_list_pending_visual_qc_missions() -> void:
	var rules = MapArtRules.new()
	var pending := rules.missions_pending_visual_qc()
	_expect(pending.is_empty(), "map art rules should no longer list any pending visual QA map after mission eleven joins the default formal batch")
	_expect(rules.visual_qc_recommendation(2) == "enabled_as_default_formal_base", "mission two should be marked as part of the default formal-base batch")
	_expect(rules.visual_qc_recommendation(3) == "enabled_as_default_formal_base", "mission three should be marked as part of the default formal-base batch")
	_expect(rules.visual_qc_recommendation(6) == "enabled_as_default_formal_base", "mission six should be marked as part of the default formal-base batch")
	_expect(rules.visual_qc_recommendation(7) == "enabled_as_default_formal_base", "mission seven should be marked as part of the default formal-base batch")
	_expect(rules.visual_qc_recommendation(8) == "enabled_as_default_formal_base", "mission eight should be marked as part of the default formal-base batch")
	_expect(rules.visual_qc_recommendation(10) == "enabled_as_default_formal_base", "mission ten should be marked as part of the default formal-base batch")
	_expect(rules.visual_qc_recommendation(11) == "enabled_as_default_formal_base", "mission eleven should be marked as part of the default formal-base batch")
	_expect(rules.missions_ready_to_enable().is_empty(), "map art rules should no longer expose any ready-to-enable pending QA map")
	_expect(rules.missions_default_formal_bases() == [2, 3, 5, 6, 7, 8, 10, 11], "map art rules should expose the missions currently using the default formal runtime-base route")

func _test_map_art_rules_contracts_default_formal_bases_to_terrain_specs() -> void:
	var art_rules = MapArtRules.new()
	_expect(
		art_rules.has_method("default_formal_terrain_contract_report"),
		"map art rules should expose a terrain contract report for default formal bases"
	)
	if not art_rules.has_method("default_formal_terrain_contract_report"):
		return
	var mission_rules = MissionRules.new()
	var terrain_specs := {}
	for mission_id in range(1, mission_rules.max_mission_id() + 1):
		terrain_specs[mission_id] = mission_rules.get_terrain_spec(mission_id)
	var report: Dictionary = art_rules.default_formal_terrain_contract_report(
		terrain_specs,
		Vector2i(22, 18),
		TerrainRules.TERRAIN_NAME_TO_ID.keys()
	)
	var mission_reports := report.get("mission_reports", {}) as Dictionary
	var mission_two_report := mission_reports.get(2, {}) as Dictionary
	var mission_five_report := mission_reports.get(5, {}) as Dictionary
	var mission_six_report := mission_reports.get(6, {}) as Dictionary
	var mission_seven_report := mission_reports.get(7, {}) as Dictionary
	var mission_eight_report := mission_reports.get(8, {}) as Dictionary
	var mission_ten_report := mission_reports.get(10, {}) as Dictionary
	var mission_eleven_report := mission_reports.get(11, {}) as Dictionary
	var mission_two_anchors := mission_two_report.get("anchor_terrain_report", {}) as Dictionary
	var mission_five_anchors := mission_five_report.get("anchor_terrain_report", {}) as Dictionary
	var mission_five_histogram := mission_five_report.get("effective_terrain_histogram", {}) as Dictionary
	var mission_six_anchors := mission_six_report.get("anchor_terrain_report", {}) as Dictionary
	var mission_six_histogram := mission_six_report.get("effective_terrain_histogram", {}) as Dictionary
	var mission_seven_anchors := mission_seven_report.get("anchor_terrain_report", {}) as Dictionary
	var mission_eight_anchors := mission_eight_report.get("anchor_terrain_report", {}) as Dictionary
	var mission_ten_anchors := mission_ten_report.get("anchor_terrain_report", {}) as Dictionary
	var mission_eleven_anchors := mission_eleven_report.get("anchor_terrain_report", {}) as Dictionary

	_expect(bool(report["success"]), "default formal runtime bases should be tied to valid terrain specs")
	_expect(report["checked_missions"] == [2, 3, 5, 6, 7, 8, 10, 11], "terrain contract should cover the current default formal map batch")
	_expect((report["failed_missions"] as Array).is_empty(), "terrain contract should not report failed default formal maps")
	_expect(str(report["message"]).contains("地图-地形合同"), "terrain contract should explain that map art and terrain rules are linked")
	_expect((mission_two_report.get("failed_anchor_names", []) as Array).is_empty(), "mission two contract should keep its flag anchors on valid terrain identities")
	_expect(str((mission_two_anchors.get("player_flag_cell", {}) as Dictionary).get("terrain_name", "")) == "village", "mission two blue flag should stay on village terrain")
	_expect(str((mission_two_anchors.get("enemy_flag_cell", {}) as Dictionary).get("terrain_name", "")) == "village", "mission two red flag should stay on village terrain")
	_expect((mission_five_report.get("missing_effective_terrain_names", []) as Array).is_empty(), "mission five contract should ensure every declared terrain appears in the final logic grid")
	_expect((mission_five_report.get("failed_turn_event_link_ids", []) as Array).is_empty(), "mission five contract should keep turn dialogue linked to its event anchors")
	_expect((mission_five_report.get("failed_hint_link_keys", []) as Array).is_empty(), "mission five contract should keep mission hints linked to warehouse anchors")
	_expect(mission_five_report.has("blocked_unit_names"), "mission five contract should expose blocked opening-unit diagnostics")
	if mission_five_report.has("blocked_unit_names"):
		_expect((mission_five_report["blocked_unit_names"] as Array).is_empty(), "mission five contract should keep opening units off blocked terrain")
	_expect(mission_five_report.has("blocked_runtime_point_names"), "mission five contract should expose runtime anchor diagnostics")
	if mission_five_report.has("blocked_runtime_point_names"):
		_expect((mission_five_report["blocked_runtime_point_names"] as Array).is_empty(), "mission five contract should keep reserve and cursor anchors off blocked terrain")
	_expect((mission_five_report.get("failed_anchor_names", []) as Array).is_empty(), "mission five contract should keep gate-and-yard event anchors on valid terrain identities")
	_expect(str((mission_five_anchors.get("granary_gate_cell", {}) as Dictionary).get("terrain_name", "")) == "road", "mission five granary gate anchor should stay on road terrain")
	_expect(str((mission_five_anchors.get("drying_yard_cell", {}) as Dictionary).get("terrain_name", "")) == "road", "mission five drying-yard anchor should stay on road terrain")
	_expect(str((mission_five_anchors.get("granary_inner_cell", {}) as Dictionary).get("terrain_name", "")) == "village", "mission five warehouse-inner anchor should stay on village terrain")
	_expect(int(mission_five_histogram.get("obstacle", 0)) > 0, "mission five contract should expose effective obstacle cells")
	_expect(int(mission_six_report.get("layer_count", 0)) == 4, "mission six contract should count the current terrain layers")
	_expect((mission_six_report.get("terrain_names", []) as Array).has("water"), "mission six contract should expose water as a logic terrain")
	_expect(mission_six_report.has("blocked_unit_names"), "mission six contract should expose blocked opening-unit diagnostics")
	if mission_six_report.has("blocked_unit_names"):
		_expect((mission_six_report["blocked_unit_names"] as Array).is_empty(), "mission six contract should keep opening units off blocked terrain")
	_expect(mission_six_report.has("blocked_runtime_point_names"), "mission six contract should expose runtime anchor diagnostics")
	if mission_six_report.has("blocked_runtime_point_names"):
		_expect((mission_six_report["blocked_runtime_point_names"] as Array).is_empty(), "mission six contract should keep reserve and cursor anchors off blocked terrain")
	_expect((mission_six_report.get("failed_turn_event_link_ids", []) as Array).is_empty(), "mission six contract should keep turn dialogue linked to crossing anchors")
	_expect((mission_six_report.get("failed_hint_link_keys", []) as Array).is_empty(), "mission six contract should keep mission hints linked to crossing anchors")
	_expect((mission_six_report.get("failed_anchor_names", []) as Array).is_empty(), "mission six contract should keep crossing event anchors on valid terrain identities")
	_expect(str((mission_six_anchors.get("bridgehead_cell", {}) as Dictionary).get("terrain_name", "")) == "road", "mission six bridgehead anchor should stay on road terrain")
	_expect(str((mission_six_anchors.get("shallows_crossing_cell", {}) as Dictionary).get("terrain_name", "")) == "road", "mission six shallows crossing anchor should stay on road terrain")
	_expect(str((mission_six_anchors.get("opposite_wharf_cell", {}) as Dictionary).get("terrain_name", "")) == "road", "mission six opposite wharf anchor should stay on road terrain")
	_expect(mission_seven_report.has("blocked_unit_names"), "mission seven contract should expose blocked opening-unit diagnostics")
	if mission_seven_report.has("blocked_unit_names"):
		_expect((mission_seven_report["blocked_unit_names"] as Array).is_empty(), "mission seven contract should keep wallhead opening units on standable terrain")
	_expect(mission_seven_report.has("blocked_runtime_point_names"), "mission seven contract should expose runtime anchor diagnostics")
	if mission_seven_report.has("blocked_runtime_point_names"):
		_expect((mission_seven_report["blocked_runtime_point_names"] as Array).is_empty(), "mission seven contract should keep reserve and cursor anchors off blocked terrain")
	_expect((mission_seven_report.get("failed_turn_event_link_ids", []) as Array).is_empty(), "mission seven contract should keep turn dialogue linked to siege anchors")
	_expect((mission_seven_report.get("failed_hint_link_keys", []) as Array).is_empty(), "mission seven contract should keep mission hints linked to siege anchors")
	_expect((mission_seven_report.get("failed_anchor_names", []) as Array).is_empty(), "mission seven contract should keep wallhead and gate event anchors on valid terrain identities")
	_expect(str((mission_seven_anchors.get("wallhead_upper_cell", {}) as Dictionary).get("terrain_name", "")) == "road", "mission seven upper wallhead anchor should stay on road terrain")
	_expect(str((mission_seven_anchors.get("gate_lane_cell", {}) as Dictionary).get("terrain_name", "")) == "road", "mission seven gate lane anchor should stay on road terrain")
	_expect(str((mission_seven_anchors.get("wallhead_lower_cell", {}) as Dictionary).get("terrain_name", "")) == "road", "mission seven lower wallhead anchor should stay on road terrain")
	_expect((mission_eight_report.get("failed_anchor_names", []) as Array).is_empty(), "mission eight contract should keep city-order event anchors on valid terrain identities")
	_expect((mission_eight_report.get("failed_turn_event_link_ids", []) as Array).is_empty(), "mission eight contract should keep turn dialogue linked to city-order anchors")
	_expect((mission_eight_report.get("failed_hint_link_keys", []) as Array).is_empty(), "mission eight contract should keep mission hints linked to city-order anchors")
	_expect(str((mission_eight_anchors.get("main_street_cell", {}) as Dictionary).get("terrain_name", "")) == "road", "mission eight main street anchor should stay on road terrain")
	_expect(str((mission_eight_anchors.get("yamen_front_cell", {}) as Dictionary).get("terrain_name", "")) == "road", "mission eight yamen-front anchor should stay on road terrain")
	_expect(str((mission_eight_anchors.get("residential_order_cell", {}) as Dictionary).get("terrain_name", "")) == "village", "mission eight residential-order anchor should stay on village terrain")
	_expect(int(mission_six_histogram.get("water", 0)) > 0, "mission six contract should expose effective water cells")
	_expect(int(mission_six_histogram.get("road", 0)) > 0, "mission six contract should expose effective road cells")
	_expect(int(mission_six_histogram.get("village", 0)) > 0, "mission six contract should expose effective village cells")
	_expect((mission_ten_report.get("failed_anchor_names", []) as Array).is_empty(), "mission ten contract should keep Longwan event anchors on valid terrain identities")
	_expect((mission_ten_report.get("failed_turn_event_link_ids", []) as Array).is_empty(), "mission ten contract should keep turn dialogue linked to Longwan anchors")
	_expect((mission_ten_report.get("failed_hint_link_keys", []) as Array).is_empty(), "mission ten contract should keep mission hints linked to Longwan anchors")
	_expect(str((mission_ten_anchors.get("bay_waterline_cell", {}) as Dictionary).get("terrain_name", "")) == "water", "mission ten bay waterline anchor should stay on water terrain")
	_expect(str((mission_ten_anchors.get("ambush_woods_cell", {}) as Dictionary).get("terrain_name", "")) == "forest", "mission ten ambush-woods anchor should stay on forest terrain")
	_expect(str((mission_ten_anchors.get("cutoff_lane_cell", {}) as Dictionary).get("terrain_name", "")) == "road", "mission ten cutoff lane anchor should stay on road terrain")
	_expect((mission_eleven_report.get("failed_anchor_names", []) as Array).is_empty(), "mission eleven contract should keep its defense anchors on valid terrain identities")
	_expect(mission_eleven_report.has("blocked_unit_names"), "mission eleven contract should expose blocked opening-unit diagnostics")
	if mission_eleven_report.has("blocked_unit_names"):
		_expect((mission_eleven_report["blocked_unit_names"] as Array).is_empty(), "mission eleven contract should keep opening units off blocked terrain")
	_expect(mission_eleven_report.has("blocked_runtime_point_names"), "mission eleven contract should expose runtime anchor diagnostics")
	if mission_eleven_report.has("blocked_runtime_point_names"):
		_expect((mission_eleven_report["blocked_runtime_point_names"] as Array).is_empty(), "mission eleven contract should keep reserve and cursor anchors off blocked terrain")
	_expect((mission_eleven_report.get("failed_turn_event_link_ids", []) as Array).is_empty(), "mission eleven contract should keep turn dialogue linked to Hongdu anchors")
	_expect((mission_eleven_report.get("failed_hint_link_keys", []) as Array).is_empty(), "mission eleven contract should keep mission hints linked to Hongdu anchors")
	_expect(str((mission_eleven_anchors.get("player_flag_cell", {}) as Dictionary).get("terrain_name", "")) == "village", "mission eleven blue flag should stay on village terrain")
	_expect(str((mission_eleven_anchors.get("enemy_flag_cell", {}) as Dictionary).get("terrain_name", "")) == "road", "mission eleven pressure anchor should stay on road terrain")
	_expect(str((mission_eleven_anchors.get("bridge_choke_cell", {}) as Dictionary).get("terrain_name", "")) == "road", "mission eleven bridge choke anchor should stay on road terrain")
	_expect(str((mission_eleven_anchors.get("bridge_front_pressure_cell", {}) as Dictionary).get("terrain_name", "")) == "grass", "mission eleven bridge-front pressure anchor should stay on standable grass")
	_expect(str((mission_eleven_anchors.get("east_pressure_lane_cell", {}) as Dictionary).get("terrain_name", "")) == "road", "mission eleven east pressure lane anchor should stay on road terrain")
	_expect(str(mission_six_report.get("scaled_base", "")).ends_with("mission_06_fullbase_runtime_v1_704.png"), "mission six contract should bind the runtime base path")
	_expect(str(mission_six_report.get("alignment_check", "")).ends_with("mission_06_alignment_check_v2.png"), "mission six contract should bind the alignment proof path")

func _test_map_art_rules_contract_tracks_reinforcement_escape_and_cursor_points() -> void:
	var art_rules = MapArtRules.new()
	var mission_rules = MissionRules.new()
	var report: Dictionary = art_rules.terrain_contract_report(
		1,
		mission_rules.get_terrain_spec(1),
		Vector2i(22, 18),
		TerrainRules.TERRAIN_NAME_TO_ID.keys()
	)
	_expect(report.has("blocked_runtime_point_names"), "mission one contract should expose runtime anchor diagnostics")
	if report.has("blocked_runtime_point_names"):
		_expect((report["blocked_runtime_point_names"] as Array).is_empty(), "mission one contract should keep reinforcement, evacuation, and cursor anchors off blocked terrain")
	_expect(report.has("runtime_point_report"), "mission one contract should describe runtime anchor terrain details")
	var runtime_point_report := report.get("runtime_point_report", {}) as Dictionary
	_expect(runtime_point_report.has("cursor_cell"), "mission one runtime anchor report should include cursor cell")
	_expect(runtime_point_report.has("evacuation_cell"), "mission one runtime anchor report should include evacuation cell")
	_expect(runtime_point_report.has("reinforcement_points"), "mission one runtime anchor report should include reinforcement spawn cells")
	var cursor_report := runtime_point_report.get("cursor_cell", {}) as Dictionary
	var evacuation_report := runtime_point_report.get("evacuation_cell", {}) as Dictionary
	_expect(str(cursor_report.get("terrain_name", "")) == "grass", "mission one cursor anchor should stay on standable grass")
	_expect(str(evacuation_report.get("terrain_name", "")) == "road", "mission one evacuation anchor should stay on road terrain")
	var reinforcement_points := runtime_point_report.get("reinforcement_points", []) as Array
	_expect(reinforcement_points.size() == 3, "mission one runtime anchor report should cover all reinforcement spawn units")
	for point_entry in reinforcement_points:
		var point_dict := point_entry as Dictionary
		_expect(bool(point_dict.get("success", false)), "mission one reinforcement spawn cells should remain standable for their unit profiles")

func _test_map_art_rules_contract_tracks_early_formal_base_anchor_links() -> void:
	var art_rules = MapArtRules.new()
	var mission_rules = MissionRules.new()

	var mission_two_report: Dictionary = art_rules.terrain_contract_report(
		2,
		mission_rules.get_terrain_spec(2),
		Vector2i(22, 18),
		TerrainRules.TERRAIN_NAME_TO_ID.keys()
	)
	_expect(mission_two_report.has("turn_event_anchor_report"), "mission two contract should describe turn-event anchor links")
	_expect(mission_two_report.has("hint_anchor_report"), "mission two contract should describe hint-anchor links")
	_expect(mission_two_report.has("setup_text_anchor_report"), "mission two contract should describe setup-text anchor links")
	var mission_two_turn_event_report := mission_two_report.get("turn_event_anchor_report", {}) as Dictionary
	var mission_two_hint_report := mission_two_report.get("hint_anchor_report", {}) as Dictionary
	var mission_two_setup_text_report := mission_two_report.get("setup_text_anchor_report", {}) as Dictionary
	var mission_two_turn_two := mission_two_turn_event_report.get("m2_turn_2_flag_pressure", {}) as Dictionary
	var mission_two_threat_turn_one := (mission_two_hint_report.get("threat_forecast", {}) as Dictionary).get("1", {}) as Dictionary
	var mission_two_opening_report := mission_two_setup_text_report.get("opening_log", {}) as Dictionary
	_expect((mission_two_report.get("failed_turn_event_link_ids", []) as Array).is_empty(), "mission two contract should keep early turn dialogue linked to existing anchors")
	_expect((mission_two_report.get("failed_hint_link_keys", []) as Array).is_empty(), "mission two contract should keep early threat and camp hints linked to existing anchors")
	_expect((mission_two_report.get("failed_setup_text_link_keys", []) as Array).is_empty(), "mission two contract should keep opening text linked to existing anchors")
	_expect((mission_two_turn_two.get("anchor_names", []) as Array) == ["player_flag_cell", "camp_gate_cell", "forest_flank_cell"], "mission two turn-event anchor report should keep flag, gate, and forest flank tied together")
	_expect((mission_two_threat_turn_one.get("anchor_names", []) as Array) == ["player_flag_cell", "camp_gate_cell", "forest_flank_cell"], "mission two hint-anchor report should keep the first warning tied to flag, gate, and flank anchors")
	_expect((mission_two_opening_report.get("anchor_names", []) as Array) == ["player_flag_cell", "camp_gate_cell", "forest_flank_cell", "supply_wagon_cell"], "mission two opening-log anchor report should keep the camp-heart setup tied to flag, gate, flank, and wagon anchors")
	_expect((mission_two_opening_report.get("missing_anchor_names", []) as Array).is_empty(), "mission two opening-log anchor report should not lose any anchor names")
	_expect(bool(mission_two_opening_report.get("success", false)), "mission two opening-log anchor report should mark valid links as successful")

	var mission_three_report: Dictionary = art_rules.terrain_contract_report(
		3,
		mission_rules.get_terrain_spec(3),
		Vector2i(22, 18),
		TerrainRules.TERRAIN_NAME_TO_ID.keys()
	)
	_expect(mission_three_report.has("turn_event_anchor_report"), "mission three contract should describe turn-event anchor links")
	_expect(mission_three_report.has("hint_anchor_report"), "mission three contract should describe hint-anchor links")
	_expect(mission_three_report.has("setup_text_anchor_report"), "mission three contract should describe setup-text anchor links")
	var mission_three_turn_event_report := mission_three_report.get("turn_event_anchor_report", {}) as Dictionary
	var mission_three_hint_report := mission_three_report.get("hint_anchor_report", {}) as Dictionary
	var mission_three_setup_text_report := mission_three_report.get("setup_text_anchor_report", {}) as Dictionary
	var mission_three_turn_two := mission_three_turn_event_report.get("m3_turn_2_new_generals", {}) as Dictionary
	var mission_three_threat_turn_one := (mission_three_hint_report.get("threat_forecast", {}) as Dictionary).get("1", {}) as Dictionary
	var mission_three_status_report := mission_three_setup_text_report.get("status_text", {}) as Dictionary
	_expect((mission_three_report.get("failed_turn_event_link_ids", []) as Array).is_empty(), "mission three contract should keep drill-ground turn dialogue linked to existing anchors")
	_expect((mission_three_report.get("failed_hint_link_keys", []) as Array).is_empty(), "mission three contract should keep drill-ground hints linked to existing anchors")
	_expect((mission_three_report.get("failed_setup_text_link_keys", []) as Array).is_empty(), "mission three contract should keep setup text linked to existing anchors")
	_expect((mission_three_turn_two.get("anchor_names", []) as Array) == ["vanguard_break_cell", "central_line_cell", "left_wing_cell", "right_wing_cell"], "mission three turn-event anchor report should keep the breakthrough and both wings tied together")
	_expect((mission_three_threat_turn_one.get("anchor_names", []) as Array) == ["vanguard_break_cell", "central_line_cell", "command_post_cell"], "mission three hint-anchor report should keep the first warning tied to breakthrough, center, and command anchors")
	_expect((mission_three_status_report.get("anchor_names", []) as Array) == ["vanguard_break_cell", "central_line_cell", "left_wing_cell", "right_wing_cell", "command_post_cell"], "mission three status-text anchor report should keep formation and command anchors together")
	_expect((mission_three_status_report.get("missing_anchor_names", []) as Array).is_empty(), "mission three status-text anchor report should not lose any anchor names")
	_expect(bool(mission_three_status_report.get("success", false)), "mission three status-text anchor report should mark valid links as successful")

func _test_map_art_rules_contract_tracks_defense_anchor_links() -> void:
	var art_rules = MapArtRules.new()
	var mission_rules = MissionRules.new()

	var mission_four_report: Dictionary = art_rules.terrain_contract_report(
		4,
		mission_rules.get_terrain_spec(4),
		Vector2i(22, 18),
		TerrainRules.TERRAIN_NAME_TO_ID.keys()
	)
	var mission_four_turn_report := mission_four_report.get("turn_event_anchor_report", {}) as Dictionary
	var mission_four_hint_report := mission_four_report.get("hint_anchor_report", {}) as Dictionary
	var mission_four_setup_report := mission_four_report.get("setup_text_anchor_report", {}) as Dictionary
	var mission_four_hold_gate := mission_four_turn_report.get("m4_turn_3_hold_gate", {}) as Dictionary
	var mission_four_threat_turn_one := (mission_four_hint_report.get("threat_forecast", {}) as Dictionary).get("1", {}) as Dictionary
	var mission_four_status_report := mission_four_setup_report.get("status_text", {}) as Dictionary
	_expect((mission_four_report.get("failed_turn_event_link_ids", []) as Array).is_empty(), "mission four contract should keep gate-defense turn dialogue linked to existing anchors")
	_expect((mission_four_report.get("failed_hint_link_keys", []) as Array).is_empty(), "mission four contract should keep gate-defense hints linked to existing anchors")
	_expect((mission_four_report.get("failed_setup_text_link_keys", []) as Array).is_empty(), "mission four contract should keep gate-defense setup text linked to existing anchors")
	_expect((mission_four_hold_gate.get("anchor_names", []) as Array) == ["gate_tower_cell", "riverbank_lane_cell", "player_flag_cell"], "mission four turn-event anchor report should keep gate tower, riverbank, and blue-flag anchors together")
	_expect((mission_four_threat_turn_one.get("anchor_names", []) as Array) == ["gate_tower_cell", "riverbank_lane_cell", "player_flag_cell"], "mission four hint-anchor report should keep the first warning tied to gate, riverbank, and blue flag")
	_expect((mission_four_status_report.get("anchor_names", []) as Array) == ["gate_tower_cell", "riverbank_lane_cell", "player_flag_cell"], "mission four status-text anchor report should keep the defense summary tied to gate, riverbank, and blue flag")
	_expect(bool(mission_four_status_report.get("success", false)), "mission four status-text anchor report should mark valid links as successful")

	var mission_nine_report: Dictionary = art_rules.terrain_contract_report(
		9,
		mission_rules.get_terrain_spec(9),
		Vector2i(22, 18),
		TerrainRules.TERRAIN_NAME_TO_ID.keys()
	)
	var mission_nine_turn_report := mission_nine_report.get("turn_event_anchor_report", {}) as Dictionary
	var mission_nine_hint_report := mission_nine_report.get("hint_anchor_report", {}) as Dictionary
	var mission_nine_setup_report := mission_nine_report.get("setup_text_anchor_report", {}) as Dictionary
	var mission_nine_hold_yamen := mission_nine_turn_report.get("m9_turn_2_hold_yamen", {}) as Dictionary
	var mission_nine_threat_turn_one := (mission_nine_hint_report.get("threat_forecast", {}) as Dictionary).get("1", {}) as Dictionary
	var mission_nine_opening_report := mission_nine_setup_report.get("opening_log", {}) as Dictionary
	_expect((mission_nine_report.get("failed_turn_event_link_ids", []) as Array).is_empty(), "mission nine contract should keep discipline-defense turn dialogue linked to existing anchors")
	_expect((mission_nine_report.get("failed_hint_link_keys", []) as Array).is_empty(), "mission nine contract should keep discipline-defense hints linked to existing anchors")
	_expect((mission_nine_report.get("failed_setup_text_link_keys", []) as Array).is_empty(), "mission nine contract should keep discipline-defense setup text linked to existing anchors")
	_expect((mission_nine_hold_yamen.get("anchor_names", []) as Array) == ["player_flag_cell", "drill_ground_cell", "command_axis_cell", "barracks_cell"], "mission nine turn-event anchor report should keep blue flag, drill ground, axis, and barracks anchors together")
	_expect((mission_nine_threat_turn_one.get("anchor_names", []) as Array) == ["player_flag_cell", "command_axis_cell", "drill_ground_cell"], "mission nine hint-anchor report should keep the first warning tied to blue flag, command axis, and drill ground")
	_expect((mission_nine_opening_report.get("anchor_names", []) as Array) == ["player_flag_cell", "command_axis_cell", "drill_ground_cell", "barracks_cell"], "mission nine opening-log anchor report should keep the discipline setup tied to blue flag, axis, drill ground, and barracks anchors")
	_expect(bool(mission_nine_opening_report.get("success", false)), "mission nine opening-log anchor report should mark valid links as successful")

func _test_map_art_rules_contract_tracks_late_campaign_anchor_links() -> void:
	var art_rules = MapArtRules.new()
	var mission_rules = MissionRules.new()

	var mission_twelve_report: Dictionary = art_rules.terrain_contract_report(
		12,
		mission_rules.get_terrain_spec(12),
		Vector2i(22, 18),
		TerrainRules.TERRAIN_NAME_TO_ID.keys()
	)
	var mission_twelve_turn_report := mission_twelve_report.get("turn_event_anchor_report", {}) as Dictionary
	var mission_twelve_hint_report := mission_twelve_report.get("hint_anchor_report", {}) as Dictionary
	var mission_twelve_setup_report := mission_twelve_report.get("setup_text_anchor_report", {}) as Dictionary
	var mission_twelve_result_report := mission_twelve_report.get("result_dialogue_anchor_report", {}) as Dictionary
	var mission_twelve_lock_flagship := mission_twelve_turn_report.get("m12_turn_3_lock_the_flagship", {}) as Dictionary
	var mission_twelve_threat_turn_one := (mission_twelve_hint_report.get("threat_forecast", {}) as Dictionary).get("1", {}) as Dictionary
	var mission_twelve_status_report := mission_twelve_setup_report.get("status_text", {}) as Dictionary
	var mission_twelve_result_victory := mission_twelve_result_report.get("victory", {}) as Dictionary
	_expect((mission_twelve_report.get("failed_turn_event_link_ids", []) as Array).is_empty(), "mission twelve contract should keep lake-battle turn dialogue linked to existing anchors")
	_expect((mission_twelve_report.get("failed_hint_link_keys", []) as Array).is_empty(), "mission twelve contract should keep lake-battle hints linked to existing anchors")
	_expect((mission_twelve_report.get("failed_setup_text_link_keys", []) as Array).is_empty(), "mission twelve contract should keep lake-battle setup text linked to existing anchors")
	_expect((mission_twelve_report.get("failed_result_dialogue_link_keys", []) as Array).is_empty(), "mission twelve contract should keep lake-battle result dialogue linked to existing anchors")
	_expect((mission_twelve_lock_flagship.get("anchor_names", []) as Array) == ["side_waterlane_cell", "outer_ring_ship_cell", "flagship_front_cell"], "mission twelve turn-event anchor report should keep side waterlane, outer ring, and flagship front anchors together")
	_expect((mission_twelve_threat_turn_one.get("anchor_names", []) as Array) == ["side_waterlane_cell", "flagship_front_cell", "outer_ring_ship_cell"], "mission twelve hint-anchor report should keep the first warning tied to side waterlane, flagship front, and outer ring anchors")
	_expect((mission_twelve_status_report.get("anchor_names", []) as Array) == ["side_waterlane_cell", "flagship_front_cell", "outer_ring_ship_cell"], "mission twelve status-text anchor report should keep the lake-battle summary tied to side waterlane, flagship front, and outer ring anchors")
	_expect((mission_twelve_result_victory.get("anchor_names", []) as Array) == ["flagship_front_cell", "side_waterlane_cell", "outer_ring_ship_cell"], "mission twelve victory result-dialogue anchor report should keep flagship, side waterlane, and outer ring anchors")
	_expect(bool(mission_twelve_status_report.get("success", false)), "mission twelve status-text anchor report should mark valid links as successful")

	var mission_thirteen_report: Dictionary = art_rules.terrain_contract_report(
		13,
		mission_rules.get_terrain_spec(13),
		Vector2i(22, 18),
		TerrainRules.TERRAIN_NAME_TO_ID.keys()
	)
	var mission_thirteen_turn_report := mission_thirteen_report.get("turn_event_anchor_report", {}) as Dictionary
	var mission_thirteen_hint_report := mission_thirteen_report.get("hint_anchor_report", {}) as Dictionary
	var mission_thirteen_setup_report := mission_thirteen_report.get("setup_text_anchor_report", {}) as Dictionary
	var mission_thirteen_result_report := mission_thirteen_report.get("result_dialogue_anchor_report", {}) as Dictionary
	var mission_thirteen_inner_wall := mission_thirteen_turn_report.get("m13_turn_4_inner_wall", {}) as Dictionary
	var mission_thirteen_threat_turn_one := (mission_thirteen_hint_report.get("threat_forecast", {}) as Dictionary).get("1", {}) as Dictionary
	var mission_thirteen_opening_report := mission_thirteen_setup_report.get("opening_log", {}) as Dictionary
	var mission_thirteen_result_defeat := mission_thirteen_result_report.get("defeat", {}) as Dictionary
	_expect((mission_thirteen_report.get("failed_turn_event_link_ids", []) as Array).is_empty(), "mission thirteen contract should keep siege turn dialogue linked to existing anchors")
	_expect((mission_thirteen_report.get("failed_hint_link_keys", []) as Array).is_empty(), "mission thirteen contract should keep siege hints linked to existing anchors")
	_expect((mission_thirteen_report.get("failed_setup_text_link_keys", []) as Array).is_empty(), "mission thirteen contract should keep siege setup text linked to existing anchors")
	_expect((mission_thirteen_report.get("failed_result_dialogue_link_keys", []) as Array).is_empty(), "mission thirteen contract should keep siege result dialogue linked to existing anchors")
	_expect((mission_thirteen_inner_wall.get("anchor_names", []) as Array) == ["main_street_cell", "inner_wall_cell", "enemy_flag_cell"], "mission thirteen turn-event anchor report should keep main street, inner wall, and yamen front anchors together")
	_expect((mission_thirteen_threat_turn_one.get("anchor_names", []) as Array) == ["gate_entry_cell", "main_street_cell"], "mission thirteen hint-anchor report should keep the first warning tied to gate entry and main street anchors")
	_expect((mission_thirteen_opening_report.get("anchor_names", []) as Array) == ["gate_entry_cell", "main_street_cell", "side_lane_cell"], "mission thirteen opening-log anchor report should keep the siege setup tied to gate entry, main street, and side-lane anchors")
	_expect((mission_thirteen_result_defeat.get("anchor_names", []) as Array) == ["gate_entry_cell", "main_street_cell", "side_lane_cell"], "mission thirteen defeat result-dialogue anchor report should keep gate entry, main street, and side-lane anchors")
	_expect(bool(mission_thirteen_opening_report.get("success", false)), "mission thirteen opening-log anchor report should mark valid links as successful")

	var mission_fourteen_report: Dictionary = art_rules.terrain_contract_report(
		14,
		mission_rules.get_terrain_spec(14),
		Vector2i(22, 18),
		TerrainRules.TERRAIN_NAME_TO_ID.keys()
	)
	var mission_fourteen_turn_report := mission_fourteen_report.get("turn_event_anchor_report", {}) as Dictionary
	var mission_fourteen_hint_report := mission_fourteen_report.get("hint_anchor_report", {}) as Dictionary
	var mission_fourteen_setup_report := mission_fourteen_report.get("setup_text_anchor_report", {}) as Dictionary
	var mission_fourteen_result_report := mission_fourteen_report.get("result_dialogue_anchor_report", {}) as Dictionary
	var mission_fourteen_cavalry_flank := mission_fourteen_turn_report.get("m14_turn_2_cavalry_flank", {}) as Dictionary
	var mission_fourteen_threat_turn_one := (mission_fourteen_hint_report.get("threat_forecast", {}) as Dictionary).get("1", {}) as Dictionary
	var mission_fourteen_status_report := mission_fourteen_setup_report.get("status_text", {}) as Dictionary
	var mission_fourteen_result_victory := mission_fourteen_result_report.get("victory", {}) as Dictionary
	_expect((mission_fourteen_report.get("failed_turn_event_link_ids", []) as Array).is_empty(), "mission fourteen contract should keep northern-expedition turn dialogue linked to existing anchors")
	_expect((mission_fourteen_report.get("failed_hint_link_keys", []) as Array).is_empty(), "mission fourteen contract should keep northern-expedition hints linked to existing anchors")
	_expect((mission_fourteen_report.get("failed_setup_text_link_keys", []) as Array).is_empty(), "mission fourteen contract should keep northern-expedition setup text linked to existing anchors")
	_expect((mission_fourteen_report.get("failed_result_dialogue_link_keys", []) as Array).is_empty(), "mission fourteen contract should keep northern-expedition result dialogue linked to existing anchors")
	_expect((mission_fourteen_cavalry_flank.get("anchor_names", []) as Array) == ["left_flank_cell", "right_flank_cell", "river_line_cell"], "mission fourteen turn-event anchor report should keep both flanks and the river line tied together")
	_expect((mission_fourteen_threat_turn_one.get("anchor_names", []) as Array) == ["left_flank_cell", "right_flank_cell", "river_line_cell"], "mission fourteen hint-anchor report should keep the first warning tied to both flanks and the river line")
	_expect((mission_fourteen_status_report.get("anchor_names", []) as Array) == ["river_line_cell", "left_flank_cell", "right_flank_cell"], "mission fourteen status-text anchor report should keep the river-line summary tied to river and flank anchors")
	_expect((mission_fourteen_result_victory.get("anchor_names", []) as Array) == ["river_line_cell", "central_crossing_cell", "left_flank_cell", "right_flank_cell"], "mission fourteen victory result-dialogue anchor report should keep river line, crossing, and flank anchors")
	_expect(bool(mission_fourteen_status_report.get("success", false)), "mission fourteen status-text anchor report should mark valid links as successful")

	var mission_fifteen_report: Dictionary = art_rules.terrain_contract_report(
		15,
		mission_rules.get_terrain_spec(15),
		Vector2i(22, 18),
		TerrainRules.TERRAIN_NAME_TO_ID.keys()
	)
	var mission_fifteen_turn_report := mission_fifteen_report.get("turn_event_anchor_report", {}) as Dictionary
	var mission_fifteen_hint_report := mission_fifteen_report.get("hint_anchor_report", {}) as Dictionary
	var mission_fifteen_setup_report := mission_fifteen_report.get("setup_text_anchor_report", {}) as Dictionary
	var mission_fifteen_result_report := mission_fifteen_report.get("result_dialogue_anchor_report", {}) as Dictionary
	var mission_fifteen_gate_breach := mission_fifteen_turn_report.get("m15_turn_2_gate_breach", {}) as Dictionary
	var mission_fifteen_threat_turn_one := (mission_fifteen_hint_report.get("threat_forecast", {}) as Dictionary).get("1", {}) as Dictionary
	var mission_fifteen_opening_report := mission_fifteen_setup_report.get("opening_log", {}) as Dictionary
	var mission_fifteen_result_defeat := mission_fifteen_result_report.get("defeat", {}) as Dictionary
	_expect((mission_fifteen_report.get("failed_turn_event_link_ids", []) as Array).is_empty(), "mission fifteen contract should keep palace-assault turn dialogue linked to existing anchors")
	_expect((mission_fifteen_report.get("failed_hint_link_keys", []) as Array).is_empty(), "mission fifteen contract should keep palace-assault hints linked to existing anchors")
	_expect((mission_fifteen_report.get("failed_setup_text_link_keys", []) as Array).is_empty(), "mission fifteen contract should keep palace-assault setup text linked to existing anchors")
	_expect((mission_fifteen_report.get("failed_result_dialogue_link_keys", []) as Array).is_empty(), "mission fifteen contract should keep palace-assault result dialogue linked to existing anchors")
	_expect((mission_fifteen_gate_breach.get("anchor_names", []) as Array) == ["outer_gate_cell", "side_gate_cell", "imperial_way_cell", "inner_wall_cell"], "mission fifteen turn-event anchor report should keep outer gate, side gate, imperial way, and inner wall anchors together")
	_expect((mission_fifteen_threat_turn_one.get("anchor_names", []) as Array) == ["outer_gate_cell", "imperial_way_cell", "inner_wall_cell"], "mission fifteen hint-anchor report should keep the first warning tied to outer gate, imperial way, and inner wall anchors")
	_expect((mission_fifteen_opening_report.get("anchor_names", []) as Array) == ["side_gate_cell", "imperial_way_cell", "inner_wall_cell", "enemy_flag_cell"], "mission fifteen opening-log anchor report should keep the palace setup tied to side gate, imperial way, inner wall, and palace core anchors")
	_expect((mission_fifteen_result_defeat.get("anchor_names", []) as Array) == ["side_gate_cell", "imperial_way_cell", "inner_wall_cell", "enemy_flag_cell"], "mission fifteen defeat result-dialogue anchor report should keep side gate, imperial way, inner wall, and palace core anchors")
	_expect(bool(mission_fifteen_opening_report.get("success", false)), "mission fifteen opening-log anchor report should mark valid links as successful")

func _test_map_art_rules_contract_tracks_turn_dialogue_anchor_links() -> void:
	var art_rules = MapArtRules.new()
	var mission_rules = MissionRules.new()
	var report: Dictionary = art_rules.terrain_contract_report(
		11,
		mission_rules.get_terrain_spec(11),
		Vector2i(22, 18),
		TerrainRules.TERRAIN_NAME_TO_ID.keys()
	)
	_expect(report.has("failed_turn_event_link_ids"), "mission eleven contract should expose turn-event anchor diagnostics")
	if report.has("failed_turn_event_link_ids"):
		_expect((report["failed_turn_event_link_ids"] as Array).is_empty(), "mission eleven contract should keep all turn dialogue linked to existing anchors")
	_expect(report.has("turn_event_anchor_report"), "mission eleven contract should describe turn-event anchor links")
	var turn_event_anchor_report := report.get("turn_event_anchor_report", {}) as Dictionary
	_expect(turn_event_anchor_report.has("m11_turn_3_hold_the_three_breaths"), "mission eleven turn-event anchor report should include the turn 3 Hongdu event")
	var hold_report := turn_event_anchor_report.get("m11_turn_3_hold_the_three_breaths", {}) as Dictionary
	_expect(int(hold_report.get("turn", -1)) == 3, "mission eleven turn-event anchor report should preserve the event turn number")
	_expect((hold_report.get("anchor_names", []) as Array) == ["bridge_choke_cell", "east_pressure_lane_cell", "player_flag_cell"], "mission eleven turn-event anchor report should keep the mapped bridge and blue-flag anchors")
	_expect((hold_report.get("missing_anchor_names", []) as Array).is_empty(), "mission eleven turn-event anchor report should not lose any mapped anchor names")
	_expect(bool(hold_report.get("success", false)), "mission eleven turn-event anchor report should mark valid links as successful")

func _test_map_art_rules_contract_tracks_hint_anchor_links() -> void:
	var art_rules = MapArtRules.new()
	var mission_rules = MissionRules.new()
	var report: Dictionary = art_rules.terrain_contract_report(
		10,
		mission_rules.get_terrain_spec(10),
		Vector2i(22, 18),
		TerrainRules.TERRAIN_NAME_TO_ID.keys()
	)
	_expect(report.has("failed_hint_link_keys"), "mission ten contract should expose hint-anchor diagnostics")
	if report.has("failed_hint_link_keys"):
		_expect((report["failed_hint_link_keys"] as Array).is_empty(), "mission ten contract should keep threat forecast and camp advice linked to existing anchors")
	_expect(report.has("hint_anchor_report"), "mission ten contract should describe hint-anchor links")
	var hint_anchor_report := report.get("hint_anchor_report", {}) as Dictionary
	var threat_report := hint_anchor_report.get("threat_forecast", {}) as Dictionary
	var camp_report := hint_anchor_report.get("camp", {}) as Dictionary
	_expect(threat_report.has("1"), "mission ten hint-anchor report should include turn 1 forecast links")
	_expect(camp_report.has("deployment_advice"), "mission ten hint-anchor report should include deployment advice links")
	var threat_turn_one := threat_report.get("1", {}) as Dictionary
	var deployment_report := camp_report.get("deployment_advice", {}) as Dictionary
	_expect((threat_turn_one.get("anchor_names", []) as Array) == ["bay_waterline_cell", "cutoff_lane_cell"], "mission ten hint-anchor report should keep the trap-first forecast tied to bay and cutoff anchors")
	_expect((deployment_report.get("anchor_names", []) as Array) == ["ambush_woods_cell", "cutoff_lane_cell", "enemy_flag_cell"], "mission ten hint-anchor report should keep deployment advice tied to woods, cutoff, and fort anchors")
	_expect((deployment_report.get("missing_anchor_names", []) as Array).is_empty(), "mission ten hint-anchor report should not lose any deployment anchor names")
	_expect(bool(deployment_report.get("success", false)), "mission ten hint-anchor report should mark valid deployment links as successful")

func _test_map_art_rules_contract_tracks_setup_text_anchor_links() -> void:
	var art_rules = MapArtRules.new()
	var mission_rules = MissionRules.new()
	var report: Dictionary = art_rules.terrain_contract_report(
		11,
		mission_rules.get_terrain_spec(11),
		Vector2i(22, 18),
		TerrainRules.TERRAIN_NAME_TO_ID.keys()
	)
	_expect(report.has("failed_setup_text_link_keys"), "mission eleven contract should expose setup-text anchor diagnostics")
	if report.has("failed_setup_text_link_keys"):
		_expect((report["failed_setup_text_link_keys"] as Array).is_empty(), "mission eleven contract should keep status and opening text linked to existing anchors")
	_expect(report.has("setup_text_anchor_report"), "mission eleven contract should describe setup-text anchor links")
	var setup_text_anchor_report := report.get("setup_text_anchor_report", {}) as Dictionary
	_expect(setup_text_anchor_report.has("status_text"), "mission eleven setup-text anchor report should include status text")
	_expect(setup_text_anchor_report.has("opening_log"), "mission eleven setup-text anchor report should include opening log")
	var status_report := setup_text_anchor_report.get("status_text", {}) as Dictionary
	var opening_report := setup_text_anchor_report.get("opening_log", {}) as Dictionary
	_expect((status_report.get("anchor_names", []) as Array) == ["bridge_choke_cell", "bridge_front_pressure_cell", "player_flag_cell"], "mission eleven status-text anchor report should keep Hongdu three-breath anchors")
	_expect((opening_report.get("anchor_names", []) as Array) == ["bridge_choke_cell", "bridge_front_pressure_cell", "player_flag_cell"], "mission eleven opening-log anchor report should keep Hongdu defense anchors")
	_expect((opening_report.get("missing_anchor_names", []) as Array).is_empty(), "mission eleven opening-log anchor report should not lose any anchor names")
	_expect(bool(opening_report.get("success", false)), "mission eleven opening-log anchor report should mark valid links as successful")

func _test_map_art_rules_contract_tracks_result_dialogue_anchor_links() -> void:
	var art_rules = MapArtRules.new()
	var mission_rules = MissionRules.new()
	var report: Dictionary = art_rules.terrain_contract_report(
		11,
		mission_rules.get_terrain_spec(11),
		Vector2i(22, 18),
		TerrainRules.TERRAIN_NAME_TO_ID.keys()
	)
	_expect(report.has("failed_result_dialogue_link_keys"), "mission eleven contract should expose result-dialogue anchor diagnostics")
	if report.has("failed_result_dialogue_link_keys"):
		_expect((report["failed_result_dialogue_link_keys"] as Array).is_empty(), "mission eleven contract should keep result dialogue linked to existing anchors")
	_expect(report.has("result_dialogue_anchor_report"), "mission eleven contract should describe result-dialogue anchor links")
	var result_dialogue_anchor_report := report.get("result_dialogue_anchor_report", {}) as Dictionary
	_expect(result_dialogue_anchor_report.has("victory"), "mission eleven result-dialogue anchor report should include victory links")
	_expect(result_dialogue_anchor_report.has("defeat"), "mission eleven result-dialogue anchor report should include defeat links")
	var victory_report := result_dialogue_anchor_report.get("victory", {}) as Dictionary
	var defeat_report := result_dialogue_anchor_report.get("defeat", {}) as Dictionary
	_expect((victory_report.get("anchor_names", []) as Array) == ["bridge_choke_cell", "bridge_front_pressure_cell", "player_flag_cell"], "mission eleven victory result-dialogue anchors should keep Hongdu bridge, lake, and city-heart links")
	_expect((defeat_report.get("anchor_names", []) as Array) == ["player_flag_cell", "bridge_choke_cell", "bridge_front_pressure_cell"], "mission eleven defeat result-dialogue anchors should keep blue-flag and bridge-line links")
	_expect((defeat_report.get("missing_anchor_names", []) as Array).is_empty(), "mission eleven defeat result-dialogue anchor report should not lose any anchor names")
	_expect(bool(defeat_report.get("success", false)), "mission eleven defeat result-dialogue anchor report should mark valid links as successful")

func _test_map_design_rules_define_distinct_mission_identities() -> void:
	var rules = MapDesignRules.new()
	_expect(rules.archetype_id(1) == "escape", "mission one should become an escape map")
	_expect(rules.archetype_id(2) == "camp_duel", "mission two should become a camp duel map")
	_expect(rules.archetype_id(3) == "drill_ground", "mission three should become a drill ground map")
	_expect(rules.archetype_id(6) == "river_crossing", "mission six should become a river crossing map")
	_expect(rules.archetype_id(8) == "urban_order", "mission eight should become an urban order map")
	_expect(rules.visual_landmark(11).contains("洪都城墙"), "mission eleven should have a Hongdu landmark")
	_expect(rules.tactical_question(4).contains("分兵防守"), "mission four should define a defensive tactical question")
	_expect(rules.art_brief(5).contains("粮仓"), "mission five art brief should include supply capture landmarks")
	_expect(rules.season_id(7) == "winter", "mission seven should use winter for siege progression")

func _test_tilemap_layer_preview_alignment_matches_hand_drawn_map() -> void:
	var adapter = TileMapLayerAdapter.new()
	var colors := {
		0: Color(0.34, 0.53, 0.31),
		1: Color(0.16, 0.36, 0.22),
		2: Color(0.17, 0.35, 0.59),
		3: Color(0.55, 0.46, 0.33),
		4: Color(0.57, 0.43, 0.29),
	}
	var tile_size := 32
	var map_origin := Vector2(32, 32)
	var terrain := [
		[0, 1, 2],
		[3, 4, 0],
	]
	var tilemap_layer = ClassDB.instantiate("TileMapLayer")
	adapter.ensure_graybox_tileset(tilemap_layer, tile_size, colors)
	adapter.apply_to_layer(tilemap_layer, terrain, tile_size, map_origin)
	var report: Dictionary = adapter.preview_alignment_report(tilemap_layer, terrain, tile_size, map_origin)

	_expect(adapter.terrain_grid_size(terrain) == Vector2i(3, 2), "adapter should report terrain grid size")
	_expect(adapter.expected_pixel_rect(terrain, tile_size, map_origin) == Rect2(map_origin, Vector2(96, 64)), "adapter should match hand-drawn map pixel rect")
	_expect(bool(report["success"]), "TileMapLayer preview should align with hand-drawn map")
	_expect(bool(report["position_matches"]), "TileMapLayer preview should match hand-drawn map origin")
	_expect(bool(report["tile_size_matches"]), "TileMapLayer preview should match hand-drawn tile size")
	_expect(bool(report["used_rect_matches"]), "TileMapLayer used rect should match terrain grid size")
	tilemap_layer.free()

func _test_main_tilemap_preview_layer_can_toggle_without_replacing_draw_default() -> void:
	var main_scene = MainSceneScript.new()
	main_scene.campaign_state = CampaignRules.new().initial_state()
	main_scene._setup_tilemap_preview_layer()
	main_scene.terrain_grid = [
		[0, 1],
		[3, 4],
	]

	_expect(not bool(main_scene.tilemap_preview_enabled), "TileMapLayer preview should be disabled by default")
	_expect(main_scene.terrain_tilemap_layer != null, "main scene should create a TileMapLayer preview node")
	_expect(not bool(main_scene.terrain_tilemap_layer.visible), "TileMapLayer preview node should be hidden by default")

	var enable_result: Dictionary = main_scene._set_tilemap_preview_enabled(true)
	var alignment_report: Dictionary = main_scene._tilemap_preview_alignment_report()
	var readiness_report: Dictionary = main_scene._tilemap_default_render_readiness_report()
	main_scene.tilemap_preview_enabled = false
	main_scene._toggle_tilemap_preview()
	_expect(bool(enable_result["success"]), "main scene should refresh TileMapLayer preview data")
	_expect(bool(alignment_report["success"]), "main scene TileMapLayer preview should align with hand-drawn map")
	_expect(bool(readiness_report["success"]), "main scene TileMapLayer readiness report should pass with current preview assets")
	_expect(main_scene.status_text.contains("资源齐全、对齐通过"), "tilemap preview toggle should surface readiness summary text")
	_expect(bool(main_scene.tilemap_preview_enabled), "main scene should enable TileMapLayer preview")
	_expect(bool(main_scene.terrain_tilemap_layer.visible), "TileMapLayer preview node should become visible")

	main_scene._set_tilemap_preview_enabled(false)
	_expect(not bool(main_scene.tilemap_preview_enabled), "main scene should disable TileMapLayer preview")
	_expect(not bool(main_scene.terrain_tilemap_layer.visible), "TileMapLayer preview node should hide again")
	main_scene.free()

func _test_main_update_ui_tolerates_missing_controls_in_headless_state() -> void:
	var main_scene = MainSceneScript.new()
	main_scene.current_mission = 1
	main_scene.cursor_cell = Vector2i(3, 7)
	main_scene.status_text = "测试"
	main_scene.units.clear()
	main_scene.units.append({"id": 1, "name": "朱元璋", "faction": "player", "alive": true, "acted": false})
	main_scene._update_ui()
	_expect(true, "main scene update ui should tolerate missing controls in headless state")
	main_scene.free()

func _test_main_tilemap_preview_uses_stable_tiles_after_layered_map_decision() -> void:
	var main_scene = MainSceneScript.new()
	var paths: Dictionary = main_scene._terrain_preview_tile_paths()
	_expect(paths[0] == "res://assets/tiles/plain.png", "main tile preview should use stable plain tile")
	_expect(paths[4] == "res://assets/tiles/camp.png", "main tile preview should use stable village tile")
	main_scene.free()

func _test_main_runtime_base_draw_uses_typed_texture_array() -> void:
	var main_scene := MainSceneScript.new()
	var renderer := RecordingMapRendererStub.new()
	var art_rules := RuntimeBaseMapArtRulesStub.new()
	var image := Image.create(2, 2, false, Image.FORMAT_RGBA8)
	image.fill(Color(0.92, 0.92, 0.92, 1.0))
	var texture := ImageTexture.create_from_image(image)
	main_scene.map_renderer = renderer
	main_scene.map_art_rules = art_rules
	main_scene.map_layer_texture_cache[art_rules.runtime_path] = texture

	var drew := main_scene._draw_runtime_base_for_current_mission()

	_expect(drew, "main scene should draw the enabled runtime base when its texture is available")
	_expect(renderer.received_layers.size() == 1, "runtime-base draw should forward exactly one texture layer")
	_expect(renderer.received_layers[0] == texture, "runtime-base draw should pass the cached runtime texture through the typed layer array")
	main_scene.free()

func _test_main_status_title_uses_project_version() -> void:
	var main_scene := MainSceneScript.new()
	_expect(main_scene.has_method("_project_version_text"), "main scene should expose a helper for the current project version")
	_expect(main_scene.has_method("_status_title_line"), "main scene should expose a helper for the status title line")
	if main_scene.has_method("_project_version_text"):
		_expect(main_scene._project_version_text() == "Prototype 2.14", "main scene should read the current project version from map art rules")
	if main_scene.has_method("_status_title_line"):
		_expect(main_scene._status_title_line() == "濠州烽起 Prototype 2.14", "main scene status title should be built from the shared project version")
	main_scene.free()

func _test_main_terrain_summary_reports_passability() -> void:
	var main_scene := MainSceneScript.new()
	main_scene.current_weather = 0
	main_scene.units = [
		{"id": 1, "name": "朱元璋", "class_id": "zhu_commander", "faction": "player", "alive": true, "pos": Vector2i.ZERO},
	]
	main_scene.selected_unit_id = 1

	var forest_summary := main_scene._terrain_summary(TerrainRules.TERRAIN_FOREST)
	var water_summary := main_scene._terrain_summary(TerrainRules.TERRAIN_WATER)
	main_scene.selected_unit_id = -1
	var generic_summary := main_scene._terrain_summary(TerrainRules.TERRAIN_VILLAGE)

	_expect(forest_summary.contains("对朱元璋"), "terrain summary should mention the selected unit when one is active")
	_expect(forest_summary.contains("移动减半"), "terrain summary should explain slowing terrain for the selected unit")
	_expect(water_summary.contains("禁行"), "terrain summary should explain blocked terrain for the selected unit")
	_expect(generic_summary.contains("步1"), "generic terrain summary should show foot movement cost")
	_expect(generic_summary.contains("骑1"), "generic terrain summary should show mounted movement cost")
	_expect(generic_summary.contains("水2"), "generic terrain summary should show navy movement cost")
	main_scene.free()

func _test_main_tilemap_batch_readiness_report_covers_all_missions() -> void:
	var main_scene = MainSceneScript.new()
	main_scene.campaign_state = CampaignRules.new().initial_state()
	var report: Dictionary = main_scene._tilemap_batch_readiness_report(1, 15)
	_expect(bool(report["success"]), "tilemap batch readiness should currently pass across all fifteen missions")
	_expect(int(report["from_mission"]) == 1, "tilemap batch readiness should keep the requested start mission")
	_expect(int(report["to_mission"]) == 15, "tilemap batch readiness should keep the requested end mission")
	_expect((report["passed_missions"] as Array).size() == 15, "tilemap batch readiness should report every mission as passing")
	_expect((report["failed_missions"] as Array).is_empty(), "tilemap batch readiness should not currently report failed missions")
	_expect((report["mission_reports"] as Dictionary).size() == 15, "tilemap batch readiness should include one report per mission")
	main_scene.free()

func _test_main_map_terrain_contract_report_covers_default_formal_bases() -> void:
	var main_scene = MainSceneScript.new()
	_expect(
		main_scene.has_method("_map_terrain_contract_report"),
		"main scene should expose a map-terrain contract report before default map decisions"
	)
	if not main_scene.has_method("_map_terrain_contract_report"):
		main_scene.free()
		return
	var report: Dictionary = main_scene._map_terrain_contract_report()

	_expect(bool(report["success"]), "main scene map-terrain contract should pass for the default formal base batch")
	_expect(report["checked_missions"] == [2, 3, 5, 6, 7, 8, 10, 11], "main scene should check the current default formal base batch")
	_expect((report["failed_missions"] as Array).is_empty(), "main scene map-terrain contract should not have failed missions")
	main_scene.free()

func _test_main_tilemap_default_render_decision_report_waits_for_manual_qa() -> void:
	var main_scene = MainSceneScript.new()
	main_scene.campaign_state = CampaignRules.new().initial_state()
	var report: Dictionary = main_scene._tilemap_default_render_decision_report()
	_expect(bool(report["rules_ready"]), "tilemap default-render decision should recognize the rules-side readiness")
	_expect(bool(report["manual_visual_qa_required"]), "tilemap default-render decision should still require manual visual QA")
	_expect(str(report["recommendation"]) == "keep_fallback_until_manual_qa", "tilemap default-render decision should keep the fallback until visual QA is done")
	_expect(str(report["message"]).contains("仍需肉眼验收"), "tilemap default-render decision should explain the remaining manual gate")
	main_scene.free()

func _test_action_menu_position_stays_near_click_and_inside_viewport() -> void:
	var rules = MenuRules.new()

	_expect(
		rules.clamp_menu_position(Vector2(100, 100), Vector2(140, 110), Vector2(1280, 720), 8) == Vector2(100, 100),
		"menu position should stay at the click anchor when it fits"
	)
	_expect(
		rules.clamp_menu_position(Vector2(1230, 680), Vector2(140, 110), Vector2(1280, 720), 8) == Vector2(1132, 602),
		"menu position should clamp inside the bottom-right viewport edge"
	)
	_expect(
		rules.clamp_menu_position(Vector2(-20, -5), Vector2(140, 110), Vector2(1280, 720), 8) == Vector2(8, 8),
		"menu position should clamp inside the top-left viewport edge"
	)

func _test_player_npc_units_are_not_player_controlled() -> void:
	var main_scene := MainSceneScript.new()
	main_scene.units = [
		{"id": 5, "name": "朱文正", "faction": "player", "pos": Vector2i(5, 10), "alive": true, "acted": false},
		{"id": 7, "name": "赵德胜", "faction": "player", "pos": Vector2i(5, 12), "alive": true, "acted": false, "npc": true},
		{"id": 101, "name": "陈军水卒", "faction": "enemy", "pos": Vector2i(7, 12), "alive": true},
	]

	_expect(main_scene._active_player_unit_indexes() == [0], "friendly NPCs should not count as controllable deployed units")
	_expect(not main_scene._all_player_units_acted(), "unacted controlled player should keep player phase active")
	main_scene.units[0]["acted"] = true
	_expect(main_scene._all_player_units_acted(), "friendly NPCs should not block ending the player phase")
	_expect(main_scene._is_npc_unit(main_scene.units[1]), "friendly NPCs should expose npc identity")
	_expect(not main_scene._is_player_controlled_unit(main_scene.units[1]), "friendly NPCs should not be player controlled")
	main_scene.free()

func _test_unit_action_menu_includes_attack_when_adjacent_enemy_exists() -> void:
	var rules = MenuRules.new()

	_expect(
		rules.unit_action_labels(true, true, true) == ["移动", "攻击", "道具：干粮", "军令：稳住阵脚", "待机"],
		"unit menu should keep move as the first tactical choice"
	)
	_expect(
		rules.unit_action_labels(false, true, false) == ["移动", "军令：稳住阵脚", "待机"],
		"unit menu should not offer attack when no adjacent enemy exists"
	)
	_expect(
		rules.unit_action_labels(true, false, true) == ["移动", "攻击", "道具：干粮", "待机"],
		"unit menu should hide command when command is unavailable"
	)
	_expect(
		rules.action_help_text("攻击").contains("红色目标"),
		"unit menu action help should explain highlighted target colors"
	)

func _test_unit_action_menu_can_include_skill_entry() -> void:
	var rules = MenuRules.new()

	_expect(
		rules.unit_action_labels(false, false, false, true) == ["移动", "技能", "待机"],
		"unit menu should include a generic skill entry when any active skill is available"
	)
	_expect(
		rules.unit_action_labels(true, true, true, true) == ["移动", "攻击", "技能", "道具：干粮", "军令：稳住阵脚", "待机"],
		"unit menu should keep move, attack, skill, item, command, wait order"
	)

func _test_post_move_menu_keeps_zhu_command_available() -> void:
	var main_scene := MainSceneScript.new()
	main_scene.command_points = 2
	main_scene.attack_target_cells.clear()
	var labels: Array[String] = main_scene._post_move_action_labels({
		"id": 1,
		"name": "朱元璋",
		"faction": "player",
		"innate_skill": "hongwu_rule",
		"hp": 24,
		"max_hp": 24,
		"alive": true,
		"acted": false,
	})

	_expect(labels.has("技能"), "post-move menu should keep Zhu's skill entry")
	_expect(labels.has("军令：稳住阵脚"), "post-move menu should keep Zhu's command entry")
	_expect(main_scene._has_post_move_action({
		"id": 1,
		"name": "朱元璋",
		"faction": "player",
		"innate_skill": "hongwu_rule",
		"hp": 24,
		"max_hp": 24,
		"alive": true,
		"acted": false,
	}), "Zhu should not auto-wait after moving while command or skill is available")
	main_scene.free()

func _test_global_menu_labels_and_end_turn() -> void:
	var rules = MenuRules.new()
	var flow = BattleFlow.new()
	var units: Array[Dictionary] = [
		{"id": 1, "name": "朱元璋", "faction": "player", "alive": true, "acted": false},
		{"id": 2, "name": "乡民", "faction": "player", "alive": true, "acted": false, "npc": true},
		{"id": 101, "name": "流寇", "faction": "enemy", "alive": true, "acted": false},
	]

	_expect(
		rules.global_action_labels() == ["结束回合", "部队", "目标", "道具", "保存", "读取", "重开"],
		"global menu should expose turn, roster, objective, inventory, save/load, and restart commands"
	)
	_expect(rules.global_action_help_text("结束回合").contains("敌军回合"), "global menu should explain end turn")

	var marked := flow.mark_all_player_controlled_acted(units)
	_expect(bool(marked[0]["acted"]), "global end turn should mark controlled units acted")
	_expect(not bool(marked[1]["acted"]), "global end turn should not mark friendly NPCs as controlled")
	_expect(not bool(marked[2]["acted"]), "global end turn should not mark enemies")

func _test_dry_ration_heals_self_and_consumes_one_item() -> void:
	var rules = ItemRules.new()
	var unit := {
		"name": "汤和",
		"hp": 12,
		"max_hp": 26,
		"items": {"dry_ration": 2},
	}
	var result: Dictionary = rules.apply_item(unit, "dry_ration")
	var updated_unit: Dictionary = result["unit"]

	_expect(bool(result["success"]), "dry ration should be usable by a wounded unit with stock")
	_expect(int(result["heal_amount"]) == 8, "dry ration should heal 8 hp")
	_expect(int(updated_unit["hp"]) == 20, "dry ration should heal current hp")
	_expect(int((updated_unit["items"] as Dictionary)["dry_ration"]) == 1, "dry ration should consume one item")
	_expect(str(result["label"]) == "干粮", "dry ration result should expose display label")

func _test_dry_ration_requires_wounded_unit_and_available_item() -> void:
	var rules = ItemRules.new()
	var full_hp_unit := {"hp": 20, "max_hp": 20, "items": {"dry_ration": 1}}
	var empty_unit := {"hp": 12, "max_hp": 20, "items": {"dry_ration": 0}}

	_expect(not rules.can_use_item(full_hp_unit, "dry_ration"), "dry ration should be unavailable at full hp")
	_expect(not bool(rules.apply_item(full_hp_unit, "dry_ration")["success"]), "dry ration should fail at full hp")
	_expect(not rules.can_use_item(empty_unit, "dry_ration"), "dry ration should be unavailable with no stock")
	_expect(not bool(rules.apply_item(empty_unit, "dry_ration")["success"]), "dry ration should fail with no stock")

func _test_equipment_labels_and_effective_stats() -> void:
	var rules = EquipmentRules.new()
	var unit := {
		"name": "朱元璋",
		"attack": 8,
		"defense": 4,
		"equipment": {
			"weapon": "plain_blade",
			"armor": "cloth_armor",
		},
	}
	var effective: Dictionary = rules.effective_unit(unit)

	_expect(rules.equipment_summary(unit) == "朴刀/布甲", "equipment summary should show weapon and armor labels")
	_expect(int(effective["attack"]) == 10, "plain blade should add 2 attack")
	_expect(int(effective["defense"]) == 5, "cloth armor should add 1 defense")
	_expect(str(effective["name"]) == "朱元璋", "effective unit should keep identity fields")
	_expect(rules.equipment_summary({"equipment": {}}) == "无装备", "empty equipment should show a clear label")

func _test_portrait_rules_map_character_faces_and_aliases() -> void:
	var rules = PortraitRules.new()

	_expect(rules.has_portrait("朱元璋"), "portrait index should include Zhu Yuanzhang")
	_expect(rules.has_portrait("刘基"), "portrait index should resolve Liu Ji alias")
	_expect(rules.resolve_name("刘基") == "刘伯温", "portrait aliases should map Liu Ji to Liu Bowen")
	_expect(rules.default_stage("朱元璋") == "初期", "Zhu Yuanzhang default portrait stage should be early")
	_expect(rules.face_path("朱元璋").ends_with("朱元璋_初期.jpg"), "default Zhu portrait should use early face")
	_expect(rules.thumb_path("朱元璋", "终局").ends_with("朱元璋_终局.png"), "Zhu final stage should expose final thumb")
	_expect(rules.face_path("徐达", "v4").ends_with("徐达_v4.jpg"), "Xu Da v4 portrait should resolve")
	_expect(rules.thumb_path("朱文正").ends_with("朱文正.png"), "Zhu Wenzheng thumb should resolve")
	_expect(rules.face_path("陈友谅").ends_with("陈友谅.jpg"), "Chen Youliang enemy portrait should resolve")
	_expect(rules.face_path("不存在") == "", "unknown portraits should fall back to empty path")
	_expect(rules.available_portrait_names().has("汤和"), "available portrait names should include Tang He")

func _test_attack_range_uses_class_and_weapon() -> void:
	var rules = RangeRules.new()
	var infantry := {"class_id": "infantry", "equipment": {"weapon": "plain_blade"}}
	var archer := {"class_id": "archer", "equipment": {"weapon": "hunting_bow"}}
	var strategist := {"class_id": "strategist", "equipment": {}}
	var units: Array[Dictionary] = [
		{"faction": "enemy", "pos": Vector2i(2, 0), "alive": true},
		{"faction": "enemy", "pos": Vector2i(3, 0), "alive": true},
		{"faction": "player", "pos": Vector2i(0, 1), "alive": true},
	]

	_expect(rules.attack_range(infantry) == 1, "infantry with blade should attack at range 1")
	_expect(rules.attack_range(archer) == 2, "archer with hunting bow should attack at range 2")
	_expect(rules.attack_range(strategist) == 2, "strategist class should use short tactical range")
	_expect(not rules.can_attack_cell(infantry, Vector2i(0, 0), Vector2i(2, 0)), "infantry should not attack 2 cells away")
	_expect(rules.can_attack_cell(archer, Vector2i(0, 0), Vector2i(2, 0)), "archer should attack 2 cells away")
	_expect(not rules.can_attack_cell(archer, Vector2i(0, 0), Vector2i(3, 0)), "archer should not attack 3 cells away")
	_expect(
		rules.enemy_cells_in_range(units, Vector2i(0, 0), "enemy", 2) == [Vector2i(2, 0)],
		"range targets should include only living enemies inside range"
	)

func _test_main_attack_targeting_uses_current_weather() -> void:
	var main_scene := MainSceneScript.new()
	main_scene.current_weather = WeatherRules.FOG
	main_scene.units = [
		{
			"id": 12,
			"name": "义军弓手",
			"class_id": "archer",
			"equipment": {"weapon": "hunting_bow"},
			"faction": "player",
			"pos": Vector2i(0, 0),
			"alive": true,
		},
		{"id": 101, "name": "元兵", "faction": "enemy", "pos": Vector2i(2, 0), "alive": true},
	]
	_expect(
		main_scene._enemy_cells_in_attack_range(main_scene.units[0], Vector2i(0, 0), "enemy").is_empty(),
		"fog should shorten player ranged targeting by one tile"
	)

	main_scene.units = [
		{
			"id": 103,
			"name": "元军弓手",
			"class_id": "archer",
			"equipment": {"weapon": "hunting_bow"},
			"faction": "enemy",
			"pos": Vector2i(0, 0),
			"alive": true,
		},
		{"id": 1, "name": "朱元璋", "faction": "player", "pos": Vector2i(2, 0), "alive": true},
	]
	_expect(
		main_scene._player_target_index_in_attack_range(main_scene.units[0]) == -1,
		"fog should prevent enemy ranged units from targeting players two tiles away"
	)
	main_scene.free()

func _test_main_attack_preview_uses_current_weather() -> void:
	var main_scene := MainSceneScript.new()
	main_scene.current_weather = WeatherRules.SNOW
	main_scene.phase = "attack_target"
	main_scene.selected_unit_id = 1
	main_scene.cursor_cell = Vector2i(1, 0)
	main_scene.attack_target_cells = [Vector2i(1, 0)]
	main_scene.terrain_grid = [[TerrainRules.TERRAIN_GRASS, TerrainRules.TERRAIN_GRASS]]
	main_scene.units = [
		{
			"id": 1,
			"name": "朱元璋",
			"faction": "player",
			"class_id": "zhu_commander",
			"equipment": {"weapon": "plain_blade"},
			"pos": Vector2i(0, 0),
			"hp": 24,
			"max_hp": 24,
			"attack": 8,
			"defense": 4,
			"alive": true,
		},
		{
			"id": 101,
			"name": "元兵",
			"faction": "enemy",
			"class_id": "infantry",
			"equipment": {"weapon": "plain_blade"},
			"pos": Vector2i(1, 0),
			"hp": 16,
			"max_hp": 16,
			"attack": 7,
			"defense": 3,
			"alive": true,
		},
	]

	_expect(
		main_scene._attack_preview_text().contains("命中 65%"),
		"attack preview should use the current weather modifiers instead of clear-weather defaults"
	)
	main_scene.free()

func _test_attack_target_index_uses_current_range() -> void:
	var rules = RangeRules.new()
	var units: Array[Dictionary] = [
		{"id": 1, "name": "朱元璋", "faction": "player", "pos": Vector2i(2, 0), "alive": true},
		{"id": 2, "name": "汤和", "faction": "player", "pos": Vector2i(1, 0), "alive": false},
		{"id": 3, "name": "义军", "faction": "player", "pos": Vector2i(3, 0), "alive": true},
	]

	_expect(
		rules.target_index_in_range(units, Vector2i(0, 0), "player", 1) == -1,
		"melee enemy should not target defeated adjacent units or living units 2 cells away"
	)
	_expect(
		rules.target_index_in_range(units, Vector2i(0, 0), "player", 2) == 0,
		"ranged enemy should target the nearest living player inside range"
	)

func _test_turn_start_terrain_healing_restores_wounded_player_on_village() -> void:
	var rules = TerrainEffectRules.new()
	var terrain := [
		[0, 4, 0],
		[0, 4, 0],
	]
	var units: Array[Dictionary] = [
		{"name": "朱元璋", "faction": "player", "pos": Vector2i(1, 0), "hp": 18, "max_hp": 24, "alive": true},
		{"name": "汤和", "faction": "player", "pos": Vector2i(2, 0), "hp": 20, "max_hp": 26, "alive": true},
		{"name": "义军", "faction": "player", "pos": Vector2i(1, 1), "hp": 20, "max_hp": 20, "alive": true},
		{"name": "元兵", "faction": "enemy", "pos": Vector2i(1, 1), "hp": 10, "max_hp": 16, "alive": true},
		{"name": "撤退义军", "faction": "player", "pos": Vector2i(1, 1), "hp": 4, "max_hp": 18, "alive": false},
	]
	var result: Dictionary = rules.apply_turn_start_healing(units, terrain, [4], 4, "player")
	var healed_units := result["units"] as Array
	var events := result["events"] as Array

	_expect(int(result["healed_count"]) == 1, "terrain healing should only affect wounded living player units on healing terrain")
	_expect(int((healed_units[0] as Dictionary)["hp"]) == 22, "village healing should restore the configured amount")
	_expect(int((healed_units[1] as Dictionary)["hp"]) == 20, "units away from healing terrain should not recover")
	_expect(int((healed_units[2] as Dictionary)["hp"]) == 20, "full hp units should not create healing events")
	_expect(int((healed_units[3] as Dictionary)["hp"]) == 10, "enemy units should not receive player turn healing")
	_expect(int((events[0] as Dictionary)["healed"]) == 4, "healing event should report the restored hp")

func _test_innate_skill_turn_start_healing_and_iron_wall() -> void:
	var rules = SkillRules.new()
	var units: Array[Dictionary] = [
		{"name": "朱元璋", "faction": "player", "innate_skill": "hongwu_rule", "hp": 20, "max_hp": 24, "alive": true},
		{"name": "汤和", "faction": "player", "innate_skill": "iron_wall", "hp": 20, "max_hp": 26, "alive": true},
		{"name": "流寇", "faction": "enemy", "innate_skill": "hongwu_rule", "hp": 8, "max_hp": 14, "alive": true},
	]
	var healing_result: Dictionary = rules.apply_turn_start_passive_healing(units, "player")
	var healed_units := healing_result["units"] as Array
	var events := healing_result["events"] as Array
	var tang: Dictionary = rules.apply_defense_passives(units[1])

	_expect(int(healing_result["healed_count"]) == 1, "Hongwu healing should only affect matching living player units")
	_expect(int((healed_units[0] as Dictionary)["hp"]) == 22, "Hongwu healing should restore 10 percent of max hp, floored")
	_expect(int((events[0] as Dictionary)["healed"]) == 2, "Hongwu event should report restored hp")
	_expect(str(events[0]["skill"]) == "洪武之治", "Hongwu event should expose skill label")
	_expect(int(tang["damage_taken_percent"]) == 50, "Iron Wall should mark defender as taking half damage")
	_expect(rules.skill_label("iron_wall") == "铁壁", "skill label should expose Tang He's innate skill")

func _test_anzhong_order_heals_nearby_allies_and_spends_command() -> void:
	var rules = SkillRules.new()
	var units: Array[Dictionary] = [
		{"id": 1, "name": "朱元璋", "faction": "player", "innate_skill": "hongwu_rule", "pos": Vector2i(2, 2), "hp": 20, "max_hp": 24, "alive": true, "acted": false},
		{"id": 2, "name": "汤和", "faction": "player", "pos": Vector2i(3, 2), "hp": 20, "max_hp": 28, "alive": true},
		{"id": 3, "name": "徐达", "faction": "player", "pos": Vector2i(6, 2), "hp": 16, "max_hp": 28, "alive": true},
		{"id": 101, "name": "元兵", "faction": "enemy", "pos": Vector2i(2, 3), "hp": 10, "max_hp": 18, "alive": true},
	]
	var result: Dictionary = rules.apply_anzhong_order(units, 1, 2)
	var healed_units := result["units"] as Array

	_expect(bool(result["success"]), "Anzhong Order should succeed for an available Hongwu user")
	_expect(int(result["command_points"]) == 1, "Anzhong Order should spend one command point")
	_expect(int(result["affected_count"]) == 2, "Anzhong Order should heal nearby wounded allies, including the caster")
	_expect(int((healed_units[0] as Dictionary)["hp"]) == 24, "Anzhong Order should heal Zhu up to max hp")
	_expect(int((healed_units[1] as Dictionary)["hp"]) == 24, "Anzhong Order should heal nearby ally")
	_expect(int((healed_units[2] as Dictionary)["hp"]) == 16, "Anzhong Order should not heal distant ally")
	_expect(int((healed_units[3] as Dictionary)["hp"]) == 10, "Anzhong Order should not heal enemies")
	_expect(bool(((healed_units[0] as Dictionary)["used_skills"] as Dictionary)["anzhong_order"]), "Anzhong Order should mark the skill used")

func _test_anzhong_order_requires_available_hongwu_user() -> void:
	var rules = SkillRules.new()
	var zhu := {"id": 1, "name": "朱元璋", "faction": "player", "innate_skill": "hongwu_rule", "pos": Vector2i(2, 2), "hp": 20, "max_hp": 24, "alive": true, "acted": false}
	var acted_zhu := zhu.duplicate()
	acted_zhu["acted"] = true
	var used_zhu := zhu.duplicate(true)
	used_zhu["used_skills"] = {"anzhong_order": true}
	var tang := {"id": 2, "name": "汤和", "faction": "player", "innate_skill": "iron_wall", "pos": Vector2i(2, 2), "hp": 20, "max_hp": 28, "alive": true, "acted": false}

	_expect(rules.active_skill_labels(zhu, 1) == ["安众号令"], "Hongwu user should expose Anzhong Order when command is enough")
	_expect(rules.active_skill_labels(zhu, 0).is_empty(), "Anzhong Order should require command points")
	_expect(rules.active_skill_labels(acted_zhu, 1).is_empty(), "Anzhong Order should require an unacted user")
	_expect(rules.active_skill_labels(used_zhu, 1).is_empty(), "Anzhong Order should be limited to once per turn")
	_expect(rules.active_skill_labels(tang, 1).is_empty(), "Non-Hongwu users should not expose Anzhong Order")

func _test_wanren_enemy_gains_attack_on_defeat_with_cap() -> void:
	var rules = SkillRules.new()
	var chang := {
		"name": "常遇春",
		"innate_skill": "wanren_enemy",
		"attack": 8,
		"wanren_attack_bonus": 18,
	}
	var triggered_result: Dictionary = rules.apply_defeat_trigger(chang, true)
	var updated_chang := triggered_result["unit"] as Dictionary
	var capped_result: Dictionary = rules.apply_defeat_trigger(updated_chang, true)
	var no_defeat_result: Dictionary = rules.apply_defeat_trigger(chang, false)

	_expect(bool(triggered_result["triggered"]), "Wanren Enemy should trigger after defeating an enemy")
	_expect(int(triggered_result["attack_gain"]) == 2, "Wanren Enemy should grant attack in two point steps")
	_expect(int(updated_chang["attack"]) == 10, "Wanren Enemy should increase base attack")
	_expect(int(updated_chang["wanren_attack_bonus"]) == 20, "Wanren Enemy should track capped bonus")
	_expect(not bool(capped_result["triggered"]), "Wanren Enemy should not trigger beyond the cap")
	_expect(not bool(no_defeat_result["triggered"]), "Wanren Enemy should not trigger without a defeated enemy")

func _test_break_array_sets_next_attack_bonus_and_spends_command() -> void:
	var rules = SkillRules.new()
	var xuda := {
		"id": 3,
		"name": "徐达",
		"faction": "player",
		"innate_skill": "break_array",
		"hp": 28,
		"max_hp": 28,
		"alive": true,
		"acted": false,
	}
	var result: Dictionary = rules.apply_break_array(xuda, 2)
	var updated_xuda := result["unit"] as Dictionary

	_expect(rules.active_skill_labels(xuda, 1) == ["破阵摧坚"], "Xu Da should expose Break Array when command is enough")
	_expect(bool(result["success"]), "Break Array should succeed for an available Xu Da")
	_expect(int(result["command_points"]) == 1, "Break Array should spend one command point")
	_expect(int(updated_xuda["next_attack_damage_percent"]) == 200, "Break Array should double the next attack")
	_expect(bool((updated_xuda["used_skills"] as Dictionary)["break_array"]), "Break Array should mark the skill used")
	_expect(rules.active_skill_labels(updated_xuda, 1).is_empty(), "Break Array should be limited to once per turn")

func _test_mission_briefs_load_from_json_with_fallback() -> void:
	var loader = MissionDataLoader.new()
	var fallback := {
		1: {
			"title": "fallback",
			"victory": "fallback",
			"defeat": "fallback",
			"optional": "fallback",
			"teaching": "fallback",
			"campaign": "fallback",
		},
	}
	var loaded: Dictionary = loader.load_dictionary_by_int_id("res://data/missions/mission_briefs.json", fallback)
	var missing: Dictionary = loader.load_dictionary_by_int_id("res://data/missions/not_found.json", fallback)
	var rules = MissionRules.new()

	_expect(loaded.has(12), "mission brief JSON should load mission 12 by integer id")
	_expect(str(loaded[11]["defeat"]).contains("朱文正"), "mission brief JSON should preserve corrected Hongdu defeat text")
	_expect(str(rules.get_mission_brief(12)["campaign"]).contains("鄱阳湖"), "mission rules should read mission briefs from JSON data")
	_expect(str(missing[1]["title"]) == "fallback", "mission data loader should fall back when JSON file is missing")

func _test_mission_data_loader_converts_vector2i_fields() -> void:
	var loader = MissionDataLoader.new()
	var converted: Dictionary = loader.convert_vector2i_fields(
		{
			"player_flag_cell": [3, 8],
			"enemy_flag_cell": {"x": 18, "y": 8},
			"cursor_cell": "bad",
		},
		["player_flag_cell", "enemy_flag_cell", "cursor_cell"]
	)
	var converted_anchor_cells := loader.convert_vector2i_dictionary(
		{
			"granary_gate_cell": [15, 9],
			"bridge_front_pressure_cell": {"x": 12, "y": 8},
			"broken_anchor": "bad",
		}
	)

	_expect(loader.vector2i_from_json([4, 5]) == Vector2i(4, 5), "loader should convert array coordinates to Vector2i")
	_expect(loader.vector2i_from_json({"x": 6, "y": 7}) == Vector2i(6, 7), "loader should convert object coordinates to Vector2i")
	_expect(loader.vector2i_to_json(Vector2i(8, 9)) == [8, 9], "loader should serialize Vector2i to JSON-friendly arrays")
	_expect(converted["player_flag_cell"] == Vector2i(3, 8), "loader should convert named array coordinate fields")
	_expect(converted["enemy_flag_cell"] == Vector2i(18, 8), "loader should convert named object coordinate fields")
	_expect(converted["cursor_cell"] == Vector2i(-1, -1), "loader should use fallback for invalid coordinate fields")
	_expect(converted_anchor_cells["granary_gate_cell"] == Vector2i(15, 9), "loader should convert event anchor array coordinates")
	_expect(converted_anchor_cells["bridge_front_pressure_cell"] == Vector2i(12, 8), "loader should convert event anchor object coordinates")
	_expect(converted_anchor_cells["broken_anchor"] == Vector2i(-1, -1), "loader should use fallback for invalid event anchor fields")

func _test_mission_setup_base_loads_from_json_and_preserves_units() -> void:
	var loader = MissionDataLoader.new()
	var loaded: Dictionary = loader.load_setup_base_by_int_id("res://data/missions/mission_setups_base.json", {})
	var rules = MissionRules.new()
	var mission_two: Dictionary = rules.get_mission_setup(2)
	var mission_three: Dictionary = rules.get_mission_setup(3)
	var mission_four: Dictionary = rules.get_mission_setup(4)
	var mission_nine: Dictionary = rules.get_mission_setup(9)
	var mission_twelve: Dictionary = rules.get_mission_setup(12)
	var mission_thirteen: Dictionary = rules.get_mission_setup(13)
	var mission_fourteen: Dictionary = rules.get_mission_setup(14)
	var mission_fifteen: Dictionary = rules.get_mission_setup(15)
	var mission_four_event_anchors := rules.event_anchor_cells(4)
	var mission_nine_event_anchors := rules.event_anchor_cells(9)
	var mission_twelve_event_anchors := rules.event_anchor_cells(12)
	var mission_thirteen_event_anchors := rules.event_anchor_cells(13)
	var mission_fourteen_event_anchors := rules.event_anchor_cells(14)
	var mission_fifteen_event_anchors := rules.event_anchor_cells(15)
	var mission_six_event_anchors := rules.event_anchor_cells(6)
	var mission_eight_event_anchors := rules.event_anchor_cells(8)
	var mission_ten_event_anchors := rules.event_anchor_cells(10)
	var mission_eleven: Dictionary = rules.get_mission_setup(11)
	var mission_two_event_anchors := rules.event_anchor_cells(2)
	var mission_three_event_anchors := rules.event_anchor_cells(3)
	var mission_five_event_anchors := rules.event_anchor_cells(5)
	var mission_seven_event_anchors := rules.event_anchor_cells(7)
	var mission_eleven_event_anchors := rules.event_anchor_cells(11)
	var mission_four_turn_anchor_names := rules.turn_event_anchor_names(4, "m4_turn_3_hold_gate")
	var mission_nine_turn_anchor_names := rules.turn_event_anchor_names(9, "m9_turn_2_hold_yamen")
	var mission_twelve_turn_anchor_names := rules.turn_event_anchor_names(12, "m12_turn_3_lock_the_flagship")
	var mission_thirteen_turn_anchor_names := rules.turn_event_anchor_names(13, "m13_turn_4_inner_wall")
	var mission_fourteen_turn_anchor_names := rules.turn_event_anchor_names(14, "m14_turn_2_cavalry_flank")
	var mission_fifteen_turn_anchor_names := rules.turn_event_anchor_names(15, "m15_turn_2_gate_breach")
	var mission_two_turn_anchor_names := rules.turn_event_anchor_names(2, "m2_turn_2_flag_pressure")
	var mission_three_turn_anchor_names := rules.turn_event_anchor_names(3, "m3_turn_2_new_generals")
	var mission_five_turn_anchor_names := rules.turn_event_anchor_names(5, "m5_turn_2_grain_pressure")
	var mission_ten_turn_anchor_names := rules.turn_event_anchor_names(10, "m10_turn_4_break_the_waterline")
	var mission_eleven_turn_anchor_names := rules.turn_event_anchor_names(11, "m11_turn_3_hold_the_three_breaths")
	var mission_four_threat_anchor_names := rules.threat_forecast_anchor_names(4, 1)
	var mission_nine_threat_anchor_names := rules.threat_forecast_anchor_names(9, 1)
	var mission_twelve_threat_anchor_names := rules.threat_forecast_anchor_names(12, 1)
	var mission_thirteen_threat_anchor_names := rules.threat_forecast_anchor_names(13, 1)
	var mission_fourteen_threat_anchor_names := rules.threat_forecast_anchor_names(14, 1)
	var mission_fifteen_threat_anchor_names := rules.threat_forecast_anchor_names(15, 1)
	var mission_two_threat_anchor_names := rules.threat_forecast_anchor_names(2, 1)
	var mission_three_threat_anchor_names := rules.threat_forecast_anchor_names(3, 1)
	var mission_four_camp_anchor_names := rules.camp_anchor_names(4, "mission_advice")
	var mission_nine_camp_anchor_names := rules.camp_anchor_names(9, "deployment_advice")
	var mission_twelve_camp_anchor_names := rules.camp_anchor_names(12, "mission_advice")
	var mission_thirteen_camp_anchor_names := rules.camp_anchor_names(13, "deployment_advice")
	var mission_fourteen_camp_anchor_names := rules.camp_anchor_names(14, "mission_advice")
	var mission_fifteen_camp_anchor_names := rules.camp_anchor_names(15, "deployment_advice")
	var mission_two_camp_anchor_names := rules.camp_anchor_names(2, "mission_advice")
	var mission_three_camp_anchor_names := rules.camp_anchor_names(3, "deployment_advice")
	var mission_six_threat_anchor_names := rules.threat_forecast_anchor_names(6, 1)
	var mission_eight_camp_anchor_names := rules.camp_anchor_names(8, "mission_advice")
	var mission_eleven_camp_anchor_names := rules.camp_anchor_names(11, "deployment_advice")
	var mission_four_status_anchor_names: Array[String] = rules.setup_text_anchor_names(4, "status_text")
	var mission_nine_opening_anchor_names: Array[String] = rules.setup_text_anchor_names(9, "opening_log")
	var mission_twelve_status_anchor_names: Array[String] = rules.setup_text_anchor_names(12, "status_text")
	var mission_thirteen_opening_anchor_names: Array[String] = rules.setup_text_anchor_names(13, "opening_log")
	var mission_fourteen_status_anchor_names: Array[String] = rules.setup_text_anchor_names(14, "status_text")
	var mission_fifteen_opening_anchor_names: Array[String] = rules.setup_text_anchor_names(15, "opening_log")
	var mission_two_status_anchor_names: Array[String] = rules.setup_text_anchor_names(2, "status_text")
	var mission_three_opening_anchor_names: Array[String] = rules.setup_text_anchor_names(3, "opening_log")
	var mission_ten_status_anchor_names: Array[String] = rules.setup_text_anchor_names(10, "status_text")
	var mission_eleven_opening_anchor_names: Array[String] = rules.setup_text_anchor_names(11, "opening_log")
	var mission_two_result_victory_anchor_names: Array[String] = rules.result_dialogue_anchor_names(2, "victory")
	var mission_five_result_defeat_anchor_names: Array[String] = rules.result_dialogue_anchor_names(5, "defeat")
	var mission_eleven_result_defeat_anchor_names: Array[String] = rules.result_dialogue_anchor_names(11, "defeat")
	var mission_twelve_result_victory_anchor_names: Array[String] = rules.result_dialogue_anchor_names(12, "victory")
	var mission_thirteen_result_defeat_anchor_names: Array[String] = rules.result_dialogue_anchor_names(13, "defeat")
	var mission_fourteen_result_victory_anchor_names: Array[String] = rules.result_dialogue_anchor_names(14, "victory")
	var mission_fifteen_result_defeat_anchor_names: Array[String] = rules.result_dialogue_anchor_names(15, "defeat")

	_expect(loaded.has(12), "mission setup base JSON should load mission 12 by integer id")
	_expect(loaded.has(15), "mission setup base JSON should load mission 15 by integer id")
	_expect((loaded[2] as Dictionary)["player_flag_cell"] == Vector2i(3, 8), "mission setup base JSON should convert player flag coordinates")
	_expect((loaded[11] as Dictionary)["cursor_cell"] == Vector2i(5, 10), "mission setup base JSON should convert cursor coordinates")
	_expect(((loaded[5] as Dictionary).get("event_anchor_cells", {}) as Dictionary).get("granary_gate_cell", Vector2i(-1, -1)) == Vector2i(15, 9), "mission setup base JSON should convert mission five event anchor cells")
	_expect(mission_two["enemy_flag_cell"] == Vector2i(18, 8), "mission setup should read flag coordinates from JSON base data")
	_expect(mission_eleven["deployment_limit"] == 6, "mission setup should read deployment limit from JSON base data")
	_expect(str(mission_eleven["opening_log"]).contains("桥口、湖汊、城心"), "mission setup should read the updated Hongdu opening log from JSON base data")
	_expect(str((loaded[10] as Dictionary)["status_text"]).contains("先别硬拼"), "mission 10 base setup text should carry the Longwan trap-first identity")
	_expect(str((loaded[11] as Dictionary)["status_text"]).contains("桥口、湖汊、城心"), "mission 11 base setup text should carry the Hongdu three-breath identity")
	_expect(str((loaded[12] as Dictionary)["status_text"]).contains("廖永忠"), "mission 12 base setup text should name the water-lane commander")
	_expect(str((loaded[13] as Dictionary)["status_text"]).contains("府衙名头"), "mission 13 base setup text should carry the new siege identity")
	_expect(str((loaded[14] as Dictionary)["opening_log"]).contains("河线"), "mission 14 base setup should describe the river line")
	_expect(str((loaded[15] as Dictionary)["opening_log"]).contains("御道"), "mission 15 base setup should describe the palace approach")
	_expect(mission_twelve_event_anchors.get("side_waterlane_cell", Vector2i(-1, -1)) == Vector2i(9, 9), "mission setup should expose mission twelve side-waterlane event anchors")
	_expect(mission_thirteen_event_anchors.get("main_street_cell", Vector2i(-1, -1)) == Vector2i(10, 9), "mission setup should expose mission thirteen main-street event anchors")
	_expect(mission_fourteen_event_anchors.get("river_line_cell", Vector2i(-1, -1)) == Vector2i(11, 10), "mission setup should expose mission fourteen river-line event anchors")
	_expect(mission_fifteen_event_anchors.get("imperial_way_cell", Vector2i(-1, -1)) == Vector2i(10, 8), "mission setup should expose mission fifteen imperial-way event anchors")
	_expect(mission_four_event_anchors.get("gate_tower_cell", Vector2i(-1, -1)) == Vector2i(8, 8), "mission setup should expose mission four gate-tower event anchors")
	_expect(mission_four_event_anchors.get("riverbank_lane_cell", Vector2i(-1, -1)) == Vector2i(13, 10), "mission setup should expose mission four riverbank event anchors")
	_expect(mission_nine_event_anchors.get("command_axis_cell", Vector2i(-1, -1)) == Vector2i(10, 9), "mission setup should expose mission nine command-axis event anchors")
	_expect(mission_nine_event_anchors.get("drill_ground_cell", Vector2i(-1, -1)) == Vector2i(13, 7), "mission setup should expose mission nine drill-ground event anchors")
	_expect(mission_two_event_anchors.get("camp_gate_cell", Vector2i(-1, -1)) == Vector2i(18, 11), "mission setup should expose mission two camp-gate event anchors")
	_expect(mission_two_event_anchors.get("forest_flank_cell", Vector2i(-1, -1)) == Vector2i(8, 5), "mission setup should expose mission two forest-flank event anchors")
	_expect(mission_three_event_anchors.get("vanguard_break_cell", Vector2i(-1, -1)) == Vector2i(10, 6), "mission setup should expose mission three vanguard-break event anchors")
	_expect(mission_three_event_anchors.get("command_post_cell", Vector2i(-1, -1)) == Vector2i(10, 4), "mission setup should expose mission three command-post event anchors")
	_expect((mission_eleven["units"] as Array).size() == 13, "mission setup should preserve unit lists from code fallback during base migration")
	_expect((mission_four["units"] as Array).size() > 0, "mission setup should still preserve mission four unit lists from code fallback during base migration")
	_expect((mission_nine["units"] as Array).size() > 0, "mission setup should still preserve mission nine unit lists from code fallback during base migration")
	_expect((mission_twelve["units"] as Array).size() > 0, "mission setup should still preserve mission twelve unit lists from code fallback during base migration")
	_expect((mission_thirteen["units"] as Array).size() > 0, "mission setup should still preserve mission thirteen unit lists from code fallback during base migration")
	_expect((mission_fourteen["units"] as Array).size() > 0, "mission setup should still preserve mission fourteen unit lists from code fallback during base migration")
	_expect((mission_fifteen["units"] as Array).size() > 0, "mission setup should still preserve mission fifteen unit lists from code fallback during base migration")
	_expect((mission_three["units"] as Array).size() > 0, "mission setup should still preserve mission three unit lists from code fallback during base migration")
	_expect(mission_six_event_anchors.get("bridgehead_cell", Vector2i(-1, -1)) == Vector2i(10, 8), "mission setup should expose mission six crossing event anchors")
	_expect(mission_eight_event_anchors.get("yamen_front_cell", Vector2i(-1, -1)) == Vector2i(17, 8), "mission setup should expose mission eight city-order event anchors")
	_expect(mission_ten_event_anchors.get("bay_waterline_cell", Vector2i(-1, -1)) == Vector2i(9, 8), "mission setup should expose mission ten bay ambush event anchors")
	_expect(mission_five_event_anchors.get("granary_inner_cell", Vector2i(-1, -1)) == Vector2i(16, 9), "mission setup should expose mission five warehouse event anchors")
	_expect(mission_seven_event_anchors.get("wallhead_upper_cell", Vector2i(-1, -1)) == Vector2i(16, 6), "mission setup should expose mission seven wallhead event anchors")
	_expect(mission_eleven_event_anchors.get("bridge_front_pressure_cell", Vector2i(-1, -1)) == Vector2i(12, 8), "mission setup should expose mission eleven bridge-front event anchors")
	_expect(mission_four_turn_anchor_names == ["gate_tower_cell", "riverbank_lane_cell", "player_flag_cell"], "mission setup should expose mission four turn-event anchor links around gate, riverbank, and blue flag")
	_expect(mission_nine_turn_anchor_names == ["player_flag_cell", "drill_ground_cell", "command_axis_cell", "barracks_cell"], "mission setup should expose mission nine turn-event anchor links around flag, drill ground, axis, and barracks")
	_expect(mission_twelve_turn_anchor_names == ["side_waterlane_cell", "outer_ring_ship_cell", "flagship_front_cell"], "mission setup should expose mission twelve turn-event anchor links around waterlane, outer ring, and flagship front")
	_expect(mission_thirteen_turn_anchor_names == ["main_street_cell", "inner_wall_cell", "enemy_flag_cell"], "mission setup should expose mission thirteen turn-event anchor links around main street, inner wall, and yamen front")
	_expect(mission_fourteen_turn_anchor_names == ["left_flank_cell", "right_flank_cell", "river_line_cell"], "mission setup should expose mission fourteen turn-event anchor links around both flanks and river line")
	_expect(mission_fifteen_turn_anchor_names == ["outer_gate_cell", "side_gate_cell", "imperial_way_cell", "inner_wall_cell"], "mission setup should expose mission fifteen turn-event anchor links around the layered palace gates")
	_expect(mission_two_turn_anchor_names == ["player_flag_cell", "camp_gate_cell", "forest_flank_cell"], "mission setup should expose mission two turn-event anchor links in defensive order")
	_expect(mission_three_turn_anchor_names == ["vanguard_break_cell", "central_line_cell", "left_wing_cell", "right_wing_cell"], "mission setup should expose mission three turn-event anchor links across the formation front")
	_expect(mission_five_turn_anchor_names == ["drying_yard_cell", "granary_gate_cell"], "mission setup should expose mission five turn-event anchor links in dialogue order")
	_expect(mission_ten_turn_anchor_names == ["bay_waterline_cell", "cutoff_lane_cell", "enemy_flag_cell"], "mission setup should expose mission ten turn-event links including the retreat fort")
	_expect(mission_eleven_turn_anchor_names == ["bridge_choke_cell", "east_pressure_lane_cell", "player_flag_cell"], "mission setup should expose mission eleven turn-event links including the blue flag pressure")
	_expect(mission_four_threat_anchor_names == ["gate_tower_cell", "riverbank_lane_cell", "player_flag_cell"], "mission setup should expose mission four threat-forecast anchors around gate, riverbank, and blue flag")
	_expect(mission_nine_threat_anchor_names == ["player_flag_cell", "command_axis_cell", "drill_ground_cell"], "mission setup should expose mission nine threat-forecast anchors around blue flag, axis, and drill ground")
	_expect(mission_twelve_threat_anchor_names == ["side_waterlane_cell", "flagship_front_cell", "outer_ring_ship_cell"], "mission setup should expose mission twelve threat-forecast anchors around side waterlane and flagship pressure")
	_expect(mission_thirteen_threat_anchor_names == ["gate_entry_cell", "main_street_cell"], "mission setup should expose mission thirteen threat-forecast anchors around gate entry and main street")
	_expect(mission_fourteen_threat_anchor_names == ["left_flank_cell", "right_flank_cell", "river_line_cell"], "mission setup should expose mission fourteen threat-forecast anchors around both flanks and river line")
	_expect(mission_fifteen_threat_anchor_names == ["outer_gate_cell", "imperial_way_cell", "inner_wall_cell"], "mission setup should expose mission fifteen threat-forecast anchors around outer gate, imperial way, and inner wall")
	_expect(mission_two_threat_anchor_names == ["player_flag_cell", "camp_gate_cell", "forest_flank_cell"], "mission setup should expose mission two threat-forecast anchors around flag, gate, and flank")
	_expect(mission_three_threat_anchor_names == ["vanguard_break_cell", "central_line_cell", "command_post_cell"], "mission setup should expose mission three threat-forecast anchors around the breakthrough lane")
	_expect(mission_four_camp_anchor_names == ["gate_tower_cell", "riverbank_lane_cell", "player_flag_cell"], "mission setup should expose mission four camp-advice anchor links")
	_expect(mission_nine_camp_anchor_names == ["player_flag_cell", "command_axis_cell", "drill_ground_cell", "barracks_cell"], "mission setup should expose mission nine deployment-advice anchor links")
	_expect(mission_twelve_camp_anchor_names == ["side_waterlane_cell", "outer_ring_ship_cell", "flagship_front_cell"], "mission setup should expose mission twelve camp-advice anchor links")
	_expect(mission_thirteen_camp_anchor_names == ["gate_entry_cell", "main_street_cell", "side_lane_cell"], "mission setup should expose mission thirteen deployment-advice anchor links")
	_expect(mission_fourteen_camp_anchor_names == ["river_line_cell", "left_flank_cell", "right_flank_cell", "central_crossing_cell"], "mission setup should expose mission fourteen camp-advice anchor links")
	_expect(mission_fifteen_camp_anchor_names == ["outer_gate_cell", "side_gate_cell", "imperial_way_cell", "inner_wall_cell"], "mission setup should expose mission fifteen deployment-advice anchor links")
	_expect(mission_two_camp_anchor_names == ["player_flag_cell", "camp_gate_cell", "forest_flank_cell", "enemy_flag_cell"], "mission setup should expose mission two camp-advice anchor links")
	_expect(mission_three_camp_anchor_names == ["vanguard_break_cell", "left_wing_cell", "right_wing_cell", "command_post_cell"], "mission setup should expose mission three deployment-advice anchor links")
	_expect(mission_six_threat_anchor_names == ["bridgehead_cell", "shallows_crossing_cell", "opposite_wharf_cell"], "mission setup should expose mission six threat-forecast anchor links in warning order")
	_expect(mission_eight_camp_anchor_names == ["yamen_front_cell", "main_street_cell", "residential_order_cell"], "mission setup should expose mission eight camp-advice anchor links")
	_expect(mission_eleven_camp_anchor_names == ["bridge_choke_cell", "east_pressure_lane_cell", "player_flag_cell"], "mission setup should expose mission eleven deployment-advice anchor links")
	_expect(mission_four_status_anchor_names == ["gate_tower_cell", "riverbank_lane_cell", "player_flag_cell"], "mission setup should expose mission four status-text anchor links")
	_expect(mission_nine_opening_anchor_names == ["player_flag_cell", "command_axis_cell", "drill_ground_cell", "barracks_cell"], "mission setup should expose mission nine opening-log anchor links")
	_expect(mission_twelve_status_anchor_names == ["side_waterlane_cell", "flagship_front_cell", "outer_ring_ship_cell"], "mission setup should expose mission twelve status-text anchor links")
	_expect(mission_thirteen_opening_anchor_names == ["gate_entry_cell", "main_street_cell", "side_lane_cell"], "mission setup should expose mission thirteen opening-log anchor links")
	_expect(mission_fourteen_status_anchor_names == ["river_line_cell", "left_flank_cell", "right_flank_cell"], "mission setup should expose mission fourteen status-text anchor links")
	_expect(mission_fifteen_opening_anchor_names == ["side_gate_cell", "imperial_way_cell", "inner_wall_cell", "enemy_flag_cell"], "mission setup should expose mission fifteen opening-log anchor links")
	_expect(mission_two_status_anchor_names == ["player_flag_cell", "camp_gate_cell", "forest_flank_cell", "enemy_flag_cell"], "mission setup should expose mission two status-text anchor links")
	_expect(mission_three_opening_anchor_names == ["vanguard_break_cell", "central_line_cell", "left_wing_cell", "right_wing_cell", "command_post_cell"], "mission setup should expose mission three opening-log anchor links")
	_expect(mission_ten_status_anchor_names == ["bay_waterline_cell", "ambush_woods_cell", "cutoff_lane_cell"], "mission setup should expose mission ten status-text anchor links")
	_expect(mission_eleven_opening_anchor_names == ["bridge_choke_cell", "bridge_front_pressure_cell", "player_flag_cell"], "mission setup should expose mission eleven opening-log anchor links")
	_expect(mission_two_result_victory_anchor_names == ["enemy_flag_cell", "camp_gate_cell", "player_flag_cell"], "mission setup should expose mission two victory result-dialogue anchors around red flag, camp gate, and blue-flag morale")
	_expect(mission_five_result_defeat_anchor_names == ["granary_gate_cell", "drying_yard_cell", "granary_inner_cell"], "mission setup should expose mission five defeat result-dialogue anchors around the blocked granary approach")
	_expect(mission_eleven_result_defeat_anchor_names == ["player_flag_cell", "bridge_choke_cell", "bridge_front_pressure_cell"], "mission setup should expose mission eleven defeat result-dialogue anchors around blue flag and bridge pressure")
	_expect(mission_twelve_result_victory_anchor_names == ["flagship_front_cell", "side_waterlane_cell", "outer_ring_ship_cell"], "mission setup should expose mission twelve victory result-dialogue anchors around flagship, waterlane, and outer ring")
	_expect(mission_thirteen_result_defeat_anchor_names == ["gate_entry_cell", "main_street_cell", "side_lane_cell"], "mission setup should expose mission thirteen defeat result-dialogue anchors around gate entry, main street, and side lane")
	_expect(mission_fourteen_result_victory_anchor_names == ["river_line_cell", "central_crossing_cell", "left_flank_cell", "right_flank_cell"], "mission setup should expose mission fourteen victory result-dialogue anchors around river line, crossing, and flanks")
	_expect(mission_fifteen_result_defeat_anchor_names == ["side_gate_cell", "imperial_way_cell", "inner_wall_cell", "enemy_flag_cell"], "mission setup should expose mission fifteen defeat result-dialogue anchors around side gate, imperial way, inner wall, and palace core")

func _test_mission_briefs_include_project_book_objectives() -> void:
	var rules = MissionRules.new()
	var mission_one: Dictionary = rules.get_mission_brief(1)
	var mission_two: Dictionary = rules.get_mission_brief(2)

	_expect(mission_one["title"] == "第 1 关：乱世求生", "mission 1 title should come from mission data")
	_expect(mission_one["victory"] == "击败流寇头目", "mission 1 victory text should be explicit")
	_expect(mission_one["defeat"] == "朱元璋撤退", "mission 1 defeat text should be explicit")
	_expect(mission_one["optional"] == "护送 2 名村民沿溪桥撤离", "mission 1 optional objective should match the current escape gameplay")
	_expect(mission_one["teaching"] == "移动、护送、卡位与撤离", "mission 1 teaching focus should reflect the escort sample mission")
	_expect(str(mission_one["campaign"]).contains("破村"), "mission 1 should define the broken-village escape story")
	_expect(str(mission_one["campaign"]).contains("田埂"), "mission 1 should match the redesigned terrain story")
	_expect(mission_two["title"] == "第 2 关：投身濠州", "mission 2 title should come from mission data")
	_expect(mission_two["optional"] == "至少 4 名我方单位存活", "mission 2 optional objective should be explicit")
	_expect(rules.get_mission_brief(4)["title"] == "第 4 关：滁州保卫战", "mission 4 title should be defined")
	_expect(str(rules.get_mission_brief(4)["victory"]).contains("守住蓝旗"), "mission 4 victory should focus on defense")
	_expect(rules.get_mission_brief(5)["title"] == "第 5 关：和州取粮", "mission 5 title should be defined")
	_expect(str(rules.get_mission_brief(5)["victory"]).contains("占领红旗"), "mission 5 victory should focus on capturing the grain store")
	_expect(rules.get_mission_brief(6)["title"] == "第 6 关：采石渡口", "mission 6 title should be defined")
	_expect(str(rules.get_mission_brief(6)["victory"]).contains("渡口"), "mission 6 victory should focus on the crossing")
	_expect(str(rules.get_mission_brief(6)["campaign"]).contains("渡江"), "mission 6 should define campaign progression text")
	_expect(rules.get_mission_brief(7)["title"] == "第 7 关：集庆城外", "mission 7 title should be defined")
	_expect(str(rules.get_mission_brief(7)["victory"]).contains("城门"), "mission 7 victory should focus on the city gate")
	_expect(rules.get_mission_brief(8)["title"] == "第 8 关：应天安民", "mission 8 title should be defined")
	_expect(str(rules.get_mission_brief(8)["campaign"]).contains("治城"), "mission 8 should define campaign governance text")
	_expect(rules.get_mission_brief(9)["title"] == "第 9 关：应天整军", "mission 9 title should be defined")
	_expect(str(rules.get_mission_brief(9)["victory"]).contains("蓝旗"), "mission 9 victory should focus on defense")
	_expect(rules.get_mission_brief(10)["title"] == "第 10 关：龙湾设伏", "mission 10 title should be defined")
	_expect(str(rules.get_mission_brief(10)["campaign"]).contains("主动气"), "mission 10 should define Longwan as a fight to flip river initiative")
	_expect(rules.get_mission_brief(11)["title"] == "第 11 关：洪都驰援", "mission 11 title should be defined")
	_expect(str(rules.get_mission_brief(11)["victory"]).contains("守住蓝旗"), "mission 11 victory should focus on relief defense")
	_expect(str(rules.get_mission_brief(2)["teaching"]).contains("营门续气"), "mission 2 teaching should now reflect the late camp-gate sustain")
	_expect(str(rules.get_mission_brief(6)["teaching"]).contains("对岸立足"), "mission 6 teaching should now reflect the post-crossing foothold")
	_expect(str(rules.get_mission_brief(10)["teaching"]).contains("水寨封退"), "mission 10 teaching should now reflect sealing the retreat at Longwan")
	_expect(str(rules.get_mission_brief(11)["teaching"]).contains("三线死守"), "mission 11 teaching should reflect the three-line Hongdu defense")
	_expect(rules.get_mission_brief(12)["title"] == "第 12 关：鄱阳湖决战", "mission 12 title should be defined")
	_expect(str(rules.get_mission_brief(12)["teaching"]).contains("廖永忠"), "mission 12 teaching should now name Liao Yongzhong's water-lane role")
	_expect(str(rules.get_mission_brief(12)["campaign"]).contains("火龙枪"), "mission 12 should define the flagship-and-firearms lake battle text")
	_expect(str(rules.get_mission_brief(13)["teaching"]).contains("主街夺口"), "mission 13 teaching should center the main-street breakthrough")
	_expect(str(rules.get_mission_brief(14)["campaign"]).contains("河线与两翼"), "mission 14 campaign should center the river line and cavalry wings")
	_expect(str(rules.get_mission_brief(15)["teaching"]).contains("分层破门"), "mission 15 teaching should center the layered palace breach")
	_expect(rules.max_mission_id() >= 13, "mission rules should report the current max mission id (13+)")

func _test_mission_objective_summary_uses_brief_and_runtime_progress() -> void:
	var rules = MissionRules.new()

	_expect(
		rules.objective_summary(1, 1, 2) == "胜利：击败流寇头目；失败：朱元璋撤退；可选：护送 2 名村民沿溪桥撤离（当前 1/2）；教学：移动、护送、卡位与撤离",
		"mission 1 objective summary should include victory, defeat, optional, and teaching text"
	)
	_expect(
		rules.objective_summary(2, 4, 4) == "胜利：占领红旗或击败元军指挥；失败：朱元璋撤退，或蓝旗被夺；可选：至少 4 名我方单位存活（当前 4/4）；教学：蓝旗营心、营门续气、林侧分压",
		"mission 2 objective summary should include survivor progress"
	)
	_expect(
		rules.objective_summary(4, 5, 4) == "胜利：守住蓝旗至第 5 回合，或击败元军先锋；失败：朱元璋撤退，或蓝旗被夺；可选：至少 4 名我方单位存活（当前 5/4）；教学：门楼守旗、河岸续气、侧路拦截",
		"mission 4 objective summary should include survivor progress and defense text"
	)
	_expect(
		rules.objective_summary(5, 4, 4) == "胜利：占领红旗粮仓，或击败守粮官；失败：朱元璋撤退；可选：至少 4 名我方单位存活（当前 4/4）；教学：仓门争粮、晒谷场开路、粮道续军",
		"mission 5 objective summary should include grain capture text"
	)
	_expect(
		rules.objective_summary(6, 4, 4) == "胜利：占领红旗渡口，或击败渡口守将；失败：朱元璋撤退；可选：至少 4 名我方单位存活（当前 4/4）；教学：桥头卡口、浅滩争渡、对岸立足",
		"mission 6 objective summary should include crossing capture text"
	)
	_expect(
		rules.objective_summary(7, 4, 4) == "胜利：占领红旗城门，或击败城门守将；失败：朱元璋撤退；可选：至少 4 名我方单位存活（当前 4/4）；教学：护城河找口、门道破关、入门续攻",
		"mission 7 objective summary should include city gate capture text"
	)
	_expect(
		rules.objective_summary(8, 5, 5) == "胜利：占领红旗府衙，或击败残元都尉；失败：朱元璋撤退；可选：至少 5 名我方单位存活（当前 5/5）；教学：府衙镇心、主街稳民、开门归城",
		"mission 8 objective summary should include city order text"
	)
	_expect(
		rules.objective_summary(9, 5, 5) == "胜利：守住蓝旗至第 5 回合，或击败残部统领；失败：朱元璋撤退，或蓝旗被夺；可选：至少 5 名我方单位存活（当前 5/5）；教学：蓝旗营心、军府稳阵、号令立军",
		"mission 9 objective summary should include defensive drill text"
	)
	_expect(
		rules.objective_summary(10, 5, 5) == "胜利：占领红旗水寨，或击败陈军先锋；失败：朱元璋撤退；可选：至少 5 名我方单位存活（当前 5/5）；教学：水湾设伏、断腰收口、水寨封退",
		"mission 10 objective summary should include Longwan ambush text"
	)
	_expect(
		rules.objective_summary(11, 5, 5) == "胜利：守住蓝旗至第 5 回合，或击败陈军都督；失败：朱文正撤退，或蓝旗被夺；可选：至少 5 名我方单位存活（当前 5/5）；教学：三线死守、桥口补位、城心续气",
		"mission 11 objective summary should include Hongdu relief text"
	)

func _test_mission_status_hints_explain_escape_pressure() -> void:
	var rules = MissionRules.new()
	var main_scene := MainSceneScript.new()
	main_scene.current_mission = 1

	var hint_text := rules.status_hint_text(1)
	_expect(hint_text.contains("自动撤离"), "mission 1 status hint should explain civilian auto-escape")
	_expect(hint_text.contains("贴身"), "mission 1 status hint should explain the stop condition")
	_expect(hint_text.contains("优先追乡民"), "mission 1 status hint should explain enemy target pressure")
	_expect(main_scene._with_mission_status_hint("第 1 回合。我方行动。").contains("提示："), "main scene should append mission hint text to battlefield status")
	_expect(main_scene._with_mission_status_hint("第 1 回合。我方行动。").contains("乡民"), "mission 1 battlefield status should mention civilians")

	main_scene.current_mission = 2
	_expect(rules.status_hint_text(2).contains("蓝旗"), "mission 2 status hint should explain the camp heart")
	_expect(rules.status_hint_text(4).contains("门楼"), "mission 4 status hint should explain the gate defense")
	_expect(rules.status_hint_text(5).contains("晒谷场"), "mission 5 status hint should explain the granary fire lane")
	_expect(rules.status_hint_text(6).contains("浅滩"), "mission 6 status hint should explain the crossing layers")
	_expect(rules.status_hint_text(7).contains("墙头"), "mission 7 status hint should explain the gate assault flow")
	_expect(rules.status_hint_text(8).contains("军纪"), "mission 8 status hint should explain order before expansion")
	_expect(rules.status_hint_text(9).contains("军府"), "mission 9 status hint should explain the command core")
	_expect(rules.status_hint_text(10).contains("水湾"), "mission 10 status hint should explain the ambush pocket")
	_expect(rules.status_hint_text(11).contains("湖汊"), "mission 11 status hint should explain the Hongdu waterways")
	_expect(rules.status_hint_text(12).contains("侧水道"), "mission 12 status hint should explain the lake battle lanes")
	_expect(rules.status_hint_text(13).contains("十字主街"), "mission 13 status hint should explain the Pingjiang street push")
	_expect(rules.status_hint_text(14).contains("河线"), "mission 14 status hint should explain the northern river line")
	_expect(rules.status_hint_text(15).contains("御道"), "mission 15 status hint should explain the palace route pressure")
	_expect(main_scene._with_mission_status_hint("第 1 回合。我方行动。").contains("红旗"), "main scene should append non-mission-1 hints once they exist")
	main_scene.free()

func _test_mission_threat_forecast_texts_preview_incoming_pressure() -> void:
	var rules = MissionRules.new()
	var main_scene := MainSceneScript.new()

	_expect(rules.threat_forecast_text(1, 1).contains("第 2 回合"), "mission 1 turn 1 forecast should preview the turn 2 spike")
	_expect(rules.threat_forecast_text(1, 1).contains("弓手"), "mission 1 turn 1 forecast should mention the ranged chaser")
	_expect(rules.threat_forecast_text(1, 2).contains("第 3 回合"), "mission 1 turn 2 forecast should preview the rear chaser")
	_expect(rules.threat_forecast_text(1, 3) == "", "mission 1 forecast should clear after the planned chase waves")
	_expect(rules.threat_forecast_text(2, 1).contains("蓝旗营心"), "mission 2 forecast should preview the camp-heart pressure")
	_expect(rules.threat_forecast_text(2, 3).contains("第 4 回合"), "mission 2 turn 3 forecast should preview reopening the camp gate")
	_expect(rules.threat_forecast_text(3, 1).contains("中线"), "mission 3 forecast should preview the opening formation pressure")
	_expect(rules.threat_forecast_text(3, 3).contains("第 4 回合"), "mission 3 turn 3 forecast should preview holding the line together")
	_expect(rules.threat_forecast_text(4, 1).contains("门楼和河岸"), "mission 4 forecast should preview the split defense fronts")
	_expect(rules.threat_forecast_text(4, 3).contains("第 4 回合"), "mission 4 turn 3 forecast should preview the city-trust pressure")
	_expect(rules.threat_forecast_text(5, 1).contains("晒谷场"), "mission 5 forecast should preview the granary fire lane")
	_expect(rules.threat_forecast_text(5, 3).contains("第 4 回合"), "mission 5 turn 3 forecast should preview securing the granary footprint")
	_expect(rules.threat_forecast_text(6, 1).contains("桥头、浅滩、码头"), "mission 6 forecast should preview the layered crossing pressure")
	_expect(rules.threat_forecast_text(6, 3).contains("第 4 回合"), "mission 6 turn 3 forecast should preview the post-crossing foothold")
	_expect(rules.threat_forecast_text(7, 1).contains("墙头和门道"), "mission 7 forecast should preview the gate-lane pressure")
	_expect(rules.threat_forecast_text(7, 3).contains("第 4 回合"), "mission 7 turn 3 forecast should preview the gate-break timing")
	_expect(rules.threat_forecast_text(8, 1).contains("府衙和主街"), "mission 8 forecast should preview the city-center discipline pressure")
	_expect(rules.threat_forecast_text(8, 3).contains("第 4 回合"), "mission 8 turn 3 forecast should preview the city reopening beat")
	_expect(rules.threat_forecast_text(9, 1).contains("蓝旗、军府、校场"), "mission 9 forecast should preview the drill-ground pressure")
	_expect(rules.threat_forecast_text(9, 3).contains("第 4 回合"), "mission 9 turn 3 forecast should preview holding discipline through turn 4")
	_expect(rules.threat_forecast_text(13, 1).contains("主街口"), "mission 13 turn 1 forecast should preview the first street choke")
	_expect(rules.threat_forecast_text(10, 1).contains("先别亮刀"), "mission 10 turn 1 forecast should preserve the trap-first Longwan identity")
	_expect(rules.threat_forecast_text(10, 3).contains("第 4 回合"), "mission 10 turn 3 forecast should preview crushing the bay on turn 4")
	_expect(rules.threat_forecast_text(11, 1).contains("三口气"), "mission 11 turn 1 forecast should preserve the three-breath Hongdu identity")
	_expect(rules.threat_forecast_text(11, 3).contains("第 4 回合"), "mission 11 turn 3 forecast should preview the late Hongdu breath test")
	_expect(rules.threat_forecast_text(12, 1).contains("侧水道和旗舰"), "mission 12 turn 1 forecast should preserve the flagship-and-lane pressure")
	_expect(rules.threat_forecast_text(12, 2).contains("别贪追沉船"), "mission 12 turn 2 forecast should preserve the mid-battle fire-lane discipline")
	_expect(rules.threat_forecast_text(12, 3).contains("第 4 回合"), "mission 12 turn 3 forecast should preview the late firestorm push")
	_expect(rules.threat_forecast_text(13, 2).contains("张士信"), "mission 13 turn 2 forecast should preview the inner-city counterpressure")
	_expect(rules.threat_forecast_text(13, 3).contains("第 4 回合"), "mission 13 turn 3 forecast should preview the yamen stand")
	_expect(rules.threat_forecast_text(14, 1).contains("铁骑"), "mission 14 turn 1 forecast should preview the cavalry flanks")
	_expect(rules.threat_forecast_text(14, 3).contains("强渡"), "mission 14 turn 3 forecast should preview the river-crossing spike")
	_expect(rules.threat_forecast_text(15, 1).contains("外门"), "mission 15 turn 1 forecast should preview the outer-gate fake finish")
	_expect(rules.threat_forecast_text(15, 2).contains("偏门"), "mission 15 turn 2 forecast should preview the side-gate split")
	_expect(rules.threat_forecast_text(2, 1).contains("蓝旗营心"), "mission 2 turn 1 forecast should preview the camp-heart split pressure")

	main_scene.current_mission = 1
	main_scene.turn_number = 1
	_expect(main_scene._threat_forecast_text().contains("第 2 回合"), "main scene should expose mission 1 forecast text on turn 1")
	main_scene.turn_number = 2
	_expect(main_scene._threat_forecast_text().contains("后路"), "main scene should expose the rear chase warning on turn 2")
	main_scene.current_mission = 13
	main_scene.turn_number = 2
	_expect(main_scene._threat_forecast_text().contains("张士信"), "main scene should expose late-mission forecast text once defined")
	main_scene.current_mission = 15
	main_scene.turn_number = 3
	_expect(main_scene._threat_forecast_text().contains("第 4 回合"), "main scene should expose palace forecast text on turn 3")
	main_scene.current_mission = 2
	main_scene.turn_number = 1
	_expect(main_scene._threat_forecast_text().contains("蓝旗营心"), "main scene should expose the new front-half forecast text once defined")
	main_scene.free()

func _test_mission_setup_contains_units_flags_and_opening_text() -> void:
	var rules = MissionRules.new()
	var loader = MissionDataLoader.new()
	var loaded_setup_units := loader.load_setup_units_by_int_id("res://data/missions/mission_setup_units.json", {})
	var loaded_briefs := loader.load_dictionary_by_int_id("res://data/missions/mission_briefs.json", {})
	var loaded_setup_base := loader.load_setup_base_by_int_id("res://data/missions/mission_setups_base.json", {})
	var loaded_terrain_specs := loader.load_terrain_specs_by_int_id("res://data/missions/mission_terrain_specs.json", {})
	var mission_one: Dictionary = rules.get_mission_setup(1)
	var mission_two: Dictionary = rules.get_mission_setup(2)
	var mission_one_units: Array = mission_one["units"]
	var mission_two_units: Array = mission_two["units"]
	var mission_two_loaded_units := (loaded_setup_units.get(2, {}) as Dictionary).get("units", []) as Array

	_expect(loaded_briefs.size() == 15, "external mission brief json should cover all fifteen missions")
	_expect(loaded_setup_base.size() == 15, "external mission setup-base json should cover all fifteen missions")
	_expect(loaded_terrain_specs.size() == 15, "external terrain-spec json should cover all fifteen missions")
	_expect(not loaded_setup_units.is_empty(), "setup unit loader should read external unit json")
	_expect(loaded_setup_units.size() == 15, "external setup-unit json should cover all fifteen missions")
	_expect((mission_two_loaded_units[0] as Dictionary)["pos"] is Vector2i, "setup unit loader should convert unit positions to Vector2i")
	_expect(mission_one["has_flags"] == false, "mission 1 should not use flag objectives yet")
	_expect(mission_one["cursor_cell"] == Vector2i(3, 7), "mission 1 should start cursor on Zhu Yuanzhang")
	_expect(mission_one_units.size() == 8, "mission 1 should define two controllable players, two civilian NPCs, and four enemies")
	_expect(str(mission_one_units[0]["name"]) == "朱元璋", "mission 1 first unit should be Zhu Yuanzhang")
	_expect(str(mission_one_units[0]["class_id"]) == "zhu_commander", "mission 1 Zhu should define a class id")
	_expect(str(mission_one_units[0]["innate_skill"]) == "hongwu_rule", "mission 1 Zhu should define Hongwu innate skill")
	_expect(str(mission_one_units[1]["innate_skill"]) == "iron_wall", "mission 1 Tang should define Iron Wall innate skill")
	_expect(int(mission_one_units[0]["level"]) == 1, "mission 1 Zhu should start at level 1")
	_expect(int(mission_one_units[0]["exp"]) == 0, "mission 1 Zhu should start with 0 exp")
	_expect(int(mission_one_units[1]["hp"]) == 20, "mission 1 should preserve Tang He's wounded starting HP")
	_expect((mission_one_units[0]["pos"] as Vector2i) == Vector2i(3, 7), "mission 1 Zhu should guard the rear of the escape group")
	_expect((mission_one_units[2]["pos"] as Vector2i).x > (mission_one_units[0]["pos"] as Vector2i).x, "mission 1 civilians should be ahead of Zhu on the escape route")
	_expect(str(mission_one_units[2]["name"]) == "乡民", "mission 1 should place protected civilians on the field")
	_expect(bool(mission_one_units[2]["npc"]), "mission 1 civilians should be friendly NPCs")
	_expect(str(mission_one_units[2]["class_id"]) == "civilian", "mission 1 civilians should use civilian class id")
	_expect(str(mission_one_units[4]["name"]).contains("拦路"), "mission 1 should mark front blockers as roadblock enemies")
	_expect((mission_one_units[4]["pos"] as Vector2i).x > (mission_one_units[2]["pos"] as Vector2i).x, "mission 1 blockers should stand ahead on the escape route")
	_expect((mission_one_units[4]["pos"] as Vector2i).x <= 8, "mission 1 first blocker should create an earlier chokepoint")
	_expect((mission_one_units[5]["pos"] as Vector2i).x <= 10, "mission 1 second blocker should close the path bend instead of standing too far away")
	_expect((mission_one_units[6]["pos"] as Vector2i).y < (mission_one_units[0]["pos"] as Vector2i).y, "mission 1 archer should chase from the upper side")
	_expect((mission_one_units[7]["pos"] as Vector2i).y < (mission_one_units[0]["pos"] as Vector2i).y, "mission 1 boss should chase from the upper side")
	_expect(str(mission_one["status_text"]).contains("破村"), "mission 1 status should match the redesigned escape map")
	_expect(str(mission_one["status_text"]).contains("卡口"), "mission 1 status should explain the front chokepoint")
	_expect(str(mission_one["status_text"]).contains("溪桥"), "mission 1 status should point to the escape destination")
	_expect(str(mission_one["opening_log"]).contains("田埂"), "mission 1 opening log should explain the escape route")
	_expect(str(mission_one["opening_log"]).contains("乡民"), "mission 1 opening log should explain who Zhu and Tang are protecting")
	_expect(str(mission_one["opening_log"]).contains("贴身"), "mission 1 opening log should explain when civilians are stopped")
	_expect(str(mission_one["opening_log"]).contains("卡口"), "mission 1 opening log should explain the front roadblock")

	_expect(mission_two["has_flags"] == true, "mission 2 should use flag objectives")
	_expect(mission_two["player_flag_cell"] == Vector2i(3, 8), "mission 2 should define the blue allied flag")
	_expect(mission_two["enemy_flag_cell"] == Vector2i(18, 8), "mission 2 should define the red enemy flag")
	_expect(mission_two["optional_survivor_goal"] == 4, "mission 2 should define the optional survivor goal")
	_expect(mission_two_units.size() == 9, "mission 2 should define five players and four enemies")
	_expect(int(mission_two_units[2]["hp"]) == 12, "mission 2 should preserve the wounded militia starting HP")
	_expect(str(mission_two_units[3]["class_id"]) == "spearman", "mission 2 spear militia should define a spearman class")
	_expect(str(mission_two["status_text"]).contains("蓝旗营心"), "mission 2 status should explain the allied rally point")
	_expect(str(mission_two["status_text"]).contains("营门人心"), "mission 2 status should now mention the camp-heart morale line")
	_expect(str(mission_two["opening_log"]).contains("营门"), "mission 2 opening log should explain the camp gate pressure")
	_expect(str(mission_two["opening_log"]).contains("人心"), "mission 2 opening log should explain the camp-heart pressure")
	_expect(str(rules.get_mission_setup(4)["opening_log"]).contains("信任"), "mission 4 opening log should explain the city trusting the defense line")
	_expect(str(rules.get_mission_setup(3)["status_text"]).contains("号令"), "mission 3 status should explain the formation discipline")
	_expect(str(rules.get_mission_setup(4)["status_text"]).contains("信任"), "mission 4 status should explain the defensive trust line")
	_expect(str(rules.get_mission_setup(5)["status_text"]).contains("补给气"), "mission 5 status should explain the supply line")
	_expect(str(rules.get_mission_setup(5)["opening_log"]).contains("仓门不开"), "mission 5 opening log should explain the supply choke")
	_expect(str(rules.get_mission_setup(6)["status_text"]).contains("过江"), "mission 6 status should explain the crossing threshold")
	_expect(str(rules.get_mission_setup(6)["opening_log"]).contains("脚不过江"), "mission 6 opening log should explain the river-crossing threshold")
	_expect(str(rules.get_mission_setup(7)["status_text"]).contains("墙下"), "mission 7 status should explain the siege pressure line")
	_expect(str(rules.get_mission_setup(7)["opening_log"]).contains("墙下"), "mission 7 opening log should explain the whole gate approach")
	_expect(str(rules.get_mission_setup(8)["status_text"]).contains("街巷"), "mission 8 status should explain the city street objective")
	_expect(str(rules.get_mission_setup(8)["opening_log"]).contains("街巷"), "mission 8 opening log should explain the city-heart civilians")
	_expect(str(rules.get_mission_setup(9)["status_text"]).contains("营舍"), "mission 9 status should explain order reaching the barracks")
	_expect(str(rules.get_mission_setup(9)["opening_log"]).contains("营舍"), "mission 9 opening log should explain order reaching the barracks")
	_expect(str(rules.get_mission_setup(10)["opening_log"]).contains("先不是硬拼"), "mission 10 opening log should open on not hard-committing before the ambush closes")
	_expect(str(rules.get_mission_setup(11)["opening_log"]).contains("桥口、湖汊、城心"), "mission 11 opening log should explain the three breaths of Hongdu")
	_expect(str(rules.get_mission_setup(12)["opening_log"]).contains("廖永忠"), "mission 12 opening log should name the water-lane commander")
	_expect(str(rules.get_mission_setup(12)["opening_log"]).contains("焦立"), "mission 12 opening log should tie the lane to Jiao Li's firearm support")
	_expect(str(rules.get_mission_setup(10)["status_text"]).contains("先别硬拼"), "mission 10 status should explain the trap-first Longwan plan")
	_expect(str(rules.get_mission_setup(11)["status_text"]).contains("桥口、湖汊、城心"), "mission 11 status should explain the three Hongdu pressure lines")
	_expect(str(rules.get_mission_setup(12)["status_text"]).contains("焦立"), "mission 12 status should tie the flagship pressure to Jiao Li's firearm support")
	_expect(str(rules.get_mission_setup(13)["status_text"]).contains("府衙名头"), "mission 13 status should explain the street-and-inner-city push")
	_expect(str(rules.get_mission_setup(14)["status_text"]).contains("河线与两翼"), "mission 14 status should explain the river line and flank pressure")
	_expect(str(rules.get_mission_setup(15)["status_text"]).contains("偏门、御道、内墙"), "mission 15 status should explain the layered palace pressure")
	_expect(str(rules.get_mission_setup(13)["opening_log"]).contains("府衙名头"), "mission 13 opening log should explain why the main street matters more than prestige")
	_expect(str(rules.get_mission_setup(14)["opening_log"]).contains("河线与两翼"), "mission 14 opening log should explain the river line and cavalry wings")
	_expect(str(rules.get_mission_setup(15)["opening_log"]).contains("偏门、御道、内墙"), "mission 15 opening log should explain the layered palace route")

func _test_mission_one_defines_civilian_escape_route() -> void:
	var rules = MissionRules.new()
	var main_scene := MainSceneScript.new()
	main_scene.current_mission = 1
	main_scene.units.clear()
	for unit in rules.get_mission_setup(1)["units"] as Array:
		main_scene.units.append(unit as Dictionary)

	var path := rules.civilian_escape_path(1)
	_expect(path.size() >= 6, "mission 1 should define a multi-step civilian escape route")
	_expect(path[0] == Vector2i(5, 8), "mission 1 escape route should start at the first civilian tile")
	_expect(rules.civilian_escape_cell(1) == Vector2i(14, 12), "mission 1 escape route should end at the creek bridge")
	_expect(rules.civilian_escape_goal(1) == 2, "mission 1 should require two civilians to evacuate for the optional goal")
	_expect(main_scene._optional_objective_goal() == 2, "main scene should expose mission 1 civilian evacuation goal")
	_expect(main_scene._optional_objective_progress() == 0, "main scene should start mission 1 evacuation progress at zero")
	_expect(main_scene._objective_text().contains("当前 0/2"), "mission 1 HUD objective should show civilian evacuation progress")
	main_scene.free()

func _test_mission_one_reinforcements_raise_escape_pressure() -> void:
	var rules = MissionRules.new()
	var main_scene := MainSceneScript.new()
	main_scene.current_mission = 1
	main_scene.turn_number = 2
	main_scene.units.clear()
	for unit in rules.get_mission_setup(1)["units"] as Array:
		main_scene.units.append(unit as Dictionary)

	var events := rules.reinforcement_events(1, 2)
	_expect(events.size() == 1, "mission 1 should define a turn 2 chase reinforcement")
	_expect(str((events[0] as Dictionary)["log"]).contains("弓手"), "mission 1 turn 2 reinforcement should call out ranged pressure")
	_expect(((events[0] as Dictionary)["units"] as Array).size() == 2, "mission 1 turn 2 reinforcement should now add a bandit and an archer")

	var before_count := main_scene.units.size()
	main_scene._spawn_mission_reinforcements_for_turn()
	_expect(main_scene.units.size() == before_count + 2, "mission 1 turn 2 reinforcement should add two enemies")
	_expect(str(main_scene.units[main_scene.units.size() - 1]["name"]).contains("追兵"), "mission 1 spawned reinforcement should be a chaser")
	main_scene._spawn_mission_reinforcements_for_turn()
	_expect(main_scene.units.size() == before_count + 2, "mission 1 reinforcement should not spawn twice")
	main_scene.turn_number = 3
	var rear_events := rules.reinforcement_events(1, 3)
	_expect(rear_events.size() == 1, "mission 1 should still use one event per turn spike")
	_expect(((rear_events[0] as Dictionary)["units"] as Array).size() == 1, "mission 1 turn 3 reinforcement should remain a single rear chaser")
	_expect((((rear_events[0] as Dictionary)["units"] as Array)[0] as Dictionary)["pos"] == Vector2i(3, 6), "mission 1 turn 3 rear chaser should now arrive closer to the escape lane")
	main_scene.free()

func _test_mission_reinforcements_reset_after_reload() -> void:
	var main_scene := MainSceneScript.new()
	main_scene._load_mission(1)
	main_scene.turn_number = 2
	var before_count := main_scene.units.size()
	main_scene._spawn_mission_reinforcements_for_turn()
	_expect(main_scene.units.size() == before_count + 2, "first mission load should spawn the turn 2 reinforcements")

	main_scene._load_mission(1)
	main_scene.turn_number = 2
	before_count = main_scene.units.size()
	main_scene._spawn_mission_reinforcements_for_turn()
	_expect(main_scene.units.size() == before_count + 2, "reloading the mission should reset reinforcement event tracking")
	main_scene.free()

func _test_blocked_reinforcement_finds_non_overlapping_spawn() -> void:
	var main_scene := MainSceneScript.new()
	main_scene._load_mission(1)
	main_scene.turn_number = 3
	for blocker in [
		{"id": 900, "name": "堵点甲", "faction": "player", "pos": Vector2i(3, 6), "alive": true},
		{"id": 901, "name": "堵点乙", "faction": "player", "pos": Vector2i(4, 6), "alive": true},
		{"id": 902, "name": "堵点丙", "faction": "player", "pos": Vector2i(2, 6), "alive": true},
		{"id": 903, "name": "堵点丁", "faction": "player", "pos": Vector2i(3, 5), "alive": true},
		{"id": 904, "name": "堵点戊", "faction": "player", "pos": Vector2i(4, 7), "alive": true},
		{"id": 905, "name": "堵点己", "faction": "player", "pos": Vector2i(2, 7), "alive": true},
	]:
		main_scene.units.append(blocker)

	main_scene._spawn_mission_reinforcements_for_turn()
	var spawned_index := -1
	for i in range(main_scene.units.size()):
		if int((main_scene.units[i] as Dictionary).get("id", -1)) == 105:
			spawned_index = i
			break
	_expect(spawned_index != -1, "rear chaser should still spawn when its entry lane is blocked")
	_expect(
		(main_scene.units[spawned_index] as Dictionary)["pos"] != Vector2i(3, 6),
		"blocked reinforcement should not be forced to overlap its origin cell"
	)

	var occupied := {}
	for unit in main_scene.units:
		if not bool((unit as Dictionary).get("alive", true)):
			continue
		var pos_key := str((unit as Dictionary).get("pos", Vector2i(-1, -1)))
		_expect(not occupied.has(pos_key), "reinforcement spawning should not create overlapping live units")
		occupied[pos_key] = true
	main_scene.free()

func _test_mission_three_introduces_xuda_with_archer_support() -> void:
	var rules = MissionRules.new()
	var mission_three: Dictionary = rules.get_mission_setup(3)
	var mission_three_units: Array = mission_three["units"]

	_expect(rules.get_mission_brief(3)["title"] == "第 3 关：濠州整军", "mission 3 title should be defined")
	_expect(mission_three["has_flags"] == false, "mission 3 should use boss defeat instead of flags")
	_expect(mission_three["optional_survivor_goal"] == 4, "mission 3 optional goal should track four player survivors")
	_expect(mission_three_units.size() == 9, "mission 3 should define four players and five enemies")
	_expect(str(mission_three_units[2]["name"]) == "徐达", "mission 3 should introduce Xu Da")
	_expect(str(mission_three_units[2]["class_id"]) == "cavalry", "Xu Da should start as cavalry")
	_expect(str(mission_three_units[2]["innate_skill"]) == "break_array", "Xu Da should define Break Array innate skill")
	_expect(int(mission_three_units[2]["move"]) == 5, "Xu Da should showcase cavalry movement")
	_expect(str(mission_three_units[3]["name"]) == "义军弓手", "mission 3 should use generic archer support before Chang Yuchun joins")
	_expect(not mission_three_units[3].has("innate_skill"), "mission 3 archer support should not have Chang Yuchun's innate skill")
	_expect(str((mission_three_units[3]["equipment"] as Dictionary)["weapon"]) == "hunting_bow", "mission 3 archer should showcase ranged pressure")
	_expect(str(mission_three_units[8]["name"]) == "元军压阵官", "mission 3 should define a boss")
	_expect(bool(mission_three_units[8]["boss"]), "mission 3 commander should be marked as boss")

func _test_mission_four_adds_chuzhou_defense() -> void:
	var rules = MissionRules.new()
	var mission_four: Dictionary = rules.get_mission_setup(4)
	var mission_four_units: Array = mission_four["units"]

	_expect(mission_four["has_flags"] == true, "mission 4 should use flag pressure")
	_expect(mission_four["player_flag_cell"] == Vector2i(4, 8), "mission 4 should define the Chuzhou blue flag")
	_expect(mission_four["enemy_flag_cell"] == Vector2i(18, 8), "mission 4 should define the enemy approach flag")
	_expect(mission_four["optional_survivor_goal"] == 4, "mission 4 optional goal should track four survivors")
	_expect(mission_four_units.size() == 10, "mission 4 should define five players and five enemies")
	_expect(str(mission_four_units[0]["name"]) == "朱元璋", "mission 4 should keep Zhu Yuanzhang deployed")
	_expect(str(mission_four_units[2]["name"]) == "徐达", "mission 4 should deploy Xu Da")
	_expect(str(mission_four_units[3]["name"]) == "义军弓手", "mission 4 should keep archer support generic before Chang Yuchun joins")
	_expect(str(mission_four_units[9]["name"]) == "元军先锋", "mission 4 should define Yuan vanguard boss")
	_expect(bool(mission_four_units[9]["boss"]), "mission 4 Yuan vanguard should be marked as boss")

func _test_mission_five_adds_hezhou_grain_objective() -> void:
	var rules = MissionRules.new()
	var mission_five: Dictionary = rules.get_mission_setup(5)
	var mission_five_units: Array = mission_five["units"]

	_expect(mission_five["has_flags"] == true, "mission 5 should use flag capture")
	_expect(mission_five["player_flag_cell"] == Vector2i(3, 9), "mission 5 should define allied staging flag")
	_expect(mission_five["enemy_flag_cell"] == Vector2i(18, 9), "mission 5 should define the grain store red flag")
	_expect(mission_five["optional_survivor_goal"] == 4, "mission 5 optional goal should track four survivors")
	_expect(mission_five["deployment_limit"] == 5, "mission 5 should define a deployment limit")
	_expect(mission_five_units.size() == 11, "mission 5 should define five players and six enemies")
	_expect(str(mission_five_units[3]["name"]) == "常遇春", "mission 5 should introduce Chang Yuchun after the early Chuzhou arc")
	_expect(str(mission_five_units[3]["innate_skill"]) == "wanren_enemy", "Chang Yuchun should define Wanren Enemy innate skill")
	_expect(str(mission_five_units[4]["name"]) == "义军枪兵", "mission 5 should include a spear militia")
	_expect(str(mission_five_units[7]["name"]) == "元军弓手", "mission 5 should include ranged pressure")
	_expect(str(mission_five_units[10]["name"]) == "守粮官", "mission 5 should define a grain officer boss")
	_expect(bool(mission_five_units[10]["boss"]), "mission 5 grain officer should be marked as boss")
	_expect((mission_five["reserve_units"] as Array).size() == 1, "mission 5 should define one reserve candidate")
	_expect(str((mission_five["reserve_units"] as Array)[0]["name"]) == "义军弓手", "mission 5 reserve should offer an archer")

func _test_mission_six_adds_caishi_crossing_objective() -> void:
	var rules = MissionRules.new()
	var mission_six: Dictionary = rules.get_mission_setup(6)
	var mission_six_units: Array = mission_six["units"]

	_expect(mission_six["has_flags"] == true, "mission 6 should use flag capture")
	_expect(mission_six["enemy_flag_cell"] == Vector2i(18, 7), "mission 6 should define the crossing red flag")
	_expect(mission_six["deployment_limit"] == 5, "mission 6 should define a deployment limit")
	_expect(mission_six_units.size() == 11, "mission 6 should define five players and six enemies")
	_expect(str(mission_six_units[10]["name"]) == "渡口守将", "mission 6 should define a crossing boss")
	_expect(bool(mission_six_units[10]["boss"]), "mission 6 crossing commander should be marked as boss")
	_expect((mission_six["reserve_units"] as Array).size() == 1, "mission 6 should define one reserve candidate")

func _test_mission_seven_adds_jiqing_gate_objective() -> void:
	var rules = MissionRules.new()
	var mission_seven: Dictionary = rules.get_mission_setup(7)
	var mission_seven_units: Array = mission_seven["units"]

	_expect(mission_seven["has_flags"] == true, "mission 7 should use flag capture")
	_expect(mission_seven["enemy_flag_cell"] == Vector2i(18, 8), "mission 7 should define the city gate red flag")
	_expect(mission_seven["deployment_limit"] == 5, "mission 7 should define a deployment limit")
	_expect(mission_seven_units.size() == 11, "mission 7 should define five players and six enemies")
	_expect(str(mission_seven_units[10]["name"]) == "城门守将", "mission 7 should define a gate boss")
	_expect(bool(mission_seven_units[10]["boss"]), "mission 7 gate commander should be marked as boss")

func _test_mission_eight_adds_yingtian_order_objective() -> void:
	var rules = MissionRules.new()
	var mission_eight: Dictionary = rules.get_mission_setup(8)
	var mission_eight_units: Array = mission_eight["units"]

	_expect(mission_eight["has_flags"] == true, "mission 8 should use flag capture")
	_expect(mission_eight["enemy_flag_cell"] == Vector2i(18, 8), "mission 8 should define the yamen red flag")
	_expect(mission_eight["deployment_limit"] == 6, "mission 8 should allow six deployed player units")
	_expect(mission_eight["optional_survivor_goal"] == 5, "mission 8 optional goal should track five survivors")
	_expect(mission_eight_units.size() == 12, "mission 8 should define six players and six enemies")
	_expect(str(mission_eight_units[11]["name"]) == "残元都尉", "mission 8 should define a city order boss")
	_expect(bool(mission_eight_units[11]["boss"]), "mission 8 commander should be marked as boss")

func _test_mission_nine_adds_yingtian_drill_defense() -> void:
	var rules = MissionRules.new()
	var mission_nine: Dictionary = rules.get_mission_setup(9)
	var mission_nine_units: Array = mission_nine["units"]

	_expect(mission_nine["has_flags"] == true, "mission 9 should use flag defense")
	_expect(mission_nine["player_flag_cell"] == Vector2i(5, 9), "mission 9 should define the yamen blue flag")
	_expect(mission_nine["optional_survivor_goal"] == 5, "mission 9 optional goal should track five survivors")
	_expect(mission_nine_units.size() == 12, "mission 9 should define six players and six enemies")
	_expect(str(mission_nine_units[11]["name"]) == "残部统领", "mission 9 should define a remnant leader boss")
	_expect(bool(mission_nine_units[11]["boss"]), "mission 9 remnant leader should be marked as boss")

func _test_mission_ten_adds_longwan_ambush() -> void:
	var rules = MissionRules.new()
	var mission_ten: Dictionary = rules.get_mission_setup(10)
	var mission_ten_units: Array = mission_ten["units"]

	_expect(mission_ten["has_flags"] == true, "mission 10 should use flag capture")
	_expect(mission_ten["enemy_flag_cell"] == Vector2i(18, 8), "mission 10 should define the Longwan red flag")
	_expect(mission_ten["deployment_limit"] == 6, "mission 10 should allow six deployed player units")
	_expect(mission_ten["optional_survivor_goal"] == 5, "mission 10 optional goal should track five survivors")
	_expect(mission_ten_units.size() == 13, "mission 10 should define six players and seven enemies")
	_expect(str(mission_ten_units[12]["name"]) == "陈军先锋", "mission 10 should define a Chen vanguard boss")
	_expect(bool(mission_ten_units[12]["boss"]), "mission 10 commander should be marked as boss")
	_expect((mission_ten["reserve_units"] as Array).size() == 1, "mission 10 should define one reserve candidate")

func _test_mission_eleven_adds_hongdu_relief() -> void:
	var rules = MissionRules.new()
	var mission_eleven: Dictionary = rules.get_mission_setup(11)
	var mission_eleven_units: Array = mission_eleven["units"]

	_expect(mission_eleven["has_flags"] == true, "mission 11 should use flag defense")
	_expect(mission_eleven["player_flag_cell"] == Vector2i(5, 10), "mission 11 should define the Hongdu blue flag")
	_expect(mission_eleven["deployment_limit"] == 6, "mission 11 should allow six deployed player units")
	_expect(mission_eleven["optional_survivor_goal"] == 5, "mission 11 optional goal should track five survivors")
	_expect(mission_eleven_units.size() == 13, "mission 11 should define six players and seven enemies")
	_expect(str(mission_eleven_units[0]["name"]) == "朱文正", "mission 11 should make Zhu Wenzheng the defending commander")
	_expect(bool(mission_eleven_units[0]["leader"]), "mission 11 Zhu Wenzheng should be the leader")
	_expect(str(mission_eleven_units[1]["name"]) == "邓愈", "mission 11 should include Deng Yu among Hongdu defenders")
	_expect(str(mission_eleven_units[2]["name"]) == "赵德胜", "mission 11 should include Zhao Desheng among Hongdu defenders")
	_expect(str(mission_eleven_units[3]["name"]) == "薛显", "mission 11 should include Xue Xian among Hongdu defenders")
	_expect(not bool(mission_eleven_units[1].get("npc", false)), "mission 11 Deng Yu should be player controllable")
	_expect(bool(mission_eleven_units[2]["npc"]), "mission 11 Zhao Desheng should be a friendly NPC")
	_expect(bool(mission_eleven_units[3]["npc"]), "mission 11 Xue Xian should be a friendly NPC")
	_expect(str(mission_eleven_units[12]["name"]) == "陈军都督", "mission 11 should define a Chen commander boss")
	_expect(bool(mission_eleven_units[12]["boss"]), "mission 11 commander should be marked as boss")
	_expect((mission_eleven["reserve_units"] as Array).size() == 1, "mission 11 should define one reserve candidate")

func _test_mission_thirteen_stages_pingjiang_layers() -> void:
	var rules = MissionRules.new()
	var mission_thirteen: Dictionary = rules.get_mission_setup(13)
	var mission_thirteen_units: Array = mission_thirteen["units"]

	_expect(mission_thirteen["has_flags"] == true, "mission 13 should use flag capture")
	_expect(mission_thirteen["enemy_flag_cell"] == Vector2i(18, 9), "mission 13 should define the Pingjiang yamen red flag")
	_expect(mission_thirteen["deployment_limit"] == 6, "mission 13 should allow six deployed player units")
	_expect(mission_thirteen_units.size() == 14, "mission 13 should define six players and eight enemies")
	_expect((mission_thirteen_units[2]["pos"] as Vector2i).y < (mission_thirteen_units[0]["pos"] as Vector2i).y, "mission 13 Xu Da should start on the upper lane for the gate push")
	_expect((mission_thirteen_units[3]["pos"] as Vector2i).x <= 2, "mission 13 Chang Yuchun should start wide enough to pressure the side lane")
	_expect((mission_thirteen_units[6]["pos"] as Vector2i).x == 10, "mission 13 front guard should block the gate line earlier")
	_expect((mission_thirteen_units[7]["pos"] as Vector2i).x == 10, "mission 13 second front guard should lock the lower gate line")
	_expect(str(mission_thirteen_units[12]["name"]) == "张士信", "mission 13 should keep Zhang Shixin as the inner-city commander")
	_expect((mission_thirteen_units[12]["pos"] as Vector2i) == Vector2i(16, 9), "mission 13 Zhang Shixin should now anchor the inner main street")
	_expect(str(mission_thirteen_units[13]["name"]) == "张士诚", "mission 13 should define Zhang Shicheng as the boss")
	_expect((mission_thirteen["reserve_units"] as Array).size() == 1, "mission 13 should define one reserve candidate")

func _test_mission_fourteen_stages_northern_breakthrough() -> void:
	var rules = MissionRules.new()
	var mission_fourteen: Dictionary = rules.get_mission_setup(14)
	var mission_fourteen_units: Array = mission_fourteen["units"]

	_expect(mission_fourteen["has_flags"] == true, "mission 14 should use flag capture")
	_expect(mission_fourteen["enemy_flag_cell"] == Vector2i(18, 9), "mission 14 should define the northern center red flag")
	_expect(mission_fourteen["deployment_limit"] == 6, "mission 14 should allow six deployed player units")
	_expect(mission_fourteen_units.size() == 13, "mission 14 should define six players and seven enemies")
	_expect((mission_fourteen_units[2]["pos"] as Vector2i) == Vector2i(3, 8), "mission 14 Xu Da should now open on the river line")
	_expect((mission_fourteen_units[5]["pos"] as Vector2i).y < (mission_fourteen_units[0]["pos"] as Vector2i).y, "mission 14 Li Wenzhong should still threaten the upper flank")
	_expect((mission_fourteen_units[6]["pos"] as Vector2i).x == 11, "mission 14 front infantry should now sit just behind the river line")
	_expect((mission_fourteen_units[10]["pos"] as Vector2i).x >= 17, "mission 14 cavalry should now threaten from the far flank")
	_expect(str(mission_fourteen_units[12]["name"]) == "王保保", "mission 14 should define Wang Baobao as the boss")

func _test_mission_fifteen_stages_palace_push() -> void:
	var rules = MissionRules.new()
	var mission_fifteen: Dictionary = rules.get_mission_setup(15)
	var mission_fifteen_units: Array = mission_fifteen["units"]

	_expect(mission_fifteen["has_flags"] == true, "mission 15 should use flag capture")
	_expect(mission_fifteen["enemy_flag_cell"] == Vector2i(18, 9), "mission 15 should define the palace red flag")
	_expect(mission_fifteen["deployment_limit"] == 6, "mission 15 should allow six deployed player units")
	_expect(mission_fifteen_units.size() == 12, "mission 15 should define six players and six enemies")
	_expect((mission_fifteen_units[1]["pos"] as Vector2i) == Vector2i(4, 8), "mission 15 Xu Da should line up on the imperial avenue")
	_expect((mission_fifteen_units[4]["pos"] as Vector2i).y < (mission_fifteen_units[0]["pos"] as Vector2i).y, "mission 15 Li Wenzhong should still start high to probe the side gate")
	_expect((mission_fifteen_units[6]["pos"] as Vector2i) == Vector2i(13, 8), "mission 15 first palace guard should hold the upper inner gate")
	_expect((mission_fifteen_units[10]["pos"] as Vector2i) == Vector2i(15, 9), "mission 15 central rider should pressure the avenue choke")
	_expect(str(mission_fifteen_units[11]["name"]) == "元顺帝", "mission 15 should define Yuan Shundi as the boss")

func _test_named_generals_follow_current_history_audit() -> void:
	var rules = MissionRules.new()
	var mission_three_names := _player_unit_names(rules.get_mission_setup(3))
	var mission_four_names := _player_unit_names(rules.get_mission_setup(4))
	var mission_five_names := _player_unit_names(rules.get_mission_setup(5))
	var mission_eleven_names := _player_unit_names(rules.get_mission_setup(11))
	var mission_twelve_names := _player_unit_names(rules.get_mission_setup(12))

	_expect(not mission_three_names.has("常遇春"), "history audit: Chang Yuchun should not appear in mission 3")
	_expect(not mission_four_names.has("常遇春"), "history audit: Chang Yuchun should not appear in mission 4")
	_expect(mission_five_names.has("常遇春"), "history audit: Chang Yuchun should first appear in mission 5")
	_expect(mission_eleven_names.has("朱文正"), "history audit: Hongdu should be led by Zhu Wenzheng")
	_expect(mission_eleven_names.has("邓愈"), "history audit: Hongdu defenders should include Deng Yu")
	_expect(mission_eleven_names.has("赵德胜"), "history audit: Hongdu defenders should include Zhao Desheng")
	_expect(mission_eleven_names.has("薛显"), "history audit: Hongdu defenders should include Xue Xian")
	_expect(not mission_eleven_names.has("徐达"), "history audit: Hongdu defense should not deploy Xu Da as inner defender")
	_expect(not mission_eleven_names.has("常遇春"), "history audit: Hongdu defense should not deploy Chang Yuchun as inner defender")
	_expect(mission_twelve_names.has("廖永忠"), "history audit: Poyang Lake should include Liao Yongzhong on the player side")
	_expect(mission_twelve_names.has("俞通海"), "history audit: Poyang Lake should include Yu Tonghai as water-force support")
	_expect(mission_twelve_names.has("焦立"), "history audit: Poyang Lake should include Jiao Li as firearm support")
	_expect(not mission_twelve_names.has("义军弓手"), "history audit: Poyang Lake should not spend a key slot on a generic rebel archer")

func _test_officer_control_policy_examples() -> void:
	var rules = MissionRules.new()
	var mission_five_units: Array = rules.get_mission_setup(5)["units"]
	var mission_eleven_units: Array = rules.get_mission_setup(11)["units"]
	var mission_twelve_units: Array = rules.get_mission_setup(12)["units"]
	var chang := mission_five_units[3] as Dictionary
	var deng := mission_eleven_units[1] as Dictionary
	var zhao := mission_eleven_units[2] as Dictionary
	var xue := mission_eleven_units[3] as Dictionary
	var liao := mission_twelve_units[5] as Dictionary
	var yu := mission_twelve_units[6] as Dictionary
	var jiao := mission_twelve_units[7] as Dictionary

	_expect(str(chang["name"]) == "常遇春", "control policy: Chang Yuchun should remain a controllable famous early-death general")
	_expect(not bool(chang.get("npc", false)), "control policy: Chang Yuchun should not be modeled as NPC")
	_expect(str(deng["name"]) == "邓愈", "control policy: Deng Yu should remain a controllable major general")
	_expect(not bool(deng.get("npc", false)), "control policy: Deng Yu should not be modeled as NPC")
	_expect(str(zhao["name"]) == "赵德胜", "control policy: Zhao Desheng can represent early-death Hongdu defenders as NPC")
	_expect(bool(zhao.get("npc", false)), "control policy: Zhao Desheng should be a friendly NPC in current Hongdu scope")
	_expect(str(xue["name"]) == "薛显", "control policy: Xue Xian can be staged as a friendly NPC in current Hongdu scope")
	_expect(bool(xue.get("npc", false)), "control policy: Xue Xian should be a friendly NPC in current Hongdu scope")
	_expect(str(liao["name"]) == "廖永忠", "control policy: Liao Yongzhong should take the controllable Poyang Lake water-command slot")
	_expect(not bool(liao.get("npc", false)), "control policy: Liao Yongzhong should be controllable in the current Poyang scope")
	_expect(str(yu["name"]) == "俞通海", "control policy: Yu Tonghai should stage as allied naval support in the current Poyang scope")
	_expect(bool(yu.get("npc", false)), "control policy: Yu Tonghai should be modeled as a friendly NPC in the current Poyang scope")
	_expect(str(jiao["name"]) == "焦立", "control policy: Jiao Li should enter mission 12 as firearm support")
	_expect(bool(jiao.get("npc", false)), "control policy: Jiao Li should remain a support NPC rather than a rostered core general")

func _test_mission_terrain_data_matches_current_maps() -> void:
	var rules = MissionRules.new()
	var loader = MissionDataLoader.new()
	var loaded_specs := loader.load_terrain_specs_by_int_id("res://data/missions/mission_terrain_specs.json", {})
	var mission_one_spec: Dictionary = rules.get_terrain_spec(1)
	var mission_two_spec: Dictionary = rules.get_terrain_spec(2)
	var mission_four_spec: Dictionary = rules.get_terrain_spec(4)
	var mission_five_spec: Dictionary = rules.get_terrain_spec(5)
	var mission_six_spec: Dictionary = rules.get_terrain_spec(6)
	var mission_seven_spec: Dictionary = rules.get_terrain_spec(7)
	var mission_eight_spec: Dictionary = rules.get_terrain_spec(8)
	var mission_nine_spec: Dictionary = rules.get_terrain_spec(9)
	var mission_ten_spec: Dictionary = rules.get_terrain_spec(10)
	var mission_eleven_spec: Dictionary = rules.get_terrain_spec(11)
	var mission_one_loaded_spec: Dictionary = loaded_specs.get(1, {})
	var mission_one_loaded_cells := (((mission_one_loaded_spec.get("layers", []) as Array)[0] as Dictionary).get("cells", []) as Array)

	_expect(not loaded_specs.is_empty(), "terrain spec loader should read external terrain json")
	_expect(mission_one_loaded_cells[0] is Vector2i, "terrain spec loader should convert cell arrays to Vector2i")
	_expect(mission_one_spec["default"] == "grass", "mission 1 terrain should default to grass")
	_expect((mission_one_spec["layers"] as Array).size() == 4, "mission 1 should define water, road, forest, and village layers")
	_expect(rules.terrain_name_at(1, Vector2i(19, 12)) == "water", "mission 1 creek escape edge should be water")
	_expect(rules.terrain_name_at(1, Vector2i(5, 8)) == "road", "mission 1 winding village path should be road")
	_expect(rules.terrain_name_at(1, Vector2i(7, 5)) == "forest", "mission 1 broken village copse should be forest")
	_expect(rules.terrain_name_at(1, Vector2i(6, 8)) == "village", "mission 1 broken village cell should be village")

	_expect(mission_two_spec["default"] == "grass", "mission 2 terrain should default to grass")
	_expect((mission_two_spec["layers"] as Array).size() == 5, "mission 2 should define road, forest, village, water, and obstacle layers")
	_expect(rules.terrain_name_at(2, Vector2i(3, 8)) == "village", "mission 2 blue flag should now sit on a rally camp tile")
	_expect(rules.terrain_name_at(2, Vector2i(18, 8)) == "village", "mission 2 red flag should sit inside the enemy camp")
	_expect(rules.terrain_name_at(2, Vector2i(12, 11)) == "forest", "mission 2 central copse should be forest")
	_expect(rules.terrain_name_at(2, Vector2i(19, 10)) == "village", "mission 2 enemy camp should include village terrain")
	_expect(rules.terrain_name_at(2, Vector2i(2, 13)) == "water", "mission 2 lower-left stream should now be water")
	_expect(rules.terrain_name_at(2, Vector2i(5, 13)) == "road", "mission 2 bridge should stay passable over the stream")
	_expect(rules.terrain_name_at(2, Vector2i(15, 7)) == "obstacle", "mission 2 enemy camp wall should be obstacle terrain")
	_expect(rules.terrain_name_at(2, Vector2i(18, 11)) == "road", "mission 2 gate opening should stay passable")

	_expect((rules.get_terrain_spec(3)["layers"] as Array).size() == 4, "mission 3 should now define road, village, water, and obstacle layers")
	_expect(rules.terrain_name_at(3, Vector2i(3, 8)) == "road", "mission 3 left training lane should be road")
	_expect(rules.terrain_name_at(3, Vector2i(10, 4)) == "village", "mission 3 command dais should be village")
	_expect(rules.terrain_name_at(3, Vector2i(20, 8)) == "obstacle", "mission 3 outer drill structures should be obstacle terrain")
	_expect(rules.terrain_name_at(3, Vector2i(1, 16)) == "water", "mission 3 bottom river edge should be water")
	_expect(rules.terrain_name_at(3, Vector2i(8, 7)) == "grass", "mission 3 open drill gap should stay grass instead of inheriting old forest logic")

	_expect(mission_four_spec["default"] == "grass", "mission 4 terrain should default to grass")
	_expect((mission_four_spec["layers"] as Array).size() == 4, "mission 4 should define village, road, forest, and water layers")
	_expect(rules.terrain_name_at(4, Vector2i(4, 8)) == "village", "mission 4 blue flag should sit on a defensive village tile")
	_expect(rules.terrain_name_at(4, Vector2i(5, 8)) == "village", "mission 4 gatehouse yard should feel like a defended built-up tile")
	_expect(rules.terrain_name_at(4, Vector2i(12, 7)) == "road", "mission 4 upper pressure road should guide enemy pressure")
	_expect(rules.terrain_name_at(4, Vector2i(7, 5)) == "forest", "mission 4 west copse should be forest")
	_expect(rules.terrain_name_at(4, Vector2i(1, 15)) == "water", "mission 4 south edge should be water")

	_expect(mission_five_spec["default"] == "grass", "mission 5 terrain should default to grass")
	_expect((mission_five_spec["layers"] as Array).size() == 5, "mission 5 should now define a hard warehouse perimeter with obstacle cells")
	_expect(rules.terrain_name_at(5, Vector2i(15, 9)) == "road", "mission 5 warehouse gate should remain the passable road entry")
	_expect(rules.terrain_name_at(5, Vector2i(15, 8)) == "obstacle", "mission 5 warehouse wall should block the upper left perimeter")
	_expect(rules.terrain_name_at(5, Vector2i(18, 9)) == "village", "mission 5 red flag should sit inside the grain store")
	_expect(rules.terrain_name_at(5, Vector2i(18, 10)) == "village", "mission 5 grain store should include village terrain")
	_expect(rules.terrain_name_at(5, Vector2i(21, 9)) == "obstacle", "mission 5 far warehouse fence should be impassable")
	_expect(rules.terrain_name_at(5, Vector2i(8, 7)) == "forest", "mission 5 approach woods should be forest")
	_expect(rules.terrain_name_at(5, Vector2i(10, 13)) == "forest", "mission 5 southern paddy edge should still provide a side-route cover")
	_expect(rules.terrain_name_at(5, Vector2i(1, 1)) == "water", "mission 5 north river should be water")

	_expect(mission_six_spec["default"] == "grass", "mission 6 terrain should default to grass")
	_expect((mission_six_spec["layers"] as Array).size() == 4, "mission 6 should define water, road, village, and forest layers")
	_expect(rules.terrain_name_at(6, Vector2i(9, 9)) == "water", "mission 6 central river should be water")
	_expect(rules.terrain_name_at(6, Vector2i(10, 8)) == "road", "mission 6 crossing road should be passable")
	_expect(rules.terrain_name_at(6, Vector2i(13, 11)) == "road", "mission 6 shallow-bank continuation should stay passable")
	_expect(rules.terrain_name_at(6, Vector2i(18, 7)) == "road", "mission 6 red flag should stay road")
	_expect(rules.terrain_name_at(6, Vector2i(14, 12)) == "forest", "mission 6 far bank woods should be forest")

	_expect(mission_seven_spec["default"] == "grass", "mission 7 terrain should default to grass")
	_expect((mission_seven_spec["layers"] as Array).size() == 5, "mission 7 should now define road, water, village, forest, and gate-wall obstacle layers")
	_expect(rules.terrain_name_at(7, Vector2i(10, 6)) == "water", "mission 7 moat should be water")
	_expect(rules.terrain_name_at(7, Vector2i(12, 9)) == "road", "mission 7 gate road should be passable")
	_expect(rules.terrain_name_at(7, Vector2i(6, 8)) == "village", "mission 7 forward mustering point should still read as built-up terrain")
	_expect(rules.terrain_name_at(7, Vector2i(18, 8)) == "road", "mission 7 red flag should stay road")
	_expect(rules.terrain_name_at(7, Vector2i(20, 8)) == "obstacle", "mission 7 city wall should become an impassable obstacle beside the gate")
	_expect(rules.terrain_name_at(7, Vector2i(8, 12)) == "forest", "mission 7 outer woods should be forest")

	_expect(mission_eight_spec["default"] == "grass", "mission 8 terrain should default to grass")
	_expect((mission_eight_spec["layers"] as Array).size() == 4, "mission 8 should define road, village, forest, and water layers")
	_expect(rules.terrain_name_at(8, Vector2i(9, 8)) == "road", "mission 8 main street should be road")
	_expect(rules.terrain_name_at(8, Vector2i(18, 8)) == "road", "mission 8 red flag should stay road")
	_expect(rules.terrain_name_at(8, Vector2i(6, 8)) == "village", "mission 8 street-side houses should read as village terrain")
	_expect(rules.terrain_name_at(8, Vector2i(7, 11)) == "village", "mission 8 city homes should be village terrain")
	_expect(rules.terrain_name_at(8, Vector2i(12, 13)) == "forest", "mission 8 courtyard trees should be forest")

	_expect(mission_nine_spec["default"] == "grass", "mission 9 terrain should default to grass")
	_expect((mission_nine_spec["layers"] as Array).size() == 4, "mission 9 should define village, road, forest, and water layers")
	_expect(rules.terrain_name_at(9, Vector2i(5, 9)) == "village", "mission 9 blue flag should sit on yamen village terrain")
	_expect(rules.terrain_name_at(9, Vector2i(12, 9)) == "road", "mission 9 central street should be road")
	_expect(rules.terrain_name_at(9, Vector2i(13, 11)) == "village", "mission 9 barracks edge should read as built-up camp space")
	_expect(rules.terrain_name_at(9, Vector2i(8, 13)) == "forest", "mission 9 courtyard woods should be forest")

	_expect(mission_ten_spec["default"] == "grass", "mission 10 terrain should default to grass")
	_expect((mission_ten_spec["layers"] as Array).size() == 4, "mission 10 should define road, water, village, and forest layers")
	_expect(rules.terrain_name_at(10, Vector2i(9, 8)) == "water", "mission 10 central waterway should be water")
	_expect(rules.terrain_name_at(10, Vector2i(10, 10)) == "road", "mission 10 crossing road should be passable")
	_expect(rules.terrain_name_at(10, Vector2i(18, 8)) == "road", "mission 10 red flag should stay on the water-fort road")
	_expect(rules.terrain_name_at(10, Vector2i(6, 7)) == "forest", "mission 10 ambush woods should be forest")
	_expect(rules.terrain_name_at(10, Vector2i(14, 13)) == "forest", "mission 10 rear ambush woods should stay forest")

	_expect(mission_eleven_spec["default"] == "grass", "mission 11 terrain should default to grass")
	_expect((mission_eleven_spec["layers"] as Array).size() == 4, "mission 11 should define village, road, water, and forest layers")
	_expect(rules.terrain_name_at(11, Vector2i(5, 10)) == "village", "mission 11 blue flag should sit on a defensive village tile")
	_expect(rules.terrain_name_at(11, Vector2i(11, 9)) == "road", "mission 11 bridge road should be passable")
	_expect(rules.terrain_name_at(11, Vector2i(9, 8)) == "water", "mission 11 water lane should constrain movement")
	_expect(rules.terrain_name_at(11, Vector2i(6, 7)) == "forest", "mission 11 relief woods should be forest")
	_expect(rules.terrain_name_at(11, Vector2i(14, 8)) == "water", "mission 11 inner lake inlet should also constrain movement")

	_expect(rules.terrain_name_at(12, Vector2i(11, 8)) == "water", "mission 12 central flagship lane should still feel like open water")
	_expect(rules.terrain_name_at(12, Vector2i(15, 12)) == "road", "mission 12 outer approach lane should stay passable")
	_expect(rules.terrain_name_at(13, Vector2i(17, 8)) == "road", "mission 13 inner-city approach should stay on the main street")
	_expect(rules.terrain_name_at(13, Vector2i(11, 7)) == "village", "mission 13 yamen edge should feel built-up")
	_expect(rules.terrain_name_at(13, Vector2i(18, 12)) == "forest", "mission 13 rear garden wedge should stay as cover")
	_expect(rules.terrain_name_at(14, Vector2i(10, 11)) == "water", "mission 14 river line should block the center push")
	_expect(rules.terrain_name_at(14, Vector2i(14, 8)) == "village", "mission 14 enemy camp edge should feel occupied")
	_expect(rules.terrain_name_at(14, Vector2i(15, 8)) == "road", "mission 14 mid-army lane should stay passable")
	_expect(rules.terrain_name_at(15, Vector2i(4, 7)) == "village", "mission 15 palace wing should feel built-up")
	_expect(rules.terrain_name_at(15, Vector2i(17, 8)) == "road", "mission 15 imperial avenue should stay passable")
	_expect(rules.terrain_name_at(15, Vector2i(5, 8)) == "water", "mission 15 palace canal should still constrain movement")

func _test_mission_intro_dialogue_data_exists() -> void:
	var rules = MissionRules.new()
	var mission_one_dialogue: Array = rules.get_intro_dialogue(1)
	var mission_two_dialogue: Array = rules.get_intro_dialogue(2)
	var mission_thirteen_dialogue: Array = rules.get_intro_dialogue(13)
	var mission_fourteen_dialogue: Array = rules.get_intro_dialogue(14)
	var mission_fifteen_dialogue: Array = rules.get_intro_dialogue(15)

	_expect(mission_one_dialogue.size() >= 5, "mission 1 should define a fuller intro scene")
	_expect(str(mission_one_dialogue[0]["speaker"]) == "【旁白】", "mission 1 intro should now open with narration")
	_expect(str(mission_one_dialogue[1]["speaker"]) == "朱元璋", "mission 1 intro should still open the character exchange with Zhu Yuanzhang")
	_expect(str(mission_one_dialogue[3]["speaker"]) == "乡民", "mission 1 intro should include the civilians being protected")
	_expect(str(mission_one_dialogue[mission_one_dialogue.size() - 1]["text"]).contains("溪桥"), "mission 1 intro should match the redesigned escape route")
	_expect(mission_two_dialogue.size() >= 5, "mission 2 should define a fuller intro scene")
	_expect(str(mission_two_dialogue[0]["speaker"]) == "【旁白】", "mission 2 intro should now open with narration")
	_expect(mission_thirteen_dialogue.size() >= 5, "mission 13 should define a fuller intro scene")
	_expect(str(mission_thirteen_dialogue[0]["speaker"]) == "【旁白】", "mission 13 intro should open with narration")
	_expect(str(mission_thirteen_dialogue[0]["text"]).contains("十字主街"), "mission 13 intro should point to the main street choke immediately")
	_expect(mission_fourteen_dialogue.size() >= 5, "mission 14 should define a fuller intro scene")
	_expect(str(mission_fourteen_dialogue[0]["text"]).contains("河线"), "mission 14 intro should frame the river-line opening tactic")
	_expect(str(mission_fourteen_dialogue[4]["text"]).contains("河线"), "mission 14 intro should end on the river-line plan")
	_expect(mission_fifteen_dialogue.size() >= 5, "mission 15 should define a fuller intro scene")
	_expect(str(mission_fifteen_dialogue[0]["text"]).contains("御道"), "mission 15 intro should frame the palace-route pressure immediately")
	_expect(str(mission_fifteen_dialogue[4]["text"]).contains("收天下"), "mission 15 intro should keep Zhu's closing tone")
	_expect(str(mission_two_dialogue[1]["speaker"]) == "汤和", "mission 2 intro should still open the character exchange with Tang He")
	_expect(str(mission_two_dialogue[0]["text"]).contains("人心"), "mission 2 intro should now frame the camp around rallying hearts")
	_expect(str(mission_two_dialogue[mission_two_dialogue.size() - 1]["text"]).contains("元兵"), "mission 2 intro should warn about Yuan soldiers")
	_expect(rules.get_intro_dialogue(3).size() >= 5, "mission 3 should define a fuller intro scene")
	_expect(str(rules.get_intro_dialogue(3)[1]["speaker"]) == "徐达", "mission 3 intro should introduce Xu Da after narration")
	_expect(str(rules.get_intro_dialogue(3)[0]["text"]).contains("中线、两翼"), "mission 3 intro should now frame the formation lanes immediately")
	_expect(rules.get_intro_dialogue(4).size() >= 5, "mission 4 should define a fuller intro scene")
	_expect(str(rules.get_intro_dialogue(4)[0]["speaker"]) == "【旁白】", "mission 4 intro should now open with narration")
	_expect(str(rules.get_intro_dialogue(4)[0]["text"]).contains("信任"), "mission 4 intro should now frame the defense around local trust")
	_expect(str(rules.get_intro_dialogue(4)[2]["text"]).contains("百姓"), "mission 4 intro should connect defense to local trust")
	_expect(rules.get_intro_dialogue(5).size() >= 5, "mission 5 should define a fuller intro scene")
	_expect(str(rules.get_intro_dialogue(5)[0]["speaker"]) == "【旁白】", "mission 5 intro should now open with narration")
	_expect(str(rules.get_intro_dialogue(5)[0]["text"]).contains("晒谷场"), "mission 5 intro should now mention the granary frontage")
	_expect(str(rules.get_intro_dialogue(5)[0]["text"]).contains("仓门不开"), "mission 5 intro should now make the supply choke explicit")
	_expect(str(rules.get_intro_dialogue(5)[1]["text"]).contains("粮车"), "mission 5 intro should mention the grain carts behind the gate")
	_expect(rules.get_intro_dialogue(6).size() >= 5, "mission 6 should define a fuller intro scene")
	_expect(str(rules.get_intro_dialogue(6)[0]["speaker"]) == "【旁白】", "mission 6 intro should now open with narration")
	_expect(str(rules.get_intro_dialogue(6)[0]["text"]).contains("浅滩"), "mission 6 intro should mention the crossing layers")
	_expect(str(rules.get_intro_dialogue(6)[0]["text"]).contains("脚不过江"), "mission 6 intro should now frame the crossing as the real threshold")
	_expect(str(rules.get_intro_dialogue(6)[4]["text"]).contains("浅滩"), "mission 6 intro should mention the ford tactic")
	_expect(rules.get_intro_dialogue(7).size() >= 5, "mission 7 should define a fuller intro scene")
	_expect(str(rules.get_intro_dialogue(7)[0]["speaker"]) == "【旁白】", "mission 7 intro should now open with narration")
	_expect(str(rules.get_intro_dialogue(7)[0]["text"]).contains("墙下"), "mission 7 intro should now frame the assault around the whole gate approach")
	_expect(str(rules.get_intro_dialogue(7)[4]["text"]).contains("门道"), "mission 7 intro should mention the breach lane")
	_expect(rules.get_intro_dialogue(8).size() >= 5, "mission 8 should define a fuller intro scene")
	_expect(str(rules.get_intro_dialogue(8)[0]["speaker"]) == "【旁白】", "mission 8 intro should now open with narration")
	_expect(str(rules.get_intro_dialogue(8)[0]["text"]).contains("街巷"), "mission 8 intro should now frame the city heart around streets and civilians")
	_expect(rules.get_intro_dialogue(9).size() >= 5, "mission 9 should define a fuller intro scene")
	_expect(str(rules.get_intro_dialogue(9)[0]["speaker"]) == "【旁白】", "mission 9 intro should now open with narration")
	_expect(str(rules.get_intro_dialogue(9)[0]["text"]).contains("营舍"), "mission 9 intro should now frame order reaching all the way into the barracks")
	_expect(rules.get_intro_dialogue(10).size() >= 5, "mission 10 should define a fuller intro dialogue")
	_expect(str(rules.get_intro_dialogue(10)[0]["text"]).contains("先不是硬拼"), "mission 10 intro should open on not hard-committing before the trap closes")
	_expect(str(rules.get_intro_dialogue(10)[3]["text"]).contains("红旗"), "mission 10 intro should mention cutting the retreat to the water fort")
	_expect(rules.get_intro_dialogue(11).size() >= 5, "mission 11 should define a fuller intro dialogue")
	_expect(str(rules.get_intro_dialogue(11)[0]["speaker"]) == "【旁白】", "mission 11 intro should now open with narration")
	_expect(str(rules.get_intro_dialogue(11)[0]["text"]).contains("桥口、湖汊、城心"), "mission 11 intro should open on the three defensive breaths of Hongdu")
	_expect(str(rules.get_intro_dialogue(11)[1]["speaker"]) == "朱文正", "mission 11 intro should still center Zhu Wenzheng")
	_expect(str(rules.get_intro_dialogue(11)[3]["text"]).contains("湖汊"), "mission 11 intro should mention the Hongdu side channels")
	_expect(rules.get_intro_dialogue(12).size() >= 11, "mission 12 should define a fuller intro dialogue")
	_expect(str(rules.get_intro_dialogue(12)[0]["speaker"]) == "【旁白】", "mission 12 intro should now open with narration")
	_expect(str(rules.get_intro_dialogue(12)[0]["text"]).contains("侧水道和旗舰"), "mission 12 intro should open on the lake lane and flagship pressure")
	_expect(str(rules.get_intro_dialogue(12)[1]["speaker"]) == "【斥候】", "mission 12 intro should still pivot into the scout report after the narrator setup")
	_expect((rules.get_intro_dialogue(12) as Array).any(func(line: Dictionary) -> bool: return str(line.get("speaker", "")) == "廖永忠"), "mission 12 intro should now give Liao Yongzhong a voice")
	_expect((rules.get_intro_dialogue(12) as Array).any(func(line: Dictionary) -> bool: return str(line.get("speaker", "")) == "俞通海"), "mission 12 intro should now give Yu Tonghai a voice")
	_expect(str(rules.get_intro_dialogue(13)[0]["text"]).contains("府衙名头"), "mission 13 intro should open on main-street control over prestige")
	_expect(str(rules.get_intro_dialogue(14)[0]["text"]).contains("河线与两翼"), "mission 14 intro should open on the river line and cavalry wings")
	_expect(str(rules.get_intro_dialogue(15)[0]["text"]).contains("偏门、御道、内墙"), "mission 15 intro should open on the layered palace accesses")

func _test_mission_result_dialogue_data_exists() -> void:
	var rules = MissionRules.new()
	var mission_one_victory: Array = rules.get_result_dialogue(1, "victory")
	var mission_one_defeat: Array = rules.get_result_dialogue(1, "defeat")
	var mission_two_victory: Array = rules.get_result_dialogue(2, "victory")
	var mission_two_defeat: Array = rules.get_result_dialogue(2, "defeat")

	_expect(mission_one_victory.size() >= 4, "mission 1 should define a fuller victory aftermath")
	_expect(str(mission_one_victory[1]["speaker"]) == "汤和", "mission 1 victory should include Tang He")
	_expect(str(mission_one_victory[mission_one_victory.size() - 1]["text"]).contains("活路"), "mission 1 victory should reinforce the escape theme")
	_expect(mission_one_defeat.size() >= 4, "mission 1 should define a fuller defeat aftermath")
	_expect(str(mission_one_defeat[1]["speaker"]) == "朱元璋", "mission 1 defeat should include Zhu Yuanzhang")
	_expect(mission_two_victory.size() >= 4, "mission 2 should define a fuller victory dialogue")
	_expect(str(mission_two_victory[0]["speaker"]) == "汤和", "mission 2 victory should now open in Tang He's voice")
	_expect(str(mission_two_victory[0]["text"]).contains("营门"), "mission 2 victory should open on taking the camp gate's momentum")
	_expect(str(mission_two_victory[mission_two_victory.size() - 1]["text"]).contains("营门前这口人心"), "mission 2 victory should close on rallying hearts under Zhu's flag")
	_expect(mission_two_defeat.size() >= 4, "mission 2 should define a fuller defeat dialogue")
	_expect(str(mission_two_defeat[0]["speaker"]) == "汤和", "mission 2 defeat should now open in Tang He's voice")
	_expect(str(mission_two_defeat[0]["text"]).contains("蓝旗"), "mission 2 defeat should acknowledge losing the camp-heart flag")
	_expect(str(mission_two_defeat[mission_two_defeat.size() - 1]["text"]).contains("营门前刚聚起来的心"), "mission 2 defeat should close on the rallying heart scattering again")
	_expect(rules.get_result_dialogue(3, "victory").size() >= 4, "mission 3 should define a fuller victory dialogue")
	_expect(str(rules.get_result_dialogue(3, "victory")[0]["speaker"]) == "徐达", "mission 3 victory should open in Xu Da's voice")
	_expect(str(rules.get_result_dialogue(3, "victory")[0]["text"]).contains("咬成一股"), "mission 3 victory should open on the formation finally biting together")
	_expect(str(rules.get_result_dialogue(3, "defeat")[0]["speaker"]) == "汤和", "mission 3 defeat should stay with early companions")
	_expect(str(rules.get_result_dialogue(3, "victory")[3]["text"]).contains("中线与两翼"), "mission 3 victory should close on the formation becoming a real army")
	_expect(rules.get_result_dialogue(4, "victory").size() >= 4, "mission 4 should define a fuller victory dialogue")
	_expect(str(rules.get_result_dialogue(4, "victory")[0]["speaker"]) == "汤和", "mission 4 victory should now open in Tang He's voice")
	_expect(str(rules.get_result_dialogue(4, "victory")[0]["text"]).contains("门楼和河岸"), "mission 4 victory should open on keeping both defense fronts")
	_expect(str(rules.get_result_dialogue(4, "defeat")[0]["speaker"]) == "汤和", "mission 4 defeat should now open in Tang He's voice")
	_expect(str(rules.get_result_dialogue(4, "defeat")[0]["text"]).contains("河岸"), "mission 4 defeat should acknowledge the split defense line collapsing")
	_expect(str(rules.get_result_dialogue(4, "victory")[3]["text"]).contains("门楼和河岸"), "mission 4 victory should close on the city-line becoming a reputation")
	_expect(str(rules.get_result_dialogue(4, "defeat")[3]["text"]).contains("门楼后头百姓"), "mission 4 defeat should close on losing the citizens' trust")
	_expect(rules.get_result_dialogue(4, "defeat").size() >= 4, "mission 4 should define a fuller defeat dialogue")
	_expect(rules.get_result_dialogue(5, "victory").size() >= 4, "mission 5 should define a fuller victory dialogue")
	_expect(str(rules.get_result_dialogue(5, "victory")[0]["speaker"]) == "常遇春", "mission 5 victory should now open in Chang Yuchun's voice")
	_expect(str(rules.get_result_dialogue(5, "victory")[0]["text"]).contains("晒谷场"), "mission 5 victory should open on securing the granary yard")
	_expect(str(rules.get_result_dialogue(5, "defeat")[0]["speaker"]) == "常遇春", "mission 5 defeat should now open in Chang Yuchun's voice")
	_expect(str(rules.get_result_dialogue(5, "defeat")[0]["text"]).contains("输肚子"), "mission 5 defeat should sound like Chang Yuchun's blunt hunger-first frustration")
	_expect(str(rules.get_result_dialogue(5, "victory")[3]["text"]).contains("仓门和晒谷场"), "mission 5 victory should close on the granary becoming the army's second gate")
	_expect(str(rules.get_result_dialogue(5, "defeat")[3]["text"]).contains("仓门不开"), "mission 5 defeat should close on the granary gates staying shut")
	_expect(rules.get_result_dialogue(5, "defeat").size() >= 4, "mission 5 should define a fuller defeat dialogue")
	_expect(rules.get_result_dialogue(6, "victory").size() >= 4, "mission 6 should define a fuller victory dialogue")
	_expect(str(rules.get_result_dialogue(6, "victory")[0]["speaker"]) == "徐达", "mission 6 victory should open in Xu Da's voice")
	_expect(str(rules.get_result_dialogue(6, "victory")[0]["text"]).contains("桥头和浅滩"), "mission 6 victory should open on stabilizing the crossing layers")
	_expect(str(rules.get_result_dialogue(6, "defeat")[0]["text"]).contains("水路"), "mission 6 defeat should mention the water route")
	_expect(str(rules.get_result_dialogue(6, "victory")[3]["text"]).contains("桥头、浅滩之后"), "mission 6 victory should close on looking beyond the crossing")
	_expect(rules.get_result_dialogue(6, "defeat").size() >= 4, "mission 6 should define a fuller defeat dialogue")
	_expect(rules.get_result_dialogue(7, "victory").size() >= 4, "mission 7 should define a fuller victory dialogue")
	_expect(str(rules.get_result_dialogue(7, "victory")[0]["speaker"]) == "常遇春", "mission 7 victory should now open in Chang Yuchun's voice")
	_expect(str(rules.get_result_dialogue(7, "victory")[0]["text"]).contains("门道"), "mission 7 victory should open on breaking through the gate lane")
	_expect(str(rules.get_result_dialogue(7, "defeat")[0]["speaker"]) == "徐达", "mission 7 defeat should now open in Xu Da's voice")
	_expect(str(rules.get_result_dialogue(7, "defeat")[0]["text"]).contains("门道"), "mission 7 defeat should mention the gate lane collapsing before the moat")
	_expect(str(rules.get_result_dialogue(7, "victory")[3]["text"]).contains("门道一开"), "mission 7 victory should close on the world finally noticing Zhu's campaign")
	_expect(str(rules.get_result_dialogue(7, "defeat")[3]["text"]).contains("门道前一失手"), "mission 7 defeat should close on losing the assault breath at the gate lane")
	_expect(rules.get_result_dialogue(7, "defeat").size() >= 4, "mission 7 should define a fuller defeat dialogue")
	_expect(rules.get_result_dialogue(8, "victory").size() >= 4, "mission 8 should define a fuller victory dialogue")
	_expect(str(rules.get_result_dialogue(8, "victory")[0]["speaker"]) == "百姓", "mission 8 victory should still open from the civilians' point of view")
	_expect(str(rules.get_result_dialogue(8, "victory")[0]["text"]).contains("不像又要乱"), "mission 8 victory should sound like frightened civilians finally easing up")
	_expect(str(rules.get_result_dialogue(8, "defeat")[0]["speaker"]) == "百姓", "mission 8 defeat should now open from the civilians' point of view")
	_expect(str(rules.get_result_dialogue(8, "defeat")[0]["text"]).contains("关上"), "mission 8 defeat should sound like civilians shutting themselves away again")
	_expect(str(rules.get_result_dialogue(8, "victory")[3]["text"]).contains("府衙与主街"), "mission 8 victory should close on the city choosing to keep people")
	_expect(str(rules.get_result_dialogue(8, "defeat")[3]["text"]).contains("街巷和府衙前"), "mission 8 defeat should close on failing to settle the city core")
	_expect(rules.get_result_dialogue(8, "defeat").size() >= 4, "mission 8 should define a fuller defeat dialogue")
	_expect(rules.get_result_dialogue(9, "victory").size() >= 4, "mission 9 should define a fuller victory dialogue")
	_expect(str(rules.get_result_dialogue(9, "victory")[0]["speaker"]) == "徐达", "mission 9 victory should open in Xu Da's voice")
	_expect(str(rules.get_result_dialogue(9, "victory")[0]["text"]).contains("军府中轴"), "mission 9 victory should open on holding the command core")
	_expect(str(rules.get_result_dialogue(9, "defeat")[0]["speaker"]) == "徐达", "mission 9 defeat should now open in Xu Da's voice")
	_expect(str(rules.get_result_dialogue(9, "defeat")[0]["text"]).contains("号令一断"), "mission 9 defeat should sound like Xu Da calling out the command break")
	_expect(str(rules.get_result_dialogue(9, "victory")[3]["text"]).contains("蓝旗和军府中轴"), "mission 9 victory should close on the command core finally holding")
	_expect(str(rules.get_result_dialogue(9, "defeat")[3]["text"]).contains("军府中轴一乱"), "mission 9 defeat should close on command order not yet counting")
	_expect(rules.get_result_dialogue(9, "defeat").size() >= 4, "mission 9 should define a fuller defeat dialogue")
	_expect(rules.get_result_dialogue(10, "victory").size() >= 4, "mission 10 should define a fuller victory dialogue")
	_expect(str(rules.get_result_dialogue(10, "victory")[0]["text"]).contains("水湾口子"), "mission 10 victory should open on the Longwan pocket closing")
	_expect(str(rules.get_result_dialogue(10, "victory")[3]["text"]).contains("水势和人心"), "mission 10 victory should close on Longwan changing how the river war is fought")
	_expect(str(rules.get_result_dialogue(10, "defeat")[0]["text"]).contains("水路"), "mission 10 defeat should mention the water route")
	_expect(str(rules.get_result_dialogue(10, "defeat")[3]["text"]).contains("整片江面"), "mission 10 defeat should close on losing initiative across the river front")
	_expect(rules.get_result_dialogue(10, "defeat").size() >= 4, "mission 10 should define a fuller defeat dialogue")
	_expect(rules.get_result_dialogue(11, "victory").size() >= 4, "mission 11 should define a fuller victory dialogue")
	_expect(str(rules.get_result_dialogue(11, "victory")[0]["text"]).contains("桥口、湖汊、城心"), "mission 11 victory should open on the three-point Hongdu defense line")
	_expect(str(rules.get_result_dialogue(11, "victory")[3]["text"]).contains("城门和蓝旗"), "mission 11 victory should close on Hongdu holding both the gates and flag line")
	_expect(str(rules.get_result_dialogue(11, "defeat")[0]["text"]).contains("蓝旗"), "mission 11 defeat should mention the blue flag")
	_expect(str(rules.get_result_dialogue(11, "defeat")[3]["text"]).contains("整口城心"), "mission 11 defeat should close on the city heart being pried open")
	_expect(rules.get_result_dialogue(11, "defeat").size() >= 4, "mission 11 should define a fuller defeat dialogue")
	_expect(str(rules.get_result_dialogue(12, "victory")[0]["text"]).contains("旗舰和侧水道"), "mission 12 victory should open on locking down the flagship and lake lane")
	_expect(str(rules.get_result_dialogue(12, "victory")[5]["text"]).contains("火器"), "mission 12 victory should close on firearms tipping Jiangnan's balance")
	_expect(str(rules.get_result_dialogue(12, "defeat")[1]["text"]).contains("今晚这口湖势"), "mission 12 defeat should close on conceding the lake's momentum for now")
	_expect(rules.get_result_dialogue(13, "victory").size() >= 4, "mission 13 should define a fuller victory dialogue")
	_expect(str(rules.get_result_dialogue(13, "victory")[0]["text"]).contains("主街和府衙"), "mission 13 victory should open on taking the main street and yamen")
	_expect(str(rules.get_result_dialogue(13, "victory")[3]["text"]).contains("深城"), "mission 13 victory should close on breaking the deep-city stalemate")
	_expect(rules.get_result_dialogue(13, "defeat").size() >= 4, "mission 13 should define a fuller defeat dialogue")
	_expect(str(rules.get_result_dialogue(13, "defeat")[0]["text"]).contains("主街"), "mission 13 defeat should mention losing the main street")
	_expect(str(rules.get_result_dialogue(13, "defeat")[3]["text"]).contains("深城壳"), "mission 13 defeat should close on promising to peel back the deep-city shell")
	_expect(rules.get_result_dialogue(14, "victory").size() >= 4, "mission 14 should define a fuller victory dialogue")
	_expect(str(rules.get_result_dialogue(14, "victory")[0]["text"]).contains("河线以北"), "mission 14 victory should open on breaking north of the river line")
	_expect(str(rules.get_result_dialogue(14, "victory")[3]["text"]).contains("这口气已经换到我们手里"), "mission 14 victory should close on the Mandate-like turn of momentum")
	_expect(rules.get_result_dialogue(14, "defeat").size() >= 4, "mission 14 should define a fuller defeat dialogue")
	_expect(str(rules.get_result_dialogue(14, "defeat")[0]["text"]).contains("河线"), "mission 14 defeat should mention the river line collapsing")
	_expect(str(rules.get_result_dialogue(14, "defeat")[3]["text"]).contains("这口中原气"), "mission 14 defeat should close on the momentum in Zhongyuan not yet turning")
	_expect(rules.get_result_dialogue(15, "victory").size() >= 4, "mission 15 should define a fuller victory dialogue")
	_expect(str(rules.get_result_dialogue(15, "victory")[0]["text"]).contains("偏门和御道"), "mission 15 victory should open on the palace access lines breaking")
	_expect(str(rules.get_result_dialogue(15, "victory")[3]["text"]).contains("那口旧气"), "mission 15 victory should close on the Yuan order finally expiring")
	_expect(rules.get_result_dialogue(15, "defeat").size() >= 4, "mission 15 should define a fuller defeat dialogue")
	_expect(str(rules.get_result_dialogue(15, "defeat")[0]["text"]).contains("偏门"), "mission 15 defeat should mention the blocked side gate")
	_expect(str(rules.get_result_dialogue(15, "defeat")[3]["text"]).contains("那口旧气掐灭"), "mission 15 defeat should close on promising to extinguish the old order")
	_expect(rules.get_result_dialogue(99, "victory").is_empty(), "unknown mission should return no result dialogue")
	_expect(rules.get_result_dialogue(1, "draw").is_empty(), "unknown result type should return no dialogue")

func _test_mission_turn_dialogue_events_exist() -> void:
	var rules = MissionRules.new()
	var mission_one_event: Dictionary = rules.get_turn_dialogue_event(1, 2)
	var mission_two_event: Dictionary = rules.get_turn_dialogue_event(2, 2)

	_expect(str(mission_one_event["id"]) == "m1_turn_2_pressure", "mission 1 turn 2 event should have a stable id")
	_expect(int(mission_one_event["turn"]) == 2, "mission 1 turn event should trigger on turn 2")
	_expect((mission_one_event["dialogue"] as Array).size() == 3, "mission 1 turn 2 event should define three dialogue lines")
	_expect(str((mission_one_event["dialogue"] as Array)[0]["speaker"]) == "汤和", "mission 1 turn event should start with Tang He")
	_expect(str((mission_one_event["dialogue"] as Array)[2]["text"]).contains("清一条路"), "mission 1 turn event should reinforce clearing a narrow escape lane")

	_expect(str(mission_two_event["id"]) == "m2_turn_2_flag_pressure", "mission 2 turn 2 event should have a stable id")
	_expect((mission_two_event["dialogue"] as Array).size() == 3, "mission 2 turn 2 event should define three dialogue lines")
	_expect(str((mission_two_event["dialogue"] as Array)[0]["text"]).contains("蓝旗"), "mission 2 turn event should warn about the blue flag")
	_expect(str(rules.get_turn_dialogue_event(1, 3)["id"]) == "m1_turn_3_last_push", "mission 1 should define a turn 3 final push event")
	_expect(str(rules.get_turn_dialogue_event(2, 3)["id"]) == "m2_turn_3_hearts_unsettled", "mission 2 should define a turn 3 morale event")
	_expect(str((rules.get_turn_dialogue_event(2, 2)["dialogue"] as Array)[2]["text"]).contains("营心续住"), "mission 2 turn 2 event should reinforce stabilizing the camp heart first")
	_expect(str((rules.get_turn_dialogue_event(2, 3)["dialogue"] as Array)[1]["text"]).contains("蓝旗守得住"), "mission 2 turn 3 event should tie morale to holding blue and taking red")
	_expect(str(rules.get_turn_dialogue_event(2, 4)["id"]) == "m2_turn_4_open_the_camp_gate", "mission 2 should define a turn 4 camp-gate event")
	_expect(str((rules.get_turn_dialogue_event(2, 4)["dialogue"] as Array)[2]["text"]).contains("营门再开"), "mission 2 turn 4 event should tie opening the camp gate to winning over the onlookers")
	_expect(str(rules.get_turn_dialogue_event(3, 2)["id"]) == "m3_turn_2_new_generals", "mission 3 should define a turn 2 new generals event")
	_expect(str(rules.get_turn_dialogue_event(3, 3)["id"]) == "m3_turn_3_order_takes_shape", "mission 3 should define a turn 3 order-taking-shape event")
	_expect(str((rules.get_turn_dialogue_event(3, 2)["dialogue"] as Array)[1]["text"]).contains("中线把口子接住"), "mission 3 turn 2 event should reinforce connecting the opening through the center")
	_expect(str((rules.get_turn_dialogue_event(3, 3)["dialogue"] as Array)[0]["text"]).contains("像一股军"), "mission 3 turn 3 event should reinforce becoming a real army")
	_expect(str(rules.get_turn_dialogue_event(3, 4)["id"]) == "m3_turn_4_hold_the_line", "mission 3 should define a turn 4 hold-the-line event")
	_expect(str((rules.get_turn_dialogue_event(3, 4)["dialogue"] as Array)[2]["text"]).contains("真有一支军"), "mission 3 turn 4 event should lock in the feeling of becoming a real army")
	_expect(str(rules.get_turn_dialogue_event(4, 3)["id"]) == "m4_turn_3_hold_gate", "mission 4 should define a turn 3 pressure event")
	_expect((rules.get_turn_dialogue_event(4, 3)["dialogue"] as Array).size() == 3, "mission 4 turn 3 event should define three dialogue lines")
	_expect(str((rules.get_turn_dialogue_event(4, 3)["dialogue"] as Array)[0]["text"]).contains("门楼前这口气"), "mission 4 turn 3 event should frame the gatehouse pressure as one breath")
	_expect(str(rules.get_turn_dialogue_event(4, 4)["id"]) == "m4_turn_4_city_trust", "mission 4 should define a turn 4 city trust event")
	_expect(str(rules.get_turn_dialogue_event(5, 2)["id"]) == "m5_turn_2_grain_pressure", "mission 5 should define a turn 2 grain pressure event")
	_expect((rules.get_turn_dialogue_event(5, 2)["dialogue"] as Array).size() == 3, "mission 5 turn 2 event should define three dialogue lines")
	_expect(str((rules.get_turn_dialogue_event(5, 2)["dialogue"] as Array)[1]["text"]).contains("先拆晒谷场"), "mission 5 turn 2 event should reinforce clearing the granary fire lane first")
	_expect(str(rules.get_turn_dialogue_event(5, 3)["id"]) == "m5_turn_3_hungry_army", "mission 5 should define a turn 3 hungry army event")
	_expect(str((rules.get_turn_dialogue_event(5, 3)["dialogue"] as Array)[1]["text"]).contains("真正有着落"), "mission 5 turn 3 event should tie the warehouse to the army's stomachs")
	_expect(str(rules.get_turn_dialogue_event(5, 4)["id"]) == "m5_turn_4_hold_the_granary", "mission 5 should define a turn 4 hold-the-granary event")
	_expect(str((rules.get_turn_dialogue_event(5, 4)["dialogue"] as Array)[2]["text"]).contains("整支军往后的脚"), "mission 5 turn 4 event should tie the granary to the army's future footing")
	_expect(str(rules.get_turn_dialogue_event(6, 2)["id"]) == "m6_turn_2_crossing_pressure", "mission 6 should define a turn 2 crossing pressure event")
	_expect((rules.get_turn_dialogue_event(6, 2)["dialogue"] as Array).size() == 3, "mission 6 turn 2 event should define three dialogue lines")
	_expect(str((rules.get_turn_dialogue_event(6, 2)["dialogue"] as Array)[0]["text"]).contains("桥头、浅滩、码头"), "mission 6 turn 2 event should reinforce the layered crossing choke")
	_expect(str(rules.get_turn_dialogue_event(6, 3)["id"]) == "m6_turn_3_beyond_the_river", "mission 6 should define a turn 3 beyond-the-river event")
	_expect(str((rules.get_turn_dialogue_event(6, 3)["dialogue"] as Array)[1]["text"]).contains("江南这盘局"), "mission 6 turn 3 event should tie the crossing to the larger southern campaign")
	_expect(str(rules.get_turn_dialogue_event(6, 4)["id"]) == "m6_turn_4_foothold_beyond_the_river", "mission 6 should define a turn 4 foothold event")
	_expect(str((rules.get_turn_dialogue_event(6, 4)["dialogue"] as Array)[1]["text"]).contains("对岸就不只是渡口"), "mission 6 turn 4 event should turn the crossing into a forward foothold")
	_expect(str(rules.get_turn_dialogue_event(7, 2)["id"]) == "m7_turn_2_gate_pressure", "mission 7 should define a turn 2 gate pressure event")
	_expect((rules.get_turn_dialogue_event(7, 2)["dialogue"] as Array).size() == 3, "mission 7 turn 2 event should define three dialogue lines")
	_expect(str((rules.get_turn_dialogue_event(7, 2)["dialogue"] as Array)[2]["text"]).contains("墙头火力"), "mission 7 turn 2 event should reinforce clearing the wall fire first")
	_expect(str(rules.get_turn_dialogue_event(7, 3)["id"]) == "m7_turn_3_city_before_us", "mission 7 should define a turn 3 city-before-us event")
	_expect(str(rules.get_turn_dialogue_event(7, 4)["id"]) == "m7_turn_4_break_the_gate", "mission 7 should define a turn 4 break-the-gate event")
	_expect(str((rules.get_turn_dialogue_event(7, 4)["dialogue"] as Array)[2]["text"]).contains("跨过这道门"), "mission 7 turn 4 event should reinforce crossing the city gate as the real threshold")
	_expect(str(rules.get_turn_dialogue_event(8, 2)["id"]) == "m8_turn_2_order_first", "mission 8 should define a turn 2 order event")
	_expect((rules.get_turn_dialogue_event(8, 2)["dialogue"] as Array).size() == 3, "mission 8 turn 2 event should define three dialogue lines")
	_expect(str((rules.get_turn_dialogue_event(8, 2)["dialogue"] as Array)[0]["text"]).contains("先镇府衙"), "mission 8 turn 2 event should reinforce stabilizing the yamen first")
	_expect(str(rules.get_turn_dialogue_event(8, 3)["id"]) == "m8_turn_3_city_breathes", "mission 8 should define a turn 3 city-breathes event")
	_expect(str(rules.get_turn_dialogue_event(8, 4)["id"]) == "m8_turn_4_people_reopen_doors", "mission 8 should define a turn 4 people-reopen-doors event")
	_expect(str((rules.get_turn_dialogue_event(8, 4)["dialogue"] as Array)[2]["text"]).contains("敢开门"), "mission 8 turn 4 event should tie city control to the people daring to reopen doors")
	_expect(str(rules.get_turn_dialogue_event(9, 2)["id"]) == "m9_turn_2_hold_yamen", "mission 9 should define a turn 2 yamen defense event")
	_expect((rules.get_turn_dialogue_event(9, 2)["dialogue"] as Array).size() == 3, "mission 9 turn 2 event should define three dialogue lines")
	_expect(str((rules.get_turn_dialogue_event(9, 2)["dialogue"] as Array)[0]["text"]).contains("军府中轴"), "mission 9 turn 2 event should reinforce the central drill-ground axis")
	_expect(str(rules.get_turn_dialogue_event(9, 3)["id"]) == "m9_turn_3_rules_take_root", "mission 9 should define a turn 3 rules-take-root event")
	_expect(str((rules.get_turn_dialogue_event(9, 3)["dialogue"] as Array)[1]["text"]).contains("怎么站、怎么打"), "mission 9 turn 3 event should tie order to future army discipline")
	_expect(str(rules.get_turn_dialogue_event(9, 4)["id"]) == "m9_turn_4_discipline_holds", "mission 9 should define a turn 4 discipline-holds event")
	_expect(str((rules.get_turn_dialogue_event(9, 4)["dialogue"] as Array)[2]["text"]).contains("更大的战场"), "mission 9 turn 4 event should tie drill-yard order to larger future campaigns")
	_expect(str(rules.get_turn_dialogue_event(10, 2)["id"]) == "m10_turn_2_longwan_ambush", "mission 10 should define a turn 2 Longwan event")
	_expect((rules.get_turn_dialogue_event(10, 2)["dialogue"] as Array).size() == 3, "mission 10 turn 2 event should now define three dialogue lines")
	_expect(str((rules.get_turn_dialogue_event(10, 2)["dialogue"] as Array)[0]["text"]).contains("谁先亮刀"), "mission 10 turn 2 event should warn against breaking the trap early")
	_expect(str(rules.get_turn_dialogue_event(10, 3)["id"]) == "m10_turn_3_close_the_pocket", "mission 10 should define a turn 3 pocket-closing event")
	_expect((rules.get_turn_dialogue_event(10, 3)["dialogue"] as Array).size() == 3, "mission 10 turn 3 event should define three dialogue lines")
	_expect(str((rules.get_turn_dialogue_event(10, 3)["dialogue"] as Array)[2]["text"]).contains("口袋收死"), "mission 10 turn 3 event should reinforce closing the Longwan pocket before chasing")
	_expect(str(rules.get_turn_dialogue_event(10, 4)["id"]) == "m10_turn_4_break_the_waterline", "mission 10 should define a turn 4 waterline-break event")
	_expect(str((rules.get_turn_dialogue_event(10, 4)["dialogue"] as Array)[2]["text"]).contains("江上人心"), "mission 10 turn 4 event should tie the bay closure to river momentum")
	_expect(str(rules.get_turn_dialogue_event(11, 2)["id"]) == "m11_turn_2_hongdu_bridge", "mission 11 should define a turn 2 Hongdu event")
	_expect((rules.get_turn_dialogue_event(11, 2)["dialogue"] as Array).size() == 3, "mission 11 turn 2 event should now define three dialogue lines")
	_expect(str((rules.get_turn_dialogue_event(11, 2)["dialogue"] as Array)[1]["text"]).contains("三口气"), "mission 11 turn 2 event should reinforce the three-point Hongdu defense")
	_expect(str(rules.get_turn_dialogue_event(11, 3)["id"]) == "m11_turn_3_hold_the_three_breaths", "mission 11 should define a turn 3 Hongdu hold event")
	_expect((rules.get_turn_dialogue_event(11, 3)["dialogue"] as Array).size() == 3, "mission 11 turn 3 event should define three dialogue lines")
	_expect(str((rules.get_turn_dialogue_event(11, 3)["dialogue"] as Array)[1]["text"]).contains("三处得一起稳"), "mission 11 turn 3 event should reinforce holding all three Hongdu lines together")
	_expect(str(rules.get_turn_dialogue_event(11, 4)["id"]) == "m11_turn_4_city_still_breathes", "mission 11 should define a turn 4 city-still-breathes event")
	_expect(str((rules.get_turn_dialogue_event(11, 4)["dialogue"] as Array)[1]["text"]).contains("城还在，人心就在"), "mission 11 turn 4 event should tie the hold to city morale")
	_expect(str(rules.get_turn_dialogue_event(12, 2)["id"]) == "m12_turn_2_fire_attack", "mission 12 should define a turn 2 fire-attack event")
	_expect((rules.get_turn_dialogue_event(12, 2)["dialogue"] as Array).size() == 5, "mission 12 turn 2 event should define five dialogue lines after adding naval support")
	_expect(str((rules.get_turn_dialogue_event(12, 2)["dialogue"] as Array)[1]["speaker"]) == "俞通海", "mission 12 turn 2 event should let Yu Tonghai call the firing window")
	_expect(str((rules.get_turn_dialogue_event(12, 2)["dialogue"] as Array)[1]["text"]).contains("侧水道"), "mission 12 turn 2 event should reinforce the lake lane objective")
	_expect(str(rules.get_turn_dialogue_event(12, 3)["id"]) == "m12_turn_3_lock_the_flagship", "mission 12 should define a turn 3 flagship-lock event")
	_expect((rules.get_turn_dialogue_event(12, 3)["dialogue"] as Array).size() == 4, "mission 12 turn 3 event should define four dialogue lines after adding the side-lane commander")
	_expect(str((rules.get_turn_dialogue_event(12, 3)["dialogue"] as Array)[0]["speaker"]) == "廖永忠", "mission 12 turn 3 event should now open with Liao Yongzhong holding the water lane")
	_expect(str((rules.get_turn_dialogue_event(12, 3)["dialogue"] as Array)[3]["text"]).contains("旗舰乱透"), "mission 12 turn 3 event should reinforce fully breaking the flagship before the final push")
	_expect(str(rules.get_turn_dialogue_event(12, 4)["id"]) == "m12_turn_4_firestorm", "mission 12 should define a turn 4 firestorm event")
	_expect(str(rules.get_turn_dialogue_event(13, 2)["id"]) == "m13_turn_2_gate_push", "mission 13 should define a turn 2 gate-push event")
	_expect((rules.get_turn_dialogue_event(13, 2)["dialogue"] as Array).size() == 3, "mission 13 turn 2 event should now define three dialogue lines")
	_expect(str((rules.get_turn_dialogue_event(13, 2)["dialogue"] as Array)[2]["text"]).contains("主街不稳"), "mission 13 turn 2 event should keep the street-first siege identity")
	_expect(str(rules.get_turn_dialogue_event(13, 3)["id"]) == "m13_turn_3_street_hold", "mission 13 should define a turn 3 street-hold event")
	_expect((rules.get_turn_dialogue_event(13, 3)["dialogue"] as Array).size() == 3, "mission 13 turn 3 event should define three dialogue lines")
	_expect(str((rules.get_turn_dialogue_event(13, 3)["dialogue"] as Array)[0]["text"]).contains("重新咬断"), "mission 13 turn 3 event should frame side lanes as trying to reclose the breach")
	_expect(str(rules.get_turn_dialogue_event(14, 2)["id"]) == "m14_turn_2_cavalry_flank", "mission 14 should define a turn 2 cavalry-flank event")
	_expect((rules.get_turn_dialogue_event(14, 2)["dialogue"] as Array).size() == 3, "mission 14 turn 2 event should now define three dialogue lines")
	_expect(str((rules.get_turn_dialogue_event(14, 2)["dialogue"] as Array)[2]["text"]).contains("平野卷起来"), "mission 14 turn 2 event should reinforce the anti-cavalry pressure")
	_expect(str(rules.get_turn_dialogue_event(14, 3)["id"]) == "m14_turn_3_hold_the_bank", "mission 14 should define a turn 3 hold-the-bank event")
	_expect((rules.get_turn_dialogue_event(14, 3)["dialogue"] as Array).size() == 3, "mission 14 turn 3 event should define three dialogue lines")
	_expect(str((rules.get_turn_dialogue_event(14, 3)["dialogue"] as Array)[2]["text"]).contains("中原气"), "mission 14 turn 3 event should tie the crossing back to the broader momentum")
	_expect(str(rules.get_turn_dialogue_event(15, 2)["id"]) == "m15_turn_2_gate_breach", "mission 15 should define a turn 2 gate-breach event")
	_expect((rules.get_turn_dialogue_event(15, 2)["dialogue"] as Array).size() == 3, "mission 15 turn 2 event should now define three dialogue lines")
	_expect(str((rules.get_turn_dialogue_event(15, 2)["dialogue"] as Array)[2]["text"]).contains("偏门、御道、内墙"), "mission 15 turn 2 event should reinforce the layered palace breakthrough")
	_expect(str(rules.get_turn_dialogue_event(15, 3)["id"]) == "m15_turn_3_inner_gates", "mission 15 should define a turn 3 inner-gates event")
	_expect((rules.get_turn_dialogue_event(15, 3)["dialogue"] as Array).size() == 3, "mission 15 turn 3 event should define three dialogue lines")
	_expect(str((rules.get_turn_dialogue_event(15, 3)["dialogue"] as Array)[2]["text"]).contains("旧气"), "mission 15 turn 3 event should tie the palace split back to ending the old order")
	for mission_id in range(2, 16):
		var turn_four_event: Dictionary = rules.get_turn_dialogue_event(mission_id, 4)
		_expect(not turn_four_event.is_empty(), "missions 2-15 should all define a turn 4 dialogue event after the pacing pass")
		_expect(int(turn_four_event.get("turn", 0)) == 4, "turn 4 dialogue coverage should stay on the fourth turn for mission " + str(mission_id))
	_expect(rules.get_turn_dialogue_event(1, 1).is_empty(), "mission 1 should have no turn event on turn 1")
	_expect(rules.get_turn_dialogue_event(99, 2).is_empty(), "unknown mission should return no turn dialogue event")

func _test_mission_boss_victory_messages_are_data_driven() -> void:
	var rules = MissionRules.new()

	_expect(
		rules.boss_victory_message(10, "陈军先锋") == "陈军先锋撤退，龙湾设伏胜利。按 R 重开，按 N 下一关。",
		"mission 10 boss victory text should come from mission rules"
	)
	_expect(
		rules.boss_victory_message(11, "陈军都督") == "陈军都督撤退，洪都驰援胜利。按 R 重开，按 N 下一关。",
		"mission 11 boss victory text should come from mission rules"
	)
	_expect(
		rules.boss_victory_message(15, "元顺帝") == "元顺帝撤退，大都入城胜利。按 R 重开，按 N 下一关。",
		"mission 15 boss victory text should come from mission rules"
	)
	_expect(rules.player_flag_defeat_message(11).contains("洪都失守"), "mission 11 blue flag defeat should come from mission rules")
	_expect(rules.player_flag_defeat_message(11).contains("桥口"), "mission 11 blue flag defeat should mention the bridge line collapsing")
	_expect(rules.leader_defeat_message(11, "朱文正").contains("朱文正撤退"), "mission 11 leader defeat should name Zhu Wenzheng")
	_expect(rules.leader_defeat_message(10, "朱元璋").contains("龙湾"), "mission 10 leader defeat should carry the ambush identity")
	_expect(rules.leader_defeat_message(13, "朱元璋").contains("平江"), "mission 13 leader defeat should carry the siege identity")
	_expect(rules.leader_defeat_message(14, "朱元璋").contains("河线"), "mission 14 leader defeat should carry the river-line identity")
	_expect(rules.leader_defeat_message(15, "徐达").contains("宫门"), "mission 15 leader defeat should carry the palace-gate identity")
	_expect(rules.holdout_victory_message(11).contains("洪都驰援胜利"), "mission 11 holdout victory should come from mission rules")
	_expect(rules.has_defense_flag_pressure(11), "mission 11 should pressure the blue flag")
	_expect(
		rules.boss_victory_message(99, "测试敌将") == "测试敌将撤退，战斗胜利。按 R 重开，按 N 下一关。",
		"unknown mission boss victory text should have a safe fallback"
	)

func _test_mission_enemy_flag_victory_messages_match_campaign_identity() -> void:
	var rules = MissionRules.new()

	_expect(
		rules.enemy_flag_victory_message(2).contains("濠州营门"),
		"mission 2 red-flag victory should keep the camp-gate identity"
	)
	_expect(
		rules.enemy_flag_victory_message(10).contains("龙湾这只口袋"),
		"mission 10 red-flag victory should keep the ambush-closing identity"
	)
	_expect(
		rules.enemy_flag_victory_message(12).contains("鄱阳湖上的胜势"),
		"mission 12 red-flag victory should keep the lake-battle turning identity"
	)
	_expect(
		rules.enemy_flag_victory_message(13).contains("十字主街"),
		"mission 13 red-flag victory should keep the Pingjiang street-break identity"
	)
	_expect(
		rules.enemy_flag_victory_message(14).contains("河线以北"),
		"mission 14 red-flag victory should keep the northern breakthrough identity"
	)
	_expect(
		rules.enemy_flag_victory_message(15).contains("偏门、御道、正殿"),
		"mission 15 red-flag victory should keep the palace-layer collapse identity"
	)
	_expect(
		rules.enemy_flag_victory_message(99) == "已占领敌方营旗，战斗胜利。按 R 重开，按 N 下一关。",
		"unknown mission red-flag victory should have a safe fallback"
	)

func _test_mission_victory_log_lines_match_campaign_identity() -> void:
	var rules = MissionRules.new()

	_expect(
		rules.victory_log_line(2).contains("营门和红旗"),
		"mission 2 victory log should keep the camp-gate and rally identity"
	)
	_expect(
		rules.victory_log_line(3).contains("中线和两翼"),
		"mission 3 victory log should keep the formation identity"
	)
	_expect(
		rules.victory_log_line(4).contains("门楼和河岸"),
		"mission 4 victory log should keep both defense fronts"
	)
	_expect(
		rules.victory_log_line(8).contains("府衙和主街"),
		"mission 8 victory log should keep the city-order identity"
	)
	_expect(
		rules.victory_log_line(9).contains("蓝旗和军府中轴"),
		"mission 9 victory log should keep the command-core identity"
	)
	_expect(
		rules.victory_log_line(10).contains("龙湾这只口袋"),
		"mission 10 victory log should keep the Longwan ambush identity"
	)
	_expect(
		rules.victory_log_line(11).contains("桥口、湖汊、城心"),
		"mission 11 victory log should keep the Hongdu three-point defense identity"
	)
	_expect(
		rules.victory_log_line(12).contains("侧水道和旗舰"),
		"mission 12 victory log should keep the lake-lane and flagship identity"
	)
	_expect(
		rules.victory_log_line(13).contains("十字主街"),
		"mission 13 victory log should keep the Pingjiang main-street identity"
	)
	_expect(
		rules.victory_log_line(14).contains("河线以北"),
		"mission 14 victory log should keep the northern breakthrough identity"
	)
	_expect(
		rules.victory_log_line(15).contains("偏门、御道、宫城正殿"),
		"mission 15 victory log should keep the palace-layer collapse identity"
	)
	_expect(
		rules.victory_log_line(99) == "战局已定：此战已分胜负。",
		"unknown mission victory log should have a safe fallback"
	)

func _test_mission_boss_defeat_report_lines_match_campaign_identity() -> void:
	var rules = MissionRules.new()

	_expect(
		rules.boss_defeat_report_line(2, "元军指挥").contains("营门和红旗"),
		"mission 2 boss defeat report should emphasize the camp-gate momentum"
	)
	_expect(
		rules.boss_defeat_report_line(3, "元军压阵官").contains("中线和两翼"),
		"mission 3 boss defeat report should emphasize formation cohesion"
	)
	_expect(
		rules.boss_defeat_report_line(4, "元军先锋").contains("门楼和河岸"),
		"mission 4 boss defeat report should emphasize both defense fronts"
	)
	_expect(
		rules.boss_defeat_report_line(5, "守粮官").contains("粮仓这口命脉"),
		"mission 5 boss defeat report should emphasize grain and supply identity"
	)
	_expect(
		rules.boss_defeat_report_line(6, "渡口守将").contains("桥头和浅滩"),
		"mission 6 boss defeat report should emphasize the crossing layers"
	)
	_expect(
		rules.boss_defeat_report_line(9, "残部统领").contains("蓝旗和军府中轴"),
		"mission 9 boss defeat report should emphasize the command-core identity"
	)
	_expect(
		rules.boss_defeat_report_line(10, "陈军先锋").contains("水湾这只口袋"),
		"mission 10 boss defeat report should emphasize the Longwan pocket closing"
	)
	_expect(
		rules.boss_defeat_report_line(11, "陈军都督").contains("蓝旗前"),
		"mission 11 boss defeat report should emphasize the Hongdu flag line stabilizing"
	)
	_expect(
		rules.boss_defeat_report_line(12, "陈友谅").contains("鄱阳湖上的胜势"),
		"mission 12 boss defeat report should emphasize the lake battle turning point"
	)
	_expect(
		rules.boss_defeat_report_line(13, "张士诚").contains("十字主街"),
		"mission 13 boss defeat report should emphasize breaking the Pingjiang main street"
	)
	_expect(
		rules.boss_defeat_report_line(14, "王保保").contains("河线以北"),
		"mission 14 boss defeat report should emphasize breaking north of the river line"
	)
	_expect(
		rules.boss_defeat_report_line(15, "元顺帝").contains("中原的那口旧气"),
		"mission 15 boss defeat report should emphasize dynastic collapse"
	)
	_expect(
		rules.boss_defeat_report_line(99, "测试敌将") == "战报：测试敌将败退，敌阵已乱。",
		"unknown mission boss defeat report should have a safe fallback"
	)

func _test_mission_boss_defeat_aftermath_lines_match_campaign_identity() -> void:
	var rules = MissionRules.new()

	_expect(
		rules.boss_defeat_aftermath_line(1, "流寇头目").contains("溪桥边终于有人敢回头招手"),
		"mission 1 aftermath should keep the escape-and-protect identity"
	)
	_expect(
		rules.boss_defeat_aftermath_line(2, "元军指挥").contains("营门这边靠"),
		"mission 2 aftermath should keep the rallying-camp identity"
	)
	_expect(
		rules.boss_defeat_aftermath_line(5, "守粮官").contains("晒谷场"),
		"mission 5 aftermath should keep the granary-yard identity"
	)
	_expect(
		rules.boss_defeat_aftermath_line(8, "残元都尉").contains("府衙前和主街边"),
		"mission 8 aftermath should keep the city-order identity"
	)
	_expect(
		rules.boss_defeat_aftermath_line(10, "陈军先锋").contains("湾口和寨船"),
		"mission 10 aftermath should keep the ambush-and-fire identity"
	)
	_expect(
		rules.boss_defeat_aftermath_line(11, "陈军都督").contains("蓝旗前"),
		"mission 11 aftermath should keep the Hongdu city-heart identity"
	)
	_expect(
		rules.boss_defeat_aftermath_line(13, "张士诚").contains("平江主街"),
		"mission 13 aftermath should keep the Pingjiang street-break identity"
	)
	_expect(
		rules.boss_defeat_aftermath_line(14, "王保保").contains("两翼铁骑"),
		"mission 14 aftermath should keep the anti-cavalry breakthrough identity"
	)
	_expect(
		rules.boss_defeat_aftermath_line(15, "元顺帝").contains("宫城里的人心先垮了"),
		"mission 15 aftermath should keep the palace-collapse identity"
	)
	_expect(
		rules.boss_defeat_aftermath_line(99, "测试敌将") == "余波：测试敌将一退，敌阵余势也跟着散了。",
		"unknown mission aftermath line should have a safe fallback"
	)

func _test_mission_defeat_log_lines_match_campaign_identity() -> void:
	var rules = MissionRules.new()

	_expect(
		rules.defeat_log_line(2).contains("蓝旗和营门"),
		"mission 2 defeat log should keep the camp-heart identity"
	)
	_expect(
		rules.defeat_log_line(3).contains("中线和两翼"),
		"mission 3 defeat log should keep the formation-collapse identity"
	)
	_expect(
		rules.defeat_log_line(5).contains("仓门和晒谷场"),
		"mission 5 defeat log should keep the granary-lane identity"
	)
	_expect(
		rules.defeat_log_line(8).contains("府衙和主街"),
		"mission 8 defeat log should keep the city-order identity"
	)
	_expect(
		rules.defeat_log_line(9).contains("军府中轴"),
		"mission 9 defeat log should keep the command-core identity"
	)
	_expect(
		rules.defeat_log_line(10).contains("水湾"),
		"mission 10 defeat log should keep the Longwan ambush identity"
	)
	_expect(
		rules.defeat_log_line(11).contains("蓝旗"),
		"mission 11 defeat log should keep the Hongdu city-heart identity"
	)
	_expect(
		rules.defeat_log_line(12).contains("侧水道"),
		"mission 12 defeat log should keep the lake-lane identity"
	)
	_expect(
		rules.defeat_log_line(13).contains("十字主街"),
		"mission 13 defeat log should keep the Pingjiang street identity"
	)
	_expect(
		rules.defeat_log_line(14).contains("两翼铁骑"),
		"mission 14 defeat log should keep the anti-cavalry identity"
	)
	_expect(
		rules.defeat_log_line(15).contains("内层攻势"),
		"mission 15 defeat log should keep the palace-layer identity"
	)
	_expect(
		rules.defeat_log_line(99) == "失败：队伍被迫撤离。",
		"unknown mission defeat log should have a safe fallback"
	)

func _test_main_mission_cycle_supports_five_missions() -> void:
	var main_scene := MainSceneScript.new()

	main_scene.current_mission = 1
	_expect(main_scene._next_mission_id() == 2, "mission cycle should advance from mission 1 to mission 2")
	main_scene.current_mission = 2
	_expect(main_scene._next_mission_id() == 3, "mission cycle should advance from mission 2 to mission 3")
	main_scene.current_mission = 3
	_expect(main_scene._next_mission_id() == 4, "mission cycle should advance from mission 3 to mission 4")
	main_scene.current_mission = 4
	_expect(main_scene._next_mission_id() == 5, "mission cycle should advance from mission 4 to mission 5")
	main_scene.current_mission = 5
	_expect(main_scene._next_mission_id() == 6, "mission cycle should advance from mission 5 to mission 6")
	main_scene.current_mission = 6
	_expect(main_scene._next_mission_id() == 7, "mission cycle should advance from mission 6 to mission 7")
	main_scene.current_mission = 7
	_expect(main_scene._next_mission_id() == 8, "mission cycle should advance from mission 7 to mission 8")
	main_scene.current_mission = 8
	_expect(main_scene._next_mission_id() == 9, "mission cycle should advance from mission 8 to mission 9")
	main_scene.current_mission = 9
	_expect(main_scene._next_mission_id() == 10, "mission cycle should advance from mission 9 to mission 10")
	main_scene.current_mission = 10
	_expect(main_scene._next_mission_id() == 11, "mission cycle should advance from mission 10 to mission 11")
	main_scene.current_mission = 11
	_expect(main_scene._next_mission_id() == 12, "mission cycle should advance from mission 11 to mission 12")
	main_scene.current_mission = 12
	_expect(main_scene._next_mission_id() == 13, "mission cycle should advance from mission 12 to mission 13")
	main_scene.current_mission = 13
	_expect(main_scene._next_mission_id() == 14, "mission cycle should advance from mission 13 to mission 14")
	main_scene.current_mission = 14
	_expect(main_scene._next_mission_id() == 15, "mission cycle should advance from mission 14 to mission 15")
	main_scene.current_mission = 15
	_expect(main_scene._next_mission_id() == 1, "mission cycle should wrap from mission 15 to mission 1")
	_expect(main_scene._mission_progress_text() == "关卡 15/15", "mission progress text should show current and max mission count")
	main_scene.free()

func _test_main_mission_objective_helpers_match_current_missions() -> void:
	var main_scene := MainSceneScript.new()

	main_scene.current_mission = 8
	_expect(main_scene._mission_allows_enemy_flag_capture_victory(), "mission 8 should allow enemy flag capture victory")
	_expect(not main_scene._mission_has_player_flag_defeat(), "mission 8 should not lose on allied staging flag")
	_expect(not main_scene._mission_has_holdout_victory(), "mission 8 should not have holdout victory")

	main_scene.current_mission = 9
	_expect(not main_scene._mission_allows_enemy_flag_capture_victory(), "mission 9 should not win by enemy flag capture")
	_expect(main_scene._mission_has_player_flag_defeat(), "mission 9 should lose when blue flag is captured")
	_expect(main_scene._mission_has_holdout_victory(), "mission 9 should support holdout victory")

	main_scene.current_mission = 10
	_expect(main_scene._mission_allows_enemy_flag_capture_victory(), "mission 10 should allow red flag capture victory")
	_expect(not main_scene._mission_has_player_flag_defeat(), "mission 10 should not lose on allied staging flag")
	_expect(not main_scene._mission_has_holdout_victory(), "mission 10 should not have holdout victory")

	main_scene.current_mission = 11
	_expect(not main_scene._mission_allows_enemy_flag_capture_victory(), "mission 11 should not win by red flag capture")
	_expect(main_scene._mission_has_player_flag_defeat(), "mission 11 should lose when blue flag is captured")
	_expect(main_scene._mission_has_holdout_victory(), "mission 11 should support holdout victory")
	main_scene.free()

func _test_main_dialogue_portrait_uses_index_and_hides_missing_faces() -> void:
	var main_scene := MainSceneScript.new()
	main_scene._setup_ui()
	main_scene._update_dialogue_portrait("朱元璋")
	_expect(main_scene.dialogue_portrait.visible, "dialogue portrait should show for indexed speakers")
	_expect(main_scene.dialogue_portrait.texture != null, "dialogue portrait should load thumb texture for indexed speakers")

	main_scene._update_dialogue_portrait("无名小卒")
	_expect(not main_scene.dialogue_portrait.visible, "dialogue portrait should hide for missing speakers")
	_expect(main_scene.dialogue_portrait.texture == null, "dialogue portrait should clear texture for missing speakers")
	main_scene.free()

func _test_main_camp_portraits_show_indexed_roster_members() -> void:
	var main_scene := MainSceneScript.new()
	main_scene._setup_ui()
	main_scene.units = [
		{"id": 1, "name": "朱元璋", "faction": "player", "npc": false, "alive": true},
		{"id": 2, "name": "无名义军", "faction": "player", "npc": false, "alive": true},
		{"id": 3, "name": "陈军哨骑", "faction": "enemy", "npc": false, "alive": true},
	]
	main_scene.reserve_units = [
		{"id": 4, "name": "徐达", "faction": "player", "npc": false, "alive": true},
	]
	main_scene._refresh_camp_portraits()
	_expect(main_scene.camp_portrait_row.get_child_count() == 2, "camp portraits should include indexed active and reserve player units only")
	_expect((main_scene.camp_portrait_row.get_child(0) as TextureRect).texture != null, "camp portrait should load a texture")
	_expect((main_scene.camp_portrait_row.get_child(0) as TextureRect).tooltip_text == "朱元璋", "camp portrait should expose the unit name as tooltip")
	main_scene.free()

func _test_main_camp_music_loads_with_quiet_fallback() -> void:
	var main_scene := MainSceneScript.new()
	main_scene._setup_ui()
	_expect(main_scene.ui_music_player != null, "main scene should create a UI music player")
	_expect(main_scene.ui_music_player.stream != null, "camp music should load from migrated music assets")
	_expect(main_scene._load_mp3_stream("res://assets/music/missing.mp3") == null, "missing camp music should fall back to silence")
	main_scene.free()

func _test_main_critical_voice_loads_with_quiet_fallback() -> void:
	var main_scene := MainSceneScript.new()
	var bark_rules := BattleBarkRules.new()

	_expect(main_scene._load_audio_stream("res://assets/voices/critical/missing.mp3", false) == null, "missing critical voice should safely return null")
	_expect(str(bark_rules.critical_voice_path({"name": "朱元璋"})).contains("zhu_yuanzhang_crit_01.mp3"), "critical bark rules should expose Zhu Yuanzhang's target voice asset path")
	_expect(main_scene._load_audio_stream("res://assets/voices/critical/zhu_yuanzhang_crit_01.mp3", false) != null, "critical voice loader should load the generated Zhu Yuanzhang voice asset")
	main_scene.free()

func _test_main_critical_visual_feedback_starts_and_expires() -> void:
	var main_scene := MainSceneScript.new()

	main_scene._trigger_critical_visual_feedback(Vector2i(2, 8), Vector2i(3, 8), 11)
	var active_snapshot: Dictionary = main_scene._critical_feedback_snapshot()
	_expect(float(active_snapshot["screen_shake_time_left"]) > 0.0, "critical visual feedback should start screen shake")
	_expect(int(active_snapshot["flash_count"]) == 2, "critical visual feedback should create attacker and defender flashes")
	_expect(int(active_snapshot["floating_text_count"]) == 1, "critical visual feedback should create one floating damage text")
	_expect(str(active_snapshot["floating_text"]).contains("暴击 11"), "critical visual feedback text should include crit damage")

	main_scene._advance_visual_effects(1.0)
	var expired_snapshot: Dictionary = main_scene._critical_feedback_snapshot()
	_expect(float(expired_snapshot["screen_shake_time_left"]) == 0.0, "critical visual feedback should stop screen shake after enough time")
	_expect(int(expired_snapshot["flash_count"]) == 0, "critical flashes should expire after enough time")
	_expect(int(expired_snapshot["floating_text_count"]) == 0, "floating combat text should expire after enough time")
	main_scene.free()

func _test_main_boss_defeat_pushes_battle_report_line() -> void:
	var main_scene := MainSceneScript.new()
	main_scene._setup_ui()
	main_scene.current_mission = 12
	main_scene.cursor_cell = Vector2i(0, 0)
	main_scene.terrain_grid = [[0, 0]]
	main_scene.units = [
		{
			"id": 1,
			"name": "朱元璋",
			"faction": "player",
			"alive": true,
			"pos": Vector2i(0, 0),
			"hp": 30,
			"max_hp": 30,
			"attack": 20,
			"defense": 3,
			"hit": 100,
			"evasion": 0,
			"level": 1,
			"exp": 0,
			"acted": false,
			"leader": true,
		},
		{
			"id": 199,
			"name": "陈友谅",
			"faction": "enemy",
			"alive": true,
			"boss": true,
			"pos": Vector2i(1, 0),
			"hp": 8,
			"max_hp": 48,
			"attack": 10,
			"defense": 2,
			"hit": 100,
			"evasion": 0,
			"acted": false,
			"leader": false,
		},
	]
	main_scene.command_points = 1
	main_scene.combat_log = []

	main_scene._perform_attack(0, 1)

	_expect(
		(main_scene.combat_log as Array[String]).any(func(line: String) -> bool: return line.contains("鄱阳湖上的胜势终于倒向我军")),
		"boss defeat should push a mission-flavored battle report line into the combat log"
	)
	main_scene.free()

func _test_main_boss_defeat_pushes_aftermath_line() -> void:
	var main_scene := MainSceneScript.new()
	main_scene._setup_ui()
	main_scene.current_mission = 10
	main_scene.cursor_cell = Vector2i(0, 0)
	main_scene.terrain_grid = [[0, 0]]
	main_scene.units = [
		{
			"id": 1,
			"name": "朱元璋",
			"faction": "player",
			"alive": true,
			"pos": Vector2i(0, 0),
			"hp": 30,
			"max_hp": 30,
			"attack": 20,
			"defense": 3,
			"hit": 100,
			"evasion": 0,
			"level": 1,
			"exp": 0,
			"acted": false,
			"leader": true,
		},
		{
			"id": 199,
			"name": "陈军先锋",
			"faction": "enemy",
			"alive": true,
			"boss": true,
			"pos": Vector2i(1, 0),
			"hp": 8,
			"max_hp": 42,
			"attack": 10,
			"defense": 2,
			"hit": 100,
			"evasion": 0,
			"acted": false,
			"leader": false,
		},
	]
	main_scene.command_points = 1
	main_scene.combat_log = []

	main_scene._perform_attack(0, 1)

	_expect(
		(main_scene.combat_log as Array[String]).any(func(line: String) -> bool: return line.contains("湾口和寨船")),
		"boss defeat should push a mission-flavored aftermath line into the combat log"
	)
	main_scene.free()

func _test_main_victory_pushes_campaign_finish_log_line() -> void:
	var main_scene := MainSceneScript.new()
	main_scene._setup_ui()
	main_scene.campaign_state = CampaignRules.new().initial_state()
	main_scene.current_mission = 15
	main_scene.turn_number = 4
	main_scene.units = [
		{"id": 1, "name": "徐达", "faction": "player", "alive": true, "leader": true, "hp": 34, "max_hp": 34, "acted": true},
		{"id": 2, "name": "李文忠", "faction": "player", "alive": true, "leader": false, "hp": 28, "max_hp": 28, "acted": true},
		{"id": 201, "name": "元顺帝", "faction": "enemy", "alive": false, "boss": true, "hp": 0, "max_hp": 40, "acted": true},
	]
	main_scene.combat_log = []

	main_scene._set_victory("宫城红旗已下，偏门、御道、正殿这一层层旧势都压垮了。按 R 重开，按 N 下一关。")

	_expect(
		(main_scene.combat_log as Array[String]).any(func(line: String) -> bool: return line.contains("偏门、御道、宫城正殿")),
		"victory flow should push a mission-flavored finish line into the combat log before settlement text"
	)
	main_scene.free()

func _test_dialogue_rules_advance_and_format_lines() -> void:
	var rules = DialogueRules.new()
	var dialogue: Array[Dictionary] = [
		{"speaker": "朱元璋", "text": "世道乱了，先护住眼前人。"},
		{"speaker": "汤和", "text": "重八，田埂那边交给你。"},
	]

	_expect(rules.current_line(dialogue, 0) == dialogue[0], "dialogue should return the current line by index")
	_expect(rules.format_line(dialogue[0]) == "朱元璋：世道乱了，先护住眼前人。", "dialogue should format speaker and text")
	_expect(rules.next_index(0, dialogue.size()) == 1, "dialogue should advance to the next line")
	_expect(rules.next_index(1, dialogue.size()) == 2, "dialogue should advance past the last line")
	_expect(not rules.is_finished(1, dialogue.size()), "dialogue should not be finished while current line exists")
	_expect(rules.is_finished(2, dialogue.size()), "dialogue should finish after the last line")
	_expect(rules.current_line(dialogue, 99).is_empty(), "dialogue should return an empty line for invalid indices")

func _test_settlement_report_rewards_fast_clean_victory() -> void:
	var rules = SettlementRules.new()
	var units: Array[Dictionary] = [
		{"faction": "player", "alive": true},
		{"faction": "player", "alive": true},
		{"faction": "enemy", "alive": false},
	]
	var report: Dictionary = rules.build_victory_report(1, 5, units, 0)

	_expect(report["martial"] == "甲", "fast victory should earn martial grade A")
	_expect(report["virtue"] == "甲", "clean mission 1 victory should earn virtue grade A")
	_expect(report["discipline"] == "甲", "no player retreats should earn discipline grade A")
	_expect(str(report["summary"]) == "战后评价：武勋甲  仁义甲  军纪甲", "settlement summary should format three grades")

	var partial_evacuation: Dictionary = rules.build_victory_report(1, 5, units, 2, 1, "乡民撤离")
	_expect(partial_evacuation["virtue"] == "乙", "mission 1 partial civilian evacuation should lower virtue grade")
	_expect(str(partial_evacuation["detail"]).contains("乡民撤离 1/2"), "settlement detail should show civilian evacuation progress")
	_expect(str(report["detail"]).contains("5 回合"), "settlement detail should include turn count")

func _test_settlement_perfect_reward_preview_text() -> void:
	var rules = SettlementRules.new()

	_expect(
		rules.perfect_reward_preview_text(8) == "奖励：全员经验 +60；银两 +490；宝物：应天安民榜",
		"settlement perfect reward preview should show all-A mission rewards"
	)

func _test_settlement_report_penalizes_losses_and_slow_clear() -> void:
	var rules = SettlementRules.new()
	var units: Array[Dictionary] = [
		{"faction": "player", "alive": true},
		{"faction": "player", "alive": true},
		{"faction": "player", "alive": false},
		{"faction": "player", "alive": false},
		{"faction": "enemy", "alive": false},
	]
	var report: Dictionary = rules.build_victory_report(2, 9, units, 4)

	_expect(report["martial"] == "乙", "slow victory should earn martial grade B")
	_expect(report["virtue"] == "乙", "missing optional survivor goal should earn virtue grade B")
	_expect(report["discipline"] == "乙", "player retreats should earn discipline grade B")
	_expect(str(report["detail"]).contains("友军存活 2/4"), "settlement detail should include optional survivor progress")
	_expect(str(report["reward_note"]) == "奖励：全员经验 +30；银两 +120；宝物：无", "slow lossy mission 2 victory should still grant base rewards")

func _test_settlement_report_calculates_grade_rewards() -> void:
	var rules = SettlementRules.new()
	var units: Array[Dictionary] = [
		{"faction": "player", "alive": true},
		{"faction": "player", "alive": true},
		{"faction": "enemy", "alive": false},
	]
	var report: Dictionary = rules.build_victory_report(1, 5, units, 0)
	var reward := report["reward"] as Dictionary

	_expect(int(reward["exp"]) == 20, "mission 1 settlement should grant base party exp")
	_expect(int(reward["silver"]) == 140, "all grade A mission 1 settlement should include silver bonuses")
	_expect(str(reward["treasure"]) == "乡勇护符", "all grade A mission 1 settlement should grant its treasure")
	_expect(str(report["reward_note"]) == "奖励：全员经验 +20；银两 +140；宝物：乡勇护符", "settlement should format concrete reward text")

func _test_settlement_report_has_mission_three_rewards() -> void:
	var rules = SettlementRules.new()
	var units: Array[Dictionary] = [
		{"faction": "player", "alive": true},
		{"faction": "player", "alive": true},
		{"faction": "player", "alive": true},
		{"faction": "player", "alive": true},
		{"faction": "enemy", "alive": false},
	]
	var report: Dictionary = rules.build_victory_report(3, 6, units, 4)
	var reward := report["reward"] as Dictionary

	_expect(int(reward["exp"]) == 35, "mission 3 settlement should grant its party exp")
	_expect(int(reward["silver"]) == 250, "all grade A mission 3 settlement should include silver bonuses")
	_expect(str(reward["treasure"]) == "整军令牌", "all grade A mission 3 settlement should grant its treasure")

func _test_settlement_report_has_mission_four_rewards() -> void:
	var rules = SettlementRules.new()
	var units: Array[Dictionary] = [
		{"faction": "player", "alive": true},
		{"faction": "player", "alive": true},
		{"faction": "player", "alive": true},
		{"faction": "player", "alive": true},
		{"faction": "enemy", "alive": false},
	]
	var report: Dictionary = rules.build_victory_report(4, 5, units, 4)
	var reward := report["reward"] as Dictionary

	_expect(int(reward["exp"]) == 40, "mission 4 settlement should grant its party exp")
	_expect(int(reward["silver"]) == 280, "all grade A mission 4 settlement should include silver bonuses")
	_expect(str(reward["treasure"]) == "滁州义旗", "all grade A mission 4 settlement should grant its treasure")

func _test_settlement_report_has_mission_five_rewards() -> void:
	var rules = SettlementRules.new()
	var units: Array[Dictionary] = [
		{"faction": "player", "alive": true},
		{"faction": "player", "alive": true},
		{"faction": "player", "alive": true},
		{"faction": "player", "alive": true},
		{"faction": "enemy", "alive": false},
	]
	var report: Dictionary = rules.build_victory_report(5, 6, units, 4)
	var reward := report["reward"] as Dictionary

	_expect(int(reward["exp"]) == 45, "mission 5 settlement should grant its party exp")
	_expect(int(reward["silver"]) == 340, "all grade A mission 5 settlement should include silver bonuses")
	_expect(str(reward["treasure"]) == "和州粮牌", "all grade A mission 5 settlement should grant its treasure")

func _test_settlement_report_has_mission_six_rewards() -> void:
	var rules = SettlementRules.new()
	var units: Array[Dictionary] = [
		{"faction": "player", "alive": true},
		{"faction": "player", "alive": true},
		{"faction": "player", "alive": true},
		{"faction": "player", "alive": true},
		{"faction": "enemy", "alive": false},
	]
	var report: Dictionary = rules.build_victory_report(6, 6, units, 4)
	var reward := report["reward"] as Dictionary

	_expect(int(reward["exp"]) == 50, "mission 6 settlement should grant its party exp")
	_expect(int(reward["silver"]) == 380, "all grade A mission 6 settlement should include silver bonuses")
	_expect(str(reward["treasure"]) == "渡江令箭", "all grade A mission 6 settlement should grant its treasure")

func _test_settlement_report_has_mission_seven_rewards() -> void:
	var rules = SettlementRules.new()
	var units: Array[Dictionary] = [
		{"faction": "player", "alive": true},
		{"faction": "player", "alive": true},
		{"faction": "player", "alive": true},
		{"faction": "player", "alive": true},
		{"faction": "enemy", "alive": false},
	]
	var report: Dictionary = rules.build_victory_report(7, 6, units, 4)
	var reward := report["reward"] as Dictionary

	_expect(int(reward["exp"]) == 55, "mission 7 settlement should grant its party exp")
	_expect(int(reward["silver"]) == 440, "all grade A mission 7 settlement should include silver bonuses")
	_expect(str(reward["treasure"]) == "集庆门符", "all grade A mission 7 settlement should grant its treasure")

func _test_settlement_report_has_mission_eight_rewards() -> void:
	var rules = SettlementRules.new()
	var units: Array[Dictionary] = [
		{"faction": "player", "alive": true},
		{"faction": "player", "alive": true},
		{"faction": "player", "alive": true},
		{"faction": "player", "alive": true},
		{"faction": "player", "alive": true},
		{"faction": "enemy", "alive": false},
	]
	var report: Dictionary = rules.build_victory_report(8, 6, units, 5)
	var reward := report["reward"] as Dictionary

	_expect(int(reward["exp"]) == 60, "mission 8 settlement should grant its party exp")
	_expect(int(reward["silver"]) == 490, "all grade A mission 8 settlement should include silver bonuses")
	_expect(str(reward["treasure"]) == "应天安民榜", "all grade A mission 8 settlement should grant its treasure")

func _test_settlement_report_has_mission_nine_rewards() -> void:
	var rules = SettlementRules.new()
	var units: Array[Dictionary] = [
		{"faction": "player", "alive": true},
		{"faction": "player", "alive": true},
		{"faction": "player", "alive": true},
		{"faction": "player", "alive": true},
		{"faction": "player", "alive": true},
		{"faction": "enemy", "alive": false},
	]
	var report: Dictionary = rules.build_victory_report(9, 5, units, 5)
	var reward := report["reward"] as Dictionary

	_expect(int(reward["exp"]) == 65, "mission 9 settlement should grant its party exp")
	_expect(int(reward["silver"]) == 550, "all grade A mission 9 settlement should include silver bonuses")
	_expect(str(reward["treasure"]) == "应天整军册", "all grade A mission 9 settlement should grant its treasure")

func _test_settlement_report_has_mission_ten_rewards() -> void:
	var rules = SettlementRules.new()
	var units: Array[Dictionary] = [
		{"faction": "player", "alive": true},
		{"faction": "player", "alive": true},
		{"faction": "player", "alive": true},
		{"faction": "player", "alive": true},
		{"faction": "player", "alive": true},
		{"faction": "enemy", "alive": false},
	]
	var report: Dictionary = rules.build_victory_report(10, 6, units, 5)
	var reward := report["reward"] as Dictionary

	_expect(int(reward["exp"]) == 70, "mission 10 settlement should grant its party exp")
	_expect(int(reward["silver"]) == 640, "all grade A mission 10 settlement should include silver bonuses")
	_expect(str(reward["treasure"]) == "龙湾伏兵图", "all grade A mission 10 settlement should grant its treasure")

func _test_settlement_report_has_mission_eleven_rewards() -> void:
	var rules = SettlementRules.new()
	var units: Array[Dictionary] = [
		{"faction": "player", "alive": true},
		{"faction": "player", "alive": true},
		{"faction": "player", "alive": true},
		{"faction": "player", "alive": true},
		{"faction": "player", "alive": true},
		{"faction": "enemy", "alive": false},
	]
	var report: Dictionary = rules.build_victory_report(11, 5, units, 5)
	var reward := report["reward"] as Dictionary

	_expect(int(reward["exp"]) == 75, "mission 11 settlement should grant its party exp")
	_expect(int(reward["silver"]) == 700, "all grade A mission 11 settlement should include silver bonuses")
	_expect(str(reward["treasure"]) == "洪都守城图", "all grade A mission 11 settlement should grant its treasure")

func _test_campaign_inventory_applies_rewards_and_dedupes_treasure() -> void:
	var rules = CampaignRules.new()
	var state: Dictionary = rules.initial_state()
	state = rules.apply_reward(state, 1, {"silver": 140, "treasure": "乡勇护符"})
	state = rules.apply_reward(state, 1, {"silver": 80, "treasure": "乡勇护符"})
	state = rules.apply_reward(state, 2, {"silver": 120, "treasure": "无"})
	var treasures := state["treasures"] as Array
	var cleared := state["cleared_missions"] as Array

	_expect(int(state["silver"]) == 340, "campaign inventory should accumulate silver")
	_expect(treasures.size() == 1, "campaign inventory should not duplicate treasures")
	_expect(str(treasures[0]) == "乡勇护符", "campaign inventory should keep earned treasure")
	_expect(cleared == [1, 2], "campaign inventory should track unique cleared missions")
	_expect(rules.inventory_text(state).contains("银两：340"), "campaign inventory text should show silver")
	_expect(rules.inventory_text(state).contains("宝物：乡勇护符"), "campaign inventory text should show treasures")

func _test_campaign_roster_saves_and_applies_player_growth() -> void:
	var rules = CampaignRules.new()
	var state: Dictionary = rules.initial_state()
	var completed_units: Array[Dictionary] = [
		{"name": "朱元璋", "faction": "player", "level": 3, "exp": 18, "hp": 26, "max_hp": 30, "attack": 12, "defense": 7, "alive": true},
		{"name": "常遇春", "faction": "player", "level": 1, "exp": 42, "hp": 14, "max_hp": 20, "attack": 12, "defense": 3, "wanren_attack_bonus": 4, "alive": true},
		{"name": "撤退义军", "faction": "player", "level": 2, "exp": 0, "hp": 0, "max_hp": 18, "attack": 7, "defense": 3, "alive": false},
		{"name": "元兵", "faction": "enemy", "level": 2, "exp": 0, "hp": 0, "max_hp": 18, "attack": 7, "defense": 3, "alive": false},
	]
	state = rules.save_roster(state, completed_units)
	var next_units: Array[Dictionary] = [
		{"name": "朱元璋", "faction": "player", "level": 1, "exp": 0, "hp": 24, "max_hp": 24, "attack": 8, "defense": 4},
		{"name": "常遇春", "faction": "player", "level": 1, "exp": 0, "hp": 20, "max_hp": 20, "attack": 8, "defense": 3},
		{"name": "撤退义军", "faction": "player", "level": 1, "exp": 0, "hp": 18, "max_hp": 18, "attack": 6, "defense": 3},
		{"name": "元兵", "faction": "enemy", "level": 1, "exp": 0, "hp": 18, "max_hp": 18, "attack": 6, "defense": 3},
	]
	var applied := rules.apply_roster(state, next_units)
	var zhu := applied[0] as Dictionary
	var chang := applied[1] as Dictionary
	var retreated := applied[2] as Dictionary
	var enemy := applied[3] as Dictionary

	_expect(int(zhu["level"]) == 3, "campaign roster should carry player level")
	_expect(int(zhu["exp"]) == 18, "campaign roster should carry player exp")
	_expect(int(zhu["max_hp"]) == 30, "campaign roster should carry max hp")
	_expect(int(zhu["attack"]) == 12, "campaign roster should carry attack")
	_expect(int(chang["wanren_attack_bonus"]) == 4, "campaign roster should carry skill growth")
	_expect(int(retreated["level"]) == 1, "campaign roster should not save defeated player units")
	_expect(int(enemy["level"]) == 1, "campaign roster should not apply to enemies")

func _test_campaign_roster_ignores_friendly_npcs() -> void:
	var rules = CampaignRules.new()
	var state: Dictionary = rules.initial_state()
	state = rules.save_roster(state, [
		{"name": "赵德胜", "faction": "player", "level": 5, "exp": 20, "hp": 32, "max_hp": 34, "attack": 13, "defense": 9, "alive": true, "npc": true},
		{"name": "朱元璋", "faction": "player", "level": 3, "exp": 18, "hp": 28, "max_hp": 30, "attack": 12, "defense": 7, "alive": true},
	])
	var roster := state["roster"] as Dictionary
	var next_units: Array[Dictionary] = [
		{"name": "赵德胜", "faction": "player", "level": 4, "exp": 0, "hp": 32, "max_hp": 32, "attack": 12, "defense": 8, "npc": true},
	]
	var applied := rules.apply_roster(state, next_units)
	var zhao := applied[0] as Dictionary

	_expect(not roster.has("赵德胜"), "campaign roster should not save friendly NPC growth")
	_expect(roster.has("朱元璋"), "campaign roster should still save controlled player growth")
	_expect(int(zhao["level"]) == 4, "campaign roster should not apply saved growth to friendly NPCs")

func _test_campaign_roster_archive_text_summarizes_saved_units() -> void:
	var rules = CampaignRules.new()
	var state: Dictionary = rules.initial_state()
	state = rules.save_roster(state, [
		{"name": "常遇春", "faction": "player", "level": 2, "exp": 30, "hp": 20, "max_hp": 22, "attack": 11, "defense": 4, "wanren_attack_bonus": 2, "alive": true},
		{"name": "元兵", "faction": "enemy", "level": 2, "exp": 0, "hp": 0, "max_hp": 20, "attack": 8, "defense": 4, "alive": false},
	])
	var text: String = rules.roster_archive_text(state)

	_expect(text.contains("战役名册"), "campaign roster archive should have a heading")
	_expect(text.contains("常遇春 Lv2 EXP 30/100 HP上限 22 攻11 防4 万人敌+2"), "campaign roster archive should summarize saved growth")
	_expect(not text.contains("元兵"), "campaign roster archive should not include enemies")

func _test_campaign_save_text_round_trips_state() -> void:
	var rules = CampaignRules.new()
	var state: Dictionary = rules.initial_state()
	state = rules.apply_reward(state, 2, {"silver": 120, "treasure": "濠州军旗"})
	state = rules.save_roster(state, [
		{"name": "朱元璋", "faction": "player", "level": 3, "exp": 42, "hp": 28, "max_hp": 30, "attack": 12, "defense": 7, "alive": true},
	])
	var loaded: Dictionary = rules.load_text(rules.save_text(state))
	var roster := loaded["roster"] as Dictionary
	var zhu := roster["朱元璋"] as Dictionary

	_expect(int(loaded["silver"]) == 120, "campaign save should preserve silver")
	_expect((loaded["treasures"] as Array).has("濠州军旗"), "campaign save should preserve treasures")
	_expect((loaded["cleared_missions"] as Array).has(2), "campaign save should preserve cleared missions")
	_expect(int(zhu["level"]) == 3, "campaign save should preserve roster level")
	_expect(int(zhu["exp"]) == 42, "campaign save should preserve roster exp")

func _test_campaign_load_text_sanitizes_bad_data() -> void:
	var rules = CampaignRules.new()
	var loaded: Dictionary = rules.load_text(JSON.stringify({
		"version": 1,
		"campaign_state": {
			"silver": -20,
			"treasures": ["乡勇护符", "乡勇护符", ""],
			"cleared_missions": [1, 1, -2, 3],
			"roster": {
				"常遇春": {"level": 0, "exp": 140, "max_hp": 0, "attack": -1, "defense": -2, "wanren_attack_bonus": 99}
			},
		},
	}))
	var roster := loaded["roster"] as Dictionary
	var chang := roster["常遇春"] as Dictionary

	_expect(int(loaded["silver"]) == 0, "campaign load should clamp silver to non-negative")
	_expect((loaded["treasures"] as Array) == ["乡勇护符"], "campaign load should dedupe and remove blank treasures")
	_expect((loaded["cleared_missions"] as Array) == [1, 3], "campaign load should keep positive unique cleared missions")
	_expect(int(chang["level"]) == 1, "campaign load should clamp level to at least one")
	_expect(int(chang["exp"]) == 99, "campaign load should clamp exp below level threshold")
	_expect(int(chang["wanren_attack_bonus"]) == 20, "campaign load should clamp Wanren growth")

func _test_progression_class_labels_and_attack_exp() -> void:
	var rules = ProgressionRules.new()
	var unit := {
		"class_id": "zhu_commander",
		"level": 1,
		"exp": 0,
		"hp": 20,
		"max_hp": 24,
		"attack": 8,
		"defense": 4,
	}
	var result: Dictionary = rules.grant_combat_exp(unit, false)
	var updated_unit: Dictionary = result["unit"]

	_expect(rules.class_label("zhu_commander") == "指挥步兵", "progression should label Zhu's class")
	_expect(rules.class_label("strategist") == "军师", "progression should label strategist class")
	_expect(rules.class_label("logistician") == "后勤官", "progression should label logistician class")
	_expect(rules.class_label("scholar") == "儒臣", "progression should label scholar class")
	_expect(rules.class_label("heavy_infantry") == "重甲步兵", "progression should label promoted infantry")
	_expect(rules.class_label("fire_ship") == "火船队", "progression should label promoted navy")
	_expect(rules.class_label("unknown") == "未知职业", "progression should handle unknown class labels")
	_expect(int(result["exp_gained"]) == 18, "normal attacks should grant 18 exp")
	_expect(not bool(result["leveled_up"]), "normal attack should not level up from 0 exp")
	_expect(int(updated_unit["level"]) == 1, "unit level should stay at 1")
	_expect(int(updated_unit["exp"]) == 18, "unit exp should increase after attack")

func _test_progression_promotion_requirements_use_level_story_merit_and_routes() -> void:
	var rules = ProgressionRules.new()
	var zhu := {"name": "朱元璋", "class_id": "zhu_monk", "level": 2, "hp": 24, "max_hp": 24, "attack": 8, "defense": 4}
	var early_context := {"cleared_missions": [1], "merits": {}, "route_flags": []}
	var haozhou_context := {"cleared_missions": [1, 2], "merits": {}, "route_flags": []}
	var chang := {"name": "常遇春", "class_id": "archer", "level": 6, "hp": 22, "max_hp": 22, "attack": 9, "defense": 4}
	var chang_merit_context := {"cleared_missions": [5], "merits": {"defeats": 8}, "route_flags": []}
	var liu := {"name": "刘基", "class_id": "liu_hermit", "level": 1, "hp": 18, "max_hp": 18, "attack": 4, "defense": 3}

	_expect(rules.current_promotion_label(zhu) == "行僧", "Zhu promotion line should start at monk identity")
	_expect(not rules.can_promote(zhu, early_context), "Zhu should not become rebel leader before Haozhou story gate")
	_expect(rules.can_promote(zhu, haozhou_context), "Zhu should become rebel leader after level and story gate")
	var promoted_zhu: Dictionary = rules.promote_unit(zhu, haozhou_context)
	_expect(str(promoted_zhu["class_id"]) == "zhu_rebel_leader", "promotion should update Zhu class id")
	_expect(rules.promotion_status_text(promoted_zhu, {"cleared_missions": [8], "merits": {}, "route_flags": []}).contains("吴王"), "promotion status should show Zhu's next identity")
	_expect(rules.current_promotion_label(chang) == "义军弓将", "Chang archer alias should map to his unique line")
	_expect(rules.can_promote(chang, chang_merit_context), "Chang promotion should use battle merit")
	_expect(not rules.can_promote(liu, {"cleared_missions": [], "merits": {}, "route_flags": []}), "Liu Ji should need a route flag to join as strategist")
	_expect(rules.can_promote(liu, {"cleared_missions": [], "merits": {}, "route_flags": ["liu_joins"]}), "Liu Ji should promote when recruitment route flag exists")

func _test_progression_generic_promotion_lines() -> void:
	var rules = ProgressionRules.new()
	var militia := {"name": "义军", "class_id": "militia", "level": 5, "hp": 18, "max_hp": 18, "attack": 6, "defense": 3}
	var elite := {"name": "义军", "class_id": "elite_infantry", "level": 10, "hp": 24, "max_hp": 24, "attack": 9, "defense": 6}
	var archer := {"name": "义军弓手", "class_id": "strong_archer", "level": 10, "hp": 20, "max_hp": 20, "attack": 8, "defense": 4}
	var navy := {"name": "水军", "class_id": "fleet_soldier", "level": 10, "hp": 24, "max_hp": 24, "attack": 9, "defense": 5}

	_expect(rules.current_promotion_label(militia) == "义军", "generic militia line should start at militia")
	_expect(rules.can_promote(militia, {"merits": {}, "route_flags": [], "cleared_missions": []}), "militia should promote to elite infantry by level")
	_expect(str(rules.promote_unit(militia, {"merits": {}, "route_flags": [], "cleared_missions": []})["class_id"]) == "elite_infantry", "militia promotion should become elite infantry")
	_expect(not rules.can_promote(elite, {"merits": {"guard_success": 2}, "route_flags": [], "cleared_missions": []}), "elite infantry should need guard merits for final promotion")
	_expect(rules.can_promote(elite, {"merits": {"guard_success": 3}, "route_flags": [], "cleared_missions": []}), "elite infantry should promote with guard merits")
	_expect(rules.next_promotion(archer)["class_id"] == "marksman", "strong archer should continue to marksman")
	_expect(rules.can_promote(archer, {"merits": {"ranged_attacks": 10}, "route_flags": [], "cleared_missions": []}), "archer final promotion should use ranged attack merit")
	_expect(rules.can_promote(navy, {"merits": {"fire_attack_success": 3}, "route_flags": [], "cleared_missions": []}), "navy final promotion should use fire attack merit")

func _test_progression_level_up_on_defeat_reward() -> void:
	var rules = ProgressionRules.new()
	var unit := {
		"class_id": "infantry",
		"level": 1,
		"exp": 80,
		"hp": 18,
		"max_hp": 24,
		"attack": 8,
		"defense": 4,
	}
	var result: Dictionary = rules.grant_combat_exp(unit, true)
	var updated_unit: Dictionary = result["unit"]

	_expect(int(result["exp_gained"]) == 42, "defeating enemies should grant 42 exp")
	_expect(bool(result["leveled_up"]), "defeat reward should level up a unit at 80 exp")
	_expect(int(updated_unit["level"]) == 2, "unit should gain one level")
	_expect(int(updated_unit["exp"]) == 22, "unit should keep overflow exp after level up")
	_expect(int(updated_unit["max_hp"]) == 26, "level up should increase max hp by 2")
	_expect(int(updated_unit["hp"]) == 20, "level up should heal current hp by 2")
	_expect(int(updated_unit["attack"]) == 9, "level up should increase attack by 1")
	_expect(int(updated_unit["defense"]) == 5, "level up should increase defense by 1")

func _test_progression_flat_exp_reuses_level_up_rules() -> void:
	var rules = ProgressionRules.new()
	var unit := {
		"class_id": "infantry",
		"level": 1,
		"exp": 90,
		"hp": 18,
		"max_hp": 24,
		"attack": 8,
		"defense": 4,
	}
	var result: Dictionary = rules.grant_flat_exp(unit, 20)
	var updated_unit: Dictionary = result["unit"]

	_expect(int(result["exp_gained"]) == 20, "flat exp should report the granted amount")
	_expect(bool(result["leveled_up"]), "flat exp should use the same level-up threshold")
	_expect(int(updated_unit["level"]) == 2, "flat exp should level the unit")
	_expect(int(updated_unit["exp"]) == 10, "flat exp should keep overflow exp")
	_expect(int(updated_unit["max_hp"]) == 26, "flat exp level up should increase max hp")

func _test_stat_rules_define_class_and_person_growth() -> void:
	var rules = StatRules.new()
	var chang_archer: Dictionary = rules.recommended_stats("常遇春", "archer", 5)
	var tang_guard: Dictionary = rules.recommended_stats("汤和", "guard", 5)
	var liu_strategist: Dictionary = rules.recommended_stats("刘基", "strategist", 5)
	var chang_summary: String = rules.stat_summary("常遇春", "archer")
	var liu_summary: String = rules.stat_summary("刘基", "strategist")

	_expect(str(rules.growth_rank(145)) == "S", "growth rank should mark high growth as S")
	_expect(int(chang_archer["attack"]) > int(chang_archer["defense"]), "Chang Yuchun archer profile should favor attack")
	_expect(rules.stat_summary("汤和", "guard").contains("defenseS"), "Tang He guard profile should have elite defense growth")
	_expect(int(liu_strategist["technique"]) > int(liu_strategist["attack"]), "Liu Ji strategist profile should favor technique")
	_expect(chang_summary.contains("attackA"), "Chang summary should show strong attack growth")
	_expect(liu_summary.contains("techniqueS"), "Liu Ji summary should show elite technique growth")

func _test_stat_rules_apply_recommended_stats() -> void:
	var rules = StatRules.new()
	var unit := {
		"name": "刘基",
		"class_id": "strategist",
		"level": 5,
		"hp": 99,
		"max_hp": 99,
		"attack": 1,
		"defense": 1,
	}
	var updated: Dictionary = rules.apply_recommended_stats(unit)

	_expect(int(updated["max_hp"]) == int(updated["hp"]), "recommended stats should clamp current hp to max hp")
	_expect(int(updated["technique"]) > int(updated["attack"]), "recommended strategist stats should include technique")
	_expect(int(updated["move"]) == 4, "recommended stats should include class movement")
	_expect(int(updated["hit"]) >= 90, "recommended stats should include hit rate")

func _test_camp_text_includes_mission_brief_and_roster() -> void:
	var rules = CampRules.new()
	var mission_brief := {
		"title": "第 2 关：投身濠州",
		"victory": "占领红旗或击败元军指挥",
		"defeat": "朱元璋撤退，或蓝旗被夺",
		"optional": "至少 4 名我方单位存活",
		"teaching": "友军、占点、军心与稳住阵脚",
	}
	var units: Array[Dictionary] = [
		{"name": "朱元璋", "faction": "player", "class_id": "zhu_commander", "innate_skill": "hongwu_rule", "level": 1, "exp": 18, "hp": 24, "max_hp": 24, "attack": 8, "defense": 4, "move": 4, "alive": true},
		{"name": "汤和", "faction": "player", "class_id": "infantry", "innate_skill": "iron_wall", "level": 1, "exp": 0, "hp": 26, "max_hp": 26, "attack": 9, "defense": 5, "move": 4, "alive": true},
		{"name": "元兵", "faction": "enemy", "class_id": "infantry", "level": 1, "exp": 0, "hp": 16, "max_hp": 16, "attack": 7, "defense": 3, "move": 3, "alive": true},
	]
	var class_labels := {
		"zhu_commander": "指挥步兵",
		"infantry": "步兵",
	}
	var text: String = rules.build_camp_text(mission_brief, units, class_labels, 2, 5)

	_expect(text.contains("营帐：第 2 关：投身濠州"), "camp should show mission title")
	_expect(text.contains("战役进程"), "camp should show campaign progression section")
	_expect(text.contains("任务目标"), "camp should separate mission goals")
	_expect(text.contains("S：保存战役进度"), "camp should show save/load shortcuts")
	_expect(text.contains("胜利：占领红旗或击败元军指挥"), "camp should show victory condition")
	_expect(text.contains("军心：2/5"), "camp should show command points")
	_expect(text.contains("提示：先把蓝旗营心稳住"), "camp should show mission-specific advice")
	_expect(text.contains("朱元璋 指挥步兵 Lv1 EXP 18/100 HP 24/24 攻8 防4 移4 技洪武之治"), "camp should show Zhu's roster line and innate skill")
	_expect(text.contains("汤和 步兵 Lv1 EXP 0/100 HP 26/26 攻9 防5 移4 技铁壁"), "camp should show Tang He's roster line and innate skill")
	_expect(not text.contains("元兵 步兵"), "camp should not list enemy units in player roster")

func _test_camp_text_includes_deployment_plan_and_archive() -> void:
	var rules = CampRules.new()
	var mission_brief := {
		"title": "第 5 关：和州取粮",
		"victory": "占领红旗粮仓，或击败守粮官",
		"defeat": "朱元璋撤退",
		"optional": "至少 4 名我方单位存活",
		"teaching": "主动推进",
	}
	var units: Array[Dictionary] = [
		{"name": "朱元璋", "faction": "player", "class_id": "zhu_commander", "innate_skill": "hongwu_rule", "level": 2, "exp": 0, "hp": 26, "max_hp": 26, "attack": 9, "defense": 5, "move": 4},
		{"name": "守粮官", "faction": "enemy", "class_id": "commander", "level": 3, "exp": 0, "hp": 32, "max_hp": 32, "attack": 10, "defense": 6, "move": 3},
	]
	var text: String = rules.build_camp_text(
		mission_brief,
		units,
		{"zhu_commander": "指挥步兵"},
		2,
		5,
		"战役库存\n银两：340",
		"战役名册\n朱元璋 Lv2 EXP 0/100 HP上限 26 攻9 防5",
		[],
		5,
		"奖励：全员经验 +45；银两 +340；宝物：和州粮牌"
	)

	_expect(text.contains("出战计划"), "camp should include deployment planning section")
	_expect(text.contains("胜利奖励预览"), "camp should include reward preview section")
	_expect(text.contains("宝物：和州粮牌"), "camp should show perfect reward treasure preview")
	_expect(text.contains("当前出战：1 人；上限：5 人"), "camp deployment should count only player units and show limit")
	_expect(text.contains("队形建议：徐达抢仓门和红旗"), "camp deployment should show mission-specific formation advice")
	_expect(text.contains("战役名册\n朱元璋 Lv2"), "camp should include saved campaign roster archive")

func _test_camp_text_lists_friendly_npcs_outside_deployment() -> void:
	var rules = CampRules.new()
	var mission_brief := {
		"title": "第 11 关：洪都驰援",
		"victory": "守住蓝旗至第 5 回合，或击败陈军都督",
		"defeat": "朱文正撤退，或蓝旗被夺",
		"optional": "至少 5 名我方单位存活",
		"teaching": "驰援防守",
	}
	var units: Array[Dictionary] = [
		{"name": "朱文正", "faction": "player", "class_id": "commander", "level": 5, "exp": 0, "hp": 34, "max_hp": 34, "attack": 12, "defense": 9, "move": 4},
		{"name": "邓愈", "faction": "player", "class_id": "infantry", "level": 4, "exp": 0, "hp": 32, "max_hp": 32, "attack": 12, "defense": 8, "move": 4},
		{"name": "赵德胜", "faction": "player", "class_id": "spearman", "level": 4, "exp": 0, "hp": 30, "max_hp": 30, "attack": 12, "defense": 8, "move": 3, "npc": true},
	]
	var text: String = rules.build_camp_text(mission_brief, units, {"commander": "指挥步兵", "infantry": "步兵", "spearman": "枪兵"}, 2, 5)

	_expect(text.contains("当前出战：2 人"), "friendly NPCs should not count against deployment slots")
	_expect(text.contains("友军 NPC"), "camp should show a friendly NPC section")
	_expect(text.contains("赵德胜 枪兵"), "camp should list friendly NPC names")

func _test_camp_text_includes_mission_one_advice() -> void:
	var rules = CampRules.new()
	var text: String = rules.build_camp_text(
		{"title": "第 1 关：乱世求生", "victory": "护送乡民撤离，或击败流寇头目", "defeat": "朱元璋撤退", "optional": "至少 2 名乡民撤离", "teaching": "撤离护送"},
		[],
		{},
		2,
		5
	)

	_expect(text.contains("护乡民往溪桥走"), "mission 1 camp advice should explain civilian escape priority")
	_expect(text.contains("汤和顶村口"), "mission 1 camp deployment should explain the village choke point")

func _test_camp_text_includes_mission_two_advice() -> void:
	var rules = CampRules.new()
	var text: String = rules.build_camp_text(
		{"title": "第 2 关：投身濠州", "victory": "占领红旗营门，或击败守营头目", "defeat": "朱元璋撤退，或蓝旗失守", "optional": "至少 4 名我方单位存活", "teaching": "营门争夺"},
		[],
		{},
		2,
		5
	)

	_expect(text.contains("蓝旗营心"), "mission 2 camp advice should explain the camp-heart pressure")
	_expect(text.contains("营门去路和林侧"), "mission 2 camp deployment should explain the two-lane approach")
	_expect(text.contains("营门这口气"), "mission 2 camp text should now preview the late push through the camp gate")

func _test_camp_text_includes_mission_three_advice() -> void:
	var rules = CampRules.new()
	var text: String = rules.build_camp_text(
		{"title": "第 3 关：濠州整军", "victory": "击败整训官，或守住蓝旗到第 4 回合", "defeat": "朱元璋撤退", "optional": "至少 4 名我方单位存活", "teaching": "开阵成军"},
		[],
		{},
		2,
		5
	)

	_expect(text.contains("徐达先开中线"), "mission 3 camp advice should explain Xu Da opening the line")
	_expect(text.contains("汤和守住中线号令"), "mission 3 camp deployment should explain the training-line anchor")
	_expect(text.contains("各顾各"), "mission 3 camp text should warn against the line breaking back into separate fights")

func _test_camp_deployment_toggle_moves_units_between_active_and_reserve() -> void:
	var main_scene := MainSceneScript.new()
	main_scene.current_mission = 2
	main_scene.phase = "player_select"
	main_scene.turn_number = 1
	main_scene.units = [
		{"id": 1, "name": "朱元璋", "faction": "player", "pos": Vector2i(2, 8), "alive": true, "acted": false, "leader": true},
		{"id": 2, "name": "汤和", "faction": "player", "pos": Vector2i(3, 9), "alive": true, "acted": false, "leader": false},
		{"id": 101, "name": "元兵", "faction": "enemy", "pos": Vector2i(12, 8), "alive": true, "acted": false, "leader": false},
	]
	main_scene.reserve_units = []

	var leader_result: Dictionary = main_scene._toggle_deployment_slot(0)
	_expect(not bool(leader_result["success"]), "deployment toggle should keep leader deployed")
	_expect(main_scene.reserve_units.is_empty(), "leader toggle should not add reserve units")

	var reserve_result: Dictionary = main_scene._toggle_deployment_slot(1)
	_expect(bool(reserve_result["success"]), "deployment toggle should move non-leader to reserve")
	_expect(main_scene.reserve_units.size() == 1, "reserve list should contain the moved unit")
	_expect(main_scene.units.size() == 2, "active unit list should remove the reserved player")

	var active_result: Dictionary = main_scene._toggle_deployment_slot(1)
	_expect(bool(active_result["success"]), "deployment toggle should restore reserve unit when its tile is free")
	_expect(main_scene.reserve_units.is_empty(), "reserve list should be empty after restoring unit")
	_expect(main_scene.units.size() == 3, "active unit list should contain restored player")
	main_scene.free()

func _test_camp_deployment_limit_blocks_extra_reserve_unit() -> void:
	var main_scene := MainSceneScript.new()
	main_scene.current_mission = 5
	main_scene.phase = "player_select"
	main_scene.turn_number = 1
	main_scene.deployment_limit = 1
	main_scene.units = [
		{"id": 1, "name": "朱元璋", "faction": "player", "pos": Vector2i(2, 8), "alive": true, "acted": false, "leader": true},
	]
	main_scene.reserve_units = [
		{"id": 11, "name": "义军弓手", "faction": "player", "pos": Vector2i(2, 10), "alive": true, "acted": false, "leader": false},
	]

	var blocked_result: Dictionary = main_scene._toggle_deployment_slot(1)
	_expect(not bool(blocked_result["success"]), "deployment limit should block adding reserve above cap")
	_expect(str(blocked_result["message"]).contains("上限"), "deployment limit failure should explain the cap")
	_expect(main_scene.units.size() == 1, "blocked reserve add should keep active units unchanged")
	_expect(main_scene.reserve_units.size() == 1, "blocked reserve add should keep reserve units unchanged")
	main_scene.free()

func _test_camp_text_includes_mission_four_advice() -> void:
	var rules = CampRules.new()
	var text: String = rules.build_camp_text(
		{"title": "第 4 关：滁州保卫战", "victory": "守住蓝旗至第 5 回合，或击败元军先锋", "defeat": "朱元璋撤退，或蓝旗被夺", "optional": "至少 4 名我方单位存活", "teaching": "据点防守"},
		[],
		{},
		2,
		5
	)

	_expect(text.contains("门楼与河岸那口气"), "mission 4 camp advice should explain defensive assignments")
	_expect(text.contains("蓝旗外沿"), "mission 4 camp deployment should explain the blue-flag perimeter")

func _test_camp_text_includes_mission_five_advice() -> void:
	var rules = CampRules.new()
	var text: String = rules.build_camp_text(
		{"title": "第 5 关：和州取粮", "victory": "占领红旗粮仓，或击败守粮官", "defeat": "朱元璋撤退", "optional": "至少 4 名我方单位存活", "teaching": "主动推进"},
		[],
		{},
		2,
		5
	)

	_expect(text.contains("抢仓门和红旗"), "mission 5 camp advice should explain the capture plan")
	_expect(text.contains("晒谷场火线"), "mission 5 camp deployment should explain the granary fire lane")
	_expect(text.contains("粮车"), "mission 5 camp text should now preview securing the granary footprint beyond the first breach")

func _test_camp_text_includes_mission_six_advice() -> void:
	var rules = CampRules.new()
	var text: String = rules.build_camp_text(
		{"title": "第 6 关：采石渡口", "victory": "占领红旗渡口，或击败渡口守将", "defeat": "朱元璋撤退", "optional": "至少 4 名我方单位存活", "teaching": "狭路推进"},
		[],
		{},
		2,
		5
	)

	_expect(text.contains("桥头、浅滩、码头"), "mission 6 camp advice should explain crossing pressure")
	_expect(text.contains("对岸码头"), "mission 6 camp deployment should explain wharf pressure")
	_expect(text.contains("别在岸边停"), "mission 6 camp text should now preview the post-crossing foothold")

func _test_camp_text_includes_mission_seven_advice() -> void:
	var rules = CampRules.new()
	var text: String = rules.build_camp_text(
		{"title": "第 7 关：集庆城外", "victory": "占领红旗城门，或击败城门守将", "defeat": "朱元璋撤退", "optional": "至少 4 名我方单位存活", "teaching": "城外推进"},
		[],
		{},
		2,
		5
	)

	_expect(text.contains("门道和墙下"), "mission 7 camp advice should explain gate approach")
	_expect(text.contains("清墙头再压侧翼弓手"), "mission 7 camp deployment should explain the siege sequence")
	_expect(text.contains("门道后的街口"), "mission 7 camp text should now preview holding the inner choke after breaching")

func _test_camp_text_includes_mission_eight_advice() -> void:
	var rules = CampRules.new()
	var text: String = rules.build_camp_text(
		{"title": "第 8 关：应天安民", "victory": "占领红旗府衙，或击败残元都尉", "defeat": "朱元璋撤退", "optional": "至少 5 名我方单位存活", "teaching": "入城整肃"},
		[],
		{},
		2,
		5
	)

	_expect(text.contains("先镇府衙和主街"), "mission 8 camp advice should explain city order")
	_expect(text.contains("街巷民居"), "mission 8 camp deployment should explain avoiding street clutter")
	_expect(text.contains("敢重新开门"), "mission 8 camp text should now preview the people-reopen-doors beat")

func _test_camp_text_includes_mission_nine_advice() -> void:
	var rules = CampRules.new()
	var text: String = rules.build_camp_text(
		{"title": "第 9 关：应天整军", "victory": "守住蓝旗至第 5 回合，或击败残部统领", "defeat": "朱元璋撤退，或蓝旗被夺", "optional": "至少 5 名我方单位存活", "teaching": "城中防守"},
		[],
		{},
		2,
		5
	)

	_expect(text.contains("军府中轴"), "mission 9 camp advice should explain yamen defense")
	_expect(text.contains("徐达截中轴"), "mission 9 camp deployment should explain the command-axis defense")
	_expect(text.contains("号令传稳"), "mission 9 camp text should now preview holding discipline through the end of the mission")

func _test_camp_text_includes_mission_ten_advice() -> void:
	var rules = CampRules.new()
	var text: String = rules.build_camp_text(
		{"title": "第 10 关：龙湾设伏", "victory": "占领红旗水寨，或击败陈军先锋", "defeat": "朱元璋撤退", "optional": "至少 5 名我方单位存活", "teaching": "水陆夹击"},
		[],
		{},
		2,
		5
	)

	_expect(text.contains("先别硬拼"), "mission 10 camp advice should explain Longwan ambush pacing")
	_expect(text.contains("徐达沿水岸断腰"), "mission 10 camp deployment should explain the water-side cut")
	_expect(text.contains("退船和水寨"), "mission 10 camp text should now preview crushing the escape lane after the bay closes")

func _test_camp_text_includes_mission_eleven_advice() -> void:
	var rules = CampRules.new()
	var text: String = rules.build_camp_text(
		{"title": "第 11 关：洪都驰援", "victory": "守住蓝旗至第 5 回合，或击败陈军都督", "defeat": "朱文正撤退，或蓝旗被夺", "optional": "至少 5 名我方单位存活", "teaching": "驰援防守"},
		[],
		{},
		2,
		5
	)

	_expect(text.contains("桥口、湖汊、城心"), "mission 11 camp advice should explain the three-line defense")
	_expect(text.contains("赵德胜卡桥口"), "mission 11 camp deployment should name the bridge defender")
	_expect(text.contains("补位"), "mission 11 camp text should now preview late-turn reinforcement between the three lines")

func _test_camp_text_includes_mission_twelve_advice() -> void:
	var rules = CampRules.new()
	var text: String = rules.build_camp_text(
		{"title": "第 12 关：鄱阳湖决战", "victory": "击败陈友谅旗舰守将，或占领旗舰红旗", "defeat": "朱元璋撤退", "optional": "至少 6 名我方单位存活", "teaching": "廖永忠压水道、焦立火龙枪、旗舰总压"},
		[],
		{},
		2,
		5
	)

	_expect(text.contains("廖永忠"), "mission 12 camp advice should explain the side-lane naval pressure through named commanders")
	_expect(text.contains("焦立"), "mission 12 camp text should now name Jiao Li's firearm support")
	_expect(text.contains("俞通海"), "mission 12 camp deployment should now name the naval support wing")

func _test_camp_text_includes_mission_thirteen_advice() -> void:
	var rules = CampRules.new()
	var text: String = rules.build_camp_text(
		{"title": "第 13 关：平江之战", "victory": "击败张士信，或占领府衙红旗", "defeat": "徐达撤退", "optional": "至少 6 名我方单位存活", "teaching": "深城攻坚"},
		[],
		{},
		2,
		5
	)

	_expect(text.contains("先抢十字主街"), "mission 13 camp advice should explain the main-street priority")
	_expect(text.contains("徐达压主街正口"), "mission 13 camp deployment should explain the layered city push")

func _test_camp_text_includes_mission_fourteen_advice() -> void:
	var rules = CampRules.new()
	var text: String = rules.build_camp_text(
		{"title": "第 14 关：北伐中原", "victory": "击败王保保中军统领", "defeat": "徐达撤退", "optional": "至少 7 名我方单位存活", "teaching": "河线破阵"},
		[],
		{},
		2,
		5
	)

	_expect(text.contains("先踩稳河线和两翼"), "mission 14 camp advice should explain river-line stability")
	_expect(text.contains("李文忠盯两翼骑阵"), "mission 14 camp deployment should explain anti-cavalry spacing")

func _test_camp_text_includes_mission_fifteen_advice() -> void:
	var rules = CampRules.new()
	var text: String = rules.build_camp_text(
		{"title": "第 15 关：大都入城", "victory": "击败元顺帝近卫统领，或占领宫城红旗", "defeat": "徐达撤退", "optional": "至少 7 名我方单位存活", "teaching": "分层破门"},
		[],
		{},
		2,
		5
	)

	_expect(text.contains("先拆偏门、御道、内墙"), "mission 15 camp advice should explain the layered palace assault")
	_expect(text.contains("李文忠试偏门"), "mission 15 camp deployment should explain the split palace approach")

func _test_camp_text_includes_campaign_inventory() -> void:
	var rules = CampRules.new()
	var text: String = rules.build_camp_text(
		{"title": "第 1 关：乱世求生", "victory": "击败流寇头目", "defeat": "朱元璋撤退", "optional": "无", "teaching": "移动"},
		[],
		{},
		2,
		5,
		"战役库存\n银两：140\n宝物：乡勇护符\n已通关：第 1 关"
	)

	_expect(text.contains("战役库存"), "camp should include campaign inventory section")
	_expect(text.contains("银两：140"), "camp should show campaign silver")
	_expect(text.contains("宝物：乡勇护符"), "camp should show campaign treasures")

func _player_unit_names(mission_setup: Dictionary) -> Array[String]:
	var names: Array[String] = []
	var units: Array = mission_setup["units"]
	for unit in units:
		var unit_data := unit as Dictionary
		if str(unit_data.get("faction", "")) == "player":
			names.append(str(unit_data.get("name", "")))
	return names

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
