-- Vermintide 1's bright_wizard lines in this level (dialogues/generated/bright_wizard_city_wall.lua), with each line's length in
-- seconds. tools/port_level_lines.py writes this file.
return function ()
	define_rule({
		name = "pbw_objective_city_wall_reaching_elevator",
		response = "pbw_objective_city_wall_reaching_elevator",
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
		name = "pbw_objective_city_wall_lets_reach_the_city_gate",
		response = "pbw_objective_city_wall_lets_reach_the_city_gate",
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
		name = "pbw_objective_city_wall_crescendo_starting",
		response = "pbw_objective_city_wall_crescendo_starting",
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
		name = "pbw_objective_city_wall_bell_brought_down",
		response = "pbw_objective_city_wall_bell_brought_down",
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
		name = "pbw_objective_city_wall_bringing_down_first_attachment",
		response = "pbw_objective_city_wall_bringing_down_first_attachment",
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
		name = "pbw_objective_city_wall_bringing_down_second_attachment",
		response = "pbw_objective_city_wall_bringing_down_second_attachment",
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
		name = "pbw_objective_city_wall_bringing_down_third_attachment",
		response = "pbw_objective_city_wall_bringing_down_third_attachment",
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
		name = "pbw_objective_city_wall_bringing_down_fourth_attachment",
		response = "pbw_objective_city_wall_bringing_down_fourth_attachment",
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
		name = "pbw_objective_city_wall_seeing_bell",
		response = "pbw_objective_city_wall_seeing_bell",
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
		name = "pbw_objective_city_wall_door_opened_by_the_falling_bell",
		response = "pbw_objective_city_wall_door_opened_by_the_falling_bell",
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
		name = "pbw_city_walls_intro",
		response = "pbw_city_walls_intro",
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
		name = "pbw_city_walls_intro_b",
		response = "pbw_city_walls_intro_b",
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
				"bright_wizard"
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
		name = "pbw_city_walls_intro_c",
		response = "pbw_city_walls_intro_c",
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
				"bright_wizard"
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
		pbw_objective_city_wall_bringing_down_second_attachment = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "bright_wizard_city_wall",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pbw_objective_city_wall_bringing_down_second_attachment_01",
				"pbw_objective_city_wall_bringing_down_second_attachment_02",
				"pbw_objective_city_wall_bringing_down_second_attachment_03",
				"pbw_objective_city_wall_bringing_down_second_attachment_04"
			},
			sound_events_duration = {
				[1] = 1.1883,
				[2] = 1.0397,
				[3] = 1.1638,
				[4] = 3.0440,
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
				"pbw_objective_city_wall_bringing_down_second_attachment_01",
				"pbw_objective_city_wall_bringing_down_second_attachment_02",
				"pbw_objective_city_wall_bringing_down_second_attachment_03",
				"pbw_objective_city_wall_bringing_down_second_attachment_04"
			},
			randomize_indexes = {}
		},
		pbw_objective_city_wall_crescendo_starting = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "bright_wizard_city_wall",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pbw_objective_city_wall_crescendo_starting_01",
				"pbw_objective_city_wall_crescendo_starting_02",
				"pbw_objective_city_wall_crescendo_starting_03",
				"pbw_objective_city_wall_crescendo_starting_04"
			},
			sound_events_duration = {
				[1] = 2.4820,
				[2] = 3.1195,
				[3] = 1.9192,
				[4] = 2.8244,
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
				"pbw_objective_city_wall_crescendo_starting_01",
				"pbw_objective_city_wall_crescendo_starting_02",
				"pbw_objective_city_wall_crescendo_starting_03",
				"pbw_objective_city_wall_crescendo_starting_04"
			},
			randomize_indexes = {}
		},
		pbw_city_walls_intro_c = {
			sound_events_n = 2,
			randomize_indexes_n = 0,
			face_animations_n = 2,
			database = "bright_wizard_city_wall",
			category = "level_talk",
			dialogue_animations_n = 2,
			sound_events = {
				[1.0] = "pbw_city_walls_intro_c_01",
				[2.0] = "pbw_city_walls_intro_c_02"
			},
			sound_events_duration = {
				[1] = 5.3679,
				[2] = 3.0190,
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
				[1.0] = "pbw_city_walls_intro_c_01",
				[2.0] = "pbw_city_walls_intro_c_02"
			},
			randomize_indexes = {}
		},
		pbw_city_walls_intro_b = {
			sound_events_n = 2,
			randomize_indexes_n = 0,
			face_animations_n = 2,
			database = "bright_wizard_city_wall",
			category = "level_talk",
			dialogue_animations_n = 2,
			sound_events = {
				[1.0] = "pbw_city_walls_intro_b_01",
				[2.0] = "pbw_city_walls_intro_b_02"
			},
			sound_events_duration = {
				[1] = 1.8015,
				[2] = 3.6284,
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
				[1.0] = "pbw_city_walls_intro_b_01",
				[2.0] = "pbw_city_walls_intro_b_02"
			},
			randomize_indexes = {}
		},
		pbw_objective_city_wall_lets_reach_the_city_gate = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "bright_wizard_city_wall",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pbw_objective_city_wall_lets_reach_the_city_gate_01",
				"pbw_objective_city_wall_lets_reach_the_city_gate_02",
				"pbw_objective_city_wall_lets_reach_the_city_gate_03",
				"pbw_objective_city_wall_lets_reach_the_city_gate_04"
			},
			sound_events_duration = {
				[1] = 1.1041,
				[2] = 1.2685,
				[3] = 1.5596,
				[4] = 1.7977,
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
				"pbw_objective_city_wall_lets_reach_the_city_gate_01",
				"pbw_objective_city_wall_lets_reach_the_city_gate_02",
				"pbw_objective_city_wall_lets_reach_the_city_gate_03",
				"pbw_objective_city_wall_lets_reach_the_city_gate_04"
			},
			randomize_indexes = {}
		},
		pbw_city_walls_intro = {
			sound_events_n = 2,
			randomize_indexes_n = 0,
			face_animations_n = 2,
			database = "bright_wizard_city_wall",
			category = "level_talk",
			dialogue_animations_n = 2,
			sound_events = {
				[1.0] = "pbw_city_walls_intro_a_01",
				[2.0] = "pbw_city_walls_intro_a_02"
			},
			sound_events_duration = {
				[1] = 3.3424,
				[2] = 4.1418,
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
				[1.0] = "pbw_city_walls_intro_a_01",
				[2.0] = "pbw_city_walls_intro_a_02"
			},
			randomize_indexes = {}
		},
		pbw_objective_city_wall_bringing_down_fourth_attachment = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "bright_wizard_city_wall",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pbw_objective_city_wall_bringing_down_fourth_attachment_01",
				"pbw_objective_city_wall_bringing_down_fourth_attachment_02",
				"pbw_objective_city_wall_bringing_down_fourth_attachment_03",
				"pbw_objective_city_wall_bringing_down_fourth_attachment_04"
			},
			sound_events_duration = {
				[1] = 2.7982,
				[2] = 1.6917,
				[3] = 2.2464,
				[4] = 3.5998,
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
				"pbw_objective_city_wall_bringing_down_fourth_attachment_01",
				"pbw_objective_city_wall_bringing_down_fourth_attachment_02",
				"pbw_objective_city_wall_bringing_down_fourth_attachment_03",
				"pbw_objective_city_wall_bringing_down_fourth_attachment_04"
			},
			randomize_indexes = {}
		},
		pbw_objective_city_wall_bringing_down_first_attachment = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "bright_wizard_city_wall",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pbw_objective_city_wall_bringing_down_first_attachment_01",
				"pbw_objective_city_wall_bringing_down_first_attachment_02",
				"pbw_objective_city_wall_bringing_down_first_attachment_03",
				"pbw_objective_city_wall_bringing_down_first_attachment_04"
			},
			sound_events_duration = {
				[1] = 1.4500,
				[2] = 1.8855,
				[3] = 2.0375,
				[4] = 1.1604,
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
				"pbw_objective_city_wall_bringing_down_first_attachment_01",
				"pbw_objective_city_wall_bringing_down_first_attachment_02",
				"pbw_objective_city_wall_bringing_down_first_attachment_03",
				"pbw_objective_city_wall_bringing_down_first_attachment_04"
			},
			randomize_indexes = {}
		},
		pbw_objective_city_wall_bringing_down_third_attachment = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "bright_wizard_city_wall",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pbw_objective_city_wall_bringing_down_third_attachment_01",
				"pbw_objective_city_wall_bringing_down_third_attachment_02",
				"pbw_objective_city_wall_bringing_down_third_attachment_03",
				"pbw_objective_city_wall_bringing_down_third_attachment_04"
			},
			sound_events_duration = {
				[1] = 1.3441,
				[2] = 3.1684,
				[3] = 1.1559,
				[4] = 1.9734,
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
				"pbw_objective_city_wall_bringing_down_third_attachment_01",
				"pbw_objective_city_wall_bringing_down_third_attachment_02",
				"pbw_objective_city_wall_bringing_down_third_attachment_03",
				"pbw_objective_city_wall_bringing_down_third_attachment_04"
			},
			randomize_indexes = {}
		},
		pbw_objective_city_wall_seeing_bell = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "bright_wizard_city_wall",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pbw_objective_city_wall_seeing_bell_01",
				"pbw_objective_city_wall_seeing_bell_02",
				"pbw_objective_city_wall_seeing_bell_03",
				"pbw_objective_city_wall_seeing_bell_04"
			},
			sound_events_duration = {
				[1] = 3.3240,
				[2] = 2.8104,
				[3] = 4.7835,
				[4] = 3.8253,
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
				"pbw_objective_city_wall_seeing_bell_01",
				"pbw_objective_city_wall_seeing_bell_02",
				"pbw_objective_city_wall_seeing_bell_03",
				"pbw_objective_city_wall_seeing_bell_04"
			},
			randomize_indexes = {}
		},
		pbw_objective_city_wall_bell_brought_down = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "bright_wizard_city_wall",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pbw_objective_city_wall_bell_brought_down_01",
				"pbw_objective_city_wall_bell_brought_down_02",
				"pbw_objective_city_wall_bell_brought_down_03",
				"pbw_objective_city_wall_bell_brought_down_04"
			},
			sound_events_duration = {
				[1] = 3.5874,
				[2] = 4.1918,
				[3] = 3.9690,
				[4] = 3.6104,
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
				"pbw_objective_city_wall_bell_brought_down_01",
				"pbw_objective_city_wall_bell_brought_down_02",
				"pbw_objective_city_wall_bell_brought_down_03",
				"pbw_objective_city_wall_bell_brought_down_04"
			},
			randomize_indexes = {}
		},
		pbw_objective_city_wall_door_opened_by_the_falling_bell = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "bright_wizard_city_wall",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pbw_objective_city_wall_door_opened_by_the_falling_bell_01",
				"pbw_objective_city_wall_door_opened_by_the_falling_bell_02",
				"pbw_objective_city_wall_door_opened_by_the_falling_bell_03",
				"pbw_objective_city_wall_door_opened_by_the_falling_bell_04"
			},
			sound_events_duration = {
				[1] = 2.3216,
				[2] = 2.5732,
				[3] = 1.4886,
				[4] = 1.7363,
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
				"pbw_objective_city_wall_door_opened_by_the_falling_bell_01",
				"pbw_objective_city_wall_door_opened_by_the_falling_bell_02",
				"pbw_objective_city_wall_door_opened_by_the_falling_bell_03",
				"pbw_objective_city_wall_door_opened_by_the_falling_bell_04"
			},
			randomize_indexes = {}
		},
		pbw_objective_city_wall_reaching_elevator = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "bright_wizard_city_wall",
			category = "level_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"pbw_objective_city_wall_reaching_elevator_01",
				"pbw_objective_city_wall_reaching_elevator_02",
				"pbw_objective_city_wall_reaching_elevator_03",
				"pbw_objective_city_wall_reaching_elevator_04"
			},
			sound_events_duration = {
				[1] = 5.3834,
				[2] = 1.0568,
				[3] = 1.8721,
				[4] = 2.2201,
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
				"pbw_objective_city_wall_reaching_elevator_01",
				"pbw_objective_city_wall_reaching_elevator_02",
				"pbw_objective_city_wall_reaching_elevator_03",
				"pbw_objective_city_wall_reaching_elevator_04"
			},
			randomize_indexes = {}
		}
	})
end
