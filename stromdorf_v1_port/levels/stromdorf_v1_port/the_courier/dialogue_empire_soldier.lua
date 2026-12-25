-- Vermintide 1's dialogues/generated/empire_soldier_stromdorf_hills.lua, with each line's length in seconds.
-- tools/port_sounds_and_lines.py writes this file.
return function ()
	define_rule({
		name = "pes_objective_stromdorf_hills_find_the_courier",
		response = "pes_objective_stromdorf_hills_find_the_courier",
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
				"empire_soldier"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"empire_soldier"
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
		name = "pes_objective_stromdorf_hills_tower_sighted",
		response = "pes_objective_stromdorf_hills_tower_sighted",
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
				"empire_soldier"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"empire_soldier"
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
		name = "pes_objective_stromdorf_hills_entering_pass",
		response = "pes_objective_stromdorf_hills_entering_pass",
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
				"empire_soldier"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"empire_soldier"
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
		name = "pes_objective_stromdorf_hills_arriving_at_tower",
		response = "pes_objective_stromdorf_hills_arriving_at_tower",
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
				"empire_soldier"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"empire_soldier"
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
		name = "pes_objective_stromdorf_hills_search_the_tower",
		response = "pes_objective_stromdorf_hills_search_the_tower",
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
				"empire_soldier"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"empire_soldier"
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
		name = "pes_objective_stromdorf_hills_top_of_the_tower",
		response = "pes_objective_stromdorf_hills_top_of_the_tower",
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
				"empire_soldier"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"empire_soldier"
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
		name = "pes_objective_stromdorf_hills_the_message",
		response = "pes_objective_stromdorf_hills_the_message",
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
				"empire_soldier"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"empire_soldier"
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
		name = "pes_objective_stromdorf_hills_get_to_stromdorf",
		response = "pes_objective_stromdorf_hills_get_to_stromdorf",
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
				"empire_soldier"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"empire_soldier"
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
		name = "pes_objective_stromdorf_hills_tower_ramp",
		response = "pes_objective_stromdorf_hills_tower_ramp",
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
				"empire_soldier"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"empire_soldier"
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
		name = "pes_objective_stromdorf_hills_horrible_swamp",
		response = "pes_objective_stromdorf_hills_horrible_swamp",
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
				"objective_stromdorf_hills_horrible_swamp"
			},
			{
				"query_context",
				"source_name",
				OP.EQ,
				"empire_soldier"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"empire_soldier"
			},
			{
				"faction_memory",
				"time_since_objective_stromdorf_hills_horrible_swamp",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_objective_stromdorf_hills_horrible_swamp",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pes_objective_stromdorf_hills_seeing_garden_of_morr",
		response = "pes_objective_stromdorf_hills_seeing_garden_of_morr",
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
				"empire_soldier"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"empire_soldier"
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
		name = "pes_objective_stromdorf_hills_passing_garden_of_morr",
		response = "pes_objective_stromdorf_hills_passing_garden_of_morr",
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
				"empire_soldier"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"empire_soldier"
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
		name = "pes_objective_stromdorf_hills_entering_garden_of_morr",
		response = "pes_objective_stromdorf_hills_entering_garden_of_morr",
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
				"empire_soldier"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"empire_soldier"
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
		name = "pes_objective_stromdorf_hills_exiting_garden_of_morr",
		response = "pes_objective_stromdorf_hills_exiting_garden_of_morr",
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
				"empire_soldier"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"empire_soldier"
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
		name = "pes_objective_stromdorf_hills_weather_drizzle",
		response = "pes_objective_stromdorf_hills_weather_drizzle",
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
				"objective_stromdorf_hills_weather_drizzle"
			},
			{
				"query_context",
				"source_name",
				OP.EQ,
				"empire_soldier"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"empire_soldier"
			},
			{
				"faction_memory",
				"time_since_objective_stromdorf_hills_weather_drizzle",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_objective_stromdorf_hills_weather_drizzle",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pes_objective_stromdorf_hills_weather_fog",
		response = "pes_objective_stromdorf_hills_weather_fog",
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
				"objective_stromdorf_hills_weather_fog"
			},
			{
				"query_context",
				"source_name",
				OP.EQ,
				"empire_soldier"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"empire_soldier"
			},
			{
				"faction_memory",
				"time_since_objective_stromdorf_hills_weather_fog",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_objective_stromdorf_hills_weather_fog",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pes_objective_stromdorf_hills_weather_rain",
		response = "pes_objective_stromdorf_hills_weather_rain",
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
				"objective_stromdorf_hills_weather_rain"
			},
			{
				"query_context",
				"source_name",
				OP.EQ,
				"empire_soldier"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"empire_soldier"
			},
			{
				"faction_memory",
				"time_since_objective_stromdorf_hills_weather_rain",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_objective_stromdorf_hills_weather_rain",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pes_objective_stromdorf_hills_seeing_stromdorf",
		response = "pes_objective_stromdorf_hills_seeing_stromdorf",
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
				"empire_soldier"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"empire_soldier"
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
		name = "pes_objective_stromdorf_hills_seeing_ferry",
		response = "pes_objective_stromdorf_hills_seeing_ferry",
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
				"empire_soldier"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"empire_soldier"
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
		name = "pes_objective_stromdorf_hills_intro_a",
		response = "pes_objective_stromdorf_hills_intro_a",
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
				"empire_soldier"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"empire_soldier"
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
		name = "pes_objective_stromdorf_hills_intro_b",
		response = "pes_objective_stromdorf_hills_intro_b",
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
				"empire_soldier"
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
		name = "pes_objective_stromdorf_hills_intro_c",
		response = "pes_objective_stromdorf_hills_intro_c",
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
				"empire_soldier"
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
		name = "pes_objective_stromdorf_hills_grave_tomb",
		response = "pes_objective_stromdorf_hills_grave_tomb",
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
				"empire_soldier"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"empire_soldier"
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
		pes_objective_stromdorf_hills_passing_garden_of_morr = {
			category = "level_talk",
			database = "empire_soldier_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pes_objective_stromdorf_hills_passing_garden_of_morr_01",
				"pes_objective_stromdorf_hills_passing_garden_of_morr_02",
				"pes_objective_stromdorf_hills_passing_garden_of_morr_03",
				"pes_objective_stromdorf_hills_passing_garden_of_morr_04",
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
				"pes_objective_stromdorf_hills_passing_garden_of_morr_01",
				"pes_objective_stromdorf_hills_passing_garden_of_morr_02",
				"pes_objective_stromdorf_hills_passing_garden_of_morr_03",
				"pes_objective_stromdorf_hills_passing_garden_of_morr_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				6.5307,
				4.8792,
				7.8087,
				4.9529,
			},
		},
		pes_objective_stromdorf_hills_tower_sighted = {
			category = "level_talk",
			database = "empire_soldier_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pes_objective_stromdorf_hills_tower_sighted_01",
				"pes_objective_stromdorf_hills_tower_sighted_02",
				"pes_objective_stromdorf_hills_tower_sighted_03",
				"pes_objective_stromdorf_hills_tower_sighted_04",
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
				"pes_objective_stromdorf_hills_tower_sighted_01",
				"pes_objective_stromdorf_hills_tower_sighted_02",
				"pes_objective_stromdorf_hills_tower_sighted_03",
				"pes_objective_stromdorf_hills_tower_sighted_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				4.2932,
				2.7122,
				3.0232,
				1.9746,
			},
		},
		pes_objective_stromdorf_hills_weather_rain = {
			category = "level_talk",
			database = "empire_soldier_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pes_objective_stromdorf_hills_weather_rain_01",
				"pes_objective_stromdorf_hills_weather_rain_02",
				"pes_objective_stromdorf_hills_weather_rain_03",
				"pes_objective_stromdorf_hills_weather_rain_04",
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
				"pes_objective_stromdorf_hills_weather_rain_01",
				"pes_objective_stromdorf_hills_weather_rain_02",
				"pes_objective_stromdorf_hills_weather_rain_03",
				"pes_objective_stromdorf_hills_weather_rain_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				4.2426,
				6.9708,
				9.6809,
				5.3961,
			},
		},
		pes_objective_stromdorf_hills_top_of_the_tower = {
			category = "level_talk",
			database = "empire_soldier_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pes_objective_stromdorf_hills_top_of_the_tower_01",
				"pes_objective_stromdorf_hills_top_of_the_tower_02",
				"pes_objective_stromdorf_hills_top_of_the_tower_03",
				"pes_objective_stromdorf_hills_top_of_the_tower_04",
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
				"pes_objective_stromdorf_hills_top_of_the_tower_01",
				"pes_objective_stromdorf_hills_top_of_the_tower_02",
				"pes_objective_stromdorf_hills_top_of_the_tower_03",
				"pes_objective_stromdorf_hills_top_of_the_tower_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				5.2481,
				4.1154,
				3.9187,
				4.6017,
			},
		},
		pes_objective_stromdorf_hills_intro_b = {
			category = "level_talk",
			database = "empire_soldier_stromdorf_hills",
			sound_events_n = 2,
			sound_events = {
				"pes_objective_stromdorf_hills_intro_b_01",
				"pes_objective_stromdorf_hills_intro_b_02",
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
				"pes_objective_stromdorf_hills_intro_b_01",
				"pes_objective_stromdorf_hills_intro_b_02",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				6.8161,
				2.5660,
			},
		},
		pes_objective_stromdorf_hills_arriving_at_tower = {
			category = "level_talk",
			database = "empire_soldier_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pes_objective_stromdorf_hills_arriving_at_tower_01",
				"pes_objective_stromdorf_hills_arriving_at_tower_02",
				"pes_objective_stromdorf_hills_arriving_at_tower_03",
				"pes_objective_stromdorf_hills_arriving_at_tower_04",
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
				"pes_objective_stromdorf_hills_arriving_at_tower_01",
				"pes_objective_stromdorf_hills_arriving_at_tower_02",
				"pes_objective_stromdorf_hills_arriving_at_tower_03",
				"pes_objective_stromdorf_hills_arriving_at_tower_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				3.7362,
				5.9723,
				3.2975,
				3.5755,
			},
		},
		pes_objective_stromdorf_hills_exiting_garden_of_morr = {
			category = "level_talk",
			database = "empire_soldier_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pes_objective_stromdorf_hills_exiting_garden_of_morr_01",
				"pes_objective_stromdorf_hills_exiting_garden_of_morr_02",
				"pes_objective_stromdorf_hills_exiting_garden_of_morr_03",
				"pes_objective_stromdorf_hills_exiting_garden_of_morr_04",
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
				"pes_objective_stromdorf_hills_exiting_garden_of_morr_01",
				"pes_objective_stromdorf_hills_exiting_garden_of_morr_02",
				"pes_objective_stromdorf_hills_exiting_garden_of_morr_03",
				"pes_objective_stromdorf_hills_exiting_garden_of_morr_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				2.1115,
				2.5021,
				2.7982,
				5.8415,
			},
		},
		pes_objective_stromdorf_hills_horrible_swamp = {
			category = "level_talk",
			database = "empire_soldier_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pes_objective_stromdorf_hills_horrible_swamp_01",
				"pes_objective_stromdorf_hills_horrible_swamp_02",
				"pes_objective_stromdorf_hills_horrible_swamp_03",
				"pes_objective_stromdorf_hills_horrible_swamp_04",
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
				"pes_objective_stromdorf_hills_horrible_swamp_01",
				"pes_objective_stromdorf_hills_horrible_swamp_02",
				"pes_objective_stromdorf_hills_horrible_swamp_03",
				"pes_objective_stromdorf_hills_horrible_swamp_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				4.0878,
				3.8440,
				7.2439,
				9.2534,
			},
		},
		pes_objective_stromdorf_hills_grave_tomb = {
			category = "player_feedback",
			database = "empire_soldier_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pes_objective_stromdorf_hills_grave_tomb_01",
				"pes_objective_stromdorf_hills_grave_tomb_02",
				"pes_objective_stromdorf_hills_grave_tomb_03",
				"pes_objective_stromdorf_hills_grave_tomb_04",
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
				"pes_objective_stromdorf_hills_grave_tomb_01",
				"pes_objective_stromdorf_hills_grave_tomb_02",
				"pes_objective_stromdorf_hills_grave_tomb_03",
				"pes_objective_stromdorf_hills_grave_tomb_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				1.6942,
				1.2455,
				1.8749,
				2.1809,
			},
		},
		pes_objective_stromdorf_hills_find_the_courier = {
			category = "level_talk",
			database = "empire_soldier_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pes_objective_stromdorf_hills_find_the_courier_01",
				"pes_objective_stromdorf_hills_find_the_courier_02",
				"pes_objective_stromdorf_hills_find_the_courier_03",
				"pes_objective_stromdorf_hills_find_the_courier_04",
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
				"pes_objective_stromdorf_hills_find_the_courier_01",
				"pes_objective_stromdorf_hills_find_the_courier_02",
				"pes_objective_stromdorf_hills_find_the_courier_03",
				"pes_objective_stromdorf_hills_find_the_courier_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				3.2445,
				3.1817,
				5.4207,
				5.1333,
			},
		},
		pes_objective_stromdorf_hills_tower_ramp = {
			category = "level_talk",
			database = "empire_soldier_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pes_objective_stromdorf_hills_tower_ramp_01",
				"pes_objective_stromdorf_hills_tower_ramp_02",
				"pes_objective_stromdorf_hills_tower_ramp_03",
				"pes_objective_stromdorf_hills_tower_ramp_04",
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
				"pes_objective_stromdorf_hills_tower_ramp_01",
				"pes_objective_stromdorf_hills_tower_ramp_02",
				"pes_objective_stromdorf_hills_tower_ramp_03",
				"pes_objective_stromdorf_hills_tower_ramp_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				1.4110,
				2.2696,
				1.9298,
				1.3536,
			},
		},
		pes_objective_stromdorf_hills_entering_garden_of_morr = {
			category = "level_talk",
			database = "empire_soldier_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pes_objective_stromdorf_hills_entering_garden_of_morr_01",
				"pes_objective_stromdorf_hills_entering_garden_of_morr_02",
				"pes_objective_stromdorf_hills_entering_garden_of_morr_03",
				"pes_objective_stromdorf_hills_entering_garden_of_morr_04",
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
				"pes_objective_stromdorf_hills_entering_garden_of_morr_01",
				"pes_objective_stromdorf_hills_entering_garden_of_morr_02",
				"pes_objective_stromdorf_hills_entering_garden_of_morr_03",
				"pes_objective_stromdorf_hills_entering_garden_of_morr_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				1.8683,
				3.3814,
				1.3932,
				2.8479,
			},
		},
		pes_objective_stromdorf_hills_seeing_garden_of_morr = {
			category = "level_talk",
			database = "empire_soldier_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pes_objective_stromdorf_hills_seeing_garden_of_morr_01",
				"pes_objective_stromdorf_hills_seeing_garden_of_morr_02",
				"pes_objective_stromdorf_hills_seeing_garden_of_morr_03",
				"pes_objective_stromdorf_hills_seeing_garden_of_morr_04",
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
				"pes_objective_stromdorf_hills_seeing_garden_of_morr_01",
				"pes_objective_stromdorf_hills_seeing_garden_of_morr_02",
				"pes_objective_stromdorf_hills_seeing_garden_of_morr_03",
				"pes_objective_stromdorf_hills_seeing_garden_of_morr_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				3.6441,
				4.7272,
				3.6497,
				6.1487,
			},
		},
		pes_objective_stromdorf_hills_intro_c = {
			category = "level_talk",
			database = "empire_soldier_stromdorf_hills",
			sound_events_n = 2,
			sound_events = {
				"pes_objective_stromdorf_hills_intro_c_01",
				"pes_objective_stromdorf_hills_intro_c_02",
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
				"pes_objective_stromdorf_hills_intro_c_01",
				"pes_objective_stromdorf_hills_intro_c_02",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				7.6658,
				3.9836,
			},
		},
		pes_objective_stromdorf_hills_intro_a = {
			category = "level_talk",
			database = "empire_soldier_stromdorf_hills",
			sound_events_n = 2,
			sound_events = {
				"pes_objective_stromdorf_hills_intro_a_01",
				"pes_objective_stromdorf_hills_intro_a_02",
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
				"pes_objective_stromdorf_hills_intro_a_01",
				"pes_objective_stromdorf_hills_intro_a_02",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				5.5862,
				4.6691,
			},
		},
		pes_objective_stromdorf_hills_seeing_ferry = {
			category = "level_talk",
			database = "empire_soldier_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pes_objective_stromdorf_hills_seeing_ferry_01",
				"pes_objective_stromdorf_hills_seeing_ferry_02",
				"pes_objective_stromdorf_hills_seeing_ferry_03",
				"pes_objective_stromdorf_hills_seeing_ferry_04",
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
				"pes_objective_stromdorf_hills_seeing_ferry_01",
				"pes_objective_stromdorf_hills_seeing_ferry_02",
				"pes_objective_stromdorf_hills_seeing_ferry_03",
				"pes_objective_stromdorf_hills_seeing_ferry_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				1.3303,
				3.5678,
				1.7537,
				2.4062,
			},
		},
		pes_objective_stromdorf_hills_seeing_stromdorf = {
			category = "level_talk",
			database = "empire_soldier_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pes_objective_stromdorf_hills_seeing_stromdorf_01",
				"pes_objective_stromdorf_hills_seeing_stromdorf_02",
				"pes_objective_stromdorf_hills_seeing_stromdorf_03",
				"pes_objective_stromdorf_hills_seeing_stromdorf_04",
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
				"pes_objective_stromdorf_hills_seeing_stromdorf_01",
				"pes_objective_stromdorf_hills_seeing_stromdorf_02",
				"pes_objective_stromdorf_hills_seeing_stromdorf_03",
				"pes_objective_stromdorf_hills_seeing_stromdorf_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				5.1205,
				6.4094,
				4.0000,
				3.4319,
			},
		},
		pes_objective_stromdorf_hills_get_to_stromdorf = {
			category = "level_talk",
			database = "empire_soldier_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pes_objective_stromdorf_hills_get_to_stromdorf_01",
				"pes_objective_stromdorf_hills_get_to_stromdorf_02",
				"pes_objective_stromdorf_hills_get_to_stromdorf_03",
				"pes_objective_stromdorf_hills_get_to_stromdorf_04",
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
				"pes_objective_stromdorf_hills_get_to_stromdorf_01",
				"pes_objective_stromdorf_hills_get_to_stromdorf_02",
				"pes_objective_stromdorf_hills_get_to_stromdorf_03",
				"pes_objective_stromdorf_hills_get_to_stromdorf_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				4.3351,
				3.7961,
				7.1173,
				5.7149,
			},
		},
		pes_objective_stromdorf_hills_weather_fog = {
			category = "level_talk",
			database = "empire_soldier_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pes_objective_stromdorf_hills_weather_fog_01",
				"pes_objective_stromdorf_hills_weather_fog_02",
				"pes_objective_stromdorf_hills_weather_fog_03",
				"pes_objective_stromdorf_hills_weather_fog_04",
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
				"pes_objective_stromdorf_hills_weather_fog_01",
				"pes_objective_stromdorf_hills_weather_fog_02",
				"pes_objective_stromdorf_hills_weather_fog_03",
				"pes_objective_stromdorf_hills_weather_fog_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				5.6517,
				6.7542,
				4.3562,
				4.5570,
			},
		},
		pes_objective_stromdorf_hills_the_message = {
			category = "level_talk",
			database = "empire_soldier_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pes_objective_stromdorf_hills_the_message_01",
				"pes_objective_stromdorf_hills_the_message_02",
				"pes_objective_stromdorf_hills_the_message_03",
				"pes_objective_stromdorf_hills_the_message_04",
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
				"pes_objective_stromdorf_hills_the_message_01",
				"pes_objective_stromdorf_hills_the_message_02",
				"pes_objective_stromdorf_hills_the_message_03",
				"pes_objective_stromdorf_hills_the_message_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				5.7061,
				9.5855,
				7.7873,
				9.5747,
			},
		},
		pes_objective_stromdorf_hills_search_the_tower = {
			category = "level_talk",
			database = "empire_soldier_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pes_objective_stromdorf_hills_search_the_tower_01",
				"pes_objective_stromdorf_hills_search_the_tower_02",
				"pes_objective_stromdorf_hills_search_the_tower_03",
				"pes_objective_stromdorf_hills_search_the_tower_04",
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
				"pes_objective_stromdorf_hills_search_the_tower_01",
				"pes_objective_stromdorf_hills_search_the_tower_02",
				"pes_objective_stromdorf_hills_search_the_tower_03",
				"pes_objective_stromdorf_hills_search_the_tower_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				3.1199,
				3.9829,
				3.7729,
				3.5496,
			},
		},
		pes_objective_stromdorf_hills_entering_pass = {
			category = "level_talk",
			database = "empire_soldier_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pes_objective_stromdorf_hills_entering_pass_01",
				"pes_objective_stromdorf_hills_entering_pass_02",
				"pes_objective_stromdorf_hills_entering_pass_03",
				"pes_objective_stromdorf_hills_entering_pass_04",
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
				"pes_objective_stromdorf_hills_entering_pass_01",
				"pes_objective_stromdorf_hills_entering_pass_02",
				"pes_objective_stromdorf_hills_entering_pass_03",
				"pes_objective_stromdorf_hills_entering_pass_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				2.1728,
				2.0990,
				2.1988,
				2.8224,
			},
		},
		pes_objective_stromdorf_hills_weather_drizzle = {
			category = "level_talk",
			database = "empire_soldier_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pes_objective_stromdorf_hills_weather_drizzle_01",
				"pes_objective_stromdorf_hills_weather_drizzle_02",
				"pes_objective_stromdorf_hills_weather_drizzle_03",
				"pes_objective_stromdorf_hills_weather_drizzle_04",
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
				"pes_objective_stromdorf_hills_weather_drizzle_01",
				"pes_objective_stromdorf_hills_weather_drizzle_02",
				"pes_objective_stromdorf_hills_weather_drizzle_03",
				"pes_objective_stromdorf_hills_weather_drizzle_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				3.2922,
				5.7475,
				3.6903,
				5.0399,
			},
		},
	})
end
