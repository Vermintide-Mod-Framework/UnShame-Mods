-- Horn of Magnus's lines for reaching a gate and finding the barrels, copied from its dialogue files
return function()
	define_rule {
		name = "pbw_objective_magnus_tower_seeing_gate",
		criterias = {
			{ "query_context", "concept", OP.EQ, "seen_item", },
			{ "query_context", "item_tag", OP.EQ, "magnus_tower_seeing_gate", },
			{ "query_context", "source_name", OP.EQ, "bright_wizard", },
			{ "user_context", "player_profile", OP.EQ, "bright_wizard", },
			{ "faction_memory", "time_since_magnus_tower_seeing_gate", OP.EQ, 0, },
		},
		response = "pbw_objective_magnus_tower_seeing_gate",
		probability = 1.000,
		on_done = {
			{ "faction_memory", "time_since_magnus_tower_seeing_gate", OP.ADD, 1, },
		},
	}
	define_rule {
		name = "pbw_objective_magnus_tower_finding_explosives",
		criterias = {
			{ "query_context", "concept", OP.EQ, "seen_item", },
			{ "query_context", "item_tag", OP.EQ, "magnus_tower_finding_explosives", },
			{ "query_context", "source_name", OP.EQ, "bright_wizard", },
			{ "user_context", "player_profile", OP.EQ, "bright_wizard", },
			{ "faction_memory", "time_since_magnus_tower_finding_explosives_gate", OP.EQ, 0, },
		},
		response = "pbw_objective_magnus_tower_finding_explosives",
		probability = 1.000,
		on_done = {
			{ "faction_memory", "time_since_magnus_tower_finding_explosives_gate", OP.ADD, 1, },
		},
	}
	define_rule {
		name = "pdr_objective_magnus_tower_seeing_gate",
		criterias = {
			{ "query_context", "concept", OP.EQ, "seen_item", },
			{ "query_context", "item_tag", OP.EQ, "magnus_tower_seeing_gate", },
			{ "query_context", "source_name", OP.EQ, "dwarf_ranger", },
			{ "user_context", "player_profile", OP.EQ, "dwarf_ranger", },
			{ "faction_memory", "time_since_magnus_tower_seeing_gate", OP.EQ, 0, },
		},
		response = "pdr_objective_magnus_tower_seeing_gate",
		probability = 1.000,
		on_done = {
			{ "faction_memory", "time_since_magnus_tower_seeing_gate", OP.ADD, 1, },
		},
	}
	define_rule {
		name = "pdr_objective_magnus_tower_finding_explosives",
		criterias = {
			{ "query_context", "concept", OP.EQ, "seen_item", },
			{ "query_context", "item_tag", OP.EQ, "magnus_tower_finding_explosives", },
			{ "query_context", "source_name", OP.EQ, "dwarf_ranger", },
			{ "user_context", "player_profile", OP.EQ, "dwarf_ranger", },
			{ "faction_memory", "time_since_magnus_tower_finding_explosives_gate", OP.EQ, 0, },
		},
		response = "pdr_objective_magnus_tower_finding_explosives",
		probability = 1.000,
		on_done = {
			{ "faction_memory", "time_since_magnus_tower_finding_explosives_gate", OP.ADD, 1, },
		},
	}
	define_rule {
		name = "pwh_objective_magnus_tower_seeing_gate",
		criterias = {
			{ "query_context", "concept", OP.EQ, "seen_item", },
			{ "query_context", "item_tag", OP.EQ, "magnus_tower_seeing_gate", },
			{ "query_context", "source_name", OP.EQ, "witch_hunter", },
			{ "user_context", "player_profile", OP.EQ, "witch_hunter", },
			{ "faction_memory", "time_since_magnus_tower_seeing_gate", OP.EQ, 0, },
		},
		response = "pwh_objective_magnus_tower_seeing_gate",
		probability = 1.000,
		on_done = {
			{ "faction_memory", "time_since_magnus_tower_seeing_gate", OP.ADD, 1, },
		},
	}
	define_rule {
		name = "pwh_objective_magnus_tower_finding_explosives",
		criterias = {
			{ "query_context", "concept", OP.EQ, "seen_item", },
			{ "query_context", "item_tag", OP.EQ, "magnus_tower_finding_explosives", },
			{ "query_context", "source_name", OP.EQ, "witch_hunter", },
			{ "user_context", "player_profile", OP.EQ, "witch_hunter", },
			{ "faction_memory", "time_since_magnus_tower_finding_explosives_gate", OP.EQ, 0, },
		},
		response = "pwh_objective_magnus_tower_finding_explosives",
		probability = 1.000,
		on_done = {
			{ "faction_memory", "time_since_magnus_tower_finding_explosives_gate", OP.ADD, 1, },
		},
	}
	define_rule {
		name = "pwe_objective_magnus_tower_seeing_gate",
		criterias = {
			{ "query_context", "concept", OP.EQ, "seen_item", },
			{ "query_context", "item_tag", OP.EQ, "magnus_tower_seeing_gate", },
			{ "query_context", "source_name", OP.EQ, "wood_elf", },
			{ "user_context", "player_profile", OP.EQ, "wood_elf", },
			{ "faction_memory", "time_since_magnus_tower_seeing_gate", OP.EQ, 0, },
		},
		response = "pwe_objective_magnus_tower_seeing_gate",
		probability = 1.000,
		on_done = {
			{ "faction_memory", "time_since_magnus_tower_seeing_gate", OP.ADD, 1, },
		},
	}
	define_rule {
		name = "pwe_objective_magnus_tower_finding_explosives",
		criterias = {
			{ "query_context", "concept", OP.EQ, "seen_item", },
			{ "query_context", "item_tag", OP.EQ, "magnus_tower_finding_explosives", },
			{ "query_context", "source_name", OP.EQ, "wood_elf", },
			{ "user_context", "player_profile", OP.EQ, "wood_elf", },
			{ "faction_memory", "time_since_magnus_tower_finding_explosives_gate", OP.EQ, 0, },
		},
		response = "pwe_objective_magnus_tower_finding_explosives",
		probability = 1.000,
		on_done = {
			{ "faction_memory", "time_since_magnus_tower_finding_explosives_gate", OP.ADD, 1, },
		},
	}
	add_dialogues {
		pbw_objective_magnus_tower_seeing_gate = {
			category = "level_talk",
			database = "bright_wizard_magnus_tower",
			dialogue_animations = {
				[1] = "dialogue_talk",
				[2] = "dialogue_talk",
				[3] = "dialogue_talk",
				[4] = "dialogue_talk",
			},
			dialogue_animations_n = 4,
			face_animations = {
				[1] = "face_concerned",
				[2] = "face_concerned",
				[3] = "face_concerned",
				[4] = "face_concerned",
			},
			face_animations_n = 4,
			localization_strings = {
				[1] = "pbw_objective_magnus_tower_seeing_gate_01",
				[2] = "pbw_objective_magnus_tower_seeing_gate_02",
				[3] = "pbw_objective_magnus_tower_seeing_gate_03",
				[4] = "pbw_objective_magnus_tower_seeing_gate_04",
			},
			randomize_indexes = {
			},
			randomize_indexes_n = 0,
			sound_events = {
				[1] = "pbw_objective_magnus_tower_seeing_gate_01",
				[2] = "pbw_objective_magnus_tower_seeing_gate_02",
				[3] = "pbw_objective_magnus_tower_seeing_gate_03",
				[4] = "pbw_objective_magnus_tower_seeing_gate_04",
			},
			sound_events_duration = {
				[1] = 1.3657292127609,
				[2] = 2.170562505722,
				[3] = 3.4914374351502,
				[4] = 3.1268124580383,
			},
			sound_events_n = 4,
		},
		pbw_objective_magnus_tower_finding_explosives = {
			category = "level_talk",
			database = "bright_wizard_magnus_tower",
			dialogue_animations = {
				[1] = "dialogue_talk",
				[2] = "dialogue_talk",
				[3] = "dialogue_talk",
				[4] = "dialogue_talk",
			},
			dialogue_animations_n = 4,
			face_animations = {
				[1] = "face_concerned",
				[2] = "face_concerned",
				[3] = "face_concerned",
				[4] = "face_concerned",
			},
			face_animations_n = 4,
			localization_strings = {
				[1] = "pbw_objective_magnus_tower_finding_explosives_01",
				[2] = "pbw_objective_magnus_tower_finding_explosives_02",
				[3] = "pbw_objective_magnus_tower_finding_explosives_03",
				[4] = "pbw_objective_magnus_tower_finding_explosives_04",
			},
			randomize_indexes = {
			},
			randomize_indexes_n = 0,
			sound_events = {
				[1] = "pbw_objective_magnus_tower_finding_explosives_01",
				[2] = "pbw_objective_magnus_tower_finding_explosives_02",
				[3] = "pbw_objective_magnus_tower_finding_explosives_03",
				[4] = "pbw_objective_magnus_tower_finding_explosives_04",
			},
			sound_events_duration = {
				[1] = 5.165958404541,
				[2] = 5.9296460151672,
				[3] = 3.865875005722,
				[4] = 3.7890207767487,
			},
			sound_events_n = 4,
		},
		pdr_objective_magnus_tower_seeing_gate = {
			category = "level_talk",
			database = "dwarf_ranger_magnus_tower",
			dialogue_animations = {
				[1] = "dialogue_talk",
				[2] = "dialogue_talk",
				[3] = "dialogue_talk",
				[4] = "dialogue_talk",
			},
			dialogue_animations_n = 4,
			face_animations = {
				[1] = "face_concerned",
				[2] = "face_concerned",
				[3] = "face_concerned",
				[4] = "face_concerned",
			},
			face_animations_n = 4,
			localization_strings = {
				[1] = "pdr_objective_magnus_tower_seeing_gate_01",
				[2] = "pdr_objective_magnus_tower_seeing_gate_02",
				[3] = "pdr_objective_magnus_tower_seeing_gate_03",
				[4] = "pdr_objective_magnus_tower_seeing_gate_04",
			},
			randomize_indexes = {
			},
			randomize_indexes_n = 0,
			sound_events = {
				[1] = "pdr_objective_magnus_tower_seeing_gate_01",
				[2] = "pdr_objective_magnus_tower_seeing_gate_02",
				[3] = "pdr_objective_magnus_tower_seeing_gate_03",
				[4] = "pdr_objective_magnus_tower_seeing_gate_04",
			},
			sound_events_duration = {
				[1] = 1.7407083511352,
				[2] = 3.2616250514984,
				[3] = 2.0719165802002,
				[4] = 2.4269375801086,
			},
			sound_events_n = 4,
		},
		pdr_objective_magnus_tower_finding_explosives = {
			category = "level_talk",
			database = "dwarf_ranger_magnus_tower",
			dialogue_animations = {
				[1] = "dialogue_talk",
				[2] = "dialogue_talk",
				[3] = "dialogue_talk",
				[4] = "dialogue_talk",
			},
			dialogue_animations_n = 4,
			face_animations = {
				[1] = "face_concerned",
				[2] = "face_concerned",
				[3] = "face_concerned",
				[4] = "face_concerned",
			},
			face_animations_n = 4,
			localization_strings = {
				[1] = "pdr_objective_magnus_tower_finding_explosives_01",
				[2] = "pdr_objective_magnus_tower_finding_explosives_02",
				[3] = "pdr_objective_magnus_tower_finding_explosives_03",
				[4] = "pdr_objective_magnus_tower_finding_explosives_04",
			},
			randomize_indexes = {
			},
			randomize_indexes_n = 0,
			sound_events = {
				[1] = "pdr_objective_magnus_tower_finding_explosives_01",
				[2] = "pdr_objective_magnus_tower_finding_explosives_02",
				[3] = "pdr_objective_magnus_tower_finding_explosives_03",
				[4] = "pdr_objective_magnus_tower_finding_explosives_04",
			},
			sound_events_duration = {
				[1] = 5.4722084999084,
				[2] = 4.6427707672119,
				[3] = 4.9427709579468,
				[4] = 3.6420209407806,
			},
			sound_events_n = 4,
		},
		pwh_objective_magnus_tower_seeing_gate = {
			category = "level_talk",
			database = "witch_hunter_magnus_tower",
			dialogue_animations = {
				[1] = "dialogue_talk",
				[2] = "dialogue_talk",
				[3] = "dialogue_talk",
				[4] = "dialogue_talk",
			},
			dialogue_animations_n = 4,
			face_animations = {
				[1] = "face_concerned",
				[2] = "face_concerned",
				[3] = "face_concerned",
				[4] = "face_concerned",
			},
			face_animations_n = 4,
			localization_strings = {
				[1] = "pwh_objective_magnus_tower_seeing_gate_01",
				[2] = "pwh_objective_magnus_tower_seeing_gate_02",
				[3] = "pwh_objective_magnus_tower_seeing_gate_03",
				[4] = "pwh_objective_magnus_tower_seeing_gate_04",
			},
			randomize_indexes = {
			},
			randomize_indexes_n = 0,
			sound_events = {
				[1] = "pwh_objective_magnus_tower_seeing_gate_01",
				[2] = "pwh_objective_magnus_tower_seeing_gate_02",
				[3] = "pwh_objective_magnus_tower_seeing_gate_03",
				[4] = "pwh_objective_magnus_tower_seeing_gate_04",
			},
			sound_events_duration = {
				[1] = 3.4919791221619,
				[2] = 1.6280208826065,
				[3] = 1.739354133606,
				[4] = 2.2250416278839,
			},
			sound_events_n = 4,
		},
		pwh_objective_magnus_tower_finding_explosives = {
			category = "level_talk",
			database = "witch_hunter_magnus_tower",
			dialogue_animations = {
				[1] = "dialogue_talk",
				[2] = "dialogue_talk",
				[3] = "dialogue_talk",
				[4] = "dialogue_talk",
			},
			dialogue_animations_n = 4,
			face_animations = {
				[1] = "face_concerned",
				[2] = "face_concerned",
				[3] = "face_concerned",
				[4] = "face_concerned",
			},
			face_animations_n = 4,
			localization_strings = {
				[1] = "pwh_objective_magnus_tower_finding_explosives_01",
				[2] = "pwh_objective_magnus_tower_finding_explosives_02",
				[3] = "pwh_objective_magnus_tower_finding_explosives_03",
				[4] = "pwh_objective_magnus_tower_finding_explosives_04",
			},
			randomize_indexes = {
			},
			randomize_indexes_n = 0,
			sound_events = {
				[1] = "pwh_objective_magnus_tower_finding_explosives_01",
				[2] = "pwh_objective_magnus_tower_finding_explosives_02",
				[3] = "pwh_objective_magnus_tower_finding_explosives_03",
				[4] = "pwh_objective_magnus_tower_finding_explosives_04",
			},
			sound_events_duration = {
				[1] = 3.2864375114441,
				[2] = 3.8364791870117,
				[3] = 4.2151460647583,
				[4] = 7.1007914543152,
			},
			sound_events_n = 4,
		},
		pwe_objective_magnus_tower_seeing_gate = {
			category = "level_talk",
			database = "wood_elf_magnus_tower",
			dialogue_animations = {
				[1] = "dialogue_talk",
				[2] = "dialogue_talk",
				[3] = "dialogue_talk",
				[4] = "dialogue_talk",
			},
			dialogue_animations_n = 4,
			face_animations = {
				[1] = "face_concerned",
				[2] = "face_concerned",
				[3] = "face_concerned",
				[4] = "face_concerned",
			},
			face_animations_n = 4,
			localization_strings = {
				[1] = "pwe_objective_magnus_tower_seeing_gate_01",
				[2] = "pwe_objective_magnus_tower_seeing_gate_02",
				[3] = "pwe_objective_magnus_tower_seeing_gate_03",
				[4] = "pwe_objective_magnus_tower_seeing_gate_04",
			},
			randomize_indexes = {
			},
			randomize_indexes_n = 0,
			sound_events = {
				[1] = "pwe_objective_magnus_tower_seeing_gate_01",
				[2] = "pwe_objective_magnus_tower_seeing_gate_02",
				[3] = "pwe_objective_magnus_tower_seeing_gate_03",
				[4] = "pwe_objective_magnus_tower_seeing_gate_04",
			},
			sound_events_duration = {
				[1] = 1.6175416707993,
				[2] = 4.1999998092651,
				[3] = 1.20412504673,
				[4] = 2.3107707500458,
			},
			sound_events_n = 4,
		},
		pwe_objective_magnus_tower_finding_explosives = {
			category = "level_talk",
			database = "wood_elf_magnus_tower",
			dialogue_animations = {
				[1] = "dialogue_talk",
				[2] = "dialogue_talk",
				[3] = "dialogue_talk",
				[4] = "dialogue_talk",
			},
			dialogue_animations_n = 4,
			face_animations = {
				[1] = "face_concerned",
				[2] = "face_concerned",
				[3] = "face_concerned",
				[4] = "face_concerned",
			},
			face_animations_n = 4,
			localization_strings = {
				[1] = "pwe_objective_magnus_tower_finding_explosives_01",
				[2] = "pwe_objective_magnus_tower_finding_explosives_02",
				[3] = "pwe_objective_magnus_tower_finding_explosives_03",
				[4] = "pwe_objective_magnus_tower_finding_explosives_04",
			},
			randomize_indexes = {
			},
			randomize_indexes_n = 0,
			sound_events = {
				[1] = "pwe_objective_magnus_tower_finding_explosives_01",
				[2] = "pwe_objective_magnus_tower_finding_explosives_02",
				[3] = "pwe_objective_magnus_tower_finding_explosives_03",
				[4] = "pwe_objective_magnus_tower_finding_explosives_04",
			},
			sound_events_duration = {
				[1] = 3.4000000953674,
				[2] = 4.019896030426,
				[3] = 5.8093123435974,
				[4] = 4.9100208282471,
			},
			sound_events_n = 4,
		},
	}
end
