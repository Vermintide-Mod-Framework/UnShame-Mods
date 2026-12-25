-- Vermintide 1's dialogues/generated/empire_soldier_stromdorf_town.lua, with each line's length in seconds.
-- tools/port_sounds_and_lines.py writes this file.
return function ()
	define_rule({
		name = "pes_objective_stromdorf_town_enter_stromdorf",
		response = "pes_objective_stromdorf_town_enter_stromdorf",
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
		name = "pes_objective_stromdorf_town_walking_coffin_road",
		response = "pes_objective_stromdorf_town_walking_coffin_road",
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
				"objective_stromdorf_town_walking_coffin_road"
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
				"time_since_objective_stromdorf_town_walking_coffin_road",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_objective_stromdorf_town_walking_coffin_road",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pes_objective_stromdorf_town_seeing_field_of_verena",
		response = "pes_objective_stromdorf_town_seeing_field_of_verena",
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
				"objective_stromdorf_town_seeing_field_of_verena"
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
				"time_since_objective_stromdorf_town_seeing_field_of_verena",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_objective_stromdorf_town_seeing_field_of_verena",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pes_objective_stromdorf_town_entering_reikland_gate",
		response = "pes_objective_stromdorf_town_entering_reikland_gate",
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
		name = "pes_objective_stromdorf_town_find_tannery",
		response = "pes_objective_stromdorf_town_find_tannery",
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
		name = "pes_objective_stromdorf_town_seeing_barracks",
		response = "pes_objective_stromdorf_town_seeing_barracks",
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
				"objective_stromdorf_town_seeing_barracks"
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
				"time_since_objective_stromdorf_town_seeing_barracks",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_objective_stromdorf_town_seeing_barracks",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pes_objective_stromdorf_town_seeing_kesslers_office",
		response = "pes_objective_stromdorf_town_seeing_kesslers_office",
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
				"objective_stromdorf_town_seeing_kesslers_office"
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
				"time_since_objective_stromdorf_town_seeing_kesslers_office",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"faction_memory",
				"time_since_objective_stromdorf_town_seeing_kesslers_office",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "pes_objective_stromdorf_town_seeing_brenner_brewery",
		response = "pes_objective_stromdorf_town_seeing_brenner_brewery",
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
		name = "pes_objective_stromdorf_town_seeing_thunderwater_inn",
		response = "pes_objective_stromdorf_town_seeing_thunderwater_inn",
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
		name = "pes_objective_stromdorf_town_seeing_tannery",
		response = "pes_objective_stromdorf_town_seeing_tannery",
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
		name = "pes_objective_stromdorf_town_kill_emissary",
		response = "pes_objective_stromdorf_town_kill_emissary",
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
		name = "pes_objective_stromdorf_town_emissary_dead",
		response = "pes_objective_stromdorf_town_emissary_dead",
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
		name = "pes_objective_stromdorf_town_go_to_olesya",
		response = "pes_objective_stromdorf_town_go_to_olesya",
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
		name = "pes_objective_stromdorf_town_fleeing",
		response = "pes_objective_stromdorf_town_fleeing",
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
		name = "pes_gameplay_chieftain_cleave_attack_taunt",
		response = "pes_gameplay_chieftain_cleave_attack_taunt",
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
		name = "pes_gameplay_chieftain_charge_attack_taunt",
		response = "pes_gameplay_chieftain_charge_attack_taunt",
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
		name = "pes_objective_stromdorf_town_intro_a",
		response = "pes_objective_stromdorf_town_intro_a",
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
				"empire_soldier"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"empire_soldier"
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
		name = "pes_objective_stromdorf_town_intro_b",
		response = "pes_objective_stromdorf_town_intro_b",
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
				"empire_soldier"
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
		name = "pes_objective_stromdorf_town_intro_c",
		response = "pes_objective_stromdorf_town_intro_c",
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
				"empire_soldier"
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
		name = "pes_objective_stromdorf_town_emissary_anticipation",
		response = "pes_objective_stromdorf_town_emissary_anticipation",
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
		name = "pes_gameplay_chieftain_tips_special_attack_cleave",
		response = "pes_gameplay_chieftain_tips_special_attack_cleave",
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
				"empire_soldier"
			},
			{
				"query_context",
				"target_name",
				OP.NEQ,
				"empire_soldier"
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
		name = "pes_gameplay_chieftain_tips_special_lunge_attack_2",
		response = "pes_gameplay_chieftain_tips_special_lunge_attack_2",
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
				"empire_soldier"
			},
			{
				"query_context",
				"target_name",
				OP.NEQ,
				"empire_soldier"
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
		name = "pes_gameplay_chieftain_banter_reply",
		response = "pes_gameplay_chieftain_banter_reply",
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
				"empire_soldier"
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
		name = "pes_objective_stromdorf_town_intro_a_gt",
		response = "pes_objective_stromdorf_town_intro_a_gt",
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
				"empire_soldier"
			},
			{
				"user_context",
				"player_profile",
				OP.EQ,
				"empire_soldier"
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
		name = "pes_objective_stromdorf_town_intro_b_gt",
		response = "pes_objective_stromdorf_town_intro_b_gt",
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
				"empire_soldier"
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
		name = "pes_objective_stromdorf_town_intro_c_gt",
		response = "pes_objective_stromdorf_town_intro_c_gt",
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
				"empire_soldier"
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
		pes_objective_stromdorf_town_seeing_tannery = {
			category = "level_talk",
			database = "empire_soldier_stromdorf_town",
			sound_events_n = 4,
			sound_events = {
				"pes_objective_stromdorf_town_seeing_tannery_01",
				"pes_objective_stromdorf_town_seeing_tannery_02",
				"pes_objective_stromdorf_town_seeing_tannery_03",
				"pes_objective_stromdorf_town_seeing_tannery_04",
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
				"pes_objective_stromdorf_town_seeing_tannery_01",
				"pes_objective_stromdorf_town_seeing_tannery_02",
				"pes_objective_stromdorf_town_seeing_tannery_03",
				"pes_objective_stromdorf_town_seeing_tannery_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				3.2681,
				2.8215,
				3.6115,
				2.6182,
			},
		},
		pes_objective_stromdorf_town_seeing_field_of_verena = {
			category = "level_talk",
			database = "empire_soldier_stromdorf_town",
			sound_events_n = 4,
			sound_events = {
				"pes_objective_stromdorf_town_seeing_field_of_verena_01",
				"pes_objective_stromdorf_town_seeing_field_of_verena_02",
				"pes_objective_stromdorf_town_seeing_field_of_verena_03",
				"pes_objective_stromdorf_town_seeing_field_of_verena_04",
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
				"pes_objective_stromdorf_town_seeing_field_of_verena_01",
				"pes_objective_stromdorf_town_seeing_field_of_verena_02",
				"pes_objective_stromdorf_town_seeing_field_of_verena_03",
				"pes_objective_stromdorf_town_seeing_field_of_verena_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				4.2036,
				6.2914,
				6.4894,
				6.0637,
			},
		},
		pes_gameplay_chieftain_banter_reply = {
			category = "player_alerts_boss",
			database = "empire_soldier_stromdorf_town",
			sound_events_n = 4,
			sound_events = {
				"pes_gameplay_chieftain_banter_reply_01",
				"pes_gameplay_chieftain_banter_reply_02",
				"pes_gameplay_chieftain_banter_reply_03",
				"pes_gameplay_chieftain_banter_reply_04",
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
				"pes_gameplay_chieftain_banter_reply_01",
				"pes_gameplay_chieftain_banter_reply_02",
				"pes_gameplay_chieftain_banter_reply_03",
				"pes_gameplay_chieftain_banter_reply_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				2.1919,
				3.0510,
				2.1499,
				2.5030,
			},
		},
		pes_objective_stromdorf_town_kill_emissary = {
			category = "level_talk",
			database = "empire_soldier_stromdorf_town",
			sound_events_n = 4,
			sound_events = {
				"pes_objective_stromdorf_town_kill_emissary_01",
				"pes_objective_stromdorf_town_kill_emissary_02",
				"pes_objective_stromdorf_town_kill_emissary_03",
				"pes_objective_stromdorf_town_kill_emissary_04",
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
				"pes_objective_stromdorf_town_kill_emissary_01",
				"pes_objective_stromdorf_town_kill_emissary_02",
				"pes_objective_stromdorf_town_kill_emissary_03",
				"pes_objective_stromdorf_town_kill_emissary_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				2.2356,
				5.1259,
				2.4846,
				2.0548,
			},
		},
		pes_objective_stromdorf_town_entering_reikland_gate = {
			category = "level_talk",
			database = "empire_soldier_stromdorf_town",
			sound_events_n = 4,
			sound_events = {
				"pes_objective_stromdorf_town_entering_reikland_gate_01",
				"pes_objective_stromdorf_town_entering_reikland_gate_02",
				"pes_objective_stromdorf_town_entering_reikland_gate_03",
				"pes_objective_stromdorf_town_entering_reikland_gate_04",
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
				"pes_objective_stromdorf_town_entering_reikland_gate_01",
				"pes_objective_stromdorf_town_entering_reikland_gate_02",
				"pes_objective_stromdorf_town_entering_reikland_gate_03",
				"pes_objective_stromdorf_town_entering_reikland_gate_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				6.8264,
				3.7256,
				3.5260,
				3.4316,
			},
		},
		pes_gameplay_chieftain_tips_special_attack_cleave = {
			category = "player_alerts",
			database = "empire_soldier_stromdorf_town",
			sound_events_n = 4,
			sound_events = {
				"pes_gameplay_chieftain_tips_01",
				"pes_gameplay_chieftain_tips_02",
				"pes_gameplay_chieftain_tips_03",
				"pes_gameplay_chieftain_tips_04",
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
				"pes_gameplay_chieftain_tips_01",
				"pes_gameplay_chieftain_tips_02",
				"pes_gameplay_chieftain_tips_03",
				"pes_gameplay_chieftain_tips_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				1.7266,
				1.3058,
				1.1955,
				2.0548,
			},
		},
		pes_objective_stromdorf_town_intro_b = {
			category = "level_talk",
			database = "empire_soldier_stromdorf_town",
			sound_events_n = 2,
			sound_events = {
				"pes_objective_stromdorf_town_intro_b_01",
				"pes_objective_stromdorf_town_intro_b_02",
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
				"pes_objective_stromdorf_town_intro_b_01",
				"pes_objective_stromdorf_town_intro_b_02",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				3.6935,
				2.8720,
			},
		},
		pes_objective_stromdorf_town_walking_coffin_road = {
			category = "level_talk",
			database = "empire_soldier_stromdorf_town",
			sound_events_n = 4,
			sound_events = {
				"pes_objective_stromdorf_town_walking_coffin_road_01",
				"pes_objective_stromdorf_town_walking_coffin_road_02",
				"pes_objective_stromdorf_town_walking_coffin_road_03",
				"pes_objective_stromdorf_town_walking_coffin_road_04",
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
				"pes_objective_stromdorf_town_walking_coffin_road_01",
				"pes_objective_stromdorf_town_walking_coffin_road_02",
				"pes_objective_stromdorf_town_walking_coffin_road_03",
				"pes_objective_stromdorf_town_walking_coffin_road_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				6.1166,
				3.5840,
				4.1024,
				6.9296,
			},
		},
		pes_objective_stromdorf_town_fleeing = {
			category = "level_talk",
			database = "empire_soldier_stromdorf_town",
			sound_events_n = 4,
			sound_events = {
				"pes_objective_stromdorf_town_fleeing_01",
				"pes_objective_stromdorf_town_fleeing_02",
				"pes_objective_stromdorf_town_fleeing_03",
				"pes_objective_stromdorf_town_fleeing_04",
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
				"pes_objective_stromdorf_town_fleeing_01",
				"pes_objective_stromdorf_town_fleeing_02",
				"pes_objective_stromdorf_town_fleeing_03",
				"pes_objective_stromdorf_town_fleeing_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				3.1584,
				3.7314,
				2.8511,
				4.2312,
			},
		},
		pes_objective_stromdorf_town_intro_c_gt = {
			category = "level_talk",
			database = "empire_soldier_stromdorf_town",
			sound_events_n = 2,
			sound_events = {
				"pes_objective_stromdorf_town_intro_c_01",
				"pes_objective_stromdorf_town_intro_c_02",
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
				"pes_objective_stromdorf_town_intro_c_01",
				"pes_objective_stromdorf_town_intro_c_02",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				3.4931,
				6.4698,
			},
		},
		pes_objective_stromdorf_town_intro_b_gt = {
			category = "level_talk",
			database = "empire_soldier_stromdorf_town",
			sound_events_n = 2,
			sound_events = {
				"pes_objective_stromdorf_town_intro_b_01",
				"pes_objective_stromdorf_town_intro_b_02",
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
				"pes_objective_stromdorf_town_intro_b_01",
				"pes_objective_stromdorf_town_intro_b_02",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				3.6935,
				2.8720,
			},
		},
		pes_objective_stromdorf_town_intro_c = {
			category = "level_talk",
			database = "empire_soldier_stromdorf_town",
			sound_events_n = 2,
			sound_events = {
				"pes_objective_stromdorf_town_intro_c_01",
				"pes_objective_stromdorf_town_intro_c_02",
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
				"pes_objective_stromdorf_town_intro_c_01",
				"pes_objective_stromdorf_town_intro_c_02",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				3.4931,
				6.4698,
			},
		},
		pes_objective_stromdorf_town_seeing_kesslers_office = {
			category = "level_talk",
			database = "empire_soldier_stromdorf_town",
			sound_events_n = 4,
			sound_events = {
				"pes_objective_stromdorf_town_seeing_kesslers_office_01",
				"pes_objective_stromdorf_town_seeing_kesslers_office_02",
				"pes_objective_stromdorf_town_seeing_kesslers_office_03",
				"pes_objective_stromdorf_town_seeing_kesslers_office_04",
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
				"pes_objective_stromdorf_town_seeing_kesslers_office_01",
				"pes_objective_stromdorf_town_seeing_kesslers_office_02",
				"pes_objective_stromdorf_town_seeing_kesslers_office_03",
				"pes_objective_stromdorf_town_seeing_kesslers_office_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				5.1814,
				5.5048,
				4.1415,
				7.1742,
			},
		},
		pes_objective_stromdorf_town_emissary_anticipation = {
			category = "level_talk",
			database = "empire_soldier_stromdorf_town",
			sound_events_n = 4,
			sound_events = {
				"pes_objective_stromdorf_town_emissary_anticipation_01",
				"pes_objective_stromdorf_town_emissary_anticipation_02",
				"pes_objective_stromdorf_town_emissary_anticipation_03",
				"pes_objective_stromdorf_town_emissary_anticipation_04",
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
				"pes_objective_stromdorf_town_emissary_anticipation_01",
				"pes_objective_stromdorf_town_emissary_anticipation_02",
				"pes_objective_stromdorf_town_emissary_anticipation_03",
				"pes_objective_stromdorf_town_emissary_anticipation_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				2.9373,
				2.0261,
				4.0303,
				4.9396,
			},
		},
		pes_gameplay_chieftain_tips_special_lunge_attack_2 = {
			category = "player_alerts",
			database = "empire_soldier_stromdorf_town",
			sound_events_n = 4,
			sound_events = {
				"pes_gameplay_chieftain_tips_01",
				"pes_gameplay_chieftain_tips_02",
				"pes_gameplay_chieftain_tips_03",
				"pes_gameplay_chieftain_tips_04",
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
				"pes_gameplay_chieftain_tips_01",
				"pes_gameplay_chieftain_tips_02",
				"pes_gameplay_chieftain_tips_03",
				"pes_gameplay_chieftain_tips_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				1.7266,
				1.3058,
				1.1955,
				2.0548,
			},
		},
		pes_gameplay_chieftain_cleave_attack_taunt = {
			category = "player_alerts",
			database = "empire_soldier_stromdorf_town",
			sound_events_n = 4,
			sound_events = {
				"pes_gameplay_chieftain_cleave_attack_taunt_01",
				"pes_gameplay_chieftain_cleave_attack_taunt_02",
				"pes_gameplay_chieftain_cleave_attack_taunt_03",
				"pes_gameplay_chieftain_cleave_attack_taunt_04",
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
				"pes_gameplay_chieftain_cleave_attack_taunt_01",
				"pes_gameplay_chieftain_cleave_attack_taunt_02",
				"pes_gameplay_chieftain_cleave_attack_taunt_03",
				"pes_gameplay_chieftain_cleave_attack_taunt_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				2.0086,
				2.4069,
				2.0871,
				3.2054,
			},
		},
		pes_objective_stromdorf_town_seeing_barracks = {
			category = "level_talk",
			database = "empire_soldier_stromdorf_town",
			sound_events_n = 4,
			sound_events = {
				"pes_objective_stromdorf_town_seeing_barracks_01",
				"pes_objective_stromdorf_town_seeing_barracks_02",
				"pes_objective_stromdorf_town_seeing_barracks_03",
				"pes_objective_stromdorf_town_seeing_barracks_04",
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
				"pes_objective_stromdorf_town_seeing_barracks_01",
				"pes_objective_stromdorf_town_seeing_barracks_02",
				"pes_objective_stromdorf_town_seeing_barracks_03",
				"pes_objective_stromdorf_town_seeing_barracks_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				3.4017,
				5.3686,
				2.5951,
				6.6951,
			},
		},
		pes_objective_stromdorf_town_intro_a_gt = {
			category = "level_talk",
			database = "empire_soldier_stromdorf_town",
			sound_events_n = 2,
			sound_events = {
				"pes_objective_stromdorf_town_intro_a_01",
				"pes_objective_stromdorf_town_intro_a_02",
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
				"pes_objective_stromdorf_town_intro_a_01",
				"pes_objective_stromdorf_town_intro_a_02",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				3.2035,
				2.8230,
			},
		},
		pes_objective_stromdorf_town_go_to_olesya = {
			category = "level_talk",
			database = "empire_soldier_stromdorf_town",
			sound_events_n = 4,
			sound_events = {
				"pes_objective_stromdorf_town_go_to_olesya_01",
				"pes_objective_stromdorf_town_go_to_olesya_02",
				"pes_objective_stromdorf_town_go_to_olesya_03",
				"pes_objective_stromdorf_town_go_to_olesya_04",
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
				"pes_objective_stromdorf_town_go_to_olesya_01",
				"pes_objective_stromdorf_town_go_to_olesya_02",
				"pes_objective_stromdorf_town_go_to_olesya_03",
				"pes_objective_stromdorf_town_go_to_olesya_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				6.5397,
				4.5766,
				3.8851,
				4.1038,
			},
		},
		pes_objective_stromdorf_town_intro_a = {
			category = "level_talk",
			database = "empire_soldier_stromdorf_town",
			sound_events_n = 2,
			sound_events = {
				"pes_objective_stromdorf_town_intro_a_01",
				"pes_objective_stromdorf_town_intro_a_02",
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
				"pes_objective_stromdorf_town_intro_a_01",
				"pes_objective_stromdorf_town_intro_a_02",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				3.2035,
				2.8230,
			},
		},
		pes_objective_stromdorf_town_find_tannery = {
			category = "level_talk",
			database = "empire_soldier_stromdorf_town",
			sound_events_n = 4,
			sound_events = {
				"pes_objective_stromdorf_town_find_tannery_01",
				"pes_objective_stromdorf_town_find_tannery_02",
				"pes_objective_stromdorf_town_find_tannery_03",
				"pes_objective_stromdorf_town_find_tannery_04",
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
				"pes_objective_stromdorf_town_find_tannery_01",
				"pes_objective_stromdorf_town_find_tannery_02",
				"pes_objective_stromdorf_town_find_tannery_03",
				"pes_objective_stromdorf_town_find_tannery_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				2.5762,
				3.6861,
				3.3407,
				2.4980,
			},
		},
		pes_objective_stromdorf_town_enter_stromdorf = {
			category = "level_talk",
			database = "empire_soldier_stromdorf_town",
			sound_events_n = 4,
			sound_events = {
				"pes_objective_stromdorf_town_enter_stromdorf_01",
				"pes_objective_stromdorf_town_enter_stromdorf_02",
				"pes_objective_stromdorf_town_enter_stromdorf_03",
				"pes_objective_stromdorf_town_enter_stromdorf_04",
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
				"pes_objective_stromdorf_town_enter_stromdorf_01",
				"pes_objective_stromdorf_town_enter_stromdorf_02",
				"pes_objective_stromdorf_town_enter_stromdorf_03",
				"pes_objective_stromdorf_town_enter_stromdorf_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				4.1608,
				3.8837,
				4.6618,
				4.2220,
			},
		},
		pes_objective_stromdorf_town_emissary_dead = {
			category = "level_talk",
			database = "empire_soldier_stromdorf_town",
			sound_events_n = 4,
			sound_events = {
				"pes_objective_stromdorf_town_emissary_dead_01",
				"pes_objective_stromdorf_town_emissary_dead_02",
				"pes_objective_stromdorf_town_emissary_dead_03",
				"pes_objective_stromdorf_town_emissary_dead_04",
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
				"pes_objective_stromdorf_town_emissary_dead_01",
				"pes_objective_stromdorf_town_emissary_dead_02",
				"pes_objective_stromdorf_town_emissary_dead_03",
				"pes_objective_stromdorf_town_emissary_dead_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				2.1549,
				2.1736,
				1.9432,
				4.6547,
			},
		},
		pes_gameplay_chieftain_charge_attack_taunt = {
			category = "player_alerts",
			database = "empire_soldier_stromdorf_town",
			sound_events_n = 4,
			sound_events = {
				"pes_gameplay_chieftain_charge_attack_taunt_01",
				"pes_gameplay_chieftain_charge_attack_taunt_02",
				"pes_gameplay_chieftain_charge_attack_taunt_03",
				"pes_gameplay_chieftain_charge_attack_taunt_04",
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
				"pes_gameplay_chieftain_charge_attack_taunt_01",
				"pes_gameplay_chieftain_charge_attack_taunt_02",
				"pes_gameplay_chieftain_charge_attack_taunt_03",
				"pes_gameplay_chieftain_charge_attack_taunt_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				3.6953,
				3.2535,
				1.2911,
				1.7603,
			},
		},
		pes_objective_stromdorf_town_seeing_thunderwater_inn = {
			category = "level_talk",
			database = "empire_soldier_stromdorf_town",
			sound_events_n = 4,
			sound_events = {
				"pes_objective_stromdorf_town_seeing_thunderwater_inn_01",
				"pes_objective_stromdorf_town_seeing_thunderwater_inn_02",
				"pes_objective_stromdorf_town_seeing_thunderwater_inn_03",
				"pes_objective_stromdorf_town_seeing_thunderwater_inn_04",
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
				"pes_objective_stromdorf_town_seeing_thunderwater_inn_01",
				"pes_objective_stromdorf_town_seeing_thunderwater_inn_02",
				"pes_objective_stromdorf_town_seeing_thunderwater_inn_03",
				"pes_objective_stromdorf_town_seeing_thunderwater_inn_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				6.1469,
				6.0300,
				7.3736,
				7.3182,
			},
		},
		pes_objective_stromdorf_town_seeing_brenner_brewery = {
			category = "level_talk",
			database = "empire_soldier_stromdorf_town",
			sound_events_n = 4,
			sound_events = {
				"pes_objective_stromdorf_town_seeing_brenner_brewery_01",
				"pes_objective_stromdorf_town_seeing_brenner_brewery_02",
				"pes_objective_stromdorf_town_seeing_brenner_brewery_03",
				"pes_objective_stromdorf_town_seeing_brenner_brewery_04",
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
				"pes_objective_stromdorf_town_seeing_brenner_brewery_01",
				"pes_objective_stromdorf_town_seeing_brenner_brewery_02",
				"pes_objective_stromdorf_town_seeing_brenner_brewery_03",
				"pes_objective_stromdorf_town_seeing_brenner_brewery_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				4.2384,
				7.2516,
				3.8858,
				3.9446,
			},
		},
	})
end
