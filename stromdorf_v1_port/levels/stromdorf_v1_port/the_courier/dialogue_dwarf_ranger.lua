-- Vermintide 1's dialogues/generated/dwarf_ranger_stromdorf_hills.lua, with each line's length in seconds.
-- tools/port_sounds_and_lines.py writes this file.
return function ()
	define_rule({
		name = "pdr_objective_stromdorf_hills_find_the_courier",
		response = "pdr_objective_stromdorf_hills_find_the_courier",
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
		name = "pdr_objective_stromdorf_hills_tower_sighted",
		response = "pdr_objective_stromdorf_hills_tower_sighted",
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
		name = "pdr_objective_stromdorf_hills_entering_pass",
		response = "pdr_objective_stromdorf_hills_entering_pass",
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
		name = "pdr_objective_stromdorf_hills_arriving_at_tower",
		response = "pdr_objective_stromdorf_hills_arriving_at_tower",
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
		name = "pdr_objective_stromdorf_hills_search_the_tower",
		response = "pdr_objective_stromdorf_hills_search_the_tower",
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
		name = "pdr_objective_stromdorf_hills_top_of_the_tower",
		response = "pdr_objective_stromdorf_hills_top_of_the_tower",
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
		name = "pdr_objective_stromdorf_hills_the_message",
		response = "pdr_objective_stromdorf_hills_the_message",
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
		name = "pdr_objective_stromdorf_hills_get_to_stromdorf",
		response = "pdr_objective_stromdorf_hills_get_to_stromdorf",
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
		name = "pdr_objective_stromdorf_hills_tower_ramp",
		response = "pdr_objective_stromdorf_hills_tower_ramp",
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
		name = "pdr_objective_stromdorf_hills_shoddy_tower_craftsmanship",
		response = "pdr_objective_stromdorf_hills_shoddy_tower_craftsmanship",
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
				"objective_stromdorf_hills_shoddy_tower_craftsmanship"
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
				"time_since_objective_stromdorf_hills_shoddy_tower_craftsmanship",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_objective_stromdorf_hills_shoddy_tower_craftsmanship",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pdr_objective_stromdorf_hills_seeing_garden_of_morr",
		response = "pdr_objective_stromdorf_hills_seeing_garden_of_morr",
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
		name = "pdr_objective_stromdorf_hills_passing_garden_of_morr",
		response = "pdr_objective_stromdorf_hills_passing_garden_of_morr",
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
		name = "pdr_objective_stromdorf_hills_entering_garden_of_morr",
		response = "pdr_objective_stromdorf_hills_entering_garden_of_morr",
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
		name = "pdr_objective_stromdorf_hills_exiting_garden_of_morr",
		response = "pdr_objective_stromdorf_hills_exiting_garden_of_morr",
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
		name = "pdr_objective_stromdorf_hills_embalming_chamber_garden_of_morr",
		response = "pdr_objective_stromdorf_hills_embalming_chamber_garden_of_morr",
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
		name = "pdr_objective_stromdorf_hills_dark_tunnel_garden_of_morr",
		response = "pdr_objective_stromdorf_hills_dark_tunnel_garden_of_morr",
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
		name = "pdr_objective_stromdorf_hills_seeing_stromdorf",
		response = "pdr_objective_stromdorf_hills_seeing_stromdorf",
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
		name = "pdr_objective_stromdorf_hills_seeing_ferry",
		response = "pdr_objective_stromdorf_hills_seeing_ferry",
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
		name = "pdr_objective_stromdorf_hills_intro_a",
		response = "pdr_objective_stromdorf_hills_intro_a",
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
		name = "pdr_objective_stromdorf_hills_intro_b",
		response = "pdr_objective_stromdorf_hills_intro_b",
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
				"dwarf_ranger"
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
		name = "pdr_objective_stromdorf_hills_intro_c",
		response = "pdr_objective_stromdorf_hills_intro_c",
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
				"dwarf_ranger"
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
		name = "pdr_objective_stromdorf_hills_grave_tomb",
		response = "pdr_objective_stromdorf_hills_grave_tomb",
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
		pdr_objective_stromdorf_hills_intro_a = {
			category = "level_talk",
			database = "dwarf_ranger_stromdorf_hills",
			sound_events_n = 2,
			sound_events = {
				"pdr_objective_stromdorf_hills_intro_a_01",
				"pdr_objective_stromdorf_hills_intro_a_02",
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
				"pdr_objective_stromdorf_hills_intro_a_01",
				"pdr_objective_stromdorf_hills_intro_a_02",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				4.5379,
				2.4811,
			},
		},
		pdr_objective_stromdorf_hills_passing_garden_of_morr = {
			category = "level_talk",
			database = "dwarf_ranger_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pdr_objective_stromdorf_hills_passing_garden_of_morr_01",
				"pdr_objective_stromdorf_hills_passing_garden_of_morr_02",
				"pdr_objective_stromdorf_hills_passing_garden_of_morr_03",
				"pdr_objective_stromdorf_hills_passing_garden_of_morr_04",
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
				"pdr_objective_stromdorf_hills_passing_garden_of_morr_01",
				"pdr_objective_stromdorf_hills_passing_garden_of_morr_02",
				"pdr_objective_stromdorf_hills_passing_garden_of_morr_03",
				"pdr_objective_stromdorf_hills_passing_garden_of_morr_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				7.6999,
				3.3878,
				4.1649,
				6.3194,
			},
		},
		pdr_objective_stromdorf_hills_tower_sighted = {
			category = "level_talk",
			database = "dwarf_ranger_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pes_objective_stromdorf_hills_tower_sighted_01",
				"pdr_objective_stromdorf_hills_tower_sighted_02",
				"pdr_objective_stromdorf_hills_tower_sighted_03",
				"pdr_objective_stromdorf_hills_tower_sighted_04",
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
				"pdr_objective_stromdorf_hills_tower_sighted_02",
				"pdr_objective_stromdorf_hills_tower_sighted_03",
				"pdr_objective_stromdorf_hills_tower_sighted_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				4.2932,
				3.5794,
				5.2594,
				2.9984,
			},
		},
		pdr_objective_stromdorf_hills_top_of_the_tower = {
			category = "level_talk",
			database = "dwarf_ranger_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pdr_objective_stromdorf_hills_top_of_the_tower_01",
				"pdr_objective_stromdorf_hills_top_of_the_tower_02",
				"pdr_objective_stromdorf_hills_top_of_the_tower_03",
				"pdr_objective_stromdorf_hills_top_of_the_tower_04",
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
				"pdr_objective_stromdorf_hills_top_of_the_tower_01",
				"pdr_objective_stromdorf_hills_top_of_the_tower_02",
				"pdr_objective_stromdorf_hills_top_of_the_tower_03",
				"pdr_objective_stromdorf_hills_top_of_the_tower_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				3.3775,
				4.2475,
				4.4821,
				3.5581,
			},
		},
		pdr_objective_stromdorf_hills_arriving_at_tower = {
			category = "level_talk",
			database = "dwarf_ranger_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pdr_objective_stromdorf_hills_arriving_at_tower_01",
				"pdr_objective_stromdorf_hills_arriving_at_tower_02",
				"pdr_objective_stromdorf_hills_arriving_at_tower_03",
				"pdr_objective_stromdorf_hills_arriving_at_tower_04",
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
				"pdr_objective_stromdorf_hills_arriving_at_tower_01",
				"pdr_objective_stromdorf_hills_arriving_at_tower_02",
				"pdr_objective_stromdorf_hills_arriving_at_tower_03",
				"pdr_objective_stromdorf_hills_arriving_at_tower_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				3.4720,
				3.3938,
				2.2397,
				2.1908,
			},
		},
		pdr_objective_stromdorf_hills_exiting_garden_of_morr = {
			category = "level_talk",
			database = "dwarf_ranger_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pdr_objective_stromdorf_hills_exiting_garden_of_morr_01",
				"pdr_objective_stromdorf_hills_exiting_garden_of_morr_02",
				"pdr_objective_stromdorf_hills_exiting_garden_of_morr_03",
				"pdr_objective_stromdorf_hills_exiting_garden_of_morr_04",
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
				"pdr_objective_stromdorf_hills_exiting_garden_of_morr_01",
				"pdr_objective_stromdorf_hills_exiting_garden_of_morr_02",
				"pdr_objective_stromdorf_hills_exiting_garden_of_morr_03",
				"pdr_objective_stromdorf_hills_exiting_garden_of_morr_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				2.3682,
				2.8384,
				1.6936,
				4.5292,
			},
		},
		pdr_objective_stromdorf_hills_embalming_chamber_garden_of_morr = {
			category = "level_talk",
			database = "dwarf_ranger_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pdr_objective_stromdorf_hills_embalming_chamber_garden_of_morr_01",
				"pdr_objective_stromdorf_hills_embalming_chamber_garden_of_morr_02",
				"pdr_objective_stromdorf_hills_embalming_chamber_garden_of_morr_03",
				"pdr_objective_stromdorf_hills_embalming_chamber_garden_of_morr_04",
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
				"pdr_objective_stromdorf_hills_embalming_chamber_garden_of_morr_01",
				"pdr_objective_stromdorf_hills_embalming_chamber_garden_of_morr_02",
				"pdr_objective_stromdorf_hills_embalming_chamber_garden_of_morr_03",
				"pdr_objective_stromdorf_hills_embalming_chamber_garden_of_morr_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				5.1874,
				4.7986,
				4.2763,
				7.3743,
			},
		},
		pdr_objective_stromdorf_hills_find_the_courier = {
			category = "level_talk",
			database = "dwarf_ranger_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pdr_objective_stromdorf_hills_find_the_courier_01",
				"pdr_objective_stromdorf_hills_find_the_courier_02",
				"pdr_objective_stromdorf_hills_find_the_courier_03",
				"pdr_objective_stromdorf_hills_find_the_courier_04",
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
				"pdr_objective_stromdorf_hills_find_the_courier_01",
				"pdr_objective_stromdorf_hills_find_the_courier_02",
				"pdr_objective_stromdorf_hills_find_the_courier_03",
				"pdr_objective_stromdorf_hills_find_the_courier_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				3.0208,
				5.5149,
				3.8184,
				4.5066,
			},
		},
		pdr_objective_stromdorf_hills_grave_tomb = {
			category = "player_feedback",
			database = "dwarf_ranger_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pdr_objective_stromdorf_hills_grave_tomb_01",
				"pdr_objective_stromdorf_hills_grave_tomb_02",
				"pdr_objective_stromdorf_hills_grave_tomb_03",
				"pdr_objective_stromdorf_hills_grave_tomb_04",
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
				"pdr_objective_stromdorf_hills_grave_tomb_01",
				"pdr_objective_stromdorf_hills_grave_tomb_02",
				"pdr_objective_stromdorf_hills_grave_tomb_03",
				"pdr_objective_stromdorf_hills_grave_tomb_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				1.2729,
				2.2525,
				2.6998,
				1.5038,
			},
		},
		pdr_objective_stromdorf_hills_tower_ramp = {
			category = "level_talk",
			database = "dwarf_ranger_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pdr_objective_stromdorf_hills_tower_ramp_01",
				"pdr_objective_stromdorf_hills_tower_ramp_02",
				"pdr_objective_stromdorf_hills_tower_ramp_03",
				"pdr_objective_stromdorf_hills_tower_ramp_04",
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
				"pdr_objective_stromdorf_hills_tower_ramp_01",
				"pdr_objective_stromdorf_hills_tower_ramp_02",
				"pdr_objective_stromdorf_hills_tower_ramp_03",
				"pdr_objective_stromdorf_hills_tower_ramp_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				1.4519,
				2.7030,
				2.2751,
				1.0096,
			},
		},
		pdr_objective_stromdorf_hills_entering_garden_of_morr = {
			category = "level_talk",
			database = "dwarf_ranger_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pdr_objective_stromdorf_hills_entering_garden_of_morr_01",
				"pdr_objective_stromdorf_hills_entering_garden_of_morr_02",
				"pdr_objective_stromdorf_hills_entering_garden_of_morr_03",
				"pdr_objective_stromdorf_hills_entering_garden_of_morr_04",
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
				"pdr_objective_stromdorf_hills_entering_garden_of_morr_01",
				"pdr_objective_stromdorf_hills_entering_garden_of_morr_02",
				"pdr_objective_stromdorf_hills_entering_garden_of_morr_03",
				"pdr_objective_stromdorf_hills_entering_garden_of_morr_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				4.6108,
				4.5935,
				4.7901,
				4.1622,
			},
		},
		pdr_objective_stromdorf_hills_the_message = {
			category = "level_talk",
			database = "dwarf_ranger_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pdr_objective_stromdorf_hills_the_message_01",
				"pdr_objective_stromdorf_hills_the_message_02",
				"pdr_objective_stromdorf_hills_the_message_03",
				"pdr_objective_stromdorf_hills_the_message_04",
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
				"pdr_objective_stromdorf_hills_the_message_01",
				"pdr_objective_stromdorf_hills_the_message_02",
				"pdr_objective_stromdorf_hills_the_message_03",
				"pdr_objective_stromdorf_hills_the_message_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				4.7323,
				6.5589,
				8.4461,
				6.0005,
			},
		},
		pdr_objective_stromdorf_hills_shoddy_tower_craftsmanship = {
			category = "level_talk",
			database = "dwarf_ranger_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pdr_objective_stromdorf_hills_shoddy_tower_craftsmanship_01",
				"pdr_objective_stromdorf_hills_shoddy_tower_craftsmanship_02",
				"pdr_objective_stromdorf_hills_shoddy_tower_craftsmanship_03",
				"pdr_objective_stromdorf_hills_shoddy_tower_craftsmanship_04",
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
				"pdr_objective_stromdorf_hills_shoddy_tower_craftsmanship_01",
				"pdr_objective_stromdorf_hills_shoddy_tower_craftsmanship_02",
				"pdr_objective_stromdorf_hills_shoddy_tower_craftsmanship_03",
				"pdr_objective_stromdorf_hills_shoddy_tower_craftsmanship_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				2.9520,
				2.4695,
				4.1047,
				5.4721,
			},
		},
		pdr_objective_stromdorf_hills_intro_c = {
			category = "level_talk",
			database = "dwarf_ranger_stromdorf_hills",
			sound_events_n = 2,
			sound_events = {
				"pdr_objective_stromdorf_hills_intro_c_01",
				"pdr_objective_stromdorf_hills_intro_c_02",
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
				"pdr_objective_stromdorf_hills_intro_c_01",
				"pdr_objective_stromdorf_hills_intro_c_02",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				3.4444,
				4.1336,
			},
		},
		pdr_objective_stromdorf_hills_intro_b = {
			category = "level_talk",
			database = "dwarf_ranger_stromdorf_hills",
			sound_events_n = 2,
			sound_events = {
				"pdr_objective_stromdorf_hills_intro_b_01",
				"pdr_objective_stromdorf_hills_intro_b_02",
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
				"pdr_objective_stromdorf_hills_intro_b_01",
				"pdr_objective_stromdorf_hills_intro_b_02",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				5.3233,
				3.2752,
			},
		},
		pdr_objective_stromdorf_hills_seeing_ferry = {
			category = "level_talk",
			database = "dwarf_ranger_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pdr_objective_stromdorf_hills_seeing_ferry_01",
				"pdr_objective_stromdorf_hills_seeing_ferry_02",
				"pdr_objective_stromdorf_hills_seeing_ferry_03",
				"pdr_objective_stromdorf_hills_seeing_ferry_04",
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
				"pdr_objective_stromdorf_hills_seeing_ferry_01",
				"pdr_objective_stromdorf_hills_seeing_ferry_02",
				"pdr_objective_stromdorf_hills_seeing_ferry_03",
				"pdr_objective_stromdorf_hills_seeing_ferry_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				2.6521,
				2.7840,
				3.8062,
				3.5848,
			},
		},
		pdr_objective_stromdorf_hills_dark_tunnel_garden_of_morr = {
			category = "level_talk",
			database = "dwarf_ranger_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pdr_objective_stromdorf_hills_dark_tunnel_garden_of_morr_01",
				"pdr_objective_stromdorf_hills_dark_tunnel_garden_of_morr_02",
				"pdr_objective_stromdorf_hills_dark_tunnel_garden_of_morr_03",
				"pdr_objective_stromdorf_hills_dark_tunnel_garden_of_morr_04",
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
				"pdr_objective_stromdorf_hills_dark_tunnel_garden_of_morr_01",
				"pdr_objective_stromdorf_hills_dark_tunnel_garden_of_morr_02",
				"pdr_objective_stromdorf_hills_dark_tunnel_garden_of_morr_03",
				"pdr_objective_stromdorf_hills_dark_tunnel_garden_of_morr_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				3.3607,
				3.4589,
				2.6976,
				2.0064,
			},
		},
		pdr_objective_stromdorf_hills_get_to_stromdorf = {
			category = "level_talk",
			database = "dwarf_ranger_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pdr_objective_stromdorf_hills_get_to_stromdorf_01",
				"pdr_objective_stromdorf_hills_get_to_stromdorf_02",
				"pdr_objective_stromdorf_hills_get_to_stromdorf_03",
				"pdr_objective_stromdorf_hills_get_to_stromdorf_04",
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
				"pdr_objective_stromdorf_hills_get_to_stromdorf_01",
				"pdr_objective_stromdorf_hills_get_to_stromdorf_02",
				"pdr_objective_stromdorf_hills_get_to_stromdorf_03",
				"pdr_objective_stromdorf_hills_get_to_stromdorf_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				3.6421,
				3.6110,
				3.9960,
				7.9866,
			},
		},
		pdr_objective_stromdorf_hills_seeing_stromdorf = {
			category = "level_talk",
			database = "dwarf_ranger_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pdr_objective_stromdorf_hills_seeing_stromdorf_01",
				"pdr_objective_stromdorf_hills_seeing_stromdorf_02",
				"pdr_objective_stromdorf_hills_seeing_stromdorf_03",
				"pdr_objective_stromdorf_hills_seeing_stromdorf_04",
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
				"pdr_objective_stromdorf_hills_seeing_stromdorf_01",
				"pdr_objective_stromdorf_hills_seeing_stromdorf_02",
				"pdr_objective_stromdorf_hills_seeing_stromdorf_03",
				"pdr_objective_stromdorf_hills_seeing_stromdorf_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				2.7412,
				3.5650,
				3.4281,
				6.0771,
			},
		},
		pdr_objective_stromdorf_hills_seeing_garden_of_morr = {
			category = "level_talk",
			database = "dwarf_ranger_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pdr_objective_stromdorf_hills_seeing_garden_of_morr_01",
				"pdr_objective_stromdorf_hills_seeing_garden_of_morr_02",
				"pdr_objective_stromdorf_hills_seeing_garden_of_morr_03",
				"pdr_objective_stromdorf_hills_seeing_garden_of_morr_04",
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
				"pdr_objective_stromdorf_hills_seeing_garden_of_morr_01",
				"pdr_objective_stromdorf_hills_seeing_garden_of_morr_02",
				"pdr_objective_stromdorf_hills_seeing_garden_of_morr_03",
				"pdr_objective_stromdorf_hills_seeing_garden_of_morr_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				1.5561,
				2.3599,
				2.1099,
				1.4607,
			},
		},
		pdr_objective_stromdorf_hills_search_the_tower = {
			category = "level_talk",
			database = "dwarf_ranger_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pdr_objective_stromdorf_hills_search_the_tower_01",
				"pdr_objective_stromdorf_hills_search_the_tower_02",
				"pdr_objective_stromdorf_hills_search_the_tower_03",
				"pdr_objective_stromdorf_hills_search_the_tower_04",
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
				"pdr_objective_stromdorf_hills_search_the_tower_01",
				"pdr_objective_stromdorf_hills_search_the_tower_02",
				"pdr_objective_stromdorf_hills_search_the_tower_03",
				"pdr_objective_stromdorf_hills_search_the_tower_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				3.1065,
				4.8853,
				5.8130,
				2.7825,
			},
		},
		pdr_objective_stromdorf_hills_entering_pass = {
			category = "level_talk",
			database = "dwarf_ranger_stromdorf_hills",
			sound_events_n = 4,
			sound_events = {
				"pdr_objective_stromdorf_hills_entering_pass_01",
				"pdr_objective_stromdorf_hills_entering_pass_02",
				"pdr_objective_stromdorf_hills_entering_pass_03",
				"pdr_objective_stromdorf_hills_entering_pass_04",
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
				"pdr_objective_stromdorf_hills_entering_pass_01",
				"pdr_objective_stromdorf_hills_entering_pass_02",
				"pdr_objective_stromdorf_hills_entering_pass_03",
				"pdr_objective_stromdorf_hills_entering_pass_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				3.1884,
				2.4842,
				2.4549,
				3.6509,
			},
		},
	})
end
