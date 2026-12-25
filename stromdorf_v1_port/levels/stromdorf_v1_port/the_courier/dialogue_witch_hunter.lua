-- Vermintide 1's dialogues/generated/witch_hunter_stromdorf_hills.lua, with each line's length in seconds.
-- tools/port_sounds_and_lines.py writes this file.
return function ()
	define_rule({
		name = "pwh_objective_stromdorf_hills_find_the_courier",
		response = "pwh_objective_stromdorf_hills_find_the_courier",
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
				"objective_stromdorf_hills_find_the_courier"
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
				"time_since_objective_stromdorf_hills_find_the_courier",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_objective_stromdorf_hills_find_the_courier",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pwh_objective_stromdorf_hills_tower_sighted",
		response = "pwh_objective_stromdorf_hills_tower_sighted",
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
				"objective_stromdorf_hills_tower_sighted"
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
				"time_since_objective_stromdorf_hills_tower_sighted",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_objective_stromdorf_hills_tower_sighted",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pwh_objective_stromdorf_hills_entering_pass",
		response = "pwh_objective_stromdorf_hills_entering_pass",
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
				"objective_stromdorf_hills_entering_pass"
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
				"time_since_objective_stromdorf_hills_entering_pass",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_objective_stromdorf_hills_entering_pass",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pwh_objective_stromdorf_hills_arriving_at_tower",
		response = "pwh_objective_stromdorf_hills_arriving_at_tower",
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
				"objective_stromdorf_hills_arriving_at_tower"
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
				"time_since_objective_stromdorf_hills_arriving_at_tower",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_objective_stromdorf_hills_arriving_at_tower",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pwh_objective_stromdorf_hills_search_the_tower",
		response = "pwh_objective_stromdorf_hills_search_the_tower",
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
				"objective_stromdorf_hills_search_the_tower"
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
				"time_since_objective_stromdorf_hills_search_the_tower",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_objective_stromdorf_hills_search_the_tower",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pwh_objective_stromdorf_hills_top_of_the_tower",
		response = "pwh_objective_stromdorf_hills_top_of_the_tower",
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
				"objective_stromdorf_hills_top_of_the_tower"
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
				"time_since_objective_stromdorf_hills_top_of_the_tower",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_objective_stromdorf_hills_top_of_the_tower",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pwh_objective_stromdorf_hills_the_message",
		response = "pwh_objective_stromdorf_hills_the_message",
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
				"objective_stromdorf_hills_the_message"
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
				"time_since_objective_stromdorf_hills_the_message",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_objective_stromdorf_hills_the_message",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pwh_objective_stromdorf_hills_get_to_stromdorf",
		response = "pwh_objective_stromdorf_hills_get_to_stromdorf",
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
				"objective_stromdorf_hills_get_to_stromdorf"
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
				"time_since_objective_stromdorf_hills_get_to_stromdorf",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_objective_stromdorf_hills_get_to_stromdorf",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pwh_objective_stromdorf_hills_tower_ramp",
		response = "pwh_objective_stromdorf_hills_tower_ramp",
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
				"objective_stromdorf_hills_tower_ramp"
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
				"time_since_objective_stromdorf_hills_tower_ramp",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_objective_stromdorf_hills_tower_ramp",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pwh_objective_stromdorf_hills_seeing_garden_of_morr",
		response = "pwh_objective_stromdorf_hills_seeing_garden_of_morr",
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
				"objective_stromdorf_hills_seeing_garden_of_morr"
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
				"time_since_objective_stromdorf_hills_seeing_garden_of_morr",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_objective_stromdorf_hills_seeing_garden_of_morr",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pwh_objective_stromdorf_hills_passing_garden_of_morr",
		response = "pwh_objective_stromdorf_hills_passing_garden_of_morr",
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
				"objective_stromdorf_hills_passing_garden_of_morr"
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
				"time_since_objective_stromdorf_hills_passing_garden_of_morr",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_objective_stromdorf_hills_passing_garden_of_morr",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pwh_objective_stromdorf_hills_entering_garden_of_morr",
		response = "pwh_objective_stromdorf_hills_entering_garden_of_morr",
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
				"objective_stromdorf_hills_entering_garden_of_morr"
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
				"time_since_objective_stromdorf_hills_entering_garden_of_morr",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_objective_stromdorf_hills_entering_garden_of_morr",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pwh_objective_stromdorf_hills_exiting_garden_of_morr",
		response = "pwh_objective_stromdorf_hills_exiting_garden_of_morr",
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
				"objective_stromdorf_hills_exiting_garden_of_morr"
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
				"time_since_objective_stromdorf_hills_exiting_garden_of_morr",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_objective_stromdorf_hills_exiting_garden_of_morr",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pwh_objective_stromdorf_hills_embalming_chamber_garden_of_morr",
		response = "pwh_objective_stromdorf_hills_embalming_chamber_garden_of_morr",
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
				"objective_stromdorf_hills_embalming_chamber_garden_of_morr"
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
				"time_since_objective_stromdorf_hills_embalming_chamber_garden_of_morr",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_objective_stromdorf_hills_embalming_chamber_garden_of_morr",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pwh_objective_stromdorf_hills_dark_tunnel_garden_of_morr",
		response = "pwh_objective_stromdorf_hills_dark_tunnel_garden_of_morr",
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
				"objective_stromdorf_hills_dark_tunnel_garden_of_morr"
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
				"time_since_objective_stromdorf_hills_dark_tunnel_garden_of_morr",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_objective_stromdorf_hills_dark_tunnel_garden_of_morr",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pwh_objective_stromdorf_hills_seeing_stromdorf",
		response = "pwh_objective_stromdorf_hills_seeing_stromdorf",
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
				"objective_stromdorf_hills_seeing_stromdorf"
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
				"time_since_objective_stromdorf_hills_seeing_stromdorf",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_objective_stromdorf_hills_seeing_stromdorf",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pwh_objective_stromdorf_hills_seeing_ferry",
		response = "pwh_objective_stromdorf_hills_seeing_ferry",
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
				"objective_stromdorf_hills_seeing_ferry"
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
				"time_since_objective_stromdorf_hills_seeing_ferry",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_objective_stromdorf_hills_seeing_ferry",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pwh_objective_stromdorf_hills_intro_a",
		response = "pwh_objective_stromdorf_hills_intro_a",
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
				"stromdorf_hills_intro"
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
				"time_since_stromdorf_hills_intro",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_stromdorf_hills_intro",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pwh_objective_stromdorf_hills_intro_b",
		response = "pwh_objective_stromdorf_hills_intro_b",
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
				"objective_stromdorf_hills_intro_a"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"witch_hunter"
			},
			{
				"faction_memory",
				"time_since_stromdorf_hills_intro_b",
				OP.TIMEDIFF,
				OP.GT,
				1
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_stromdorf_hills_intro_b",
				OP.TIMESET
			}
		}
	})
	define_rule({
		name = "pwh_objective_stromdorf_hills_intro_c",
		response = "pwh_objective_stromdorf_hills_intro_c",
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
				"objective_stromdorf_hills_intro_b"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"witch_hunter"
			},
			{
				"faction_memory",
				"time_since_stromdorf_hills_intro_c",
				OP.TIMEDIFF,
				OP.GT,
				1
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_stromdorf_hills_intro_c",
				OP.TIMESET
			}
		}
	})
	define_rule({
		name = "pwh_objective_stromdorf_hills_grave_tomb",
		response = "pwh_objective_stromdorf_hills_grave_tomb",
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
				"objective_stromdorf_hills_grave_tomb"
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
				"time_since_objective_stromdorf_hills_grave_tomb",
				OP.TIMEDIFF,
				OP.GT,
				10
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_objective_stromdorf_hills_grave_tomb",
				OP.TIMESET
			}
		}
	})
	add_dialogues({
		pwh_objective_stromdorf_hills_seeing_garden_of_morr = {
			category = "level_talk",
			database = "witch_hunter_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pwh_objective_stromdorf_hills_seeing_garden_of_morr_01",
				"pwh_objective_stromdorf_hills_seeing_garden_of_morr_02",
				"pwh_objective_stromdorf_hills_seeing_garden_of_morr_03",
				"pwh_objective_stromdorf_hills_seeing_garden_of_morr_04",
			},
			dialogue_animations_n = 4,
			dialogue_animations = {
				"dialogue_talk",
				"dialogue_talk",
				"dialogue_talk",
				"dialogue_talk",
			},
			face_animations_n = 4,
			face_animations = {
				"face_neutral",
				"face_neutral",
				"face_neutral",
				"face_neutral",
			},
			localization_strings_n = 4,
			localization_strings = {
				"pwh_objective_stromdorf_hills_seeing_garden_of_morr_01",
				"pwh_objective_stromdorf_hills_seeing_garden_of_morr_02",
				"pwh_objective_stromdorf_hills_seeing_garden_of_morr_03",
				"pwh_objective_stromdorf_hills_seeing_garden_of_morr_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				4.7151,
				4.2389,
				4.2576,
				1.8719,
			},
		},
		pwh_objective_stromdorf_hills_arriving_at_tower = {
			category = "level_talk",
			database = "witch_hunter_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pwh_objective_stromdorf_hills_arriving_at_tower_01",
				"pwh_objective_stromdorf_hills_arriving_at_tower_02",
				"pwh_objective_stromdorf_hills_arriving_at_tower_03",
				"pwh_objective_stromdorf_hills_arriving_at_tower_04",
			},
			dialogue_animations_n = 4,
			dialogue_animations = {
				"dialogue_talk",
				"dialogue_talk",
				"dialogue_talk",
				"dialogue_talk",
			},
			face_animations_n = 4,
			face_animations = {
				"face_concerned",
				"face_concerned",
				"face_concerned",
				"face_concerned",
			},
			localization_strings_n = 4,
			localization_strings = {
				"pwh_objective_stromdorf_hills_arriving_at_tower_01",
				"pwh_objective_stromdorf_hills_arriving_at_tower_02",
				"pwh_objective_stromdorf_hills_arriving_at_tower_03",
				"pwh_objective_stromdorf_hills_arriving_at_tower_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				2.8560,
				7.4878,
				3.6852,
				3.1079,
			},
		},
		pwh_objective_stromdorf_hills_tower_ramp = {
			category = "level_talk",
			database = "witch_hunter_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pwh_objective_stromdorf_hills_tower_ramp_01",
				"pwh_objective_stromdorf_hills_tower_ramp_02",
				"pwh_objective_stromdorf_hills_tower_ramp_03",
				"pwh_objective_stromdorf_hills_tower_ramp_04",
			},
			dialogue_animations_n = 4,
			dialogue_animations = {
				"dialogue_shout",
				"dialogue_shout",
				"dialogue_talk",
				"dialogue_talk",
			},
			face_animations_n = 4,
			face_animations = {
				"face_neutral",
				"face_neutral",
				"face_neutral",
				"face_neutral",
			},
			localization_strings_n = 4,
			localization_strings = {
				"pwh_objective_stromdorf_hills_tower_ramp_01",
				"pwh_objective_stromdorf_hills_tower_ramp_02",
				"pwh_objective_stromdorf_hills_tower_ramp_03",
				"pwh_objective_stromdorf_hills_tower_ramp_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				1.4505,
				2.9111,
				1.4357,
				1.5745,
			},
		},
		pwh_objective_stromdorf_hills_entering_garden_of_morr = {
			category = "level_talk",
			database = "witch_hunter_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pwh_objective_stromdorf_hills_entering_garden_of_morr_01",
				"pwh_objective_stromdorf_hills_entering_garden_of_morr_02",
				"pwh_objective_stromdorf_hills_entering_garden_of_morr_03",
				"pwh_objective_stromdorf_hills_entering_garden_of_morr_04",
			},
			dialogue_animations_n = 4,
			dialogue_animations = {
				"dialogue_talk",
				"dialogue_talk",
				"dialogue_talk",
				"dialogue_talk",
			},
			face_animations_n = 4,
			face_animations = {
				"face_neutral",
				"face_neutral",
				"face_neutral",
				"face_neutral",
			},
			localization_strings_n = 4,
			localization_strings = {
				"pwh_objective_stromdorf_hills_entering_garden_of_morr_01",
				"pwh_objective_stromdorf_hills_entering_garden_of_morr_02",
				"pwh_objective_stromdorf_hills_entering_garden_of_morr_03",
				"pwh_objective_stromdorf_hills_entering_garden_of_morr_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				4.8293,
				4.3775,
				3.8348,
				3.1756,
			},
		},
		pwh_objective_stromdorf_hills_seeing_ferry = {
			category = "level_talk",
			database = "witch_hunter_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pwh_objective_stromdorf_hills_seeing_ferry_01",
				"pwh_objective_stromdorf_hills_seeing_ferry_02",
				"pwh_objective_stromdorf_hills_seeing_ferry_03",
				"pwh_objective_stromdorf_hills_seeing_ferry_04",
			},
			dialogue_animations_n = 4,
			dialogue_animations = {
				"dialogue_talk",
				"dialogue_talk",
				"dialogue_talk",
				"dialogue_talk",
			},
			face_animations_n = 4,
			face_animations = {
				"face_neutral",
				"face_neutral",
				"face_neutral",
				"face_neutral",
			},
			localization_strings_n = 4,
			localization_strings = {
				"pwh_objective_stromdorf_hills_seeing_ferry_01",
				"pwh_objective_stromdorf_hills_seeing_ferry_02",
				"pwh_objective_stromdorf_hills_seeing_ferry_03",
				"pwh_objective_stromdorf_hills_seeing_ferry_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				0.9680,
				2.5626,
				2.5543,
				6.1267,
			},
		},
		pwh_objective_stromdorf_hills_search_the_tower = {
			category = "level_talk",
			database = "witch_hunter_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pwh_objective_stromdorf_hills_search_the_tower_01",
				"pwh_objective_stromdorf_hills_search_the_tower_02",
				"pwh_objective_stromdorf_hills_search_the_tower_03",
				"pwh_objective_stromdorf_hills_search_the_tower_04",
			},
			dialogue_animations_n = 4,
			dialogue_animations = {
				"dialogue_talk",
				"dialogue_talk",
				"dialogue_talk",
				"dialogue_talk",
			},
			face_animations_n = 4,
			face_animations = {
				"face_angry",
				"face_angry",
				"face_angry",
				"face_angry",
			},
			localization_strings_n = 4,
			localization_strings = {
				"pwh_objective_stromdorf_hills_search_the_tower_01",
				"pwh_objective_stromdorf_hills_search_the_tower_02",
				"pwh_objective_stromdorf_hills_search_the_tower_03",
				"pwh_objective_stromdorf_hills_search_the_tower_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				3.9155,
				3.9747,
				5.5202,
				4.1911,
			},
		},
		pwh_objective_stromdorf_hills_dark_tunnel_garden_of_morr = {
			category = "level_talk",
			database = "witch_hunter_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pwh_objective_stromdorf_hills_dark_tunnel_garden_of_morr_01",
				"pwh_objective_stromdorf_hills_dark_tunnel_garden_of_morr_02",
				"pwh_objective_stromdorf_hills_dark_tunnel_garden_of_morr_03",
				"pwh_objective_stromdorf_hills_dark_tunnel_garden_of_morr_04",
			},
			dialogue_animations_n = 4,
			dialogue_animations = {
				"dialogue_talk",
				"dialogue_talk",
				"dialogue_talk",
				"dialogue_talk",
			},
			face_animations_n = 4,
			face_animations = {
				"face_neutral",
				"face_neutral",
				"face_neutral",
				"face_neutral",
			},
			localization_strings_n = 4,
			localization_strings = {
				"pwh_objective_stromdorf_hills_dark_tunnel_garden_of_morr_01",
				"pwh_objective_stromdorf_hills_dark_tunnel_garden_of_morr_02",
				"pwh_objective_stromdorf_hills_dark_tunnel_garden_of_morr_03",
				"pwh_objective_stromdorf_hills_dark_tunnel_garden_of_morr_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				5.3460,
				3.4186,
				4.2499,
				5.0377,
			},
		},
		pwh_objective_stromdorf_hills_the_message = {
			category = "level_talk",
			database = "witch_hunter_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pwh_objective_stromdorf_hills_the_message_01",
				"pwh_objective_stromdorf_hills_the_message_02",
				"pwh_objective_stromdorf_hills_the_message_03",
				"pwh_objective_stromdorf_hills_the_message_04",
			},
			dialogue_animations_n = 4,
			dialogue_animations = {
				"dialogue_talk",
				"dialogue_talk",
				"dialogue_talk",
				"dialogue_talk",
			},
			face_animations_n = 4,
			face_animations = {
				"face_neutral",
				"face_angry",
				"face_angry",
				"face_angry",
			},
			localization_strings_n = 4,
			localization_strings = {
				"pwh_objective_stromdorf_hills_the_message_01",
				"pwh_objective_stromdorf_hills_the_message_02",
				"pwh_objective_stromdorf_hills_the_message_03",
				"pwh_objective_stromdorf_hills_the_message_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				8.9217,
				9.6222,
				9.1969,
				9.6543,
			},
		},
		pwh_objective_stromdorf_hills_seeing_stromdorf = {
			category = "level_talk",
			database = "witch_hunter_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pwh_objective_stromdorf_hills_seeing_stromdorf_01",
				"pwh_objective_stromdorf_hills_seeing_stromdorf_02",
				"pwh_objective_stromdorf_hills_seeing_stromdorf_03",
				"pwh_objective_stromdorf_hills_seeing_stromdorf_04",
			},
			dialogue_animations_n = 4,
			dialogue_animations = {
				"dialogue_talk",
				"dialogue_talk",
				"dialogue_talk",
				"dialogue_talk",
			},
			face_animations_n = 4,
			face_animations = {
				"face_neutral",
				"face_neutral",
				"face_neutral",
				"face_neutral",
			},
			localization_strings_n = 4,
			localization_strings = {
				"pwh_objective_stromdorf_hills_seeing_stromdorf_01",
				"pwh_objective_stromdorf_hills_seeing_stromdorf_02",
				"pwh_objective_stromdorf_hills_seeing_stromdorf_03",
				"pwh_objective_stromdorf_hills_seeing_stromdorf_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				4.1365,
				5.0207,
				2.2099,
				5.4201,
			},
		},
		pwh_objective_stromdorf_hills_top_of_the_tower = {
			category = "level_talk",
			database = "witch_hunter_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pwh_objective_stromdorf_hills_top_of_the_tower_01",
				"pwh_objective_stromdorf_hills_top_of_the_tower_02",
				"pwh_objective_stromdorf_hills_top_of_the_tower_03",
				"pwh_objective_stromdorf_hills_top_of_the_tower_04",
			},
			dialogue_animations_n = 4,
			dialogue_animations = {
				"dialogue_talk",
				"dialogue_talk",
				"dialogue_talk",
				"dialogue_talk",
			},
			face_animations_n = 4,
			face_animations = {
				"face_angry",
				"face_angry",
				"face_angry",
				"face_angry",
			},
			localization_strings_n = 4,
			localization_strings = {
				"pwh_objective_stromdorf_hills_top_of_the_tower_01",
				"pwh_objective_stromdorf_hills_top_of_the_tower_02",
				"pwh_objective_stromdorf_hills_top_of_the_tower_03",
				"pwh_objective_stromdorf_hills_top_of_the_tower_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				5.0122,
				3.6212,
				5.7939,
				4.3536,
			},
		},
		pwh_objective_stromdorf_hills_entering_pass = {
			category = "level_talk",
			database = "witch_hunter_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pwh_objective_stromdorf_hills_entering_pass_01",
				"pwh_objective_stromdorf_hills_entering_pass_02",
				"pwh_objective_stromdorf_hills_entering_pass_03",
				"pwh_objective_stromdorf_hills_entering_pass_04",
			},
			dialogue_animations_n = 4,
			dialogue_animations = {
				"dialogue_talk",
				"dialogue_talk",
				"dialogue_talk",
				"dialogue_talk",
			},
			face_animations_n = 4,
			face_animations = {
				"face_concerned",
				"face_concerned",
				"face_concerned",
				"face_concerned",
			},
			localization_strings_n = 4,
			localization_strings = {
				"pwh_objective_stromdorf_hills_entering_pass_01",
				"pwh_objective_stromdorf_hills_entering_pass_02",
				"pwh_objective_stromdorf_hills_entering_pass_03",
				"pwh_objective_stromdorf_hills_entering_pass_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				3.3344,
				3.1797,
				4.0486,
				4.4791,
			},
		},
		pwh_objective_stromdorf_hills_embalming_chamber_garden_of_morr = {
			category = "level_talk",
			database = "witch_hunter_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pwh_objective_stromdorf_hills_embalming_chamber_garden_of_morr_01",
				"pwh_objective_stromdorf_hills_embalming_chamber_garden_of_morr_02",
				"pwh_objective_stromdorf_hills_embalming_chamber_garden_of_morr_03",
				"pwh_objective_stromdorf_hills_embalming_chamber_garden_of_morr_04",
			},
			dialogue_animations_n = 4,
			dialogue_animations = {
				"dialogue_talk",
				"dialogue_talk",
				"dialogue_talk",
				"dialogue_talk",
			},
			face_animations_n = 4,
			face_animations = {
				"face_neutral",
				"face_neutral",
				"face_neutral",
				"face_neutral",
			},
			localization_strings_n = 4,
			localization_strings = {
				"pwh_objective_stromdorf_hills_embalming_chamber_garden_of_morr_01",
				"pwh_objective_stromdorf_hills_embalming_chamber_garden_of_morr_02",
				"pwh_objective_stromdorf_hills_embalming_chamber_garden_of_morr_03",
				"pwh_objective_stromdorf_hills_embalming_chamber_garden_of_morr_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				5.0884,
				7.2837,
				6.0463,
				7.5412,
			},
		},
		pwh_objective_stromdorf_hills_grave_tomb = {
			category = "player_feedback",
			database = "witch_hunter_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pwh_objective_stromdorf_hills_grave_tomb_01",
				"pwh_objective_stromdorf_hills_grave_tomb_02",
				"pwh_objective_stromdorf_hills_grave_tomb_03",
				"pwh_objective_stromdorf_hills_grave_tomb_04",
			},
			dialogue_animations_n = 4,
			dialogue_animations = {
				"dialogue_talk",
				"dialogue_talk",
				"dialogue_talk",
				"dialogue_talk",
			},
			face_animations_n = 4,
			face_animations = {
				"face_concerned",
				"face_concerned",
				"face_concerned",
				"face_concerned",
			},
			localization_strings_n = 4,
			localization_strings = {
				"pwh_objective_stromdorf_hills_grave_tomb_01",
				"pwh_objective_stromdorf_hills_grave_tomb_02",
				"pwh_objective_stromdorf_hills_grave_tomb_03",
				"pwh_objective_stromdorf_hills_grave_tomb_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				1.3738,
				1.8276,
				2.6776,
				2.5691,
			},
		},
		pwh_objective_stromdorf_hills_intro_a = {
			category = "level_talk",
			database = "witch_hunter_stromdorf_hills",
			sound_events_n = 2,
			sound_events = {
				"pwh_objective_stromdorf_hills_intro_a_01",
				"pwh_objective_stromdorf_hills_intro_a_02",
			},
			dialogue_animations_n = 2,
			dialogue_animations = {
				"dialogue_talk",
				"dialogue_talk",
			},
			face_animations_n = 2,
			face_animations = {
				"face_neutral",
				"face_neutral",
			},
			localization_strings_n = 2,
			localization_strings = {
				"pwh_objective_stromdorf_hills_intro_a_01",
				"pwh_objective_stromdorf_hills_intro_a_02",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				5.5369,
				4.1123,
			},
		},
		pwh_objective_stromdorf_hills_exiting_garden_of_morr = {
			category = "level_talk",
			database = "witch_hunter_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pwh_objective_stromdorf_hills_exiting_garden_of_morr_01",
				"pwh_objective_stromdorf_hills_exiting_garden_of_morr_02",
				"pwh_objective_stromdorf_hills_exiting_garden_of_morr_03",
				"pwh_objective_stromdorf_hills_exiting_garden_of_morr_04",
			},
			dialogue_animations_n = 4,
			dialogue_animations = {
				"dialogue_shout",
				"dialogue_talk",
				"dialogue_talk",
				"dialogue_talk",
			},
			face_animations_n = 4,
			face_animations = {
				"face_neutral",
				"face_neutral",
				"face_neutral",
				"face_neutral",
			},
			localization_strings_n = 4,
			localization_strings = {
				"pwh_objective_stromdorf_hills_exiting_garden_of_morr_01",
				"pwh_objective_stromdorf_hills_exiting_garden_of_morr_02",
				"pwh_objective_stromdorf_hills_exiting_garden_of_morr_03",
				"pwh_objective_stromdorf_hills_exiting_garden_of_morr_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				4.0252,
				6.1342,
				5.8954,
				3.1943,
			},
		},
		pwh_objective_stromdorf_hills_intro_c = {
			category = "level_talk",
			database = "witch_hunter_stromdorf_hills",
			sound_events_n = 2,
			sound_events = {
				"pwh_objective_stromdorf_hills_intro_c_01",
				"pwh_objective_stromdorf_hills_intro_c_02",
			},
			dialogue_animations_n = 2,
			dialogue_animations = {
				"dialogue_talk",
				"dialogue_talk",
			},
			face_animations_n = 2,
			face_animations = {
				"face_neutral",
				"face_neutral",
			},
			localization_strings_n = 2,
			localization_strings = {
				"pwh_objective_stromdorf_hills_intro_c_01",
				"pwh_objective_stromdorf_hills_intro_c_02",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				5.5485,
				7.6751,
			},
		},
		pwh_objective_stromdorf_hills_intro_b = {
			category = "level_talk",
			database = "witch_hunter_stromdorf_hills",
			sound_events_n = 2,
			sound_events = {
				"pwh_objective_stromdorf_hills_intro_b_01",
				"pwh_objective_stromdorf_hills_intro_b_02",
			},
			dialogue_animations_n = 2,
			dialogue_animations = {
				"dialogue_talk",
				"dialogue_talk",
			},
			face_animations_n = 2,
			face_animations = {
				"face_neutral",
				"face_neutral",
			},
			localization_strings_n = 2,
			localization_strings = {
				"pwh_objective_stromdorf_hills_intro_b_01",
				"pwh_objective_stromdorf_hills_intro_b_02",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				9.9718,
				7.6632,
			},
		},
		pwh_objective_stromdorf_hills_tower_sighted = {
			category = "level_talk",
			database = "witch_hunter_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pwh_objective_stromdorf_hills_tower_sighted_01",
				"pwh_objective_stromdorf_hills_tower_sighted_02",
				"pwh_objective_stromdorf_hills_tower_sighted_03",
				"pwh_objective_stromdorf_hills_tower_sighted_04",
			},
			dialogue_animations_n = 4,
			dialogue_animations = {
				"dialogue_talk",
				"dialogue_talk",
				"dialogue_talk",
				"dialogue_talk",
			},
			face_animations_n = 4,
			face_animations = {
				"face_concerned",
				"face_concerned",
				"face_concerned",
				"face_concerned",
			},
			localization_strings_n = 4,
			localization_strings = {
				"pwh_objective_stromdorf_hills_tower_sighted_01",
				"pwh_objective_stromdorf_hills_tower_sighted_02",
				"pwh_objective_stromdorf_hills_tower_sighted_03",
				"pwh_objective_stromdorf_hills_tower_sighted_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				6.6832,
				7.3980,
				2.6603,
				6.1052,
			},
		},
		pwh_objective_stromdorf_hills_find_the_courier = {
			category = "level_talk",
			database = "witch_hunter_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pwh_objective_stromdorf_hills_find_the_courier_01",
				"pwh_objective_stromdorf_hills_find_the_courier_02",
				"pwh_objective_stromdorf_hills_find_the_courier_03",
				"pwh_objective_stromdorf_hills_find_the_courier_04",
			},
			dialogue_animations_n = 4,
			dialogue_animations = {
				"dialogue_talk",
				"dialogue_talk",
				"dialogue_talk",
				"dialogue_talk",
			},
			face_animations_n = 4,
			face_animations = {
				"face_concerned",
				"face_concerned",
				"face_concerned",
				"face_concerned",
			},
			localization_strings_n = 4,
			localization_strings = {
				"pwh_objective_stromdorf_hills_find_the_courier_01",
				"pwh_objective_stromdorf_hills_find_the_courier_02",
				"pwh_objective_stromdorf_hills_find_the_courier_03",
				"pwh_objective_stromdorf_hills_find_the_courier_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				5.9516,
				7.5397,
				7.3660,
				6.8659,
			},
		},
		pwh_objective_stromdorf_hills_passing_garden_of_morr = {
			category = "level_talk",
			database = "witch_hunter_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pwh_objective_stromdorf_hills_passing_garden_of_morr_01",
				"pwh_objective_stromdorf_hills_passing_garden_of_morr_02",
				"pwh_objective_stromdorf_hills_passing_garden_of_morr_03",
				"pwh_objective_stromdorf_hills_passing_garden_of_morr_04",
			},
			dialogue_animations_n = 4,
			dialogue_animations = {
				"dialogue_talk",
				"dialogue_talk",
				"dialogue_talk",
				"dialogue_talk",
			},
			face_animations_n = 4,
			face_animations = {
				"face_neutral",
				"face_neutral",
				"face_neutral",
				"face_neutral",
			},
			localization_strings_n = 4,
			localization_strings = {
				"pwh_objective_stromdorf_hills_passing_garden_of_morr_01",
				"pwh_objective_stromdorf_hills_passing_garden_of_morr_02",
				"pwh_objective_stromdorf_hills_passing_garden_of_morr_03",
				"pwh_objective_stromdorf_hills_passing_garden_of_morr_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				3.2311,
				4.0977,
				4.1226,
				9.2922,
			},
		},
		pwh_objective_stromdorf_hills_get_to_stromdorf = {
			category = "level_talk",
			database = "witch_hunter_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pwh_objective_stromdorf_hills_get_to_stromdorf_01",
				"pwh_objective_stromdorf_hills_get_to_stromdorf_02",
				"pwh_objective_stromdorf_hills_get_to_stromdorf_03",
				"pwh_objective_stromdorf_hills_get_to_stromdorf_04",
			},
			dialogue_animations_n = 4,
			dialogue_animations = {
				"dialogue_talk",
				"dialogue_talk",
				"dialogue_talk",
				"dialogue_talk",
			},
			face_animations_n = 4,
			face_animations = {
				"face_happy",
				"face_contempt",
				"face_contempt",
				"face_neutral",
			},
			localization_strings_n = 4,
			localization_strings = {
				"pwh_objective_stromdorf_hills_get_to_stromdorf_01",
				"pwh_objective_stromdorf_hills_get_to_stromdorf_02",
				"pwh_objective_stromdorf_hills_get_to_stromdorf_03",
				"pwh_objective_stromdorf_hills_get_to_stromdorf_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				5.4243,
				4.8909,
				4.5588,
				5.1451,
			},
		},
	})
end
