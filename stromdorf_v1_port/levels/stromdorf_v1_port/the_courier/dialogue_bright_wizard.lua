-- Vermintide 1's dialogues/generated/bright_wizard_stromdorf_hills.lua, with each line's length in seconds.
-- tools/port_sounds_and_lines.py writes this file.
return function ()
	define_rule({
		name = "pbw_objective_stromdorf_hills_find_the_courier",
		response = "pbw_objective_stromdorf_hills_find_the_courier",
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
		name = "pbw_objective_stromdorf_hills_tower_sighted",
		response = "pbw_objective_stromdorf_hills_tower_sighted",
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
		name = "pbw_objective_stromdorf_hills_arriving_at_tower",
		response = "pbw_objective_stromdorf_hills_arriving_at_tower",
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
		name = "pbw_objective_stromdorf_hills_search_the_tower",
		response = "pbw_objective_stromdorf_hills_search_the_tower",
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
		name = "pbw_objective_stromdorf_hills_top_of_the_tower",
		response = "pbw_objective_stromdorf_hills_top_of_the_tower",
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
				"time_since_objective_stromdorf_hills_top_of_the_tower",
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
		name = "pbw_objective_stromdorf_hills_the_message",
		response = "pbw_objective_stromdorf_hills_the_message",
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
		name = "pbw_objective_stromdorf_hills_get_to_stromdorf",
		response = "pbw_objective_stromdorf_hills_get_to_stromdorf",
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
		name = "pbw_objective_stromdorf_hills_tower_ramp",
		response = "pbw_objective_stromdorf_hills_tower_ramp",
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
		name = "pbw_objective_stromdorf_hills_seeing_garden_of_morr",
		response = "pbw_objective_stromdorf_hills_seeing_garden_of_morr",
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
		name = "pbw_objective_stromdorf_hills_passing_garden_of_morr",
		response = "pbw_objective_stromdorf_hills_passing_garden_of_morr",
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
		name = "pbw_objective_stromdorf_hills_entering_garden_of_morr",
		response = "pbw_objective_stromdorf_hills_entering_garden_of_morr",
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
		name = "pbw_objective_stromdorf_hills_embalming_chamber_garden_of_morr",
		response = "pbw_objective_stromdorf_hills_embalming_chamber_garden_of_morr",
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
		name = "pbw_objective_stromdorf_hills_dark_tunnel_garden_of_morr",
		response = "pbw_objective_stromdorf_hills_dark_tunnel_garden_of_morr",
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
		name = "pbw_objective_stromdorf_hills_exiting_garden_of_morr",
		response = "pbw_objective_stromdorf_hills_exiting_garden_of_morr",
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
		name = "pbw_objective_stromdorf_hills_seeing_stromdorf",
		response = "pbw_objective_stromdorf_hills_seeing_stromdorf",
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
		name = "pbw_objective_stromdorf_hills_weather_drizzle",
		response = "pbw_objective_stromdorf_hills_weather_drizzle",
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
		name = "pbw_objective_stromdorf_hills_weather_fog",
		response = "pbw_objective_stromdorf_hills_weather_fog",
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
		name = "pbw_objective_stromdorf_hills_weather_rain",
		response = "pbw_objective_stromdorf_hills_weather_rain",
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
		name = "pbw_objective_stromdorf_hills_seeing_ferry",
		response = "pbw_objective_stromdorf_hills_seeing_ferry",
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
		name = "pbw_objective_stromdorf_hills_intro_a",
		response = "pbw_objective_stromdorf_hills_intro_a",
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
		name = "pbw_objective_stromdorf_hills_intro_b",
		response = "pbw_objective_stromdorf_hills_intro_b",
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
				"bright_wizard"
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
		name = "pbw_objective_stromdorf_hills_intro_c",
		response = "pbw_objective_stromdorf_hills_intro_c",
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
				"bright_wizard"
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
		name = "pbw_objective_stromdorf_hills_grave_tomb",
		response = "pbw_objective_stromdorf_hills_grave_tomb",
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
		pbw_objective_stromdorf_hills_top_of_the_tower = {
			category = "level_talk",
			database = "bright_wizard_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pbw_objective_stromdorf_hills_top_of_the_tower_01",
				"pbw_objective_stromdorf_hills_top_of_the_tower_02",
				"pbw_objective_stromdorf_hills_top_of_the_tower_03",
				"pbw_objective_stromdorf_hills_top_of_the_tower_04",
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
				"pbw_objective_stromdorf_hills_top_of_the_tower_01",
				"pbw_objective_stromdorf_hills_top_of_the_tower_02",
				"pbw_objective_stromdorf_hills_top_of_the_tower_03",
				"pbw_objective_stromdorf_hills_top_of_the_tower_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				3.4386,
				3.9906,
				2.8406,
				3.7863,
			},
		},
		pbw_objective_stromdorf_hills_weather_rain = {
			category = "level_talk",
			database = "bright_wizard_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pbw_objective_stromdorf_hills_weather_rain_01",
				"pbw_objective_stromdorf_hills_weather_rain_02",
				"pbw_objective_stromdorf_hills_weather_rain_03",
				"pbw_objective_stromdorf_hills_weather_rain_04",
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
				"pbw_objective_stromdorf_hills_weather_rain_01",
				"pbw_objective_stromdorf_hills_weather_rain_02",
				"pbw_objective_stromdorf_hills_weather_rain_03",
				"pbw_objective_stromdorf_hills_weather_rain_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				4.2905,
				6.7369,
				3.9694,
				5.6013,
			},
		},
		pbw_objective_stromdorf_hills_exiting_garden_of_morr = {
			category = "level_talk",
			database = "bright_wizard_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pbw_objective_stromdorf_hills_exiting_garden_of_morr_01",
				"pbw_objective_stromdorf_hills_exiting_garden_of_morr_02",
				"pbw_objective_stromdorf_hills_exiting_garden_of_morr_03",
				"pbw_objective_stromdorf_hills_exiting_garden_of_morr_04",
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
				"pbw_objective_stromdorf_hills_exiting_garden_of_morr_01",
				"pbw_objective_stromdorf_hills_exiting_garden_of_morr_02",
				"pbw_objective_stromdorf_hills_exiting_garden_of_morr_03",
				"pbw_objective_stromdorf_hills_exiting_garden_of_morr_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				2.2733,
				3.9240,
				1.5849,
				4.6377,
			},
		},
		pbw_objective_stromdorf_hills_passing_garden_of_morr = {
			category = "level_talk",
			database = "bright_wizard_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pbw_objective_stromdorf_hills_passing_garden_of_morr_01",
				"pbw_objective_stromdorf_hills_passing_garden_of_morr_02",
				"pbw_objective_stromdorf_hills_passing_garden_of_morr_03",
				"pbw_objective_stromdorf_hills_passing_garden_of_morr_04",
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
				"pbw_objective_stromdorf_hills_passing_garden_of_morr_01",
				"pbw_objective_stromdorf_hills_passing_garden_of_morr_02",
				"pbw_objective_stromdorf_hills_passing_garden_of_morr_03",
				"pbw_objective_stromdorf_hills_passing_garden_of_morr_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				4.4589,
				3.7273,
				6.3044,
				5.3196,
			},
		},
		pbw_objective_stromdorf_hills_find_the_courier = {
			category = "level_talk",
			database = "bright_wizard_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pbw_objective_stromdorf_hills_find_the_courier_01",
				"pbw_objective_stromdorf_hills_find_the_courier_02",
				"pbw_objective_stromdorf_hills_find_the_courier_03",
				"pbw_objective_stromdorf_hills_find_the_courier_04",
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
				"pbw_objective_stromdorf_hills_find_the_courier_01",
				"pbw_objective_stromdorf_hills_find_the_courier_02",
				"pbw_objective_stromdorf_hills_find_the_courier_03",
				"pbw_objective_stromdorf_hills_find_the_courier_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				2.0500,
				2.7186,
				4.7676,
				4.3914,
			},
		},
		pbw_objective_stromdorf_hills_embalming_chamber_garden_of_morr = {
			category = "level_talk",
			database = "bright_wizard_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pbw_objective_stromdorf_hills_embalming_chamber_garden_of_morr_01",
				"pbw_objective_stromdorf_hills_embalming_chamber_garden_of_morr_02",
				"pbw_objective_stromdorf_hills_embalming_chamber_garden_of_morr_03",
				"pbw_objective_stromdorf_hills_embalming_chamber_garden_of_morr_04",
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
				"pbw_objective_stromdorf_hills_embalming_chamber_garden_of_morr_01",
				"pbw_objective_stromdorf_hills_embalming_chamber_garden_of_morr_02",
				"pbw_objective_stromdorf_hills_embalming_chamber_garden_of_morr_03",
				"pbw_objective_stromdorf_hills_embalming_chamber_garden_of_morr_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				7.6344,
				2.8274,
				2.8785,
				2.5838,
			},
		},
		pbw_objective_stromdorf_hills_weather_drizzle = {
			category = "level_talk",
			database = "bright_wizard_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pbw_objective_stromdorf_hills_weather_drizzle_01",
				"pbw_objective_stromdorf_hills_weather_drizzle_02",
				"pbw_objective_stromdorf_hills_weather_drizzle_03",
				"pbw_objective_stromdorf_hills_weather_drizzle_04",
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
				"pbw_objective_stromdorf_hills_weather_drizzle_01",
				"pbw_objective_stromdorf_hills_weather_drizzle_02",
				"pbw_objective_stromdorf_hills_weather_drizzle_03",
				"pbw_objective_stromdorf_hills_weather_drizzle_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				3.9463,
				3.9232,
				4.5565,
				4.7254,
			},
		},
		pbw_objective_stromdorf_hills_seeing_stromdorf = {
			category = "level_talk",
			database = "bright_wizard_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pbw_objective_stromdorf_hills_seeing_stromdorf_01",
				"pbw_objective_stromdorf_hills_seeing_stromdorf_02",
				"pbw_objective_stromdorf_hills_seeing_stromdorf_03",
				"pbw_objective_stromdorf_hills_seeing_stromdorf_04",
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
				"pbw_objective_stromdorf_hills_seeing_stromdorf_01",
				"pbw_objective_stromdorf_hills_seeing_stromdorf_02",
				"pbw_objective_stromdorf_hills_seeing_stromdorf_03",
				"pbw_objective_stromdorf_hills_seeing_stromdorf_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				5.0239,
				3.8313,
				1.9578,
				4.9654,
			},
		},
		pbw_objective_stromdorf_hills_arriving_at_tower = {
			category = "level_talk",
			database = "bright_wizard_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pbw_objective_stromdorf_hills_arriving_at_tower_01",
				"pbw_objective_stromdorf_hills_arriving_at_tower_02",
				"pbw_objective_stromdorf_hills_arriving_at_tower_03",
				"pbw_objective_stromdorf_hills_arriving_at_tower_04",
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
				"pbw_objective_stromdorf_hills_arriving_at_tower_01",
				"pbw_objective_stromdorf_hills_arriving_at_tower_02",
				"pbw_objective_stromdorf_hills_arriving_at_tower_03",
				"pbw_objective_stromdorf_hills_arriving_at_tower_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				2.9198,
				3.0835,
				5.2287,
				3.2437,
			},
		},
		pbw_objective_stromdorf_hills_tower_ramp = {
			category = "level_talk",
			database = "bright_wizard_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pbw_objective_stromdorf_hills_tower_ramp_01",
				"pbw_objective_stromdorf_hills_tower_ramp_02",
				"pbw_objective_stromdorf_hills_tower_ramp_03",
				"pbw_objective_stromdorf_hills_tower_ramp_04",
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
				"pbw_objective_stromdorf_hills_tower_ramp_01",
				"pbw_objective_stromdorf_hills_tower_ramp_02",
				"pbw_objective_stromdorf_hills_tower_ramp_03",
				"pbw_objective_stromdorf_hills_tower_ramp_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				2.2011,
				2.3640,
				2.9914,
				1.4822,
			},
		},
		pbw_objective_stromdorf_hills_search_the_tower = {
			category = "level_talk",
			database = "bright_wizard_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pbw_objective_stromdorf_hills_search_the_tower_01",
				"pbw_objective_stromdorf_hills_search_the_tower_02",
				"pbw_objective_stromdorf_hills_search_the_tower_03",
				"pbw_objective_stromdorf_hills_search_the_tower_04",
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
				"pbw_objective_stromdorf_hills_search_the_tower_01",
				"pbw_objective_stromdorf_hills_search_the_tower_02",
				"pbw_objective_stromdorf_hills_search_the_tower_03",
				"pbw_objective_stromdorf_hills_search_the_tower_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				2.6544,
				3.2129,
				2.7101,
				2.3496,
			},
		},
		pbw_objective_stromdorf_hills_seeing_garden_of_morr = {
			category = "level_talk",
			database = "bright_wizard_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pbw_objective_stromdorf_hills_seeing_garden_of_morr_01",
				"pbw_objective_stromdorf_hills_seeing_garden_of_morr_02",
				"pbw_objective_stromdorf_hills_seeing_garden_of_morr_03",
				"pbw_objective_stromdorf_hills_seeing_garden_of_morr_04",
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
				"pbw_objective_stromdorf_hills_seeing_garden_of_morr_01",
				"pbw_objective_stromdorf_hills_seeing_garden_of_morr_02",
				"pbw_objective_stromdorf_hills_seeing_garden_of_morr_03",
				"pbw_objective_stromdorf_hills_seeing_garden_of_morr_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				4.6498,
				2.0742,
				2.4645,
				5.5344,
			},
		},
		pbw_objective_stromdorf_hills_get_to_stromdorf = {
			category = "level_talk",
			database = "bright_wizard_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pbw_objective_stromdorf_hills_get_to_stromdorf_01",
				"pbw_objective_stromdorf_hills_get_to_stromdorf_02",
				"pbw_objective_stromdorf_hills_get_to_stromdorf_03",
				"pbw_objective_stromdorf_hills_get_to_stromdorf_04",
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
				"pbw_objective_stromdorf_hills_get_to_stromdorf_01",
				"pbw_objective_stromdorf_hills_get_to_stromdorf_02",
				"pbw_objective_stromdorf_hills_get_to_stromdorf_03",
				"pbw_objective_stromdorf_hills_get_to_stromdorf_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				2.2767,
				3.4249,
				3.5856,
				4.0548,
			},
		},
		pbw_objective_stromdorf_hills_grave_tomb = {
			category = "player_feedback",
			database = "bright_wizard_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pbw_objective_stromdorf_hills_grave_tomb_01",
				"pbw_objective_stromdorf_hills_grave_tomb_02",
				"pbw_objective_stromdorf_hills_grave_tomb_03",
				"pbw_objective_stromdorf_hills_grave_tomb_04",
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
				"pbw_objective_stromdorf_hills_grave_tomb_01",
				"pbw_objective_stromdorf_hills_grave_tomb_02",
				"pbw_objective_stromdorf_hills_grave_tomb_03",
				"pbw_objective_stromdorf_hills_grave_tomb_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				2.2556,
				1.8130,
				2.5589,
				3.5067,
			},
		},
		pbw_objective_stromdorf_hills_entering_garden_of_morr = {
			category = "level_talk",
			database = "bright_wizard_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pbw_objective_stromdorf_hills_entering_garden_of_morr_01",
				"pbw_objective_stromdorf_hills_entering_garden_of_morr_02",
				"pbw_objective_stromdorf_hills_entering_garden_of_morr_03",
				"pbw_objective_stromdorf_hills_entering_garden_of_morr_04",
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
				"pbw_objective_stromdorf_hills_entering_garden_of_morr_01",
				"pbw_objective_stromdorf_hills_entering_garden_of_morr_02",
				"pbw_objective_stromdorf_hills_entering_garden_of_morr_03",
				"pbw_objective_stromdorf_hills_entering_garden_of_morr_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				4.0475,
				3.6610,
				4.7246,
				3.9185,
			},
		},
		pbw_objective_stromdorf_hills_dark_tunnel_garden_of_morr = {
			category = "level_talk",
			database = "bright_wizard_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pbw_objective_stromdorf_hills_dark_tunnel_garden_of_morr_01",
				"pbw_objective_stromdorf_hills_dark_tunnel_garden_of_morr_02",
				"pbw_objective_stromdorf_hills_dark_tunnel_garden_of_morr_03",
				"pbw_objective_stromdorf_hills_dark_tunnel_garden_of_morr_04",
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
				"pbw_objective_stromdorf_hills_dark_tunnel_garden_of_morr_01",
				"pbw_objective_stromdorf_hills_dark_tunnel_garden_of_morr_02",
				"pbw_objective_stromdorf_hills_dark_tunnel_garden_of_morr_03",
				"pbw_objective_stromdorf_hills_dark_tunnel_garden_of_morr_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				2.9588,
				1.6951,
				3.5988,
				2.3087,
			},
		},
		pbw_objective_stromdorf_hills_tower_sighted = {
			category = "level_talk",
			database = "bright_wizard_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pbw_objective_stromdorf_hills_tower_sighted_01",
				"pbw_objective_stromdorf_hills_tower_sighted_02",
				"pbw_objective_stromdorf_hills_tower_sighted_03",
				"pbw_objective_stromdorf_hills_tower_sighted_04",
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
				"pbw_objective_stromdorf_hills_tower_sighted_01",
				"pbw_objective_stromdorf_hills_tower_sighted_02",
				"pbw_objective_stromdorf_hills_tower_sighted_03",
				"pbw_objective_stromdorf_hills_tower_sighted_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				3.5783,
				4.1056,
				1.4013,
				4.5927,
			},
		},
		pbw_objective_stromdorf_hills_intro_b = {
			category = "level_talk",
			database = "bright_wizard_stromdorf_hills",
			sound_events_n = 2,
			sound_events = {
				"pbw_objective_stromdorf_hills_intro_b_01",
				"pbw_objective_stromdorf_hills_intro_b_02",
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
				"pbw_objective_stromdorf_hills_intro_b_01",
				"pbw_objective_stromdorf_hills_intro_b_02",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				4.6893,
				5.0609,
			},
		},
		pbw_objective_stromdorf_hills_intro_a = {
			category = "level_talk",
			database = "bright_wizard_stromdorf_hills",
			sound_events_n = 2,
			sound_events = {
				"pbw_objective_stromdorf_hills_intro_a_01",
				"pbw_objective_stromdorf_hills_intro_a_02",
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
				"pbw_objective_stromdorf_hills_intro_a_01",
				"pbw_objective_stromdorf_hills_intro_a_02",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				3.7820,
				3.7543,
			},
		},
		pbw_objective_stromdorf_hills_seeing_ferry = {
			category = "level_talk",
			database = "bright_wizard_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pbw_objective_stromdorf_hills_seeing_ferry_01",
				"pbw_objective_stromdorf_hills_seeing_ferry_02",
				"pbw_objective_stromdorf_hills_seeing_ferry_03",
				"pbw_objective_stromdorf_hills_seeing_ferry_04",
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
				"pbw_objective_stromdorf_hills_seeing_ferry_01",
				"pbw_objective_stromdorf_hills_seeing_ferry_02",
				"pbw_objective_stromdorf_hills_seeing_ferry_03",
				"pbw_objective_stromdorf_hills_seeing_ferry_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				2.8566,
				3.4179,
				0.8552,
				3.0769,
			},
		},
		pbw_objective_stromdorf_hills_weather_fog = {
			category = "level_talk",
			database = "bright_wizard_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pbw_objective_stromdorf_hills_weather_fog_01",
				"pbw_objective_stromdorf_hills_weather_fog_02",
				"pbw_objective_stromdorf_hills_weather_fog_03",
				"pbw_objective_stromdorf_hills_weather_fog_04",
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
				"pbw_objective_stromdorf_hills_weather_fog_01",
				"pbw_objective_stromdorf_hills_weather_fog_02",
				"pbw_objective_stromdorf_hills_weather_fog_03",
				"pbw_objective_stromdorf_hills_weather_fog_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				2.6739,
				5.7914,
				4.5880,
				3.5162,
			},
		},
		pbw_objective_stromdorf_hills_intro_c = {
			category = "level_talk",
			database = "bright_wizard_stromdorf_hills",
			sound_events_n = 2,
			sound_events = {
				"pbw_objective_stromdorf_hills_intro_c_01",
				"pbw_objective_stromdorf_hills_intro_c_02",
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
				"pbw_objective_stromdorf_hills_intro_c_01",
				"pbw_objective_stromdorf_hills_intro_c_02",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				4.2827,
				3.9598,
			},
		},
		pbw_objective_stromdorf_hills_the_message = {
			category = "level_talk",
			database = "bright_wizard_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pbw_objective_stromdorf_hills_the_message_01",
				"pbw_objective_stromdorf_hills_the_message_02",
				"pbw_objective_stromdorf_hills_the_message_03",
				"pbw_objective_stromdorf_hills_the_message_04",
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
				"pbw_objective_stromdorf_hills_the_message_01",
				"pbw_objective_stromdorf_hills_the_message_02",
				"pbw_objective_stromdorf_hills_the_message_03",
				"pbw_objective_stromdorf_hills_the_message_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				6.0117,
				8.5187,
				7.4502,
				6.5026,
			},
		},
	})
end
