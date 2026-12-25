-- Vermintide 1's dialogues/generated/wood_elf_stromdorf_town.lua, with each line's length in seconds.
-- tools/port_sounds_and_lines.py writes this file.
return function ()
	define_rule({
		name = "pwe_objective_stromdorf_town_enter_stromdorf",
		response = "pwe_objective_stromdorf_town_enter_stromdorf",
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
				"objective_stromdorf_town_enter_stromdorf"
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
				"time_since_objective_stromdorf_town_enter_stromdorf",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_objective_stromdorf_town_enter_stromdorf",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pwe_objective_stromdorf_town_entering_reikland_gate",
		response = "pwe_objective_stromdorf_town_entering_reikland_gate",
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
		name = "pwe_objective_stromdorf_town_find_tannery",
		response = "pwe_objective_stromdorf_town_find_tannery",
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
		name = "pwe_objective_stromdorf_town_seeing_well",
		response = "pwe_objective_stromdorf_town_seeing_well",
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
				"objective_stromdorf_town_seeing_well"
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
				"time_since_objective_stromdorf_town_seeing_well",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_objective_stromdorf_town_seeing_well",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pwe_objective_stromdorf_town_seeing_shallya_shrine",
		response = "pwe_objective_stromdorf_town_seeing_shallya_shrine",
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
				"objective_stromdorf_town_seeing_shallya_shrine"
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
				"time_since_objective_stromdorf_town_seeing_shallya_shrine",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_objective_stromdorf_town_seeing_shallya_shrine",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pwe_objective_stromdorf_town_seeing_tannery",
		response = "pwe_objective_stromdorf_town_seeing_tannery",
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
				"time_since_objective_stromdorf_town_seeing_tannery",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_objective_stromdorf_town_seeing_tannery",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pwe_objective_stromdorf_town_kill_emissary",
		response = "pwe_objective_stromdorf_town_kill_emissary",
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
		name = "pwe_objective_stromdorf_town_emissary_dead",
		response = "pwe_objective_stromdorf_town_emissary_dead",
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
				"objective_objective_stromdorf_town_emissary_dead",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"objective_objective_stromdorf_town_emissary_dead",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pwe_objective_stromdorf_town_go_to_olesya",
		response = "pwe_objective_stromdorf_town_go_to_olesya",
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
		name = "pwe_objective_stromdorf_town_suspicions",
		response = "pwe_objective_stromdorf_town_suspicions",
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
				"objective_stromdorf_town_suspicions"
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
				"time_since_objective_stromdorf_town_suspicions",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_objective_stromdorf_town_suspicions",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pwe_objective_stromdorf_town_more_suspicions",
		response = "pwe_objective_stromdorf_town_more_suspicions",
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
				"objective_stromdorf_town_more_suspicions"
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
				"time_since_objective_stromdorf_town_more_suspicions",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_objective_stromdorf_town_more_suspicions",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pwe_objective_stromdorf_town_fleeing",
		response = "pwe_objective_stromdorf_town_fleeing",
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
		name = "pwe_gameplay_chieftain_charge_attack_taunt",
		response = "pwe_gameplay_chieftain_charge_attack_taunt",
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
		name = "pwe_gameplay_chieftain_cleave_attack_taunt",
		response = "pwe_gameplay_chieftain_cleave_attack_taunt",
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
		name = "pwe_objective_stromdorf_town_intro_a",
		response = "pwe_objective_stromdorf_town_intro_a",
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
				"wood_elf"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"wood_elf"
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
		name = "pwe_objective_stromdorf_town_intro_b",
		response = "pwe_objective_stromdorf_town_intro_b",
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
				"wood_elf"
			},
			{
				"global_context",
				"completed_times",
				OP.LT,
				3
			},
			{
				"faction_memory",
				"time_since_stromdorf_town_intro_b",
				OP.TIMEDIFF,
				OP.GT,
				1
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_stromdorf_town_intro_b",
				OP.TIMESET
			}
		}
	})
	define_rule({
		name = "pwe_objective_stromdorf_town_intro_c",
		response = "pwe_objective_stromdorf_town_intro_c",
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
				"wood_elf"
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
		name = "pwe_gameplay_chieftain_banter_reply",
		response = "pwe_gameplay_chieftain_banter_reply",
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
				"wood_elf"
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
		name = "pwe_gameplay_chieftain_tips_special_attack_cleave",
		response = "pwe_gameplay_chieftain_tips_special_attack_cleave",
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
				"wood_elf"
			},
			{
				"query_context",
				"target_name",
				OP.NEQ,
				"wood_elf"
			},
			{
				"faction_memory",
				"time_since_last_special_attack_cleave_hit",
				OP.TIMEDIFF,
				OP.GT,
				30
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
		name = "pwe_gameplay_chieftain_tips_special_lunge_attack_2",
		response = "pwe_gameplay_chieftain_tips_special_lunge_attack_2",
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
				"wood_elf"
			},
			{
				"query_context",
				"target_name",
				OP.NEQ,
				"wood_elf"
			},
			{
				"faction_memory",
				"time_since_last_special_lunge_attack_2_hit",
				OP.TIMEDIFF,
				OP.GT,
				30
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
		name = "pwe_objective_stromdorf_town_intro_a_gt",
		response = "pwe_objective_stromdorf_town_intro_a_gt",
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
				"wood_elf"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"wood_elf"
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
		name = "pwe_objective_stromdorf_town_intro_b_gt",
		response = "pwe_objective_stromdorf_town_intro_b_gt",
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
				"wood_elf"
			},
			{
				"global_context",
				"completed_times",
				OP.GTEQ,
				6
			},
			{
				"faction_memory",
				"time_since_stromdorf_town_intro_b",
				OP.TIMEDIFF,
				OP.GT,
				1
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_stromdorf_town_intro_b",
				OP.TIMESET
			}
		}
	})
	define_rule({
		name = "pwe_objective_stromdorf_town_intro_c_gt",
		response = "pwe_objective_stromdorf_town_intro_c_gt",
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
				"wood_elf"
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
		pwe_gameplay_chieftain_tips_special_lunge_attack_2 = {
			category = "player_alerts",
			database = "wood_elf_stromdorf_town",
			sound_events_n = 2,
			sound_events = {
				"pwe_gameplay_chieftain_tips_03",
				"pwe_gameplay_chieftain_tips_04",
			},
			dialogue_animations_n = 2,
			dialogue_animations = {
				"dialogue_talk",
				"dialogue_shout",
			},
			face_animations_n = 2,
			face_animations = {
				"face_concerned",
				"face_concerned",
			},
			localization_strings_n = 2,
			localization_strings = {
				"pwe_gameplay_chieftain_tips_03",
				"pwe_gameplay_chieftain_tips_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				2.2063,
				2.6766,
			},
		},
		pwe_objective_stromdorf_town_emissary_dead = {
			category = "level_talk",
			database = "wood_elf_stromdorf_town",
			sound_events_n = 4,
			sound_events = {
				"pwe_objective_stromdorf_town_emissary_dead_01",
				"pwe_objective_stromdorf_town_emissary_dead_02",
				"pwe_objective_stromdorf_town_emissary_dead_03",
				"pwe_objective_stromdorf_town_emissary_dead_04",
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
				"pwe_objective_stromdorf_town_emissary_dead_01",
				"pwe_objective_stromdorf_town_emissary_dead_02",
				"pwe_objective_stromdorf_town_emissary_dead_03",
				"pwe_objective_stromdorf_town_emissary_dead_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				3.0301,
				6.1114,
				5.2949,
				3.7990,
			},
		},
		pwe_objective_stromdorf_town_intro_a_gt = {
			category = "level_talk",
			database = "wood_elf_stromdorf_town",
			sound_events_n = 2,
			sound_events = {
				"pwe_objective_stromdorf_town_intro_a_01",
				"pwe_objective_stromdorf_town_intro_a_02",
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
				"pwe_objective_stromdorf_town_intro_a_01",
				"pwe_objective_stromdorf_town_intro_a_02",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				3.9368,
				4.6462,
			},
		},
		pwe_gameplay_chieftain_cleave_attack_taunt = {
			category = "player_alerts",
			database = "wood_elf_stromdorf_town",
			sound_events_n = 4,
			sound_events = {
				"pwe_gameplay_chieftain_cleave_attack_taunt_01",
				"pwe_gameplay_chieftain_cleave_attack_taunt_02",
				"pwe_gameplay_chieftain_cleave_attack_taunt_03",
				"pwe_gameplay_chieftain_cleave_attack_taunt_04",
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
				"pwe_gameplay_chieftain_cleave_attack_taunt_01",
				"pwe_gameplay_chieftain_cleave_attack_taunt_02",
				"pwe_gameplay_chieftain_cleave_attack_taunt_03",
				"pwe_gameplay_chieftain_cleave_attack_taunt_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				2.6426,
				1.4087,
				2.3278,
				1.6856,
			},
		},
		pwe_gameplay_chieftain_charge_attack_taunt = {
			category = "player_alerts",
			database = "wood_elf_stromdorf_town",
			sound_events_n = 4,
			sound_events = {
				"pwe_gameplay_chieftain_charge_attack_taunt_01",
				"pwe_gameplay_chieftain_charge_attack_taunt_02",
				"pwe_gameplay_chieftain_charge_attack_taunt_03",
				"pwe_gameplay_chieftain_charge_attack_taunt_04",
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
				"pwe_gameplay_chieftain_charge_attack_taunt_01",
				"pwe_gameplay_chieftain_charge_attack_taunt_02",
				"pwe_gameplay_chieftain_charge_attack_taunt_03",
				"pwe_gameplay_chieftain_charge_attack_taunt_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				2.1319,
				2.3004,
				3.0881,
				2.5943,
			},
		},
		pwe_objective_stromdorf_town_go_to_olesya = {
			category = "level_talk",
			database = "wood_elf_stromdorf_town",
			sound_events_n = 4,
			sound_events = {
				"pwe_objective_stromdorf_town_go_to_olesya_01",
				"pwe_objective_stromdorf_town_go_to_olesya_02",
				"pwe_objective_stromdorf_town_go_to_olesya_03",
				"pwe_objective_stromdorf_town_go_to_olesya_04",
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
				"pwe_objective_stromdorf_town_go_to_olesya_01",
				"pwe_objective_stromdorf_town_go_to_olesya_02",
				"pwe_objective_stromdorf_town_go_to_olesya_03",
				"pwe_objective_stromdorf_town_go_to_olesya_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				2.2354,
				3.0468,
				1.7398,
				4.1226,
			},
		},
		pwe_objective_stromdorf_town_find_tannery = {
			category = "level_talk",
			database = "wood_elf_stromdorf_town",
			sound_events_n = 4,
			sound_events = {
				"pwe_objective_stromdorf_town_find_tannery_01",
				"pwe_objective_stromdorf_town_find_tannery_02",
				"pwe_objective_stromdorf_town_find_tannery_03",
				"pwe_objective_stromdorf_town_find_tannery_04",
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
				"pwe_objective_stromdorf_town_find_tannery_01",
				"pwe_objective_stromdorf_town_find_tannery_02",
				"pwe_objective_stromdorf_town_find_tannery_03",
				"pwe_objective_stromdorf_town_find_tannery_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				5.4627,
				3.3799,
				6.0047,
				2.4896,
			},
		},
		pwe_objective_stromdorf_town_enter_stromdorf = {
			category = "level_talk",
			database = "wood_elf_stromdorf_town",
			sound_events_n = 4,
			sound_events = {
				"pwe_objective_stromdorf_town_enter_stromdorf_01",
				"pwe_objective_stromdorf_town_enter_stromdorf_02",
				"pwe_objective_stromdorf_town_enter_stromdorf_03",
				"pwe_objective_stromdorf_town_enter_stromdorf_04",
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
				"pwe_objective_stromdorf_town_enter_stromdorf_01",
				"pwe_objective_stromdorf_town_enter_stromdorf_02",
				"pwe_objective_stromdorf_town_enter_stromdorf_03",
				"pwe_objective_stromdorf_town_enter_stromdorf_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				3.7546,
				2.3874,
				4.3250,
				4.7524,
			},
		},
		pwe_objective_stromdorf_town_suspicions = {
			category = "level_talk",
			database = "wood_elf_stromdorf_town",
			sound_events_n = 4,
			sound_events = {
				"pwe_objective_stromdorf_town_suspicions_01",
				"pwe_objective_stromdorf_town_suspicions_02",
				"pwe_objective_stromdorf_town_suspicions_03",
				"pwe_objective_stromdorf_town_suspicions_04",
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
				"pwe_objective_stromdorf_town_suspicions_01",
				"pwe_objective_stromdorf_town_suspicions_02",
				"pwe_objective_stromdorf_town_suspicions_03",
				"pwe_objective_stromdorf_town_suspicions_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				7.5424,
				6.1844,
				7.3239,
				9.0805,
			},
		},
		pwe_objective_stromdorf_town_seeing_tannery = {
			category = "level_talk",
			database = "wood_elf_stromdorf_town",
			sound_events_n = 4,
			sound_events = {
				"pwe_objective_stromdorf_town_seeing_tannery_01",
				"pwe_objective_stromdorf_town_seeing_tannery_02",
				"pwe_objective_stromdorf_town_seeing_tannery_03",
				"pwe_objective_stromdorf_town_seeing_tannery_04",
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
				"pwe_objective_stromdorf_town_seeing_tannery_01",
				"pwe_objective_stromdorf_town_seeing_tannery_02",
				"pwe_objective_stromdorf_town_seeing_tannery_03",
				"pwe_objective_stromdorf_town_seeing_tannery_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				2.2409,
				1.9889,
				2.7901,
				3.7329,
			},
		},
		pwe_objective_stromdorf_town_intro_c_gt = {
			category = "level_talk",
			database = "wood_elf_stromdorf_town",
			sound_events_n = 2,
			sound_events = {
				"pwe_objective_stromdorf_town_intro_c_01",
				"pwe_objective_stromdorf_town_intro_c_02",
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
				"pwe_objective_stromdorf_town_intro_c_01",
				"pwe_objective_stromdorf_town_intro_c_02",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				5.6528,
				5.4360,
			},
		},
		pwe_objective_stromdorf_town_seeing_well = {
			category = "level_talk",
			database = "wood_elf_stromdorf_town",
			sound_events_n = 4,
			sound_events = {
				"pwe_objective_stromdorf_town_seeing_well_01",
				"pwe_objective_stromdorf_town_seeing_well_02",
				"pwe_objective_stromdorf_town_seeing_well_03",
				"pwe_objective_stromdorf_town_seeing_well_04",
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
				"pwe_objective_stromdorf_town_seeing_well_01",
				"pwe_objective_stromdorf_town_seeing_well_02",
				"pwe_objective_stromdorf_town_seeing_well_03",
				"pwe_objective_stromdorf_town_seeing_well_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				3.0392,
				5.3566,
				5.8518,
				4.7964,
			},
		},
		pwe_objective_stromdorf_town_kill_emissary = {
			category = "level_talk",
			database = "wood_elf_stromdorf_town",
			sound_events_n = 4,
			sound_events = {
				"pwe_objective_stromdorf_town_kill_emissary_01",
				"pwe_objective_stromdorf_town_kill_emissary_02",
				"pwe_objective_stromdorf_town_kill_emissary_03",
				"pwe_objective_stromdorf_town_kill_emissary_04",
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
				"pwe_objective_stromdorf_town_kill_emissary_01",
				"pwe_objective_stromdorf_town_kill_emissary_02",
				"pwe_objective_stromdorf_town_kill_emissary_03",
				"pwe_objective_stromdorf_town_kill_emissary_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				3.5233,
				2.2437,
				3.1713,
				3.3145,
			},
		},
		pwe_objective_stromdorf_town_seeing_shallya_shrine = {
			category = "level_talk",
			database = "wood_elf_stromdorf_town",
			sound_events_n = 4,
			sound_events = {
				"pwe_objective_stromdorf_town_seeing_shallya_shrine_01",
				"pwe_objective_stromdorf_town_seeing_shallya_shrine_02",
				"pwe_objective_stromdorf_town_seeing_shallya_shrine_03",
				"pwe_objective_stromdorf_town_seeing_shallya_shrine_04",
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
				"pwe_objective_stromdorf_town_seeing_shallya_shrine_01",
				"pwe_objective_stromdorf_town_seeing_shallya_shrine_02",
				"pwe_objective_stromdorf_town_seeing_shallya_shrine_03",
				"pwe_objective_stromdorf_town_seeing_shallya_shrine_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				4.4817,
				2.1361,
				6.7368,
				4.8936,
			},
		},
		pwe_gameplay_chieftain_tips_special_attack_cleave = {
			category = "player_alerts",
			database = "wood_elf_stromdorf_town",
			sound_events_n = 2,
			sound_events = {
				"pwe_gameplay_chieftain_tips_03",
				"pwe_gameplay_chieftain_tips_04",
			},
			dialogue_animations_n = 2,
			dialogue_animations = {
				"dialogue_talk",
				"dialogue_shout",
			},
			face_animations_n = 2,
			face_animations = {
				"face_concerned",
				"face_concerned",
			},
			localization_strings_n = 2,
			localization_strings = {
				"pwe_gameplay_chieftain_tips_03",
				"pwe_gameplay_chieftain_tips_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				2.2063,
				2.6766,
			},
		},
		pwe_objective_stromdorf_town_fleeing = {
			category = "level_talk",
			database = "wood_elf_stromdorf_town",
			sound_events_n = 4,
			sound_events = {
				"pwe_objective_stromdorf_town_fleeing_01",
				"pwe_objective_stromdorf_town_fleeing_02",
				"pwe_objective_stromdorf_town_fleeing_03",
				"pwe_objective_stromdorf_town_fleeing_04",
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
				"pwe_objective_stromdorf_town_fleeing_01",
				"pwe_objective_stromdorf_town_fleeing_02",
				"pwe_objective_stromdorf_town_fleeing_03",
				"pwe_objective_stromdorf_town_fleeing_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				2.8065,
				3.2074,
				2.2729,
				3.2292,
			},
		},
		pwe_objective_stromdorf_town_intro_b_gt = {
			category = "level_talk",
			database = "wood_elf_stromdorf_town",
			sound_events_n = 2,
			sound_events = {
				"pwe_objective_stromdorf_town_intro_b_01",
				"pwe_objective_stromdorf_town_intro_b_02",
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
				"pwe_objective_stromdorf_town_intro_b_01",
				"pwe_objective_stromdorf_town_intro_b_02",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				3.9068,
				6.0346,
			},
		},
		pwe_objective_stromdorf_town_entering_reikland_gate = {
			category = "level_talk",
			database = "wood_elf_stromdorf_town",
			sound_events_n = 4,
			sound_events = {
				"pwe_objective_stromdorf_town_entering_reikland_gate_01",
				"pwe_objective_stromdorf_town_entering_reikland_gate_02",
				"pwe_objective_stromdorf_town_entering_reikland_gate_03",
				"pwe_objective_stromdorf_town_entering_reikland_gate_04",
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
				"pwe_objective_stromdorf_town_entering_reikland_gate_01",
				"pwe_objective_stromdorf_town_entering_reikland_gate_02",
				"pwe_objective_stromdorf_town_entering_reikland_gate_03",
				"pwe_objective_stromdorf_town_entering_reikland_gate_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				3.2398,
				6.3311,
				5.4663,
				4.1457,
			},
		},
		pwe_gameplay_chieftain_banter_reply = {
			category = "player_alerts_boss",
			database = "wood_elf_stromdorf_town",
			sound_events_n = 4,
			sound_events = {
				"pwe_gameplay_chieftain_banter_reply_01",
				"pwe_gameplay_chieftain_banter_reply_02",
				"pwe_gameplay_chieftain_banter_reply_03",
				"pwe_gameplay_chieftain_banter_reply_04",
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
				"pwe_gameplay_chieftain_banter_reply_01",
				"pwe_gameplay_chieftain_banter_reply_02",
				"pwe_gameplay_chieftain_banter_reply_03",
				"pwe_gameplay_chieftain_banter_reply_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				1.3303,
				1.0254,
				3.0419,
				4.0109,
			},
		},
		pwe_objective_stromdorf_town_intro_c = {
			category = "level_talk",
			database = "wood_elf_stromdorf_town",
			sound_events_n = 2,
			sound_events = {
				"pwe_objective_stromdorf_town_intro_c_01",
				"pwe_objective_stromdorf_town_intro_c_02",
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
				"pwe_objective_stromdorf_town_intro_c_01",
				"pwe_objective_stromdorf_town_intro_c_02",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				5.6528,
				5.4360,
			},
		},
		pwe_objective_stromdorf_town_intro_a = {
			category = "level_talk",
			database = "wood_elf_stromdorf_town",
			sound_events_n = 2,
			sound_events = {
				"pwe_objective_stromdorf_town_intro_a_01",
				"pwe_objective_stromdorf_town_intro_a_02",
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
				"pwe_objective_stromdorf_town_intro_a_01",
				"pwe_objective_stromdorf_town_intro_a_02",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				3.9368,
				4.6462,
			},
		},
		pwe_objective_stromdorf_town_intro_b = {
			category = "level_talk",
			database = "wood_elf_stromdorf_town",
			sound_events_n = 2,
			sound_events = {
				"pwe_objective_stromdorf_town_intro_b_01",
				"pwe_objective_stromdorf_town_intro_b_02",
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
				"pwe_objective_stromdorf_town_intro_b_01",
				"pwe_objective_stromdorf_town_intro_b_02",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				3.9068,
				6.0346,
			},
		},
		pwe_objective_stromdorf_town_more_suspicions = {
			category = "level_talk",
			database = "wood_elf_stromdorf_town",
			sound_events_n = 4,
			sound_events = {
				"pwe_objective_stromdorf_town_more_suspicions_01",
				"pwe_objective_stromdorf_town_more_suspicions_02",
				"pwe_objective_stromdorf_town_more_suspicions_03",
				"pwe_objective_stromdorf_town_more_suspicions_04",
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
				"pwe_objective_stromdorf_town_more_suspicions_01",
				"pwe_objective_stromdorf_town_more_suspicions_02",
				"pwe_objective_stromdorf_town_more_suspicions_03",
				"pwe_objective_stromdorf_town_more_suspicions_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				7.0706,
				6.9896,
				4.2618,
				4.0568,
			},
		},
	})
end
