-- Vermintide 1's wood_elf lines in this level (dialogues/generated/wood_elf_docks.lua), with each line's length in
-- seconds. tools/port_level_lines.py writes this file.
return function ()
	define_rule({
		name = "pwe_objective_docks_first_warehouse_door",
		response = "pwe_objective_docks_first_warehouse_door",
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
				"wood_elf"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"wood_elf"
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
		name = "pwe_objective_docks_second_warehouse_door",
		response = "pwe_objective_docks_second_warehouse_door",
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
				"wood_elf"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"wood_elf"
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
		name = "pwe_objective_docks_leave",
		response = "pwe_objective_docks_leave",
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
				"wood_elf"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"wood_elf"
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
		name = "pwe_objective_docks_first_warehouse_inside",
		response = "pwe_objective_docks_first_warehouse_inside",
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
				"wood_elf"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"wood_elf"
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
		name = "pwe_objective_docks_second_warehouse_inside",
		response = "pwe_objective_docks_second_warehouse_inside",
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
				"wood_elf"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"wood_elf"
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
		name = "pwe_objective_docks_second_warehouse_escape",
		response = "pwe_objective_docks_second_warehouse_escape",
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
				"wood_elf"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"wood_elf"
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
		name = "pwe_objective_docks_explosion",
		response = "pwe_objective_docks_explosion",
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
				"wood_elf"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"wood_elf"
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
		name = "pwe_docks_intro",
		response = "pwe_docks_intro",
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
				"wood_elf"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"wood_elf"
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
		name = "pwe_docks_intro_b",
		response = "pwe_docks_intro_b",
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
				"wood_elf"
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
		name = "pwe_docks_intro_c",
		response = "pwe_docks_intro_c",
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
				"wood_elf"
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
		pwe_objective_docks_first_warehouse_inside = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "wood_elf_docks",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pwe_objective_docks_first_warehouse_inside_01",
				"pwe_objective_docks_first_warehouse_inside_02",
				"pwe_objective_docks_first_warehouse_inside_03",
				"pwe_objective_docks_first_warehouse_inside_04"
			},
			sound_events_duration = {
				[1] = 2.9411,
				[2] = 2.1334,
				[3] = 3.5572,
				[4] = 2.9378,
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
				"pwe_objective_docks_first_warehouse_inside_01",
				"pwe_objective_docks_first_warehouse_inside_02",
				"pwe_objective_docks_first_warehouse_inside_03",
				"pwe_objective_docks_first_warehouse_inside_04"
			},
			randomize_indexes = {}
		},
		pwe_objective_docks_second_warehouse_inside = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "wood_elf_docks",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pwe_objective_docks_second_warehouse_inside_01",
				"pwe_objective_docks_second_warehouse_inside_02",
				"pwe_objective_docks_second_warehouse_inside_03",
				"pwe_objective_docks_second_warehouse_inside_04"
			},
			sound_events_duration = {
				[1] = 4.2301,
				[2] = 3.5328,
				[3] = 3.2441,
				[4] = 3.1643,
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
				"pwe_objective_docks_second_warehouse_inside_01",
				"pwe_objective_docks_second_warehouse_inside_02",
				"pwe_objective_docks_second_warehouse_inside_03",
				"pwe_objective_docks_second_warehouse_inside_04"
			},
			randomize_indexes = {}
		},
		pwe_docks_intro_c = {
			sound_events_n = 2,
			randomize_indexes_n = 0,
			face_animations_n = 2,
			database = "wood_elf_docks",
			category = "level_talk",
			dialogue_animations_n = 2,
			sound_events = {
				[1.0] = "pwe_docks_intro_c_01",
				[2.0] = "pwe_docks_intro_c_02"
			},
			sound_events_duration = {
				[1] = 5.0403,
				[2] = 7.4848,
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
				[1.0] = "pwe_docks_intro_c_01",
				[2.0] = "pwe_docks_intro_c_02"
			},
			randomize_indexes = {}
		},
		pwe_objective_docks_first_warehouse_door = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "wood_elf_docks",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pwe_objective_docks_first_warehouse_door_01",
				"pwe_objective_docks_first_warehouse_door_02",
				"pwe_objective_docks_first_warehouse_door_03",
				"pwe_objective_docks_first_warehouse_door_04"
			},
			sound_events_duration = {
				[1] = 3.4179,
				[2] = 4.1966,
				[3] = 3.3738,
				[4] = 5.4967,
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
				"pwe_objective_docks_first_warehouse_door_01",
				"pwe_objective_docks_first_warehouse_door_02",
				"pwe_objective_docks_first_warehouse_door_03",
				"pwe_objective_docks_first_warehouse_door_04"
			},
			randomize_indexes = {}
		},
		pwe_objective_docks_second_warehouse_door = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "wood_elf_docks",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pwe_objective_docks_second_warehouse_door_01",
				"pwe_objective_docks_second_warehouse_door_02",
				"pwe_objective_docks_second_warehouse_door_03",
				"pwe_objective_docks_second_warehouse_door_04"
			},
			sound_events_duration = {
				[1] = 3.2096,
				[2] = 3.7158,
				[3] = 4.5301,
				[4] = 4.3526,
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
				"pwe_objective_docks_second_warehouse_door_01",
				"pwe_objective_docks_second_warehouse_door_02",
				"pwe_objective_docks_second_warehouse_door_03",
				"pwe_objective_docks_second_warehouse_door_04"
			},
			randomize_indexes = {}
		},
		pwe_objective_docks_second_warehouse_escape = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "wood_elf_docks",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pwe_objective_docks_second_warehouse_escape_01",
				"pwe_objective_docks_second_warehouse_escape_02",
				"pwe_objective_docks_second_warehouse_escape_03",
				"pwe_objective_docks_second_warehouse_escape_04"
			},
			sound_events_duration = {
				[1] = 2.9362,
				[2] = 2.5499,
				[3] = 1.7814,
				[4] = 2.5115,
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
				"pwe_objective_docks_second_warehouse_escape_01",
				"pwe_objective_docks_second_warehouse_escape_02",
				"pwe_objective_docks_second_warehouse_escape_03",
				"pwe_objective_docks_second_warehouse_escape_04"
			},
			randomize_indexes = {}
		},
		pwe_docks_intro = {
			sound_events_n = 2,
			randomize_indexes_n = 0,
			face_animations_n = 2,
			database = "wood_elf_docks",
			category = "level_talk",
			dialogue_animations_n = 2,
			sound_events = {
				[1.0] = "pwe_docks_intro_a_01",
				[2.0] = "pwe_docks_intro_a_02"
			},
			sound_events_duration = {
				[1] = 2.5091,
				[2] = 3.0758,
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
				[1.0] = "pwe_docks_intro_a_01",
				[2.0] = "pwe_docks_intro_a_02"
			},
			randomize_indexes = {}
		},
		pwe_docks_intro_b = {
			sound_events_n = 2,
			randomize_indexes_n = 0,
			face_animations_n = 2,
			database = "wood_elf_docks",
			category = "level_talk",
			dialogue_animations_n = 2,
			sound_events = {
				[1.0] = "pwe_docks_intro_b_01",
				[2.0] = "pwe_docks_intro_b_02"
			},
			sound_events_duration = {
				[1] = 5.7403,
				[2] = 2.5389,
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
				[1.0] = "pwe_docks_intro_b_01",
				[2.0] = "pwe_docks_intro_b_02"
			},
			randomize_indexes = {}
		},
		pwe_objective_docks_explosion = {
			sound_events_n = 2,
			randomize_indexes_n = 0,
			face_animations_n = 2,
			database = "wood_elf_docks",
			category = "level_talk",
			dialogue_animations_n = 2,
			sound_events = {
				[1.0] = "pwe_objective_docks_explosion_01",
				[2.0] = "pwe_objective_docks_explosion_02"
			},
			sound_events_duration = {
				[1] = 2.4695,
				[2] = 2.8379,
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
				[1.0] = "pwe_objective_docks_explosion_01",
				[2.0] = "pwe_objective_docks_explosion_02"
			},
			randomize_indexes = {}
		},
		pwe_objective_docks_leave = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "wood_elf_docks",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pwe_objective_docks_leave_01",
				"pwe_objective_docks_leave_02",
				"pwe_objective_docks_leave_03",
				"pwe_objective_docks_leave_04"
			},
			sound_events_duration = {
				[1] = 1.6294,
				[2] = 3.0092,
				[3] = 3.0944,
				[4] = 4.6189,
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
				"pwe_objective_docks_leave_01",
				"pwe_objective_docks_leave_02",
				"pwe_objective_docks_leave_03",
				"pwe_objective_docks_leave_04"
			},
			randomize_indexes = {}
		}
	})
end
