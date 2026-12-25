-- Vermintide 1's dialogues/generated/wood_elf_stromdorf_hills.lua, with each line's length in seconds.
-- tools/port_sounds_and_lines.py writes this file.
return function ()
	define_rule({
		name = "pwe_objective_stromdorf_hills_find_the_courier",
		response = "pwe_objective_stromdorf_hills_find_the_courier",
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
		name = "pwe_objective_stromdorf_hills_tower_sighted",
		response = "pwe_objective_stromdorf_hills_tower_sighted",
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
		name = "pwe_objective_stromdorf_hills_arriving_at_tower",
		response = "pwe_objective_stromdorf_hills_arriving_at_tower",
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
		name = "pwe_objective_stromdorf_hills_search_the_tower",
		response = "pwe_objective_stromdorf_hills_search_the_tower",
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
		name = "pwe_objective_stromdorf_hills_top_of_the_tower",
		response = "pwe_objective_stromdorf_hills_top_of_the_tower",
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
		name = "pwe_objective_stromdorf_hills_the_message",
		response = "pwe_objective_stromdorf_hills_the_message",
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
		name = "pwe_objective_stromdorf_hills_get_to_stromdorf",
		response = "pwe_objective_stromdorf_hills_get_to_stromdorf",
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
		name = "pwe_objective_stromdorf_hills_tower_ramp",
		response = "pwe_objective_stromdorf_hills_tower_ramp",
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
		name = "pwe_objective_stromdorf_hills_seeing_garden_of_morr",
		response = "pwe_objective_stromdorf_hills_seeing_garden_of_morr",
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
		name = "pwe_objective_stromdorf_hills_passing_garden_of_morr",
		response = "pwe_objective_stromdorf_hills_passing_garden_of_morr",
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
		name = "pwe_objective_stromdorf_hills_entering_garden_of_morr",
		response = "pwe_objective_stromdorf_hills_entering_garden_of_morr",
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
		name = "pwe_objective_stromdorf_hills_grave_tomb",
		response = "pwe_objective_stromdorf_hills_grave_tomb",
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
				"time_since_objective_stromdorf_hills_grave_tomb",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_objective_stromdorf_hills_grave_tomb",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pwe_objective_stromdorf_hills_exiting_garden_of_morr",
		response = "pwe_objective_stromdorf_hills_exiting_garden_of_morr",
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
		name = "pwe_objective_stromdorf_hills_dark_tunnel_garden_of_morr",
		response = "pwe_objective_stromdorf_hills_dark_tunnel_garden_of_morr",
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
		name = "pwe_objective_stromdorf_hills_seeing_stromdorf",
		response = "pwe_objective_stromdorf_hills_seeing_stromdorf",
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
		name = "pwe_objective_stromdorf_hills_weather_drizzle",
		response = "pwe_objective_stromdorf_hills_weather_drizzle",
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
		name = "pwe_objective_stromdorf_hills_weather_fog",
		response = "pwe_objective_stromdorf_hills_weather_fog",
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
		name = "pwe_objective_stromdorf_hills_weather_rain",
		response = "pwe_objective_stromdorf_hills_weather_rain",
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
		name = "pwe_objective_stromdorf_hills_seeing_ferry",
		response = "pwe_objective_stromdorf_hills_seeing_ferry",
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
		name = "pwe_objective_stromdorf_hills_intro_a",
		response = "pwe_objective_stromdorf_hills_intro_a",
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
		name = "pwe_objective_stromdorf_hills_intro_b",
		response = "pwe_objective_stromdorf_hills_intro_b",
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
				"wood_elf"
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
		name = "pwe_objective_stromdorf_hills_intro_c",
		response = "pwe_objective_stromdorf_hills_intro_c",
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
				"wood_elf"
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
	add_dialogues({
		pwe_objective_stromdorf_hills_the_message = {
			category = "level_talk",
			database = "wood_elf_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pwe_objective_stromdorf_hills_the_message_01",
				"pwe_objective_stromdorf_hills_the_message_02",
				"pwe_objective_stromdorf_hills_the_message_03",
				"pwe_objective_stromdorf_hills_the_message_04",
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
				"pwe_objective_stromdorf_hills_the_message_01",
				"pwe_objective_stromdorf_hills_the_message_02",
				"pwe_objective_stromdorf_hills_the_message_03",
				"pwe_objective_stromdorf_hills_the_message_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				6.2735,
				7.1688,
				7.8868,
				12.2610,
			},
		},
		pwe_objective_stromdorf_hills_seeing_garden_of_morr = {
			category = "level_talk",
			database = "wood_elf_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pwe_objective_stromdorf_hills_seeing_garden_of_morr_01",
				"pwe_objective_stromdorf_hills_seeing_garden_of_morr_02",
				"pwe_objective_stromdorf_hills_seeing_garden_of_morr_03",
				"pwe_objective_stromdorf_hills_seeing_garden_of_morr_04",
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
				"pwe_objective_stromdorf_hills_seeing_garden_of_morr_01",
				"pwe_objective_stromdorf_hills_seeing_garden_of_morr_02",
				"pwe_objective_stromdorf_hills_seeing_garden_of_morr_03",
				"pwe_objective_stromdorf_hills_seeing_garden_of_morr_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				2.3166,
				2.3796,
				2.1088,
				2.7489,
			},
		},
		pwe_objective_stromdorf_hills_entering_garden_of_morr = {
			category = "level_talk",
			database = "wood_elf_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pwe_objective_stromdorf_hills_entering_garden_of_morr_01",
				"pwe_objective_stromdorf_hills_entering_garden_of_morr_02",
				"pwe_objective_stromdorf_hills_entering_garden_of_morr_03",
				"pwe_objective_stromdorf_hills_entering_garden_of_morr_04",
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
				"pwe_objective_stromdorf_hills_entering_garden_of_morr_01",
				"pwe_objective_stromdorf_hills_entering_garden_of_morr_02",
				"pwe_objective_stromdorf_hills_entering_garden_of_morr_03",
				"pwe_objective_stromdorf_hills_entering_garden_of_morr_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				2.8231,
				2.2244,
				3.3155,
				5.2931,
			},
		},
		pwe_objective_stromdorf_hills_get_to_stromdorf = {
			category = "level_talk",
			database = "wood_elf_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pwe_objective_stromdorf_hills_get_to_stromdorf_01",
				"pwe_objective_stromdorf_hills_get_to_stromdorf_02",
				"pwe_objective_stromdorf_hills_get_to_stromdorf_03",
				"pwe_objective_stromdorf_hills_get_to_stromdorf_04",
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
				"pwe_objective_stromdorf_hills_get_to_stromdorf_01",
				"pwe_objective_stromdorf_hills_get_to_stromdorf_02",
				"pwe_objective_stromdorf_hills_get_to_stromdorf_03",
				"pwe_objective_stromdorf_hills_get_to_stromdorf_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				2.8727,
				4.9943,
				4.9007,
				3.3527,
			},
		},
		pwe_objective_stromdorf_hills_seeing_ferry = {
			category = "level_talk",
			database = "wood_elf_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pwe_objective_stromdorf_hills_seeing_ferry_01",
				"pwe_objective_stromdorf_hills_seeing_ferry_02",
				"pwe_objective_stromdorf_hills_seeing_ferry_03",
				"pwe_objective_stromdorf_hills_seeing_ferry_04",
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
				"pwe_objective_stromdorf_hills_seeing_ferry_01",
				"pwe_objective_stromdorf_hills_seeing_ferry_02",
				"pwe_objective_stromdorf_hills_seeing_ferry_03",
				"pwe_objective_stromdorf_hills_seeing_ferry_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				1.6335,
				4.4195,
				2.2379,
				1.7953,
			},
		},
		pwe_objective_stromdorf_hills_search_the_tower = {
			category = "level_talk",
			database = "wood_elf_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pwe_objective_stromdorf_hills_search_the_tower_01",
				"pwe_objective_stromdorf_hills_search_the_tower_02",
				"pwe_objective_stromdorf_hills_search_the_tower_03",
				"pwe_objective_stromdorf_hills_search_the_tower_04",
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
				"pwe_objective_stromdorf_hills_search_the_tower_01",
				"pwe_objective_stromdorf_hills_search_the_tower_02",
				"pwe_objective_stromdorf_hills_search_the_tower_03",
				"pwe_objective_stromdorf_hills_search_the_tower_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				3.7797,
				2.8997,
				6.7492,
				3.9550,
			},
		},
		pwe_objective_stromdorf_hills_dark_tunnel_garden_of_morr = {
			category = "level_talk",
			database = "wood_elf_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pwe_objective_stromdorf_hills_dark_tunnel_garden_of_morr_01",
				"pwe_objective_stromdorf_hills_dark_tunnel_garden_of_morr_02",
				"pwe_objective_stromdorf_hills_dark_tunnel_garden_of_morr_03",
				"pwe_objective_stromdorf_hills_dark_tunnel_garden_of_morr_04",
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
				"pwe_objective_stromdorf_hills_dark_tunnel_garden_of_morr_01",
				"pwe_objective_stromdorf_hills_dark_tunnel_garden_of_morr_02",
				"pwe_objective_stromdorf_hills_dark_tunnel_garden_of_morr_03",
				"pwe_objective_stromdorf_hills_dark_tunnel_garden_of_morr_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				2.7779,
				3.1947,
				3.4911,
				4.7151,
			},
		},
		pwe_objective_stromdorf_hills_intro_c = {
			category = "level_talk",
			database = "wood_elf_stromdorf_hills",
			sound_events_n = 2,
			sound_events = {
				"pwe_objective_stromdorf_hills_intro_c_01",
				"pwe_objective_stromdorf_hills_intro_c_02",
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
				"pwe_objective_stromdorf_hills_intro_c_01",
				"pwe_objective_stromdorf_hills_intro_c_02",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				4.5668,
				2.3564,
			},
		},
		pwe_objective_stromdorf_hills_seeing_stromdorf = {
			category = "level_talk",
			database = "wood_elf_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pwe_objective_stromdorf_hills_seeing_stromdorf_01",
				"pwe_objective_stromdorf_hills_seeing_stromdorf_02",
				"pwe_objective_stromdorf_hills_seeing_stromdorf_03",
				"pwe_objective_stromdorf_hills_seeing_stromdorf_04",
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
				"pwe_objective_stromdorf_hills_seeing_stromdorf_01",
				"pwe_objective_stromdorf_hills_seeing_stromdorf_02",
				"pwe_objective_stromdorf_hills_seeing_stromdorf_03",
				"pwe_objective_stromdorf_hills_seeing_stromdorf_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				2.5269,
				2.3027,
				1.3779,
				5.0218,
			},
		},
		pwe_objective_stromdorf_hills_intro_b = {
			category = "level_talk",
			database = "wood_elf_stromdorf_hills",
			sound_events_n = 2,
			sound_events = {
				"pwe_objective_stromdorf_hills_intro_b_01",
				"pwe_objective_stromdorf_hills_intro_b_02",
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
				"pwe_objective_stromdorf_hills_intro_b_01",
				"pwe_objective_stromdorf_hills_intro_b_02",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				5.5016,
				3.7827,
			},
		},
		pwe_objective_stromdorf_hills_tower_sighted = {
			category = "level_talk",
			database = "wood_elf_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pwe_objective_stromdorf_hills_tower_sighted_01",
				"pwe_objective_stromdorf_hills_tower_sighted_02",
				"pwe_objective_stromdorf_hills_tower_sighted_03",
				"pwe_objective_stromdorf_hills_tower_sighted_04",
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
				"pwe_objective_stromdorf_hills_tower_sighted_01",
				"pwe_objective_stromdorf_hills_tower_sighted_02",
				"pwe_objective_stromdorf_hills_tower_sighted_03",
				"pwe_objective_stromdorf_hills_tower_sighted_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				4.2056,
				1.6911,
				5.2163,
				2.6462,
			},
		},
		pwe_objective_stromdorf_hills_top_of_the_tower = {
			category = "level_talk",
			database = "wood_elf_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pwe_objective_stromdorf_hills_top_of_the_tower_01",
				"pwe_objective_stromdorf_hills_top_of_the_tower_02",
				"pwe_objective_stromdorf_hills_top_of_the_tower_03",
				"pwe_objective_stromdorf_hills_top_of_the_tower_04",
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
				"pwe_objective_stromdorf_hills_top_of_the_tower_01",
				"pwe_objective_stromdorf_hills_top_of_the_tower_02",
				"pwe_objective_stromdorf_hills_top_of_the_tower_03",
				"pwe_objective_stromdorf_hills_top_of_the_tower_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				3.0048,
				4.6022,
				2.4539,
				2.6499,
			},
		},
		pwe_objective_stromdorf_hills_intro_a = {
			category = "level_talk",
			database = "wood_elf_stromdorf_hills",
			sound_events_n = 2,
			sound_events = {
				"pwe_objective_stromdorf_hills_intro_a_01",
				"pwe_objective_stromdorf_hills_intro_a_02",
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
				"pwe_objective_stromdorf_hills_intro_a_01",
				"pwe_objective_stromdorf_hills_intro_a_02",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				5.8214,
				4.0836,
			},
		},
		pwe_objective_stromdorf_hills_weather_rain = {
			category = "level_talk",
			database = "wood_elf_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pwe_objective_stromdorf_hills_weather_rain_01",
				"pwe_objective_stromdorf_hills_weather_rain_02",
				"pwe_objective_stromdorf_hills_weather_rain_03",
				"pwe_objective_stromdorf_hills_weather_rain_04",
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
				"pwe_objective_stromdorf_hills_weather_rain_01",
				"pwe_objective_stromdorf_hills_weather_rain_02",
				"pwe_objective_stromdorf_hills_weather_rain_03",
				"pwe_objective_stromdorf_hills_weather_rain_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				7.0841,
				7.8957,
				7.1286,
				5.5971,
			},
		},
		pwe_objective_stromdorf_hills_weather_fog = {
			category = "level_talk",
			database = "wood_elf_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pwe_objective_stromdorf_hills_weather_fog_01",
				"pwe_objective_stromdorf_hills_weather_fog_02",
				"pwe_objective_stromdorf_hills_weather_fog_03",
				"pwe_objective_stromdorf_hills_weather_fog_04",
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
				"pwe_objective_stromdorf_hills_weather_fog_01",
				"pwe_objective_stromdorf_hills_weather_fog_02",
				"pwe_objective_stromdorf_hills_weather_fog_03",
				"pwe_objective_stromdorf_hills_weather_fog_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				3.8299,
				5.1820,
				4.2539,
				3.7855,
			},
		},
		pwe_objective_stromdorf_hills_weather_drizzle = {
			category = "level_talk",
			database = "wood_elf_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pwe_objective_stromdorf_hills_weather_drizzle_01",
				"pwe_objective_stromdorf_hills_weather_drizzle_02",
				"pwe_objective_stromdorf_hills_weather_drizzle_03",
				"pwe_objective_stromdorf_hills_weather_drizzle_04",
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
				"pwe_objective_stromdorf_hills_weather_drizzle_01",
				"pwe_objective_stromdorf_hills_weather_drizzle_02",
				"pwe_objective_stromdorf_hills_weather_drizzle_03",
				"pwe_objective_stromdorf_hills_weather_drizzle_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				5.5998,
				1.9158,
				5.8950,
				3.4748,
			},
		},
		pwe_objective_stromdorf_hills_exiting_garden_of_morr = {
			category = "level_talk",
			database = "wood_elf_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pwe_objective_stromdorf_hills_exiting_garden_of_morr_01",
				"pwe_objective_stromdorf_hills_exiting_garden_of_morr_02",
				"pwe_objective_stromdorf_hills_exiting_garden_of_morr_03",
				"pwe_objective_stromdorf_hills_exiting_garden_of_morr_04",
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
				"pwe_objective_stromdorf_hills_exiting_garden_of_morr_01",
				"pwe_objective_stromdorf_hills_exiting_garden_of_morr_02",
				"pwe_objective_stromdorf_hills_exiting_garden_of_morr_03",
				"pwe_objective_stromdorf_hills_exiting_garden_of_morr_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				2.4802,
				1.6503,
				1.6598,
				2.0407,
			},
		},
		pwe_objective_stromdorf_hills_tower_ramp = {
			category = "level_talk",
			database = "wood_elf_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pwe_objective_stromdorf_hills_tower_ramp_01",
				"pwe_objective_stromdorf_hills_tower_ramp_02",
				"pwe_objective_stromdorf_hills_tower_ramp_03",
				"pwe_objective_stromdorf_hills_tower_ramp_04",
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
				"pwe_objective_stromdorf_hills_tower_ramp_01",
				"pwe_objective_stromdorf_hills_tower_ramp_02",
				"pwe_objective_stromdorf_hills_tower_ramp_03",
				"pwe_objective_stromdorf_hills_tower_ramp_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				1.6426,
				1.0467,
				1.3100,
				1.7526,
			},
		},
		pwe_objective_stromdorf_hills_grave_tomb = {
			category = "level_talk",
			database = "wood_elf_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pwe_objective_stromdorf_hills_grave_tomb_01",
				"pwe_objective_stromdorf_hills_grave_tomb_02",
				"pwe_objective_stromdorf_hills_grave_tomb_03",
				"pwe_objective_stromdorf_hills_grave_tomb_04",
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
				"pwe_objective_stromdorf_hills_grave_tomb_01",
				"pwe_objective_stromdorf_hills_grave_tomb_02",
				"pwe_objective_stromdorf_hills_grave_tomb_03",
				"pwe_objective_stromdorf_hills_grave_tomb_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				3.3440,
				1.7964,
				2.4305,
				2.1967,
			},
		},
		pwe_objective_stromdorf_hills_find_the_courier = {
			category = "level_talk",
			database = "wood_elf_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pwe_objective_stromdorf_hills_find_the_courier_01",
				"pwe_objective_stromdorf_hills_find_the_courier_02",
				"pwe_objective_stromdorf_hills_find_the_courier_03",
				"pwe_objective_stromdorf_hills_find_the_courier_04",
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
				"pwe_objective_stromdorf_hills_find_the_courier_01",
				"pwe_objective_stromdorf_hills_find_the_courier_02",
				"pwe_objective_stromdorf_hills_find_the_courier_03",
				"pwe_objective_stromdorf_hills_find_the_courier_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				4.5139,
				5.5724,
				6.9114,
				7.1529,
			},
		},
		pwe_objective_stromdorf_hills_passing_garden_of_morr = {
			category = "level_talk",
			database = "wood_elf_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pwe_objective_stromdorf_hills_passing_garden_of_morr_01",
				"pwe_objective_stromdorf_hills_passing_garden_of_morr_02",
				"pwe_objective_stromdorf_hills_passing_garden_of_morr_03",
				"pwe_objective_stromdorf_hills_passing_garden_of_morr_04",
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
				"pwe_objective_stromdorf_hills_passing_garden_of_morr_01",
				"pwe_objective_stromdorf_hills_passing_garden_of_morr_02",
				"pwe_objective_stromdorf_hills_passing_garden_of_morr_03",
				"pwe_objective_stromdorf_hills_passing_garden_of_morr_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				3.7935,
				5.1184,
				3.1592,
				3.9717,
			},
		},
		pwe_objective_stromdorf_hills_arriving_at_tower = {
			category = "level_talk",
			database = "wood_elf_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pwe_objective_stromdorf_hills_arriving_at_tower_01",
				"pwe_objective_stromdorf_hills_arriving_at_tower_02",
				"pwe_objective_stromdorf_hills_arriving_at_tower_03",
				"pwe_objective_stromdorf_hills_arriving_at_tower_04",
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
				"pwe_objective_stromdorf_hills_arriving_at_tower_01",
				"pwe_objective_stromdorf_hills_arriving_at_tower_02",
				"pwe_objective_stromdorf_hills_arriving_at_tower_03",
				"pwe_objective_stromdorf_hills_arriving_at_tower_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				2.3808,
				3.3622,
				2.4845,
				2.5750,
			},
		},
	})
end
