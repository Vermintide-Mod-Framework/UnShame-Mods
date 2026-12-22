-- Vermintide 1's dwarf_ranger lines in this level (dialogues/generated/dwarf_ranger_bridge.lua), with each line's length in
-- seconds. tools/port_level_lines.py writes this file.
return function ()
	define_rule({
		name = "pdr_objective_bridge_shanty_town",
		response = "pdr_objective_bridge_shanty_town",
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
				"dwarf_ranger"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"dwarf_ranger"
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
		name = "pdr_objective_bridge_crescendo_starting",
		response = "pdr_objective_bridge_crescendo_starting",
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
				"dwarf_ranger"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"dwarf_ranger"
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
		name = "pdr_objective_bridge_close_to_the_bridge",
		response = "pdr_objective_bridge_close_to_the_bridge",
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
				"dwarf_ranger"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"dwarf_ranger"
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
		name = "pdr_objective_bridge_mission_completed",
		response = "pdr_objective_bridge_mission_completed",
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
				"dwarf_ranger"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"dwarf_ranger"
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
		name = "pdr_objective_bridge_treasure",
		response = "pdr_objective_bridge_treasure",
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
				"dwarf_ranger"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"dwarf_ranger"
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
		name = "pdr_bridge_intro",
		response = "pdr_bridge_intro",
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
				"dwarf_ranger"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"dwarf_ranger"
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
		name = "pdr_bridge_intro_b",
		response = "pdr_bridge_intro_b",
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
				"dwarf_ranger"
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
		name = "pdr_bridge_intro_c",
		response = "pdr_bridge_intro_c",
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
				"dwarf_ranger"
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
		pdr_objective_bridge_treasure = {
			sound_events_n = 2,
			randomize_indexes_n = 0,
			face_animations_n = 2,
			database = "dwarf_ranger_bridge",
			category = "level_talk",
			dialogue_animations_n = 2,
			sound_events = {
				[1.0] = "pdr_objective_bridge_treasure_01",
				[2.0] = "pdr_objective_bridge_treasure_02"
			},
			sound_events_duration = {
				[1] = 4.6729,
				[2] = 6.9532,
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
				[1.0] = "pdr_objective_bridge_treasure_01",
				[2.0] = "pdr_objective_bridge_treasure_02"
			},
			randomize_indexes = {}
		},
		pdr_objective_bridge_close_to_the_bridge = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "dwarf_ranger_bridge",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pdr_objective_bridge_close_to_the_bridge_01",
				"pdr_objective_bridge_close_to_the_bridge_02",
				"pdr_objective_bridge_close_to_the_bridge_03",
				"pdr_objective_bridge_close_to_the_bridge_04"
			},
			sound_events_duration = {
				[1] = 2.7284,
				[2] = 3.2455,
				[3] = 2.5458,
				[4] = 1.9940,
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
				"pdr_objective_bridge_close_to_the_bridge_01",
				"pdr_objective_bridge_close_to_the_bridge_02",
				"pdr_objective_bridge_close_to_the_bridge_03",
				"pdr_objective_bridge_close_to_the_bridge_04"
			},
			randomize_indexes = {}
		},
		pdr_objective_bridge_mission_completed = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "dwarf_ranger_bridge",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pdr_objective_bridge_mission_completed_01",
				"pdr_objective_bridge_mission_completed_02",
				"pdr_objective_bridge_mission_completed_03",
				"pdr_objective_bridge_mission_completed_04"
			},
			sound_events_duration = {
				[1] = 0.7973,
				[2] = 2.1371,
				[3] = 1.4092,
				[4] = 1.9144,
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
				"pdr_objective_bridge_mission_completed_01",
				"pdr_objective_bridge_mission_completed_02",
				"pdr_objective_bridge_mission_completed_03",
				"pdr_objective_bridge_mission_completed_04"
			},
			randomize_indexes = {}
		},
		pdr_objective_bridge_shanty_town = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "dwarf_ranger_bridge",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pdr_objective_bridge_shanty_town_01",
				"pdr_objective_bridge_shanty_town_02",
				"pdr_objective_bridge_shanty_town_03",
				"pdr_objective_bridge_shanty_town_04"
			},
			sound_events_duration = {
				[1] = 4.6000,
				[2] = 3.5404,
				[3] = 3.5102,
				[4] = 6.0748,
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
				"pdr_objective_bridge_shanty_town_01",
				"pdr_objective_bridge_shanty_town_02",
				"pdr_objective_bridge_shanty_town_03",
				"pdr_objective_bridge_shanty_town_04"
			},
			randomize_indexes = {}
		},
		pdr_bridge_intro_b = {
			sound_events_n = 2,
			randomize_indexes_n = 0,
			face_animations_n = 2,
			database = "dwarf_ranger_bridge",
			category = "level_talk",
			dialogue_animations_n = 2,
			sound_events = {
				[1.0] = "pdr_bridge_intro_b_01",
				[2.0] = "pdr_bridge_intro_b_02"
			},
			sound_events_duration = {
				[1] = 3.3519,
				[2] = 4.2432,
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
				[1.0] = "pdr_bridge_intro_b_01",
				[2.0] = "pdr_bridge_intro_b_02"
			},
			randomize_indexes = {}
		},
		pdr_bridge_intro = {
			sound_events_n = 2,
			randomize_indexes_n = 0,
			face_animations_n = 2,
			database = "dwarf_ranger_bridge",
			category = "level_talk",
			dialogue_animations_n = 2,
			sound_events = {
				[1.0] = "pdr_bridge_intro_a_01",
				[2.0] = "pdr_bridge_intro_a_02"
			},
			sound_events_duration = {
				[1] = 4.5886,
				[2] = 2.8661,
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
				[1.0] = "pdr_bridge_intro_a_01",
				[2.0] = "pdr_bridge_intro_a_02"
			},
			randomize_indexes = {}
		},
		pdr_bridge_intro_c = {
			sound_events_n = 2,
			randomize_indexes_n = 0,
			face_animations_n = 2,
			database = "dwarf_ranger_bridge",
			category = "level_talk",
			dialogue_animations_n = 2,
			sound_events = {
				[1.0] = "pdr_bridge_c_01",
				[2.0] = "pdr_bridge_c_02"
			},
			sound_events_duration = {
				[1] = 3.7597,
				[2] = 4.1400,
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
				[1.0] = "pdr_bridge_c_01",
				[2.0] = "pdr_bridge_c_02"
			},
			randomize_indexes = {}
		},
		pdr_objective_bridge_crescendo_starting = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "dwarf_ranger_bridge",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pdr_objective_bridge_crescendo_starting_01",
				"pdr_objective_bridge_crescendo_starting_02",
				"pdr_objective_bridge_crescendo_starting_03",
				"pdr_objective_bridge_crescendo_starting_04"
			},
			sound_events_duration = {
				[1] = 1.6074,
				[2] = 2.4523,
				[3] = 3.5514,
				[4] = 4.2860,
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
				"pdr_objective_bridge_crescendo_starting_01",
				"pdr_objective_bridge_crescendo_starting_02",
				"pdr_objective_bridge_crescendo_starting_03",
				"pdr_objective_bridge_crescendo_starting_04"
			},
			randomize_indexes = {}
		}
	})
end
