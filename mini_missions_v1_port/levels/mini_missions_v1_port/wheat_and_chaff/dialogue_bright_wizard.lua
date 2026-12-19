-- Vermintide 1's bright_wizard lines in this level (dialogues/generated/bright_wizard_farm.lua), with each line's length in
-- seconds. tools/port_level_lines.py writes this file.
return function ()
	define_rule({
		name = "pbw_objective_farm_supply_started",
		response = "pbw_objective_farm_supply_started",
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
		name = "pbw_objective_farm_supply_midway",
		response = "pbw_objective_farm_supply_midway",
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
		name = "pbw_objective_farm_supply_successful",
		response = "pbw_objective_farm_supply_successful",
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
		name = "pbw_objective_farm_mission_successful",
		response = "pbw_objective_farm_mission_successful",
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
		name = "pbw_objective_farm_spotting_farm",
		response = "pbw_objective_farm_spotting_farm",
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
		name = "pbw_objective_farm_search_the_area",
		response = "pbw_objective_farm_search_the_area",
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
		name = "pbw_farm_intro",
		response = "pbw_farm_intro",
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
		name = "pbw_farm_intro_b",
		response = "pbw_farm_intro_b",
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
				"bright_wizard"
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
		name = "pbw_farm_intro_c",
		response = "pbw_farm_intro_c",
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
				"bright_wizard"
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
		pbw_objective_farm_search_the_area = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "bright_wizard_farm",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pbw_objective_farm_search_the_area_01",
				"pbw_objective_farm_search_the_area_02",
				"pbw_objective_farm_search_the_area_03",
				"pbw_objective_farm_search_the_area_04"
			},
			sound_events_duration = {
				[1] = 2.4770,
				[2] = 2.4112,
				[3] = 2.7986,
				[4] = 3.9502,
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
				"pbw_objective_farm_search_the_area_01",
				"pbw_objective_farm_search_the_area_02",
				"pbw_objective_farm_search_the_area_03",
				"pbw_objective_farm_search_the_area_04"
			},
			randomize_indexes = {}
		},
		pbw_objective_farm_mission_successful = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "bright_wizard_farm",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pbw_objective_farm_mission_successful_01",
				"pbw_objective_farm_mission_successful_02",
				"pbw_objective_farm_mission_successful_03",
				"pbw_objective_farm_mission_successful_04"
			},
			sound_events_duration = {
				[1] = 1.2607,
				[2] = 1.4648,
				[3] = 2.6469,
				[4] = 4.3815,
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
				"pbw_objective_farm_mission_successful_01",
				"pbw_objective_farm_mission_successful_02",
				"pbw_objective_farm_mission_successful_03",
				"pbw_objective_farm_mission_successful_04"
			},
			randomize_indexes = {}
		},
		pbw_objective_farm_supply_successful = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "bright_wizard_farm",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pbw_objective_farm_supply_successful_01",
				"pbw_objective_farm_supply_successful_02",
				"pbw_objective_farm_supply_successful_03",
				"pbw_objective_farm_supply_successful_04"
			},
			sound_events_duration = {
				[1] = 3.0564,
				[2] = 1.6901,
				[3] = 2.6688,
				[4] = 1.7332,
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
				"pbw_objective_farm_supply_successful_01",
				"pbw_objective_farm_supply_successful_02",
				"pbw_objective_farm_supply_successful_03",
				"pbw_objective_farm_supply_successful_04"
			},
			randomize_indexes = {}
		},
		pbw_objective_farm_supply_midway = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "bright_wizard_farm",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pbw_objective_farm_supply_midway_01",
				"pbw_objective_farm_supply_midway_02",
				"pbw_objective_farm_supply_midway_03",
				"pbw_objective_farm_supply_midway_04"
			},
			sound_events_duration = {
				[1] = 0.9543,
				[2] = 1.2737,
				[3] = 1.1052,
				[4] = 2.8022,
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
				"pbw_objective_farm_supply_midway_01",
				"pbw_objective_farm_supply_midway_02",
				"pbw_objective_farm_supply_midway_03",
				"pbw_objective_farm_supply_midway_04"
			},
			randomize_indexes = {}
		},
		pbw_farm_intro_c = {
			sound_events_n = 2,
			randomize_indexes_n = 0,
			face_animations_n = 2,
			database = "bright_wizard_farm",
			category = "level_talk",
			dialogue_animations_n = 2,
			sound_events = {
				[1.0] = "pbw_farm_intro_c_01",
				[2.0] = "pbw_farm_intro_c_02"
			},
			sound_events_duration = {
				[1] = 4.1811,
				[2] = 4.6905,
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
				[1.0] = "pbw_farm_intro_c_01",
				[2.0] = "pbw_farm_intro_c_02"
			},
			randomize_indexes = {}
		},
		pbw_objective_farm_spotting_farm = {
			sound_events_n = 2,
			randomize_indexes_n = 0,
			face_animations_n = 2,
			database = "bright_wizard_farm",
			category = "level_talk",
			dialogue_animations_n = 2,
			sound_events = {
				[1.0] = "pbw_objective_farm_spotting_farm_01",
				[2.0] = "pbw_objective_farm_spotting_farm_04"
			},
			sound_events_duration = {
				[1] = 2.8213,
				[2] = 4.8656,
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
				[1.0] = "pbw_objective_farm_spotting_farm_01",
				[2.0] = "pbw_objective_farm_spotting_farm_04"
			},
			randomize_indexes = {}
		},
		pbw_objective_farm_supply_started = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "bright_wizard_farm",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pbw_objective_farm_supply_started_01",
				"pbw_objective_farm_supply_started_02",
				"pbw_objective_farm_supply_started_03",
				"pbw_objective_farm_supply_started_04"
			},
			sound_events_duration = {
				[1] = 1.0787,
				[2] = 1.0780,
				[3] = 1.5007,
				[4] = 1.5626,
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
				"pbw_objective_farm_supply_started_01",
				"pbw_objective_farm_supply_started_02",
				"pbw_objective_farm_supply_started_03",
				"pbw_objective_farm_supply_started_04"
			},
			randomize_indexes = {}
		},
		pbw_farm_intro = {
			sound_events_n = 2,
			randomize_indexes_n = 0,
			face_animations_n = 2,
			database = "bright_wizard_farm",
			category = "level_talk",
			dialogue_animations_n = 2,
			sound_events = {
				[1.0] = "pbw_farm_intro_a_01",
				[2.0] = "pbw_farm_intro_a_02"
			},
			sound_events_duration = {
				[1] = 3.8940,
				[2] = 1.7099,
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
				[1.0] = "pbw_farm_intro_a_01",
				[2.0] = "pbw_farm_intro_a_02"
			},
			randomize_indexes = {}
		},
		pbw_farm_intro_b = {
			sound_events_n = 2,
			randomize_indexes_n = 0,
			face_animations_n = 2,
			database = "bright_wizard_farm",
			category = "level_talk",
			dialogue_animations_n = 2,
			sound_events = {
				[1.0] = "pbw_farm_intro_b_01",
				[2.0] = "pbw_farm_intro_b_02"
			},
			sound_events_duration = {
				[1] = 2.5091,
				[2] = 2.5264,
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
				[1.0] = "pbw_farm_intro_b_01",
				[2.0] = "pbw_farm_intro_b_02"
			},
			randomize_indexes = {}
		}
	})
end
