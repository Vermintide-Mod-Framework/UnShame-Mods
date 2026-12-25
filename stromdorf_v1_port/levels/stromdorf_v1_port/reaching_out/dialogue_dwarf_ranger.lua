-- Vermintide 1's dialogues/generated/dwarf_ranger_stromdorf_town.lua, with each line's length in seconds.
-- tools/port_sounds_and_lines.py writes this file.
return function ()
	define_rule({
		name = "pdr_objective_stromdorf_town_entering_reikland_gate",
		response = "pdr_objective_stromdorf_town_entering_reikland_gate",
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
				"objective_stromdorf_town_entering_reikland_gate"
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
				"time_since_objective_stromdorf_town_entering_reikland_gate",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_objective_stromdorf_town_entering_reikland_gate",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pdr_objective_stromdorf_town_find_tannery",
		response = "pdr_objective_stromdorf_town_find_tannery",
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
				"objective_stromdorf_town_find_tannery"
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
				"time_since_objective_stromdorf_town_find_tannery",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_objective_stromdorf_town_find_tannery",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pdr_objective_stromdorf_town_seeing_brenner_brewery",
		response = "pdr_objective_stromdorf_town_seeing_brenner_brewery",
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
				"objective_stromdorf_town_seeing_brenner_brewery"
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
				"time_since_objective_stromdorf_town_seeing_brenner_brewery",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_objective_stromdorf_town_seeing_brenner_brewery",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pdr_objective_stromdorf_town_seeing_thunderwater_inn",
		response = "pdr_objective_stromdorf_town_seeing_thunderwater_inn",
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
				"objective_stromdorf_town_seeing_thunderwater_inn"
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
				"time_since_objective_stromdorf_town_seeing_thunderwater_inn",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_objective_stromdorf_town_seeing_thunderwater_inn",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pdr_objective_stromdorf_town_seeing_barber_surgeon",
		response = "pdr_objective_stromdorf_town_seeing_barber_surgeon",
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
				"objective_stromdorf_town_seeing_barber_surgeon"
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
				"time_since_objective_stromdorf_town_seeing_barber_surgeon",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_objective_stromdorf_town_seeing_barber_surgeon",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pdr_objective_stromdorf_town_seeing_tannery",
		response = "pdr_objective_stromdorf_town_seeing_tannery",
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
				"objective_stromdorf_town_seeing_tannery"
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
				"objective_stromdorf_town_seeing_tannery",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"objective_stromdorf_town_seeing_tannery",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pdr_objective_stromdorf_town_kill_emissary",
		response = "pdr_objective_stromdorf_town_kill_emissary",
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
				"objective_stromdorf_town_kill_emissary"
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
				"time_since_objective_stromdorf_town_kill_emissary",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_objective_stromdorf_town_kill_emissary",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pdr_objective_stromdorf_town_emissary_dead",
		response = "pdr_objective_stromdorf_town_emissary_dead",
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
				"objective_stromdorf_town_emissary_dead"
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
				"time_since_objective_stromdorf_town_emissary_dead",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_objective_stromdorf_town_emissary_dead",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pdr_objective_stromdorf_town_go_to_olesya",
		response = "pdr_objective_stromdorf_town_go_to_olesya",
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
				"objective_stromdorf_town_go_to_olesya"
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
				"time_since_objective_stromdorf_town_go_to_olesya",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_objective_stromdorf_town_go_to_olesya",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pdr_objective_stromdorf_town_fleeing",
		response = "pdr_objective_stromdorf_town_fleeing",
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
				"objective_stromdorf_town_fleeing"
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
				"time_since_objective_stromdorf_town_fleeing",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_objective_stromdorf_town_fleeing",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pdr_gameplay_chieftain_cleave_attack_taunt",
		response = "pdr_gameplay_chieftain_cleave_attack_taunt",
		criterias = {
			{
				"query_context",
				"concept",
				OP.EQ,
				"enemy_attack"
			},
			{
				"query_context",
				"attack_tag",
				OP.EQ,
				"special_attack_cleave"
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
				"last_played_special_attack_cleave",
				OP.TIMEDIFF,
				OP.GT,
				30
			}
		},
		on_done = {
			{
				"faction_memory",
				"last_played_special_attack_cleave",
				OP.TIMESET
			}
		}
	})
	define_rule({
		name = "pdr_gameplay_chieftain_charge_attack_taunt",
		response = "pdr_gameplay_chieftain_charge_attack_taunt",
		criterias = {
			{
				"query_context",
				"concept",
				OP.EQ,
				"enemy_attack"
			},
			{
				"query_context",
				"attack_tag",
				OP.EQ,
				"special_lunge_attack"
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
				"last_played_special_lunge_attack_taunt",
				OP.TIMEDIFF,
				OP.GT,
				10
			}
		},
		on_done = {
			{
				"faction_memory",
				"last_played_special_lunge_attack_taunt",
				OP.TIMESET
			}
		}
	})
	define_rule({
		name = "pdr_objective_stromdorf_town_intro_a",
		response = "pdr_objective_stromdorf_town_intro_a",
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
				"stromdorf_town_intro"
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
				"global_context",
				"completed_times",
				OP.LT,
				3
			},
			{
				"faction_memory",
				"time_since_stromdorf_town_intro_a",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_stromdorf_town_intro_a",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pdr_objective_stromdorf_town_intro_b",
		response = "pdr_objective_stromdorf_town_intro_b",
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
				"objective_stromdorf_town_intro_a"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"dwarf_ranger"
			},
			{
				"global_context",
				"completed_times",
				OP.LT,
				3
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
		name = "pdr_objective_stromdorf_town_intro_c",
		response = "pdr_objective_stromdorf_town_intro_c",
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
				"objective_stromdorf_town_intro_b"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"dwarf_ranger"
			},
			{
				"global_context",
				"completed_times",
				OP.LT,
				3
			},
			{
				"faction_memory",
				"time_since_stromdorf_town_intro_c",
				OP.TIMEDIFF,
				OP.GT,
				1
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_stromdorf_town_intro_c",
				OP.TIMESET
			}
		}
	})
	define_rule({
		name = "pdr_objective_stromdorf_town_emissary_anticipation",
		response = "pdr_objective_stromdorf_town_emissary_anticipation",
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
				"objective_stromdorf_town_emissary_anticipation"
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
				"time_since_objective_stromdorf_town_emissary_anticipation",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_objective_stromdorf_town_emissary_anticipation",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pdr_gameplay_chieftain_tips_special_attack_cleave",
		response = "pdr_gameplay_chieftain_tips_special_attack_cleave",
		criterias = {
			{
				"query_context",
				"concept",
				OP.EQ,
				"enemy_attack"
			},
			{
				"query_context",
				"attack_hit",
				OP.EQ,
				1
			},
			{
				"query_context",
				"attack_tag",
				OP.EQ,
				"special_attack_cleave"
			},
			{
				"user_context",
				"source_name",
				OP.EQ,
				"dwarf_ranger"
			},
			{
				"query_context",
				"target_name",
				OP.NEQ,
				"dwarf_ranger"
			},
			{
				"faction_memory",
				"time_since_last_special_attack_cleave_hit",
				OP.TIMEDIFF,
				OP.GT,
				15
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_last_special_attack_cleave_hit",
				OP.TIMESET
			}
		}
	})
	define_rule({
		name = "pdr_gameplay_chieftain_tips_special_lunge_attack_2",
		response = "pdr_gameplay_chieftain_tips_special_lunge_attack_2",
		criterias = {
			{
				"query_context",
				"concept",
				OP.EQ,
				"enemy_attack"
			},
			{
				"query_context",
				"attack_hit",
				OP.EQ,
				1
			},
			{
				"query_context",
				"attack_tag",
				OP.EQ,
				"special_lunge_attack_2"
			},
			{
				"user_context",
				"source_name",
				OP.EQ,
				"dwarf_ranger"
			},
			{
				"query_context",
				"target_name",
				OP.NEQ,
				"dwarf_ranger"
			},
			{
				"faction_memory",
				"time_since_last_special_lunge_attack_2_hit",
				OP.TIMEDIFF,
				OP.GT,
				15
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_last_special_lunge_attack_2_hit",
				OP.TIMESET
			}
		}
	})
	define_rule({
		name = "pdr_gameplay_chieftain_banter_reply",
		response = "pdr_gameplay_chieftain_banter_reply",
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
				"gameplay_banter"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"dwarf_ranger"
			},
			{
				"faction_memory",
				"time_since_gameplay_banter",
				OP.TIMEDIFF,
				OP.GT,
				10
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_gameplay_banter",
				OP.TIMESET
			}
		}
	})
	define_rule({
		name = "pdr_objective_stromdorf_town_intro_a_gt",
		response = "pdr_objective_stromdorf_town_intro_a_gt",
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
				"stromdorf_town_intro"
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
				"global_context",
				"completed_times",
				OP.GTEQ,
				6
			},
			{
				"faction_memory",
				"time_since_stromdorf_town_intro_a",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_stromdorf_town_intro_a",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pdr_objective_stromdorf_town_intro_b_gt",
		response = "pdr_objective_stromdorf_town_intro_b_gt",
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
				"objective_stromdorf_town_intro_a_gt"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"dwarf_ranger"
			},
			{
				"global_context",
				"completed_times",
				OP.GTEQ,
				6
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
		name = "pdr_objective_stromdorf_town_intro_c_gt",
		response = "pdr_objective_stromdorf_town_intro_c_gt",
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
				"objective_stromdorf_town_intro_b_gt"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"dwarf_ranger"
			},
			{
				"global_context",
				"completed_times",
				OP.GTEQ,
				6
			},
			{
				"faction_memory",
				"time_since_stromdorf_town_intro_c",
				OP.TIMEDIFF,
				OP.GT,
				1
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_stromdorf_town_intro_c",
				OP.TIMESET
			}
		}
	})
	add_dialogues({
		pdr_objective_stromdorf_town_intro_a = {
			category = "level_talk",
			database = "dwarf_ranger_stromdorf_town",
			sound_events_n = 2,
			sound_events = {
				"pdr_objective_stromdorf_town_intro_a_01",
				"pdr_objective_stromdorf_town_intro_a_02",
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
				"pdr_objective_stromdorf_town_intro_a_01",
				"pdr_objective_stromdorf_town_intro_a_02",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				4.0012,
				3.8238,
			},
		},
		pdr_objective_stromdorf_town_seeing_tannery = {
			category = "level_talk",
			database = "dwarf_ranger_stromdorf_town",
			sound_events_n = 4,
			sound_events = {
				"pdr_objective_stromdorf_town_seeing_tannery_01",
				"pdr_objective_stromdorf_town_seeing_tannery_02",
				"pdr_objective_stromdorf_town_seeing_tannery_03",
				"pdr_objective_stromdorf_town_seeing_tannery_04",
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
				"pdr_objective_stromdorf_town_seeing_tannery_01",
				"pdr_objective_stromdorf_town_seeing_tannery_02",
				"pdr_objective_stromdorf_town_seeing_tannery_03",
				"pdr_objective_stromdorf_town_seeing_tannery_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				2.2189,
				3.5725,
				2.2576,
				2.8965,
			},
		},
		pdr_objective_stromdorf_town_kill_emissary = {
			category = "level_talk",
			database = "dwarf_ranger_stromdorf_town",
			sound_events_n = 4,
			sound_events = {
				"pdr_objective_stromdorf_town_kill_emissary_01",
				"pdr_objective_stromdorf_town_kill_emissary_02",
				"pdr_objective_stromdorf_town_kill_emissary_03",
				"pdr_objective_stromdorf_town_kill_emissary_04",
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
				"pdr_objective_stromdorf_town_kill_emissary_01",
				"pdr_objective_stromdorf_town_kill_emissary_02",
				"pdr_objective_stromdorf_town_kill_emissary_03",
				"pdr_objective_stromdorf_town_kill_emissary_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				2.4685,
				2.9668,
				1.8728,
				1.7441,
			},
		},
		pdr_gameplay_chieftain_banter_reply = {
			category = "player_alerts_boss",
			database = "dwarf_ranger_stromdorf_town",
			sound_events_n = 4,
			sound_events = {
				"pdr_gameplay_chieftain_banter_reply_01",
				"pdr_gameplay_chieftain_banter_reply_02",
				"pdr_gameplay_chieftain_banter_reply_03",
				"pdr_gameplay_chieftain_banter_reply_04",
			},
			dialogue_animations_n = 4,
			dialogue_animations = {
				"dialogue_shout",
				"dialogue_shout",
				"dialogue_shout",
				"dialogue_shout",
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
				"pdr_gameplay_chieftain_banter_reply_01",
				"pdr_gameplay_chieftain_banter_reply_02",
				"pdr_gameplay_chieftain_banter_reply_03",
				"pdr_gameplay_chieftain_banter_reply_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				2.5577,
				2.4868,
				2.8579,
				3.0417,
			},
		},
		pdr_gameplay_chieftain_tips_special_attack_cleave = {
			category = "player_alerts",
			database = "dwarf_ranger_stromdorf_town",
			sound_events_n = 4,
			sound_events = {
				"pdr_gameplay_chieftain_tips_01",
				"pdr_gameplay_chieftain_tips_02",
				"pdr_gameplay_chieftain_tips_03",
				"pdr_gameplay_chieftain_tips_04",
			},
			dialogue_animations_n = 4,
			dialogue_animations = {
				"dialogue_shout",
				"dialogue_talk",
				"dialogue_talk",
				"dialogue_shout",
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
				"pdr_gameplay_chieftain_tips_01",
				"pdr_gameplay_chieftain_tips_02",
				"pdr_gameplay_chieftain_tips_03",
				"pdr_gameplay_chieftain_tips_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				1.1581,
				1.2274,
				1.6189,
				1.5556,
			},
		},
		pdr_objective_stromdorf_town_entering_reikland_gate = {
			category = "level_talk",
			database = "dwarf_ranger_stromdorf_town",
			sound_events_n = 4,
			sound_events = {
				"pdr_objective_stromdorf_town_entering_reikland_gate_01",
				"pdr_objective_stromdorf_town_entering_reikland_gate_02",
				"pdr_objective_stromdorf_town_entering_reikland_gate_03",
				"pdr_objective_stromdorf_town_entering_reikland_gate_04",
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
				"pdr_objective_stromdorf_town_entering_reikland_gate_01",
				"pdr_objective_stromdorf_town_entering_reikland_gate_02",
				"pdr_objective_stromdorf_town_entering_reikland_gate_03",
				"pdr_objective_stromdorf_town_entering_reikland_gate_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				2.8265,
				3.1382,
				3.4760,
				3.1687,
			},
		},
		pdr_objective_stromdorf_town_intro_b = {
			category = "level_talk",
			database = "dwarf_ranger_stromdorf_town",
			sound_events_n = 2,
			sound_events = {
				"pdr_objective_stromdorf_town_intro_b_01",
				"pdr_objective_stromdorf_town_intro_b_02",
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
				"pdr_objective_stromdorf_town_intro_b_01",
				"pdr_objective_stromdorf_town_intro_b_02",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				4.8519,
				3.6334,
			},
		},
		pdr_objective_stromdorf_town_seeing_barber_surgeon = {
			category = "level_talk",
			database = "dwarf_ranger_stromdorf_town",
			sound_events_n = 4,
			sound_events = {
				"pdr_objective_stromdorf_town_seeing_barber_surgeon_01",
				"pdr_objective_stromdorf_town_seeing_barber_surgeon_02",
				"pdr_objective_stromdorf_town_seeing_barber_surgeon_03",
				"pdr_objective_stromdorf_town_seeing_barber_surgeon_04",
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
				"pdr_objective_stromdorf_town_seeing_barber_surgeon_01",
				"pdr_objective_stromdorf_town_seeing_barber_surgeon_02",
				"pdr_objective_stromdorf_town_seeing_barber_surgeon_03",
				"pdr_objective_stromdorf_town_seeing_barber_surgeon_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				4.2711,
				5.2355,
				6.4237,
				5.7323,
			},
		},
		pdr_objective_stromdorf_town_fleeing = {
			category = "level_talk",
			database = "dwarf_ranger_stromdorf_town",
			sound_events_n = 4,
			sound_events = {
				"pdr_objective_stromdorf_town_fleeing_01",
				"pdr_objective_stromdorf_town_fleeing_02",
				"pdr_objective_stromdorf_town_fleeing_03",
				"pdr_objective_stromdorf_town_fleeing_04",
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
				"pdr_objective_stromdorf_town_fleeing_01",
				"pdr_objective_stromdorf_town_fleeing_02",
				"pdr_objective_stromdorf_town_fleeing_03",
				"pdr_objective_stromdorf_town_fleeing_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				3.1257,
				4.4368,
				2.8804,
				2.5733,
			},
		},
		pdr_objective_stromdorf_town_intro_c = {
			category = "level_talk",
			database = "dwarf_ranger_stromdorf_town",
			sound_events_n = 2,
			sound_events = {
				"pdr_objective_stromdorf_town_intro_c_01",
				"pdr_objective_stromdorf_town_intro_c_02",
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
				"pdr_objective_stromdorf_town_intro_c_01",
				"pdr_objective_stromdorf_town_intro_c_02",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				4.6058,
				3.5861,
			},
		},
		pdr_gameplay_chieftain_tips_special_lunge_attack_2 = {
			category = "player_alerts",
			database = "dwarf_ranger_stromdorf_town",
			sound_events_n = 4,
			sound_events = {
				"pdr_gameplay_chieftain_tips_01",
				"pdr_gameplay_chieftain_tips_02",
				"pdr_gameplay_chieftain_tips_03",
				"pdr_gameplay_chieftain_tips_04",
			},
			dialogue_animations_n = 4,
			dialogue_animations = {
				"dialogue_shout",
				"dialogue_talk",
				"dialogue_talk",
				"dialogue_shout",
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
				"pdr_gameplay_chieftain_tips_01",
				"pdr_gameplay_chieftain_tips_02",
				"pdr_gameplay_chieftain_tips_03",
				"pdr_gameplay_chieftain_tips_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				1.1581,
				1.2274,
				1.6189,
				1.5556,
			},
		},
		pdr_objective_stromdorf_town_intro_c_gt = {
			category = "level_talk",
			database = "dwarf_ranger_stromdorf_town",
			sound_events_n = 2,
			sound_events = {
				"pdr_objective_stromdorf_town_intro_c_01",
				"pdr_objective_stromdorf_town_intro_c_02",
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
				"pdr_objective_stromdorf_town_intro_c_01",
				"pdr_objective_stromdorf_town_intro_c_02",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				4.6058,
				3.5861,
			},
		},
		pdr_objective_stromdorf_town_intro_a_gt = {
			category = "level_talk",
			database = "dwarf_ranger_stromdorf_town",
			sound_events_n = 2,
			sound_events = {
				"pdr_objective_stromdorf_town_intro_a_01",
				"pdr_objective_stromdorf_town_intro_a_02",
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
				"pdr_objective_stromdorf_town_intro_a_01",
				"pdr_objective_stromdorf_town_intro_a_02",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				4.0012,
				3.8238,
			},
		},
		pdr_objective_stromdorf_town_intro_b_gt = {
			category = "level_talk",
			database = "dwarf_ranger_stromdorf_town",
			sound_events_n = 2,
			sound_events = {
				"pdr_objective_stromdorf_town_intro_b_01",
				"pdr_objective_stromdorf_town_intro_b_02",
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
				"pdr_objective_stromdorf_town_intro_b_01",
				"pdr_objective_stromdorf_town_intro_b_02",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				4.8519,
				3.6334,
			},
		},
		pdr_objective_stromdorf_town_seeing_brenner_brewery = {
			category = "level_talk",
			database = "dwarf_ranger_stromdorf_town",
			sound_events_n = 4,
			sound_events = {
				"pdr_objective_stromdorf_town_seeing_brenner_brewery_01",
				"pdr_objective_stromdorf_town_seeing_brenner_brewery_02",
				"pdr_objective_stromdorf_town_seeing_brenner_brewery_03",
				"pdr_objective_stromdorf_town_seeing_brenner_brewery_04",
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
				"pdr_objective_stromdorf_town_seeing_brenner_brewery_01",
				"pdr_objective_stromdorf_town_seeing_brenner_brewery_02",
				"pdr_objective_stromdorf_town_seeing_brenner_brewery_03",
				"pdr_objective_stromdorf_town_seeing_brenner_brewery_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				3.6202,
				6.8746,
				3.9959,
				5.3026,
			},
		},
		pdr_objective_stromdorf_town_go_to_olesya = {
			category = "level_talk",
			database = "dwarf_ranger_stromdorf_town",
			sound_events_n = 4,
			sound_events = {
				"pdr_objective_stromdorf_town_go_to_olesya_01",
				"pdr_objective_stromdorf_town_go_to_olesya_02",
				"pdr_objective_stromdorf_town_go_to_olesya_03",
				"pdr_objective_stromdorf_town_go_to_olesya_04",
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
				"pdr_objective_stromdorf_town_go_to_olesya_01",
				"pdr_objective_stromdorf_town_go_to_olesya_02",
				"pdr_objective_stromdorf_town_go_to_olesya_03",
				"pdr_objective_stromdorf_town_go_to_olesya_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				2.4176,
				3.7103,
				2.4364,
				5.5102,
			},
		},
		pdr_gameplay_chieftain_cleave_attack_taunt = {
			category = "player_alerts",
			database = "dwarf_ranger_stromdorf_town",
			sound_events_n = 4,
			sound_events = {
				"pdr_gameplay_chieftain_cleave_attack_taunt_01",
				"pdr_gameplay_chieftain_cleave_attack_taunt_02",
				"pdr_gameplay_chieftain_cleave_attack_taunt_03",
				"pdr_gameplay_chieftain_cleave_attack_taunt_04",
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
				"pdr_gameplay_chieftain_cleave_attack_taunt_01",
				"pdr_gameplay_chieftain_cleave_attack_taunt_02",
				"pdr_gameplay_chieftain_cleave_attack_taunt_03",
				"pdr_gameplay_chieftain_cleave_attack_taunt_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				1.6992,
				2.7595,
				3.4238,
				3.2639,
			},
		},
		pdr_objective_stromdorf_town_find_tannery = {
			category = "level_talk",
			database = "dwarf_ranger_stromdorf_town",
			sound_events_n = 4,
			sound_events = {
				"pdr_objective_stromdorf_town_find_tannery_01",
				"pdr_objective_stromdorf_town_find_tannery_02",
				"pdr_objective_stromdorf_town_find_tannery_03",
				"pdr_objective_stromdorf_town_find_tannery_04",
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
				"pdr_objective_stromdorf_town_find_tannery_01",
				"pdr_objective_stromdorf_town_find_tannery_02",
				"pdr_objective_stromdorf_town_find_tannery_03",
				"pdr_objective_stromdorf_town_find_tannery_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				2.8624,
				3.6885,
				1.1631,
				2.1408,
			},
		},
		pdr_gameplay_chieftain_charge_attack_taunt = {
			category = "player_alerts",
			database = "dwarf_ranger_stromdorf_town",
			sound_events_n = 4,
			sound_events = {
				"pdr_gameplay_chieftain_charge_attack_taunt_01",
				"pdr_gameplay_chieftain_charge_attack_taunt_02",
				"pdr_gameplay_chieftain_charge_attack_taunt_03",
				"pdr_gameplay_chieftain_charge_attack_taunt_04",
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
				"pdr_gameplay_chieftain_charge_attack_taunt_01",
				"pdr_gameplay_chieftain_charge_attack_taunt_02",
				"pdr_gameplay_chieftain_charge_attack_taunt_03",
				"pdr_gameplay_chieftain_charge_attack_taunt_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				2.8721,
				2.2957,
				3.5637,
				3.4925,
			},
		},
		pdr_objective_stromdorf_town_emissary_dead = {
			category = "level_talk",
			database = "dwarf_ranger_stromdorf_town",
			sound_events_n = 4,
			sound_events = {
				"pdr_objective_stromdorf_town_emissary_dead_01",
				"pdr_objective_stromdorf_town_emissary_dead_02",
				"pdr_objective_stromdorf_town_emissary_dead_03",
				"pdr_objective_stromdorf_town_emissary_dead_04",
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
				"pdr_objective_stromdorf_town_emissary_dead_01",
				"pdr_objective_stromdorf_town_emissary_dead_02",
				"pdr_objective_stromdorf_town_emissary_dead_03",
				"pdr_objective_stromdorf_town_emissary_dead_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				1.6476,
				3.6991,
				4.1294,
				4.1188,
			},
		},
		pdr_objective_stromdorf_town_emissary_anticipation = {
			category = "level_talk",
			database = "dwarf_ranger_stromdorf_town",
			sound_events_n = 4,
			sound_events = {
				"pdr_objective_stromdorf_town_emissary_anticipation_01",
				"pdr_objective_stromdorf_town_emissary_anticipation_02",
				"pdr_objective_stromdorf_town_emissary_anticipation_03",
				"pdr_objective_stromdorf_town_emissary_anticipation_04",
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
				"pdr_objective_stromdorf_town_emissary_anticipation_01",
				"pdr_objective_stromdorf_town_emissary_anticipation_02",
				"pdr_objective_stromdorf_town_emissary_anticipation_03",
				"pdr_objective_stromdorf_town_emissary_anticipation_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				4.0169,
				1.8739,
				1.7765,
				1.7809,
			},
		},
		pdr_objective_stromdorf_town_seeing_thunderwater_inn = {
			category = "level_talk",
			database = "dwarf_ranger_stromdorf_town",
			sound_events_n = 4,
			sound_events = {
				"pdr_objective_stromdorf_town_seeing_thunderwater_inn_01",
				"pdr_objective_stromdorf_town_seeing_thunderwater_inn_02",
				"pdr_objective_stromdorf_town_seeing_thunderwater_inn_03",
				"pdr_objective_stromdorf_town_seeing_thunderwater_inn_04",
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
				"pdr_objective_stromdorf_town_seeing_thunderwater_inn_01",
				"pdr_objective_stromdorf_town_seeing_thunderwater_inn_02",
				"pdr_objective_stromdorf_town_seeing_thunderwater_inn_03",
				"pdr_objective_stromdorf_town_seeing_thunderwater_inn_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				3.9772,
				5.0449,
				4.8887,
				4.9179,
			},
		},
	})
end
