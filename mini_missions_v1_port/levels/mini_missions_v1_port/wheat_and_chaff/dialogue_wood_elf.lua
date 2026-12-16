-- Vermintide 1's wood_elf lines in this level (dialogues/generated/wood_elf_farm.lua), with each line's length in
-- seconds. tools/port_level_lines.py writes this file.
return function ()
	define_rule({
		name = "pwe_objective_farm_supply_started",
		response = "pwe_objective_farm_supply_started",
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
		name = "pwe_objective_farm_supply_midway",
		response = "pwe_objective_farm_supply_midway",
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
		name = "pwe_objective_farm_supply_successful",
		response = "pwe_objective_farm_supply_successful",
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
		name = "pwe_objective_farm_mission_successful",
		response = "pwe_objective_farm_mission_successful",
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
		name = "pwe_objective_farm_spotting_farm",
		response = "pwe_objective_farm_spotting_farm",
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
		name = "pwe_objective_farm_search_the_area",
		response = "pwe_objective_farm_search_the_area",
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
		name = "pwe_farm_intro",
		response = "pwe_farm_intro",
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
		name = "pwe_farm_intro_b",
		response = "pwe_farm_intro_b",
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
				"wood_elf"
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
		name = "pwe_farm_intro_c",
		response = "pwe_farm_intro_c",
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
				"wood_elf"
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
		pwe_farm_intro_b = {
			sound_events_n = 2,
			randomize_indexes_n = 0,
			face_animations_n = 2,
			database = "wood_elf_farm",
			category = "level_talk",
			dialogue_animations_n = 2,
			sound_events = {
				[1.0] = "pwe_farm_intro_b_01",
				[2.0] = "pwe_farm_intro_b_02"
			},
			sound_events_duration = {
				[1] = 4.8434,
				[2] = 4.1421,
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
				[1.0] = "pwe_farm_intro_b_01",
				[2.0] = "pwe_farm_intro_b_02"
			},
			randomize_indexes = {}
		},
		pwe_objective_farm_supply_successful = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "wood_elf_farm",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pwe_objective_farm_supply_successful_01",
				"pwe_objective_farm_supply_successful_02",
				"pwe_objective_farm_supply_successful_03",
				"pwe_objective_farm_supply_successful_04"
			},
			sound_events_duration = {
				[1] = 4.5096,
				[2] = 2.3411,
				[3] = 3.4000,
				[4] = 3.0783,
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
				"pwe_objective_farm_supply_successful_01",
				"pwe_objective_farm_supply_successful_02",
				"pwe_objective_farm_supply_successful_03",
				"pwe_objective_farm_supply_successful_04"
			},
			randomize_indexes = {}
		},
		pwe_farm_intro_c = {
			sound_events_n = 2,
			randomize_indexes_n = 0,
			face_animations_n = 2,
			database = "wood_elf_farm",
			category = "level_talk",
			dialogue_animations_n = 2,
			sound_events = {
				[1.0] = "pwe_farm_intro_c_01",
				[2.0] = "pwe_farm_intro_c_02"
			},
			sound_events_duration = {
				[1] = 4.1597,
				[2] = 2.6148,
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
				[1.0] = "pwe_farm_intro_c_01",
				[2.0] = "pwe_farm_intro_c_02"
			},
			randomize_indexes = {}
		},
		pwe_objective_farm_mission_successful = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "wood_elf_farm",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pwe_objective_farm_mission_successful_01",
				"pwe_objective_farm_mission_successful_02",
				"pwe_objective_farm_mission_successful_03",
				"pwe_objective_farm_mission_successful_04"
			},
			sound_events_duration = {
				[1] = 3.0761,
				[2] = 2.7177,
				[3] = 1.8801,
				[4] = 5.3219,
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
				"pwe_objective_farm_mission_successful_01",
				"pwe_objective_farm_mission_successful_02",
				"pwe_objective_farm_mission_successful_03",
				"pwe_objective_farm_mission_successful_04"
			},
			randomize_indexes = {}
		},
		pwe_farm_intro = {
			sound_events_n = 2,
			randomize_indexes_n = 0,
			face_animations_n = 2,
			database = "wood_elf_farm",
			category = "level_talk",
			dialogue_animations_n = 2,
			sound_events = {
				[1.0] = "pwe_farm_intro_a_01",
				[2.0] = "pwe_farm_intro_a_02"
			},
			sound_events_duration = {
				[1] = 4.9776,
				[2] = 8.6245,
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
				[1.0] = "pwe_farm_intro_a_01",
				[2.0] = "pwe_farm_intro_a_02"
			},
			randomize_indexes = {}
		},
		pwe_objective_farm_search_the_area = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "wood_elf_farm",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pwe_objective_farm_search_the_area_01",
				"pwe_objective_farm_search_the_area_02",
				"pwe_objective_farm_search_the_area_03",
				"pwe_objective_farm_search_the_area_04"
			},
			sound_events_duration = {
				[1] = 2.2086,
				[2] = 2.5589,
				[3] = 2.7529,
				[4] = 3.6614,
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
				"pwe_objective_farm_search_the_area_01",
				"pwe_objective_farm_search_the_area_02",
				"pwe_objective_farm_search_the_area_03",
				"pwe_objective_farm_search_the_area_04"
			},
			randomize_indexes = {}
		},
		pwe_objective_farm_supply_midway = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "wood_elf_farm",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pwe_objective_farm_supply_midway_01",
				"pwe_objective_farm_supply_midway_02",
				"pwe_objective_farm_supply_midway_03",
				"pwe_objective_farm_supply_midway_04"
			},
			sound_events_duration = {
				[1] = 3.7750,
				[2] = 5.0531,
				[3] = 5.6188,
				[4] = 2.9603,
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
				"pwe_objective_farm_supply_midway_01",
				"pwe_objective_farm_supply_midway_02",
				"pwe_objective_farm_supply_midway_03",
				"pwe_objective_farm_supply_midway_04"
			},
			randomize_indexes = {}
		},
		pwe_objective_farm_spotting_farm = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "wood_elf_farm",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pwe_objective_farm_spotting_farm_01",
				"pwe_objective_farm_spotting_farm_02",
				"pwe_objective_farm_spotting_farm_03",
				"pwe_objective_farm_spotting_farm_04"
			},
			sound_events_duration = {
				[1] = 3.4540,
				[2] = 4.0344,
				[3] = 4.1135,
				[4] = 3.0113,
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
				"pwe_objective_farm_spotting_farm_01",
				"pwe_objective_farm_spotting_farm_02",
				"pwe_objective_farm_spotting_farm_03",
				"pwe_objective_farm_spotting_farm_04"
			},
			randomize_indexes = {}
		},
		pwe_objective_farm_supply_started = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "wood_elf_farm",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pwe_objective_farm_supply_started_01",
				"pwe_objective_farm_supply_started_02",
				"pwe_objective_farm_supply_started_03",
				"pwe_objective_farm_supply_started_04"
			},
			sound_events_duration = {
				[1] = 2.2854,
				[2] = 6.2000,
				[3] = 2.9333,
				[4] = 3.0745,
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
				"pwe_objective_farm_supply_started_01",
				"pwe_objective_farm_supply_started_02",
				"pwe_objective_farm_supply_started_03",
				"pwe_objective_farm_supply_started_04"
			},
			randomize_indexes = {}
		}
	})
end
