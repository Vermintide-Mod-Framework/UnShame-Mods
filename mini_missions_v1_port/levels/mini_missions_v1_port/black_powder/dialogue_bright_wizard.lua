-- Vermintide 1's bright_wizard lines in this level (dialogues/generated/bright_wizard_bridge.lua), with each line's length in
-- seconds. tools/port_level_lines.py writes this file.
return function ()
	define_rule({
		name = "pbw_objective_bridge_shanty_town",
		response = "pbw_objective_bridge_shanty_town",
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
				"bridge_shanty_town"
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
				"time_since_bridge_shanty_town",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_bridge_shanty_town",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pbw_objective_bridge_crescendo_starting",
		response = "pbw_objective_bridge_crescendo_starting",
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
				"bridge_reaching_the_bridge"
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
				"time_since_bridge_reaching_the_bridge",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_bridge_reaching_the_bridge",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pbw_objective_bridge_close_to_the_bridge",
		response = "pbw_objective_bridge_close_to_the_bridge",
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
				"bridge_close_to_the_bridge"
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
				"time_since_bridge_close_to_the_bridge",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_bridge_close_to_the_bridge",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pbw_objective_bridge_mission_completed",
		response = "pbw_objective_bridge_mission_completed",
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
				"bridge_mission_completed"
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
				"time_since_bridge_mission_completed",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_bridge_mission_completed",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pbw_objective_bridge_treasure",
		response = "pbw_objective_bridge_treasure",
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
				"bridge_treasure"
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
				"time_since_bridge_treasure",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_bridge_treasure",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pbw_bridge_intro",
		response = "pbw_bridge_intro",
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
				"bridge_intro"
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
				"time_since_bridge_intro",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_bridge_intro",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pbw_bridge_intro_b",
		response = "pbw_bridge_intro_b",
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
				"bridge_intro"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"bright_wizard"
			},
			{
				"faction_memory",
				"time_since_bridge_intro_b",
				OP.TIMEDIFF,
				OP.GT,
				1
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_bridge_intro_b",
				OP.TIMESET
			}
		}
	})
	define_rule({
		name = "pbw_bridge_intro_c",
		response = "pbw_bridge_intro_c",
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
				"bridge_intro_b"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"bright_wizard"
			},
			{
				"faction_memory",
				"time_since_bridge_intro_c",
				OP.TIMEDIFF,
				OP.GT,
				1
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_bridge_intro_c",
				OP.TIMESET
			}
		}
	})
	add_dialogues({
		pbw_bridge_intro_c = {
			sound_events_n = 2,
			randomize_indexes_n = 0,
			face_animations_n = 2,
			database = "bright_wizard_bridge",
			category = "level_talk",
			dialogue_animations_n = 2,
			sound_events = {
				[1.0] = "pbw_bridge_intro_c_01",
				[2.0] = "pbw_bridge_intro_c_02"
			},
			sound_events_duration = {
				[1] = 4.0936,
				[2] = 3.4576,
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
				[1.0] = "pbw_bridge_intro_c_01",
				[2.0] = "pbw_bridge_intro_c_02"
			},
			randomize_indexes = {}
		},
		pbw_objective_bridge_shanty_town = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "bright_wizard_bridge",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pbw_objective_bridge_shanty_town_01",
				"pbw_objective_bridge_shanty_town_02",
				"pbw_objective_bridge_shanty_town_03",
				"pbw_objective_bridge_shanty_town_04"
			},
			sound_events_duration = {
				[1] = 6.5119,
				[2] = 2.7626,
				[3] = 5.7995,
				[4] = 5.0840,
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
				"pbw_objective_bridge_shanty_town_01",
				"pbw_objective_bridge_shanty_town_02",
				"pbw_objective_bridge_shanty_town_03",
				"pbw_objective_bridge_shanty_town_04"
			},
			randomize_indexes = {}
		},
		pbw_bridge_intro_b = {
			sound_events_n = 2,
			randomize_indexes_n = 0,
			face_animations_n = 2,
			database = "bright_wizard_bridge",
			category = "level_talk",
			dialogue_animations_n = 2,
			sound_events = {
				[1.0] = "pbw_bridge_intro_b_01",
				[2.0] = "pbw_bridge_intro_b_02"
			},
			sound_events_duration = {
				[1] = 2.1635,
				[2] = 1.8536,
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
				[1.0] = "pbw_bridge_intro_b_01",
				[2.0] = "pbw_bridge_intro_b_02"
			},
			randomize_indexes = {}
		},
		pbw_objective_bridge_close_to_the_bridge = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "bright_wizard_bridge",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pbw_objective_bridge_close_to_the_bridge_01",
				"pbw_objective_bridge_close_to_the_bridge_02",
				"pbw_objective_bridge_close_to_the_bridge_03",
				"pbw_objective_bridge_close_to_the_bridge_04"
			},
			sound_events_duration = {
				[1] = 3.0189,
				[2] = 2.3000,
				[3] = 1.8372,
				[4] = 3.9395,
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
				"pbw_objective_bridge_close_to_the_bridge_01",
				"pbw_objective_bridge_close_to_the_bridge_02",
				"pbw_objective_bridge_close_to_the_bridge_03",
				"pbw_objective_bridge_close_to_the_bridge_04"
			},
			randomize_indexes = {}
		},
		pbw_objective_bridge_crescendo_starting = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "bright_wizard_bridge",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pbw_objective_bridge_crescendo_starting_01",
				"pbw_objective_bridge_crescendo_starting_02",
				"pbw_objective_bridge_crescendo_starting_03",
				"pbw_objective_bridge_crescendo_starting_04"
			},
			sound_events_duration = {
				[1] = 1.0895,
				[2] = 2.4464,
				[3] = 2.3847,
				[4] = 0.9472,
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
				"pbw_objective_bridge_crescendo_starting_01",
				"pbw_objective_bridge_crescendo_starting_02",
				"pbw_objective_bridge_crescendo_starting_03",
				"pbw_objective_bridge_crescendo_starting_04"
			},
			randomize_indexes = {}
		},
		pbw_objective_bridge_treasure = {
			sound_events_n = 2,
			randomize_indexes_n = 0,
			face_animations_n = 2,
			database = "bright_wizard_bridge",
			category = "level_talk",
			dialogue_animations_n = 2,
			sound_events = {
				[1.0] = "pbw_objective_bridge_treasure_01",
				[2.0] = "pbw_objective_bridge_treasure_02"
			},
			sound_events_duration = {
				[1] = 4.8523,
				[2] = 2.8825,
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
				[1.0] = "pbw_objective_bridge_treasure_01",
				[2.0] = "pbw_objective_bridge_treasure_02"
			},
			randomize_indexes = {}
		},
		pbw_bridge_intro = {
			sound_events_n = 2,
			randomize_indexes_n = 0,
			face_animations_n = 2,
			database = "bright_wizard_bridge",
			category = "level_talk",
			dialogue_animations_n = 2,
			sound_events = {
				[1.0] = "pbw_bridge_intro_a_01",
				[2.0] = "pbw_bridge_intro_a_02"
			},
			sound_events_duration = {
				[1] = 2.1543,
				[2] = 1.8251,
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
				[1.0] = "pbw_bridge_intro_a_01",
				[2.0] = "pbw_bridge_intro_a_02"
			},
			randomize_indexes = {}
		},
		pbw_objective_bridge_mission_completed = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "bright_wizard_bridge",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pbw_objective_bridge_mission_completed_01",
				"pbw_objective_bridge_mission_completed_02",
				"pbw_objective_bridge_mission_completed_03",
				"pbw_objective_bridge_mission_completed_04"
			},
			sound_events_duration = {
				[1] = 2.8041,
				[2] = 7.0151,
				[3] = 2.9064,
				[4] = 3.1890,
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
				"pbw_objective_bridge_mission_completed_01",
				"pbw_objective_bridge_mission_completed_02",
				"pbw_objective_bridge_mission_completed_03",
				"pbw_objective_bridge_mission_completed_04"
			},
			randomize_indexes = {}
		}
	})
end
