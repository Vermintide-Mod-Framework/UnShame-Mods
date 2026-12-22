-- Vermintide 1's wood_elf lines in this level (dialogues/generated/wood_elf_courtyard.lua), with each line's length in
-- seconds. tools/port_level_lines.py writes this file.
return function ()
	define_rule({
		name = "pwe_objective_courtyard_crescendo_starting",
		response = "pwe_objective_courtyard_crescendo_starting",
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
				"courtyard_crescendo_starting"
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
				"time_since_courtyard_crescendo_starting",
				OP.TIMEDIFF,
				OP.GT,
				15
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_courtyard_crescendo_starting",
				OP.TIMESET
			}
		}
	})
	define_rule({
		name = "pwe_objective_courtyard_crescendo_close_to_ending",
		response = "pwe_objective_courtyard_crescendo_close_to_ending",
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
				"courtyard_crescendo_close_to_ending"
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
				"time_since_courtyard_crescendo_close_to_ending",
				OP.TIMEDIFF,
				OP.GT,
				15
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_courtyard_crescendo_close_to_ending",
				OP.TIMESET
			}
		}
	})
	define_rule({
		name = "pwe_objective_courtyard_mission_completed",
		response = "pwe_objective_courtyard_mission_completed",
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
				"courtyard_mission_completed"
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
				"time_since_courtyard_mission_completed",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_courtyard_mission_completed",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pwe_objective_courtyard_well_in_danger",
		response = "pwe_objective_courtyard_well_in_danger",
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
				"courtyard_well_in_danger"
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
				"time_since_courtyard_well_in_danger",
				OP.TIMEDIFF,
				OP.GT,
				5
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_courtyard_well_in_danger",
				OP.TIMESET
			}
		}
	})
	define_rule({
		name = "pwe_objective_courtyard_well_is_lost",
		response = "pwe_objective_courtyard_well_is_lost",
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
				"courtyard_well_is_lost"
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
				"time_since_courtyard_well_is_lost",
				OP.TIMEDIFF,
				OP.GT,
				5
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_courtyard_well_is_lost",
				OP.TIMESET
			}
		}
	})
	define_rule({
		name = "pwe_objective_courtyard_well_targeted",
		response = "pwe_objective_courtyard_well_targeted",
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
				"courtyard_well_targeted"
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
				"time_since_courtyard_well_targeted",
				OP.TIMEDIFF,
				OP.GT,
				5
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_courtyard_well_targeted",
				OP.TIMESET
			}
		}
	})
	define_rule({
		name = "pwe_objective_courtyard_well_safe",
		response = "pwe_objective_courtyard_well_safe",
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
				"courtyard_well_safe"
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
				"time_since_courtyard_well_safe",
				OP.TIMEDIFF,
				OP.GT,
				5
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_courtyard_well_safe",
				OP.TIMESET
			}
		}
	})
	define_rule({
		name = "pwe_objective_courtyard_calm_time",
		response = "pwe_objective_courtyard_calm_time",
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
				"courtyard_calm_time"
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
				"time_since_courtyard_calm_time",
				OP.TIMEDIFF,
				OP.GT,
				5
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_courtyard_calm_time",
				OP.TIMESET
			}
		}
	})
	define_rule({
		name = "pwe_courtyard_intro",
		response = "pwe_courtyard_intro",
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
				"courtyard_intro"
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
				"time_since_courtyard_intro",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_courtyard_intro",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pwe_courtyard_intro_b",
		response = "pwe_courtyard_intro_b",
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
				"courtyard_intro"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"wood_elf"
			},
			{
				"faction_memory",
				"time_since_courtyard_intro_b",
				OP.TIMEDIFF,
				OP.GT,
				1
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_courtyard_intro_b",
				OP.TIMESET
			}
		}
	})
	define_rule({
		name = "pwe_courtyard_intro_c",
		response = "pwe_courtyard_intro_c",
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
				"courtyard_intro_b"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"wood_elf"
			},
			{
				"faction_memory",
				"time_since_courtyard_intro_c",
				OP.TIMEDIFF,
				OP.GT,
				1
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_courtyard_intro_c",
				OP.TIMESET
			}
		}
	})
	add_dialogues({
		pwe_courtyard_intro_c = {
			sound_events_n = 2,
			randomize_indexes_n = 0,
			face_animations_n = 2,
			database = "wood_elf_courtyard",
			category = "level_talk",
			dialogue_animations_n = 2,
			sound_events = {
				[1.0] = "pwe_courtyard_intro_c_01",
				[2.0] = "pwe_courtyard_intro_c_02"
			},
			sound_events_duration = {
				[1] = 6.9977,
				[2] = 6.6256,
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
				[1.0] = "pwe_courtyard_intro_c_01",
				[2.0] = "pwe_courtyard_intro_c_02"
			},
			randomize_indexes = {}
		},
		pwe_objective_courtyard_crescendo_close_to_ending = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "wood_elf_courtyard",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pwe_objective_courtyard_crescendo_close_to_ending_01",
				"pwe_objective_courtyard_crescendo_close_to_ending_02",
				"pwe_objective_courtyard_crescendo_close_to_ending_03",
				"pwe_objective_courtyard_crescendo_close_to_ending_04"
			},
			sound_events_duration = {
				[1] = 1.6396,
				[2] = 2.8319,
				[3] = 2.9166,
				[4] = 3.3055,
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
				"pwe_objective_courtyard_crescendo_close_to_ending_01",
				"pwe_objective_courtyard_crescendo_close_to_ending_02",
				"pwe_objective_courtyard_crescendo_close_to_ending_03",
				"pwe_objective_courtyard_crescendo_close_to_ending_04"
			},
			randomize_indexes = {}
		},
		pwe_courtyard_intro = {
			sound_events_n = 2,
			randomize_indexes_n = 0,
			face_animations_n = 2,
			database = "wood_elf_courtyard",
			category = "level_talk",
			dialogue_animations_n = 2,
			sound_events = {
				[1.0] = "pwe_courtyard_intro_a_01",
				[2.0] = "pwe_courtyard_intro_a_02"
			},
			sound_events_duration = {
				[1] = 3.7628,
				[2] = 5.4952,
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
				[1.0] = "pwe_courtyard_intro_a_01",
				[2.0] = "pwe_courtyard_intro_a_02"
			},
			randomize_indexes = {}
		},
		pwe_objective_courtyard_well_safe = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "wood_elf_courtyard",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pwe_objective_courtyard_well_safe_01",
				"pwe_objective_courtyard_well_safe_02",
				"pwe_objective_courtyard_well_safe_03",
				"pwe_objective_courtyard_well_safe_04"
			},
			sound_events_duration = {
				[1] = 2.4551,
				[2] = 1.8500,
				[3] = 2.5861,
				[4] = 1.8898,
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
				"pwe_objective_courtyard_well_safe_01",
				"pwe_objective_courtyard_well_safe_02",
				"pwe_objective_courtyard_well_safe_03",
				"pwe_objective_courtyard_well_safe_04"
			},
			randomize_indexes = {}
		},
		pwe_courtyard_intro_b = {
			sound_events_n = 2,
			randomize_indexes_n = 0,
			face_animations_n = 2,
			database = "wood_elf_courtyard",
			category = "level_talk",
			dialogue_animations_n = 2,
			sound_events = {
				[1.0] = "pwe_courtyard_intro_b_01",
				[2.0] = "pwe_courtyard_intro_b_02"
			},
			sound_events_duration = {
				[1] = 4.9770,
				[2] = 4.5098,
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
				[1.0] = "pwe_courtyard_intro_b_01",
				[2.0] = "pwe_courtyard_intro_b_02"
			},
			randomize_indexes = {}
		},
		pwe_objective_courtyard_calm_time = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "wood_elf_courtyard",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pwe_objective_courtyard_calm_time_01",
				"pwe_objective_courtyard_calm_time_02",
				"pwe_objective_courtyard_calm_time_03",
				"pwe_objective_courtyard_calm_time_04"
			},
			sound_events_duration = {
				[1] = 1.6031,
				[2] = 3.4301,
				[3] = 3.2606,
				[4] = 3.3624,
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
				"pwe_objective_courtyard_calm_time_01",
				"pwe_objective_courtyard_calm_time_02",
				"pwe_objective_courtyard_calm_time_03",
				"pwe_objective_courtyard_calm_time_04"
			},
			randomize_indexes = {}
		},
		pwe_objective_courtyard_well_targeted = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "wood_elf_courtyard",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pwe_objective_courtyard_well_targeted_01",
				"pwe_objective_courtyard_well_targeted_02",
				"pwe_objective_courtyard_well_targeted_03",
				"pwe_objective_courtyard_well_targeted_04"
			},
			sound_events_duration = {
				[1] = 2.4667,
				[2] = 2.0600,
				[3] = 2.1617,
				[4] = 1.4389,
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
				"pwe_objective_courtyard_well_targeted_01",
				"pwe_objective_courtyard_well_targeted_02",
				"pwe_objective_courtyard_well_targeted_03",
				"pwe_objective_courtyard_well_targeted_04"
			},
			randomize_indexes = {}
		},
		pwe_objective_courtyard_mission_completed = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "wood_elf_courtyard",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pwe_objective_courtyard_mission_completed_01",
				"pwe_objective_courtyard_mission_completed_02",
				"pwe_objective_courtyard_mission_completed_03",
				"pwe_objective_courtyard_mission_completed_04"
			},
			sound_events_duration = {
				[1] = 5.2848,
				[2] = 4.6603,
				[3] = 4.2584,
				[4] = 5.3749,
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
				"pwe_objective_courtyard_mission_completed_01",
				"pwe_objective_courtyard_mission_completed_02",
				"pwe_objective_courtyard_mission_completed_03",
				"pwe_objective_courtyard_mission_completed_04"
			},
			randomize_indexes = {}
		},
		pwe_objective_courtyard_crescendo_starting = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "wood_elf_courtyard",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pwe_objective_courtyard_crescendo_starting_01",
				"pwe_objective_courtyard_crescendo_starting_02",
				"pwe_objective_courtyard_crescendo_starting_03",
				"pwe_objective_courtyard_crescendo_starting_04"
			},
			sound_events_duration = {
				[1] = 3.4351,
				[2] = 2.7396,
				[3] = 3.7117,
				[4] = 4.1989,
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
				"pwe_objective_courtyard_crescendo_starting_01",
				"pwe_objective_courtyard_crescendo_starting_02",
				"pwe_objective_courtyard_crescendo_starting_03",
				"pwe_objective_courtyard_crescendo_starting_04"
			},
			randomize_indexes = {}
		},
		pwe_objective_courtyard_well_is_lost = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "wood_elf_courtyard",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pwe_objective_courtyard_well_is_lost_01",
				"pwe_objective_courtyard_well_is_lost_02",
				"pwe_objective_courtyard_well_is_lost_03",
				"pwe_objective_courtyard_well_is_lost_04"
			},
			sound_events_duration = {
				[1] = 2.5463,
				[2] = 4.0714,
				[3] = 2.5198,
				[4] = 2.3194,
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
				"pwe_objective_courtyard_well_is_lost_01",
				"pwe_objective_courtyard_well_is_lost_02",
				"pwe_objective_courtyard_well_is_lost_03",
				"pwe_objective_courtyard_well_is_lost_04"
			},
			randomize_indexes = {}
		},
		pwe_objective_courtyard_well_in_danger = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "wood_elf_courtyard",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pwe_objective_courtyard_well_in_danger_01",
				"pwe_objective_courtyard_well_in_danger_02",
				"pwe_objective_courtyard_well_in_danger_03",
				"pwe_objective_courtyard_well_in_danger_04"
			},
			sound_events_duration = {
				[1] = 2.6325,
				[2] = 3.0668,
				[3] = 4.1254,
				[4] = 2.5794,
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
				"pwe_objective_courtyard_well_in_danger_01",
				"pwe_objective_courtyard_well_in_danger_02",
				"pwe_objective_courtyard_well_in_danger_03",
				"pwe_objective_courtyard_well_in_danger_04"
			},
			randomize_indexes = {}
		}
	})
end
