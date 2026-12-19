-- Vermintide 1's witch_hunter lines in this level (dialogues/generated/witch_hunter_bridge.lua), with each line's length in
-- seconds. tools/port_level_lines.py writes this file.
return function ()
	define_rule({
		name = "pwh_objective_bridge_shanty_town",
		response = "pwh_objective_bridge_shanty_town",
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
		name = "pwh_objective_bridge_crescendo_starting",
		response = "pwh_objective_bridge_crescendo_starting",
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
		name = "pwh_objective_bridge_close_to_the_bridge",
		response = "pwh_objective_bridge_close_to_the_bridge",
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
		name = "pwh_objective_bridge_mission_completed",
		response = "pwh_objective_bridge_mission_completed",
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
		name = "pwh_objective_bridge_treasure",
		response = "pwh_objective_bridge_treasure",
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
		name = "pwh_bridge_intro",
		response = "pwh_bridge_intro",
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
		name = "pwh_bridge_intro_b",
		response = "pwh_bridge_intro_b",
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
				"witch_hunter"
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
		name = "pwh_bridge_intro_c",
		response = "pwh_bridge_intro_c",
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
				"witch_hunter"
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
		pwh_objective_bridge_shanty_town = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "witch_hunter_bridge",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pwh_objective_bridge_shanty_town_01",
				"pwh_objective_bridge_shanty_town_02",
				"pwh_objective_bridge_shanty_town_03",
				"pwh_objective_bridge_shanty_town_04"
			},
			sound_events_duration = {
				[1] = 4.4478,
				[2] = 6.4024,
				[3] = 4.6951,
				[4] = 5.3740,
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
				"pwh_objective_bridge_shanty_town_01",
				"pwh_objective_bridge_shanty_town_02",
				"pwh_objective_bridge_shanty_town_03",
				"pwh_objective_bridge_shanty_town_04"
			},
			randomize_indexes = {}
		},
		pwh_bridge_intro_b = {
			sound_events_n = 2,
			randomize_indexes_n = 0,
			face_animations_n = 2,
			database = "witch_hunter_bridge",
			category = "level_talk",
			dialogue_animations_n = 2,
			sound_events = {
				[1.0] = "pwh_bridge_intro_b_01",
				[2.0] = "pwh_bridge_intro_b_02"
			},
			sound_events_duration = {
				[1] = 3.5821,
				[2] = 3.9274,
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
				[1.0] = "pwh_bridge_intro_b_01",
				[2.0] = "pwh_bridge_intro_b_02"
			},
			randomize_indexes = {}
		},
		pwh_bridge_intro = {
			sound_events_n = 2,
			randomize_indexes_n = 0,
			face_animations_n = 2,
			database = "witch_hunter_bridge",
			category = "level_talk",
			dialogue_animations_n = 2,
			sound_events = {
				[1.0] = "pwh_bridge_intro_a_01",
				[2.0] = "pwh_bridge_intro_a_02"
			},
			sound_events_duration = {
				[1] = 2.0000,
				[2] = 2.1751,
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
				[1.0] = "pwh_bridge_intro_a_01",
				[2.0] = "pwh_bridge_intro_a_02"
			},
			randomize_indexes = {}
		},
		pwh_objective_bridge_treasure = {
			sound_events_n = 2,
			randomize_indexes_n = 0,
			face_animations_n = 2,
			database = "witch_hunter_bridge",
			category = "level_talk",
			dialogue_animations_n = 2,
			sound_events = {
				[1.0] = "pwh_objective_bridge_treasure_01",
				[2.0] = "pwh_objective_bridge_treasure_02"
			},
			sound_events_duration = {
				[1] = 6.2074,
				[2] = 8.7107,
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
				[1.0] = "pwh_objective_bridge_treasure_01",
				[2.0] = "pwh_objective_bridge_treasure_02"
			},
			randomize_indexes = {}
		},
		pwh_objective_bridge_mission_completed = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "witch_hunter_bridge",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pwh_objective_bridge_mission_completed_01",
				"pwh_objective_bridge_mission_completed_02",
				"pwh_objective_bridge_mission_completed_03",
				"pwh_objective_bridge_mission_completed_04"
			},
			sound_events_duration = {
				[1] = 2.1876,
				[2] = 4.5000,
				[3] = 4.5518,
				[4] = 3.9190,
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
				"pwh_objective_bridge_mission_completed_01",
				"pwh_objective_bridge_mission_completed_02",
				"pwh_objective_bridge_mission_completed_03",
				"pwh_objective_bridge_mission_completed_04"
			},
			randomize_indexes = {}
		},
		pwh_objective_bridge_crescendo_starting = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "witch_hunter_bridge",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pwh_objective_bridge_crescendo_starting_01",
				"pwh_objective_bridge_crescendo_starting_02",
				"pwh_objective_bridge_crescendo_starting_03",
				"pwh_objective_bridge_crescendo_starting_04"
			},
			sound_events_duration = {
				[1] = 1.9699,
				[2] = 3.7874,
				[3] = 3.2378,
				[4] = 2.8545,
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
				"pwh_objective_bridge_crescendo_starting_01",
				"pwh_objective_bridge_crescendo_starting_02",
				"pwh_objective_bridge_crescendo_starting_03",
				"pwh_objective_bridge_crescendo_starting_04"
			},
			randomize_indexes = {}
		},
		pwh_objective_bridge_close_to_the_bridge = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "witch_hunter_bridge",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pwh_objective_bridge_close_to_the_bridge_01",
				"pwh_objective_bridge_close_to_the_bridge_02",
				"pwh_objective_bridge_close_to_the_bridge_03",
				"pwh_objective_bridge_close_to_the_bridge_04"
			},
			sound_events_duration = {
				[1] = 2.9089,
				[2] = 1.6571,
				[3] = 2.6255,
				[4] = 3.5246,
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
				"pwh_objective_bridge_close_to_the_bridge_01",
				"pwh_objective_bridge_close_to_the_bridge_02",
				"pwh_objective_bridge_close_to_the_bridge_03",
				"pwh_objective_bridge_close_to_the_bridge_04"
			},
			randomize_indexes = {}
		},
		pwh_bridge_intro_c = {
			sound_events_n = 2,
			randomize_indexes_n = 0,
			face_animations_n = 2,
			database = "witch_hunter_bridge",
			category = "level_talk",
			dialogue_animations_n = 2,
			sound_events = {
				[1.0] = "pwh_bridge_intro_c_01",
				[2.0] = "pwh_bridge_intro_c_02"
			},
			sound_events_duration = {
				[1] = 6.9475,
				[2] = 5.5091,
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
				[1.0] = "pwh_bridge_intro_c_01",
				[2.0] = "pwh_bridge_intro_c_02"
			},
			randomize_indexes = {}
		}
	})
end
