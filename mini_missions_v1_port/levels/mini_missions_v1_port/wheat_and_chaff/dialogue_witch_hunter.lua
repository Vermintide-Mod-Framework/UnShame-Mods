-- Vermintide 1's witch_hunter lines in this level (dialogues/generated/witch_hunter_farm.lua), with each line's length in
-- seconds. tools/port_level_lines.py writes this file.
return function ()
	define_rule({
		name = "pwh_objective_farm_supply_started",
		response = "pwh_objective_farm_supply_started",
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
				"objective_farm_supply_started"
			},
			{
				"query_context",
				"source_name",
				OP.EQ,
				"witch_hunter"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"witch_hunter"
			},
			{
				"faction_memory",
				"time_since_objective_farm_supply_started",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_objective_farm_supply_started",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pwh_objective_farm_supply_midway",
		response = "pwh_objective_farm_supply_midway",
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
				"objective_farm_supply_midway"
			},
			{
				"query_context",
				"source_name",
				OP.EQ,
				"witch_hunter"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"witch_hunter"
			},
			{
				"faction_memory",
				"time_since_objective_farm_supply_midway",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_objective_farm_supply_midway",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pwh_objective_farm_supply_successful",
		response = "pwh_objective_farm_supply_successful",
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
				"objective_farm_supply_successful"
			},
			{
				"query_context",
				"source_name",
				OP.EQ,
				"witch_hunter"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"witch_hunter"
			},
			{
				"faction_memory",
				"time_since_objective_farm_supply_successful",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_objective_farm_supply_successful",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pwh_objective_farm_mission_successful",
		response = "pwh_objective_farm_mission_successful",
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
				"objective_farm_mission_successful"
			},
			{
				"query_context",
				"source_name",
				OP.EQ,
				"witch_hunter"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"witch_hunter"
			},
			{
				"faction_memory",
				"time_since_objective_farm_mission_successful",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_objective_farm_mission_successful",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pwh_objective_farm_spotting_farm",
		response = "pwh_objective_farm_spotting_farm",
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
				"objective_farm_spotting_farm"
			},
			{
				"query_context",
				"source_name",
				OP.EQ,
				"witch_hunter"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"witch_hunter"
			},
			{
				"faction_memory",
				"time_since_objective_farm_spotting_farm",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_objective_farm_spotting_farm",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pwh_objective_farm_search_the_area",
		response = "pwh_objective_farm_search_the_area",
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
				"objective_farm_search_the_area"
			},
			{
				"query_context",
				"source_name",
				OP.EQ,
				"witch_hunter"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"witch_hunter"
			},
			{
				"faction_memory",
				"time_since_objective_farm_search_the_area",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_objective_farm_search_the_area",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pwh_farm_intro",
		response = "pwh_farm_intro",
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
				"objective_farm_intro"
			},
			{
				"query_context",
				"source_name",
				OP.EQ,
				"witch_hunter"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"witch_hunter"
			},
			{
				"faction_memory",
				"time_since_farm_intro",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_farm_intro",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pwh_farm_intro_b",
		response = "pwh_farm_intro_b",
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
				"objective_farm_intro"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"witch_hunter"
			},
			{
				"faction_memory",
				"time_since_farm_intro_b",
				OP.TIMEDIFF,
				OP.GT,
				1
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_farm_intro_b",
				OP.TIMESET
			}
		}
	})
	define_rule({
		name = "pwh_farm_intro_c",
		response = "pwh_farm_intro_c",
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
				"farm_intro_b"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"witch_hunter"
			},
			{
				"faction_memory",
				"time_since_farm_intro_c",
				OP.TIMEDIFF,
				OP.GT,
				1
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_farm_intro_c",
				OP.TIMESET
			}
		}
	})
	add_dialogues({
		pwh_objective_farm_supply_started = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "witch_hunter_farm",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pwh_objective_farm_supply_started_01",
				"pwh_objective_farm_supply_started_02",
				"pwh_objective_farm_supply_started_03",
				"pwh_objective_farm_supply_started_04"
			},
			sound_events_duration = {
				[1] = 2.0883,
				[2] = 1.5493,
				[3] = 1.5193,
				[4] = 1.5971,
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
				"pwh_objective_farm_supply_started_01",
				"pwh_objective_farm_supply_started_02",
				"pwh_objective_farm_supply_started_03",
				"pwh_objective_farm_supply_started_04"
			},
			randomize_indexes = {}
		},
		pwh_objective_farm_mission_successful = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "witch_hunter_farm",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pwh_objective_farm_mission_successful_01",
				"pwh_objective_farm_mission_successful_02",
				"pwh_objective_farm_mission_successful_03",
				"pwh_objective_farm_mission_successful_04"
			},
			sound_events_duration = {
				[1] = 4.8978,
				[2] = 2.8613,
				[3] = 2.5711,
				[4] = 2.5000,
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
				"pwh_objective_farm_mission_successful_01",
				"pwh_objective_farm_mission_successful_02",
				"pwh_objective_farm_mission_successful_03",
				"pwh_objective_farm_mission_successful_04"
			},
			randomize_indexes = {}
		},
		pwh_farm_intro = {
			sound_events_n = 2,
			randomize_indexes_n = 0,
			face_animations_n = 2,
			database = "witch_hunter_farm",
			category = "level_talk",
			dialogue_animations_n = 2,
			sound_events = {
				[1.0] = "pwh_farm_intro_a_01",
				[2.0] = "pwh_farm_intro_a_02"
			},
			sound_events_duration = {
				[1] = 3.4694,
				[2] = 5.0844,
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
				[1.0] = "pwh_farm_intro_a_01",
				[2.0] = "pwh_farm_intro_a_02"
			},
			randomize_indexes = {}
		},
		pwh_objective_farm_supply_successful = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "witch_hunter_farm",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pwh_objective_farm_supply_successful_01",
				"pwh_objective_farm_supply_successful_02",
				"pwh_objective_farm_supply_successful_03",
				"pwh_objective_farm_supply_successful_04"
			},
			sound_events_duration = {
				[1] = 1.6391,
				[2] = 4.1087,
				[3] = 1.1305,
				[4] = 3.0704,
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
				"pwh_objective_farm_supply_successful_01",
				"pwh_objective_farm_supply_successful_02",
				"pwh_objective_farm_supply_successful_03",
				"pwh_objective_farm_supply_successful_04"
			},
			randomize_indexes = {}
		},
		pwh_farm_intro_b = {
			sound_events_n = 2,
			randomize_indexes_n = 0,
			face_animations_n = 2,
			database = "witch_hunter_farm",
			category = "level_talk",
			dialogue_animations_n = 2,
			sound_events = {
				[1.0] = "pwh_farm_intro_b_01",
				[2.0] = "pwh_farm_intro_b_02"
			},
			sound_events_duration = {
				[1] = 3.8601,
				[2] = 4.8810,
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
				[1.0] = "pwh_farm_intro_b_01",
				[2.0] = "pwh_farm_intro_b_02"
			},
			randomize_indexes = {}
		},
		pwh_objective_farm_supply_midway = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "witch_hunter_farm",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pwh_objective_farm_supply_midway_01",
				"pwh_objective_farm_supply_midway_02",
				"pwh_objective_farm_supply_midway_03",
				"pwh_objective_farm_supply_midway_04"
			},
			sound_events_duration = {
				[1] = 2.3448,
				[2] = 1.8541,
				[3] = 1.1589,
				[4] = 1.7407,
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
				"pwh_objective_farm_supply_midway_01",
				"pwh_objective_farm_supply_midway_02",
				"pwh_objective_farm_supply_midway_03",
				"pwh_objective_farm_supply_midway_04"
			},
			randomize_indexes = {}
		},
		pwh_farm_intro_c = {
			sound_events_n = 2,
			randomize_indexes_n = 0,
			face_animations_n = 2,
			database = "witch_hunter_farm",
			category = "level_talk",
			dialogue_animations_n = 2,
			sound_events = {
				[1.0] = "pwh_farm_intro_c_01",
				[2.0] = "pwh_farm_intro_c_02"
			},
			sound_events_duration = {
				[1] = 5.1502,
				[2] = 5.4126,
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
				[1.0] = "pwh_farm_intro_c_01",
				[2.0] = "pwh_farm_intro_c_02"
			},
			randomize_indexes = {}
		},
		pwh_objective_farm_spotting_farm = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "witch_hunter_farm",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pwh_objective_farm_spotting_farm_01",
				"pwh_objective_farm_spotting_farm_02",
				"pwh_objective_farm_spotting_farm_03",
				"pwh_objective_farm_spotting_farm_04"
			},
			sound_events_duration = {
				[1] = 1.6151,
				[2] = 4.1453,
				[3] = 1.6159,
				[4] = 2.9908,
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
				"pwh_objective_farm_spotting_farm_01",
				"pwh_objective_farm_spotting_farm_02",
				"pwh_objective_farm_spotting_farm_03",
				"pwh_objective_farm_spotting_farm_04"
			},
			randomize_indexes = {}
		},
		pwh_objective_farm_search_the_area = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "witch_hunter_farm",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pwh_objective_farm_search_the_area_01",
				"pwh_objective_farm_search_the_area_02",
				"pwh_objective_farm_search_the_area_03",
				"pwh_objective_farm_search_the_area_04"
			},
			sound_events_duration = {
				[1] = 1.4894,
				[2] = 2.2431,
				[3] = 3.0077,
				[4] = 2.4381,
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
				"pwh_objective_farm_search_the_area_01",
				"pwh_objective_farm_search_the_area_02",
				"pwh_objective_farm_search_the_area_03",
				"pwh_objective_farm_search_the_area_04"
			},
			randomize_indexes = {}
		}
	})
end
