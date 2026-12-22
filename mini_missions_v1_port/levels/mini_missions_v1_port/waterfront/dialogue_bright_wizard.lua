-- Vermintide 1's bright_wizard lines in this level (dialogues/generated/bright_wizard_docks.lua), with each line's length in
-- seconds. tools/port_level_lines.py writes this file.
return function ()
	define_rule({
		name = "pbw_objective_docks_first_warehouse_door",
		response = "pbw_objective_docks_first_warehouse_door",
		criterias = {
			{
				"query_context",
				"concept",
				OP.EQ,
				"seen_item"
			},
			{
				"query_context",
				"item_tag",
				OP.EQ,
				"docks_first_warehouse_door"
			},
			{
				"query_context",
				"source_name",
				OP.EQ,
				"bright_wizard"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"bright_wizard"
			},
			{
				"faction_memory",
				"time_since_docks_first_warehouse_door",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_docks_first_warehouse_door",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pbw_objective_docks_second_warehouse_door",
		response = "pbw_objective_docks_second_warehouse_door",
		criterias = {
			{
				"query_context",
				"concept",
				OP.EQ,
				"seen_item"
			},
			{
				"query_context",
				"item_tag",
				OP.EQ,
				"docks_second_warehouse_door"
			},
			{
				"query_context",
				"source_name",
				OP.EQ,
				"bright_wizard"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"bright_wizard"
			},
			{
				"faction_memory",
				"time_since_docks_second_warehouse_door",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_docks_second_warehouse_door",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pbw_objective_docks_leave",
		response = "pbw_objective_docks_leave",
		criterias = {
			{
				"query_context",
				"concept",
				OP.EQ,
				"seen_item"
			},
			{
				"query_context",
				"item_tag",
				OP.EQ,
				"docks_leave"
			},
			{
				"query_context",
				"source_name",
				OP.EQ,
				"bright_wizard"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"bright_wizard"
			},
			{
				"faction_memory",
				"time_since_docks_leave",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_docks_leave",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pbw_objective_docks_first_warehouse_inside",
		response = "pbw_objective_docks_first_warehouse_inside",
		criterias = {
			{
				"query_context",
				"concept",
				OP.EQ,
				"seen_item"
			},
			{
				"query_context",
				"item_tag",
				OP.EQ,
				"docks_first_warehouse_inside"
			},
			{
				"query_context",
				"source_name",
				OP.EQ,
				"bright_wizard"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"bright_wizard"
			},
			{
				"faction_memory",
				"time_since_docks_first_warehouse_inside",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_docks_first_warehouse_inside",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pbw_objective_docks_second_warehouse_inside",
		response = "pbw_objective_docks_second_warehouse_inside",
		criterias = {
			{
				"query_context",
				"concept",
				OP.EQ,
				"seen_item"
			},
			{
				"query_context",
				"item_tag",
				OP.EQ,
				"docks_second_warehouse_inside"
			},
			{
				"query_context",
				"source_name",
				OP.EQ,
				"bright_wizard"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"bright_wizard"
			},
			{
				"faction_memory",
				"time_since_docks_second_warehouse_inside",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_docks_second_warehouse_inside",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pbw_objective_docks_second_warehouse_escape",
		response = "pbw_objective_docks_second_warehouse_escape",
		criterias = {
			{
				"query_context",
				"concept",
				OP.EQ,
				"seen_item"
			},
			{
				"query_context",
				"item_tag",
				OP.EQ,
				"docks_second_warehouse_escape"
			},
			{
				"query_context",
				"source_name",
				OP.EQ,
				"bright_wizard"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"bright_wizard"
			},
			{
				"faction_memory",
				"time_since_docks_second_warehouse_escape",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_docks_second_warehouse_escape",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pbw_objective_docks_explosion",
		response = "pbw_objective_docks_explosion",
		criterias = {
			{
				"query_context",
				"concept",
				OP.EQ,
				"seen_item"
			},
			{
				"query_context",
				"item_tag",
				OP.EQ,
				"docks_explosion"
			},
			{
				"query_context",
				"source_name",
				OP.EQ,
				"bright_wizard"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"bright_wizard"
			},
			{
				"faction_memory",
				"time_since_docks_explosion",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_docks_explosion",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pbw_docks_intro",
		response = "pbw_docks_intro",
		criterias = {
			{
				"query_context",
				"concept",
				OP.EQ,
				"seen_item"
			},
			{
				"query_context",
				"item_tag",
				OP.EQ,
				"docks_intro"
			},
			{
				"query_context",
				"source_name",
				OP.EQ,
				"bright_wizard"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"bright_wizard"
			},
			{
				"faction_memory",
				"time_since_docks_intro",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_docks_intro",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pbw_docks_intro_b",
		response = "pbw_docks_intro_b",
		criterias = {
			{
				"query_context",
				"concept",
				OP.EQ,
				"heard_speak"
			},
			{
				"query_context",
				"dialogue_name_nopre",
				OP.EQ,
				"docks_intro"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"bright_wizard"
			},
			{
				"faction_memory",
				"time_since_docks_intro_b",
				OP.TIMEDIFF,
				OP.GT,
				1
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_docks_intro_b",
				OP.TIMESET
			}
		}
	})
	define_rule({
		name = "pbw_docks_intro_c",
		response = "pbw_docks_intro_c",
		criterias = {
			{
				"query_context",
				"concept",
				OP.EQ,
				"heard_speak"
			},
			{
				"query_context",
				"dialogue_name_nopre",
				OP.EQ,
				"docks_intro_b"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"bright_wizard"
			},
			{
				"faction_memory",
				"time_since_docks_intro_c",
				OP.TIMEDIFF,
				OP.GT,
				1
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_docks_intro_c",
				OP.TIMESET
			}
		}
	})
	add_dialogues({
		pbw_objective_docks_second_warehouse_inside = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "bright_wizard_docks",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pbw_objective_docks_second_warehouse_inside_01",
				"pbw_objective_docks_second_warehouse_inside_02",
				"pbw_objective_docks_second_warehouse_inside_03",
				"pbw_objective_docks_second_warehouse_inside_04"
			},
			sound_events_duration = {
				[1] = 4.5545,
				[2] = 3.6481,
				[3] = 2.8223,
				[4] = 3.0948,
			},
			dialogue_animations = {
				"dialogue_talk",
				"dialogue_talk",
				"dialogue_talk",
				"dialogue_talk"
			},
			face_animations = {
				"face_neutral",
				"face_neutral",
				"face_neutral",
				"face_neutral"
			},
			localization_strings = {
				"pbw_objective_docks_second_warehouse_inside_01",
				"pbw_objective_docks_second_warehouse_inside_02",
				"pbw_objective_docks_second_warehouse_inside_03",
				"pbw_objective_docks_second_warehouse_inside_04"
			},
			randomize_indexes = {}
		},
		pbw_objective_docks_first_warehouse_door = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "bright_wizard_docks",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pbw_objective_docks_first_warehouse_door_01",
				"pbw_objective_docks_first_warehouse_door_02",
				"pbw_objective_docks_first_warehouse_door_03",
				"pbw_objective_docks_first_warehouse_door_04"
			},
			sound_events_duration = {
				[1] = 2.4636,
				[2] = 3.2223,
				[3] = 4.9832,
				[4] = 4.7349,
			},
			dialogue_animations = {
				"dialogue_talk",
				"dialogue_talk",
				"dialogue_talk",
				"dialogue_talk"
			},
			face_animations = {
				"face_neutral",
				"face_neutral",
				"face_neutral",
				"face_neutral"
			},
			localization_strings = {
				"pbw_objective_docks_first_warehouse_door_01",
				"pbw_objective_docks_first_warehouse_door_02",
				"pbw_objective_docks_first_warehouse_door_03",
				"pbw_objective_docks_first_warehouse_door_04"
			},
			randomize_indexes = {}
		},
		pbw_docks_intro_c = {
			sound_events_n = 2,
			randomize_indexes_n = 0,
			face_animations_n = 2,
			database = "bright_wizard_docks",
			category = "level_talk",
			dialogue_animations_n = 2,
			sound_events = {
				[1.0] = "pbw_docks_intro_c_01",
				[2.0] = "pbw_docks_intro_c_02"
			},
			sound_events_duration = {
				[1] = 3.2121,
				[2] = 2.9934,
			},
			dialogue_animations = {
				[1.0] = "dialogue_talk",
				[2.0] = "dialogue_talk"
			},
			face_animations = {
				[1.0] = "face_neutral",
				[2.0] = "face_neutral"
			},
			localization_strings = {
				[1.0] = "pbw_docks_intro_c_01",
				[2.0] = "pbw_docks_intro_c_02"
			},
			randomize_indexes = {}
		},
		pbw_objective_docks_second_warehouse_door = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "bright_wizard_docks",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pbw_objective_docks_second_warehouse_door_01",
				"pbw_objective_docks_second_warehouse_door_02",
				"pbw_objective_docks_second_warehouse_door_03",
				"pbw_objective_docks_second_warehouse_door_04"
			},
			sound_events_duration = {
				[1] = 6.5219,
				[2] = 4.6819,
				[3] = 3.5838,
				[4] = 4.7247,
			},
			dialogue_animations = {
				"dialogue_talk",
				"dialogue_talk",
				"dialogue_talk",
				"dialogue_talk"
			},
			face_animations = {
				"face_neutral",
				"face_neutral",
				"face_neutral",
				"face_neutral"
			},
			localization_strings = {
				"pbw_objective_docks_second_warehouse_door_01",
				"pbw_objective_docks_second_warehouse_door_02",
				"pbw_objective_docks_second_warehouse_door_03",
				"pbw_objective_docks_second_warehouse_door_04"
			},
			randomize_indexes = {}
		},
		pbw_docks_intro = {
			sound_events_n = 2,
			randomize_indexes_n = 0,
			face_animations_n = 2,
			database = "bright_wizard_docks",
			category = "level_talk",
			dialogue_animations_n = 2,
			sound_events = {
				[1.0] = "pbw_docks_intro_a_01",
				[2.0] = "pbw_docks_intro_a_02"
			},
			sound_events_duration = {
				[1] = 3.8363,
				[2] = 2.0968,
			},
			dialogue_animations = {
				[1.0] = "dialogue_talk",
				[2.0] = "dialogue_talk"
			},
			face_animations = {
				[1.0] = "face_neutral",
				[2.0] = "face_neutral"
			},
			localization_strings = {
				[1.0] = "pbw_docks_intro_a_01",
				[2.0] = "pbw_docks_intro_a_02"
			},
			randomize_indexes = {}
		},
		pbw_objective_docks_explosion = {
			sound_events_n = 2,
			randomize_indexes_n = 0,
			face_animations_n = 2,
			database = "bright_wizard_docks",
			category = "level_talk",
			dialogue_animations_n = 2,
			sound_events = {
				[1.0] = "pbw_objective_docks_explosion_01",
				[2.0] = "pbw_objective_docks_explosion_02"
			},
			sound_events_duration = {
				[1] = 3.0947,
				[2] = 3.4007,
			},
			dialogue_animations = {
				[1.0] = "dialogue_talk",
				[2.0] = "dialogue_talk"
			},
			face_animations = {
				[1.0] = "face_neutral",
				[2.0] = "face_neutral"
			},
			localization_strings = {
				[1.0] = "pbw_objective_docks_explosion_01",
				[2.0] = "pbw_objective_docks_explosion_02"
			},
			randomize_indexes = {}
		},
		pbw_objective_docks_leave = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "bright_wizard_docks",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pbw_objective_docks_leave_01",
				"pbw_objective_docks_leave_02",
				"pbw_objective_docks_leave_03",
				"pbw_objective_docks_leave_04"
			},
			sound_events_duration = {
				[1] = 1.9392,
				[2] = 5.8063,
				[3] = 5.7849,
				[4] = 5.4285,
			},
			dialogue_animations = {
				"dialogue_talk",
				"dialogue_talk",
				"dialogue_talk",
				"dialogue_talk"
			},
			face_animations = {
				"face_neutral",
				"face_neutral",
				"face_neutral",
				"face_neutral"
			},
			localization_strings = {
				"pbw_objective_docks_leave_01",
				"pbw_objective_docks_leave_02",
				"pbw_objective_docks_leave_03",
				"pbw_objective_docks_leave_04"
			},
			randomize_indexes = {}
		},
		pbw_objective_docks_second_warehouse_escape = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "bright_wizard_docks",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pbw_objective_docks_second_warehouse_escape_01",
				"pbw_objective_docks_second_warehouse_escape_02",
				"pbw_objective_docks_second_warehouse_escape_03",
				"pbw_objective_docks_second_warehouse_escape_04"
			},
			sound_events_duration = {
				[1] = 1.4816,
				[2] = 3.3811,
				[3] = 2.1324,
				[4] = 1.3257,
			},
			dialogue_animations = {
				"dialogue_talk",
				"dialogue_talk",
				"dialogue_talk",
				"dialogue_talk"
			},
			face_animations = {
				"face_neutral",
				"face_neutral",
				"face_neutral",
				"face_neutral"
			},
			localization_strings = {
				"pbw_objective_docks_second_warehouse_escape_01",
				"pbw_objective_docks_second_warehouse_escape_02",
				"pbw_objective_docks_second_warehouse_escape_03",
				"pbw_objective_docks_second_warehouse_escape_04"
			},
			randomize_indexes = {}
		},
		pbw_objective_docks_first_warehouse_inside = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "bright_wizard_docks",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pbw_objective_docks_first_warehouse_inside_01",
				"pbw_objective_docks_first_warehouse_inside_02",
				"pbw_objective_docks_first_warehouse_inside_03",
				"pbw_objective_docks_first_warehouse_inside_04"
			},
			sound_events_duration = {
				[1] = 2.5602,
				[2] = 2.0789,
				[3] = 2.4652,
				[4] = 3.5519,
			},
			dialogue_animations = {
				"dialogue_talk",
				"dialogue_talk",
				"dialogue_talk",
				"dialogue_talk"
			},
			face_animations = {
				"face_neutral",
				"face_neutral",
				"face_neutral",
				"face_neutral"
			},
			localization_strings = {
				"pbw_objective_docks_first_warehouse_inside_01",
				"pbw_objective_docks_first_warehouse_inside_02",
				"pbw_objective_docks_first_warehouse_inside_03",
				"pbw_objective_docks_first_warehouse_inside_04"
			},
			randomize_indexes = {}
		},
		pbw_docks_intro_b = {
			sound_events_n = 2,
			randomize_indexes_n = 0,
			face_animations_n = 2,
			database = "bright_wizard_docks",
			category = "level_talk",
			dialogue_animations_n = 2,
			sound_events = {
				[1.0] = "pbw_docks_intro_b_01",
				[2.0] = "pbw_docks_intro_b_02"
			},
			sound_events_duration = {
				[1] = 4.6803,
				[2] = 3.7042,
			},
			dialogue_animations = {
				[1.0] = "dialogue_talk",
				[2.0] = "dialogue_talk"
			},
			face_animations = {
				[1.0] = "face_neutral",
				[2.0] = "face_neutral"
			},
			localization_strings = {
				[1.0] = "pbw_docks_intro_b_01",
				[2.0] = "pbw_docks_intro_b_02"
			},
			randomize_indexes = {}
		}
	})
end
