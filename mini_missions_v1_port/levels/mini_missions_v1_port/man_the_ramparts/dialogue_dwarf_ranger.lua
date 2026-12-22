-- Vermintide 1's dwarf_ranger lines in this level (dialogues/generated/dwarf_ranger_city_wall.lua), with each line's length in
-- seconds. tools/port_level_lines.py writes this file.
return function ()
	define_rule({
		name = "pdr_objective_city_wall_reaching_elevator",
		response = "pdr_objective_city_wall_reaching_elevator",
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
				"city_wall_reaching_elevator"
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
				"time_since_city_wall_reaching_elevator",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_city_wall_reaching_elevator",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pdr_objective_city_wall_lets_reach_the_city_gate",
		response = "pdr_objective_city_wall_lets_reach_the_city_gate",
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
				"city_wall_lets_reach_the_city_gate"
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
				"time_since_city_wall_lets_reach_the_city_gate",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_city_wall_lets_reach_the_city_gate",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pdr_objective_city_wall_crescendo_starting",
		response = "pdr_objective_city_wall_crescendo_starting",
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
				"city_wall_crescendo_starting"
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
				"time_since_city_wall_crescendo_starting",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_city_wall_crescendo_starting",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pdr_objective_city_wall_bell_brought_down",
		response = "pdr_objective_city_wall_bell_brought_down",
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
				"city_wall_bell_brought_down"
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
				"time_since_city_wall_bell_brought_down",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_city_wall_bell_brought_down",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pdr_objective_city_wall_bringing_down_first_attachment",
		response = "pdr_objective_city_wall_bringing_down_first_attachment",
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
				"city_wall_bringing_down_first_attachment"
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
				"time_since_city_wall_bringing_down_first_attachment",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_city_wall_bringing_down_first_attachment",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pdr_objective_city_wall_bringing_down_second_attachment",
		response = "pdr_objective_city_wall_bringing_down_second_attachment",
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
				"city_wall_bringing_down_second_attachment"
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
				"time_since_city_wall_bringing_down_second_attachment",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_city_wall_bringing_down_second_attachment",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pdr_objective_city_wall_bringing_down_third_attachment",
		response = "pdr_objective_city_wall_bringing_down_third_attachment",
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
				"city_wall_bringing_down_third_attachment"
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
				"time_since_city_wall_bringing_down_third_attachment",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_city_wall_bringing_down_third_attachment",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pdr_objective_city_wall_bringing_down_fourth_attachment",
		response = "pdr_objective_city_wall_bringing_down_fourth_attachment",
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
				"city_wall_bringing_down_fourth_attachment"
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
				"time_since_city_wall_bringing_down_fourth_attachment",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_city_wall_bringing_down_fourth_attachment",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pdr_objective_city_wall_seeing_bell",
		response = "pdr_objective_city_wall_seeing_bell",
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
				"city_wall_seeing_bell"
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
				"time_since_city_wall_seeing_bell",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_city_wall_seeing_bell",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pdr_objective_city_wall_door_opened_by_the_falling_bell",
		response = "pdr_objective_city_wall_door_opened_by_the_falling_bell",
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
				"city_wall_door_opened_by_the_falling_bell"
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
				"time_since_city_wall_door_opened_by_the_falling_bell",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_city_wall_door_opened_by_the_falling_bell",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pdr_city_walls_intro",
		response = "pdr_city_walls_intro",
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
				"city_wall_intro"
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
				"time_since_city_walls_intro",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_city_walls_intro",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pdr_city_walls_intro_b",
		response = "pdr_city_walls_intro_b",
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
				"city_walls_intro"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"dwarf_ranger"
			},
			{
				"faction_memory",
				"time_since_city_walls_intro_b",
				OP.TIMEDIFF,
				OP.GT,
				1
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_city_walls_intro_b",
				OP.TIMESET
			}
		}
	})
	define_rule({
		name = "pdr_city_walls_intro_c",
		response = "pdr_city_walls_intro_c",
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
				"city_walls_intro_b"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"dwarf_ranger"
			},
			{
				"faction_memory",
				"time_since_city_walls_intro_c",
				OP.TIMEDIFF,
				OP.GT,
				1
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_city_walls_intro_c",
				OP.TIMESET
			}
		}
	})
	add_dialogues({
		pdr_city_walls_intro = {
			sound_events_n = 2,
			randomize_indexes_n = 0,
			face_animations_n = 2,
			database = "dwarf_ranger_city_wall",
			category = "level_talk",
			dialogue_animations_n = 2,
			sound_events = {
				[1.0] = "pdr_city_walls_intro_a_01",
				[2.0] = "pdr_city_walls_intro_a_02"
			},
			sound_events_duration = {
				[1] = 5.7934,
				[2] = 4.0037,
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
				[1.0] = "pdr_city_walls_intro_a_01",
				[2.0] = "pdr_city_walls_intro_a_02"
			},
			randomize_indexes = {}
		},
		pdr_objective_city_wall_bell_brought_down = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "dwarf_ranger_city_wall",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pdr_objective_city_wall_bell_brought_down_01",
				"pdr_objective_city_wall_bell_brought_down_02",
				"pdr_objective_city_wall_bell_brought_down_03",
				"pdr_objective_city_wall_bell_brought_down_04"
			},
			sound_events_duration = {
				[1] = 3.1779,
				[2] = 3.0024,
				[3] = 2.6648,
				[4] = 2.4011,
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
				"pdr_objective_city_wall_bell_brought_down_01",
				"pdr_objective_city_wall_bell_brought_down_02",
				"pdr_objective_city_wall_bell_brought_down_03",
				"pdr_objective_city_wall_bell_brought_down_04"
			},
			randomize_indexes = {}
		},
		pdr_city_walls_intro_c = {
			sound_events_n = 2,
			randomize_indexes_n = 0,
			face_animations_n = 2,
			database = "dwarf_ranger_city_wall",
			category = "level_talk",
			dialogue_animations_n = 2,
			sound_events = {
				[1.0] = "pdr_city_walls_intro_c_01",
				[2.0] = "pdr_city_walls_intro_c_02"
			},
			sound_events_duration = {
				[1] = 2.5841,
				[2] = 4.7525,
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
				[1.0] = "pdr_city_walls_intro_c_01",
				[2.0] = "pdr_city_walls_intro_c_02"
			},
			randomize_indexes = {}
		},
		pdr_objective_city_wall_bringing_down_fourth_attachment = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "dwarf_ranger_city_wall",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pdr_objective_city_wall_bringing_down_fourth_attachment_01",
				"pdr_objective_city_wall_bringing_down_fourth_attachment_02",
				"pdr_objective_city_wall_bringing_down_fourth_attachment_03",
				"pdr_objective_city_wall_bringing_down_fourth_attachment_04"
			},
			sound_events_duration = {
				[1] = 2.2314,
				[2] = 2.1506,
				[3] = 2.2492,
				[4] = 2.8553,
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
				"pdr_objective_city_wall_bringing_down_fourth_attachment_01",
				"pdr_objective_city_wall_bringing_down_fourth_attachment_02",
				"pdr_objective_city_wall_bringing_down_fourth_attachment_03",
				"pdr_objective_city_wall_bringing_down_fourth_attachment_04"
			},
			randomize_indexes = {}
		},
		pdr_objective_city_wall_crescendo_starting = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "dwarf_ranger_city_wall",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pdr_objective_city_wall_crescendo_starting_01",
				"pdr_objective_city_wall_crescendo_starting_02",
				"pdr_objective_city_wall_crescendo_starting_03",
				"pdr_objective_city_wall_crescendo_starting_04"
			},
			sound_events_duration = {
				[1] = 2.7588,
				[2] = 3.6039,
				[3] = 3.4980,
				[4] = 3.0990,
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
				"pdr_objective_city_wall_crescendo_starting_01",
				"pdr_objective_city_wall_crescendo_starting_02",
				"pdr_objective_city_wall_crescendo_starting_03",
				"pdr_objective_city_wall_crescendo_starting_04"
			},
			randomize_indexes = {}
		},
		pdr_objective_city_wall_reaching_elevator = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "dwarf_ranger_city_wall",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pdr_objective_city_wall_reaching_elevator_01",
				"pdr_objective_city_wall_reaching_elevator_02",
				"pdr_objective_city_wall_reaching_elevator_03",
				"pdr_objective_city_wall_reaching_elevator_04"
			},
			sound_events_duration = {
				[1] = 2.2120,
				[2] = 3.7461,
				[3] = 3.3617,
				[4] = 2.6515,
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
				"pdr_objective_city_wall_reaching_elevator_01",
				"pdr_objective_city_wall_reaching_elevator_02",
				"pdr_objective_city_wall_reaching_elevator_03",
				"pdr_objective_city_wall_reaching_elevator_04"
			},
			randomize_indexes = {}
		},
		pdr_objective_city_wall_bringing_down_second_attachment = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "dwarf_ranger_city_wall",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pdr_objective_city_wall_bringing_down_second_attachment_01",
				"pdr_objective_city_wall_bringing_down_second_attachment_02",
				"pdr_objective_city_wall_bringing_down_second_attachment_03",
				"pdr_objective_city_wall_bringing_down_second_attachment_04"
			},
			sound_events_duration = {
				[1] = 1.2783,
				[2] = 0.9241,
				[3] = 1.2858,
				[4] = 0.8926,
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
				"pdr_objective_city_wall_bringing_down_second_attachment_01",
				"pdr_objective_city_wall_bringing_down_second_attachment_02",
				"pdr_objective_city_wall_bringing_down_second_attachment_03",
				"pdr_objective_city_wall_bringing_down_second_attachment_04"
			},
			randomize_indexes = {}
		},
		pdr_objective_city_wall_bringing_down_first_attachment = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "dwarf_ranger_city_wall",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pdr_objective_city_wall_bringing_down_first_attachment_01",
				"pdr_objective_city_wall_bringing_down_first_attachment_02",
				"pdr_objective_city_wall_bringing_down_first_attachment_03",
				"pdr_objective_city_wall_bringing_down_first_attachment_04"
			},
			sound_events_duration = {
				[1] = 1.0034,
				[2] = 0.9790,
				[3] = 1.9757,
				[4] = 1.9087,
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
				"pdr_objective_city_wall_bringing_down_first_attachment_01",
				"pdr_objective_city_wall_bringing_down_first_attachment_02",
				"pdr_objective_city_wall_bringing_down_first_attachment_03",
				"pdr_objective_city_wall_bringing_down_first_attachment_04"
			},
			randomize_indexes = {}
		},
		pdr_objective_city_wall_lets_reach_the_city_gate = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "dwarf_ranger_city_wall",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pdr_objective_city_wall_lets_reach_the_city_gate_01",
				"pdr_objective_city_wall_lets_reach_the_city_gate_02",
				"pdr_objective_city_wall_lets_reach_the_city_gate_03",
				"pdr_objective_city_wall_lets_reach_the_city_gate_04"
			},
			sound_events_duration = {
				[1] = 1.5712,
				[2] = 1.2220,
				[3] = 1.3587,
				[4] = 2.1237,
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
				"pdr_objective_city_wall_lets_reach_the_city_gate_01",
				"pdr_objective_city_wall_lets_reach_the_city_gate_02",
				"pdr_objective_city_wall_lets_reach_the_city_gate_03",
				"pdr_objective_city_wall_lets_reach_the_city_gate_04"
			},
			randomize_indexes = {}
		},
		pdr_city_walls_intro_b = {
			sound_events_n = 2,
			randomize_indexes_n = 0,
			face_animations_n = 2,
			database = "dwarf_ranger_city_wall",
			category = "level_talk",
			dialogue_animations_n = 2,
			sound_events = {
				[1.0] = "pdr_city_walls_intro_b_01",
				[2.0] = "pdr_city_walls_intro_b_02"
			},
			sound_events_duration = {
				[1] = 4.1681,
				[2] = 3.9308,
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
				[1.0] = "pdr_city_walls_intro_b_01",
				[2.0] = "pdr_city_walls_intro_b_02"
			},
			randomize_indexes = {}
		},
		pdr_objective_city_wall_door_opened_by_the_falling_bell = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "dwarf_ranger_city_wall",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pdr_objective_city_wall_door_opened_by_the_falling_bell_01",
				"pdr_objective_city_wall_door_opened_by_the_falling_bell_02",
				"pdr_objective_city_wall_door_opened_by_the_falling_bell_03",
				"pdr_objective_city_wall_door_opened_by_the_falling_bell_04"
			},
			sound_events_duration = {
				[1] = 2.4272,
				[2] = 2.6524,
				[3] = 1.9055,
				[4] = 1.9765,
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
				"pdr_objective_city_wall_door_opened_by_the_falling_bell_01",
				"pdr_objective_city_wall_door_opened_by_the_falling_bell_02",
				"pdr_objective_city_wall_door_opened_by_the_falling_bell_03",
				"pdr_objective_city_wall_door_opened_by_the_falling_bell_04"
			},
			randomize_indexes = {}
		},
		pdr_objective_city_wall_seeing_bell = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "dwarf_ranger_city_wall",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pdr_objective_city_wall_seeing_bell_01",
				"pdr_objective_city_wall_seeing_bell_02",
				"pdr_objective_city_wall_seeing_bell_03",
				"pdr_objective_city_wall_seeing_bell_04"
			},
			sound_events_duration = {
				[1] = 1.5378,
				[2] = 1.9062,
				[3] = 2.7076,
				[4] = 3.3400,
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
				"pdr_objective_city_wall_seeing_bell_01",
				"pdr_objective_city_wall_seeing_bell_02",
				"pdr_objective_city_wall_seeing_bell_03",
				"pdr_objective_city_wall_seeing_bell_04"
			},
			randomize_indexes = {}
		},
		pdr_objective_city_wall_bringing_down_third_attachment = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "dwarf_ranger_city_wall",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pdr_objective_city_wall_bringing_down_third_attachment_01",
				"pdr_objective_city_wall_bringing_down_third_attachment_02",
				"pdr_objective_city_wall_bringing_down_third_attachment_03",
				"pdr_objective_city_wall_bringing_down_third_attachment_04"
			},
			sound_events_duration = {
				[1] = 1.4942,
				[2] = 1.2661,
				[3] = 1.3192,
				[4] = 1.5702,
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
				"pdr_objective_city_wall_bringing_down_third_attachment_01",
				"pdr_objective_city_wall_bringing_down_third_attachment_02",
				"pdr_objective_city_wall_bringing_down_third_attachment_03",
				"pdr_objective_city_wall_bringing_down_third_attachment_04"
			},
			randomize_indexes = {}
		}
	})
end
