-- Vermintide 1's dialogues/generated/enemy_champion_chieftain_stromdorf_town.lua, with each line's length in seconds.
-- tools/port_sounds_and_lines.py writes this file.
return function ()
	define_rule({
		response = "ect_gameplay_introduction",
		name = "ect_gameplay_introduction",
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
				"introduction_talk"
			},
			{
				"query_context",
				"player_profile",
				OP.EQ,
				"skaven_storm_vermin_champion"
			}
		}
	})
	define_rule({
		name = "ect_gameplay_introduction_evil_laugh",
		response = "ect_gameplay_introduction_evil_laugh",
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
				"gameplay_introduction_evil_laugh"
			},
			{
				"query_context",
				"source_name",
				OP.EQ,
				"skaven_storm_vermin_champion"
			},
			{
				"query_context",
				"player_profile",
				OP.EQ,
				"skaven_storm_vermin_champion"
			},
			{
				"user_memory",
				"time_since_ect_gameplay_introduction",
				OP.EQ,
				0
			}
		},
		on_done = {
			{
				"user_memory",
				"time_since_ect_gameplay_introduction",
				OP.ADD,
				1
			}
		}
	})
	define_rule({
		name = "ect_gameplay_banter",
		response = "ect_gameplay_banter",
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
				"ect_gameplay_banter"
			},
			{
				"query_context",
				"source_name",
				OP.EQ,
				"skaven_storm_vermin_champion"
			},
			{
				"user_memory",
				"time_since_ect_gameplay_banter",
				OP.TIMEDIFF,
				OP.GT,
				10
			}
		},
		on_done = {
			{
				"user_memory",
				"time_since_ect_gameplay_banter",
				OP.TIMESET
			}
		}
	})
	define_rule({
		name = "ect_gameplay_summoning_skaven",
		response = "ect_gameplay_summoning_skaven",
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
				"ect_gameplay_summoning_skaven"
			},
			{
				"query_context",
				"source_name",
				OP.EQ,
				"skaven_storm_vermin_champion"
			},
			{
				"user_memory",
				"time_since_ect_gameplay_summoning_skaven",
				OP.TIMEDIFF,
				OP.GT,
				30
			}
		},
		on_done = {
			{
				"user_memory",
				"time_since_ect_gameplay_summoning_skaven",
				OP.TIMESET
			}
		}
	})
	define_rule({
		name = "ect_gameplay_witch_hunter_knocked_down",
		response = "ect_gameplay_witch_hunter_knocked_down",
		criterias = {
			{
				"query_context",
				"concept",
				OP.EQ,
				"knocked_down"
			},
			{
				"query_context",
				"source_name",
				OP.EQ,
				"skaven_storm_vermin_champion"
			},
			{
				"query_context",
				"target_name",
				OP.EQ,
				"witch_hunter"
			},
			{
				"user_memory",
				"last_cr_seen_knockdown",
				OP.TIMEDIFF,
				OP.GT,
				3
			}
		},
		on_done = {
			{
				"user_memory",
				"last_cr_seen_knockdown",
				OP.TIMESET
			}
		}
	})
	define_rule({
		name = "ect_gameplay_bright_wizard_knocked_down",
		response = "ect_gameplay_bright_wizard_knocked_down",
		criterias = {
			{
				"query_context",
				"concept",
				OP.EQ,
				"knocked_down"
			},
			{
				"query_context",
				"source_name",
				OP.EQ,
				"skaven_storm_vermin_champion"
			},
			{
				"query_context",
				"target_name",
				OP.EQ,
				"bright_wizard"
			},
			{
				"user_memory",
				"last_cr_seen_knockdown",
				OP.TIMEDIFF,
				OP.GT,
				3
			}
		},
		on_done = {
			{
				"user_memory",
				"last_cr_seen_knockdown",
				OP.TIMESET
			}
		}
	})
	define_rule({
		name = "ect_gameplay_dwarf_ranger_knocked_down",
		response = "ect_gameplay_dwarf_ranger_knocked_down",
		criterias = {
			{
				"query_context",
				"concept",
				OP.EQ,
				"knocked_down"
			},
			{
				"query_context",
				"source_name",
				OP.EQ,
				"skaven_storm_vermin_champion"
			},
			{
				"query_context",
				"target_name",
				OP.EQ,
				"dwarf_ranger"
			},
			{
				"user_memory",
				"last_cr_seen_knockdown",
				OP.TIMEDIFF,
				OP.GT,
				3
			}
		},
		on_done = {
			{
				"user_memory",
				"last_cr_seen_knockdown",
				OP.TIMESET
			}
		}
	})
	define_rule({
		name = "ect_gameplay_wood_elf_knocked_down",
		response = "ect_gameplay_wood_elf_knocked_down",
		criterias = {
			{
				"query_context",
				"concept",
				OP.EQ,
				"knocked_down"
			},
			{
				"query_context",
				"source_name",
				OP.EQ,
				"skaven_storm_vermin_champion"
			},
			{
				"query_context",
				"target_name",
				OP.EQ,
				"wood_elf"
			},
			{
				"user_memory",
				"last_cr_seen_knockdown",
				OP.TIMEDIFF,
				OP.GT,
				3
			}
		},
		on_done = {
			{
				"user_memory",
				"last_cr_seen_knockdown",
				OP.TIMESET
			}
		}
	})
	define_rule({
		name = "ect_gameplay_empire_soldier_knocked_down",
		response = "ect_gameplay_empire_soldier_knocked_down",
		criterias = {
			{
				"query_context",
				"concept",
				OP.EQ,
				"knocked_down"
			},
			{
				"query_context",
				"source_name",
				OP.EQ,
				"skaven_storm_vermin_champion"
			},
			{
				"query_context",
				"target_name",
				OP.EQ,
				"empire_soldier"
			},
			{
				"user_memory",
				"last_cr_seen_knockdown",
				OP.TIMEDIFF,
				OP.GT,
				3
			}
		},
		on_done = {
			{
				"user_memory",
				"last_cr_seen_knockdown",
				OP.TIMESET
			}
		}
	})
	add_dialogues({
		ect_gameplay_introduction_evil_laugh = {
			category = "boss_talk",
			database = "enemy_champion_chieftain_stromdorf_town",
			sound_events_n = 1,
			sound_events = {
				"ect_intro_evil_laugh_01",
			},
			dialogue_animations_n = 1,
			dialogue_animations = {
				"dialogue_shout",
			},
			face_animations_n = 1,
			face_animations = {
				"face_angry",
			},
			localization_strings_n = 1,
			localization_strings = {
				"ect_intro_evil_laugh_01",
			},
			sound_events_duration = {
				5.7295,
			},
		},
		ect_gameplay_dwarf_ranger_knocked_down = {
			category = "boss_reaction_talk",
			database = "enemy_champion_chieftain_stromdorf_town",
			sound_events_n = 4,
			sound_events = {
				"ect_gameplay_dwarf_ranger_knocked_down_01",
				"ect_gameplay_dwarf_ranger_knocked_down_02",
				"ect_gameplay_dwarf_ranger_knocked_down_03",
				"ect_gameplay_dwarf_ranger_knocked_down_04",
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
				"ect_gameplay_dwarf_ranger_knocked_down_01",
				"ect_gameplay_dwarf_ranger_knocked_down_02",
				"ect_gameplay_dwarf_ranger_knocked_down_03",
				"ect_gameplay_dwarf_ranger_knocked_down_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				1.5528,
				1.0362,
				1.6733,
				1.4338,
			},
		},
		ect_gameplay_witch_hunter_knocked_down = {
			category = "boss_reaction_talk",
			database = "enemy_champion_chieftain_stromdorf_town",
			sound_events_n = 4,
			sound_events = {
				"ect_gameplay_witch_hunter_knocked_down_01",
				"ect_gameplay_witch_hunter_knocked_down_02",
				"ect_gameplay_witch_hunter_knocked_down_03",
				"ect_gameplay_witch_hunter_knocked_down_04",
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
				"ect_gameplay_witch_hunter_knocked_down_01",
				"ect_gameplay_witch_hunter_knocked_down_02",
				"ect_gameplay_witch_hunter_knocked_down_03",
				"ect_gameplay_witch_hunter_knocked_down_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				0.7677,
				1.5717,
				1.6007,
				2.8169,
			},
		},
		ect_gameplay_wood_elf_knocked_down = {
			category = "boss_reaction_talk",
			database = "enemy_champion_chieftain_stromdorf_town",
			sound_events_n = 4,
			sound_events = {
				"ect_gameplay_wood_elf_knocked_down_01",
				"ect_gameplay_wood_elf_knocked_down_02",
				"ect_gameplay_wood_elf_knocked_down_03",
				"ect_gameplay_wood_elf_knocked_down_04",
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
				"ect_gameplay_wood_elf_knocked_down_01",
				"ect_gameplay_wood_elf_knocked_down_02",
				"ect_gameplay_wood_elf_knocked_down_03",
				"ect_gameplay_wood_elf_knocked_down_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				1.3729,
				1.5064,
				1.3395,
				2.5803,
			},
		},
		ect_gameplay_empire_soldier_knocked_down = {
			category = "boss_reaction_talk",
			database = "enemy_champion_chieftain_stromdorf_town",
			sound_events_n = 4,
			sound_events = {
				"ect_gameplay_empire_soldier_knocked_down_01",
				"ect_gameplay_empire_soldier_knocked_down_02",
				"ect_gameplay_empire_soldier_knocked_down_03",
				"ect_gameplay_empire_soldier_knocked_down_04",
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
				"ect_gameplay_empire_soldier_knocked_down_01",
				"ect_gameplay_empire_soldier_knocked_down_02",
				"ect_gameplay_empire_soldier_knocked_down_03",
				"ect_gameplay_empire_soldier_knocked_down_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				1.5673,
				1.3308,
				1.5978,
				2.1319,
			},
		},
		ect_gameplay_banter = {
			category = "boss_talk",
			database = "enemy_champion_chieftain_stromdorf_town",
			sound_events_n = 9,
			sound_events = {
				"ect_gameplay_banter_01",
				"ect_gameplay_banter_03",
				"ect_gameplay_banter_04",
				"ect_gameplay_banter_05",
				"ect_gameplay_banter_06",
				"ect_gameplay_banter_07",
				"ect_gameplay_banter_08",
				"ect_gameplay_banter_09",
				"ect_gameplay_banter_10",
			},
			dialogue_animations_n = 9,
			dialogue_animations = {
				"dialogue_shout",
				"dialogue_shout",
				"dialogue_shout",
				"dialogue_shout",
				"dialogue_shout",
				"dialogue_shout",
				"dialogue_shout",
				"dialogue_shout",
				"dialogue_shout",
			},
			face_animations_n = 9,
			face_animations = {
				"face_angry",
				"face_angry",
				"face_angry",
				"face_angry",
				"face_angry",
				"face_angry",
				"face_angry",
				"face_angry",
				"face_angry",
			},
			localization_strings_n = 9,
			localization_strings = {
				"ect_gameplay_banter_01",
				"ect_gameplay_banter_03",
				"ect_gameplay_banter_04",
				"ect_gameplay_banter_05",
				"ect_gameplay_banter_06",
				"ect_gameplay_banter_07",
				"ect_gameplay_banter_08",
				"ect_gameplay_banter_09",
				"ect_gameplay_banter_10",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				1.9271,
				2.0243,
				1.9853,
				1.8519,
				1.5110,
				2.6078,
				1.1453,
				2.9518,
				2.9954,
			},
		},
		ect_gameplay_summoning_skaven = {
			category = "boss_talk",
			database = "enemy_champion_chieftain_stromdorf_town",
			sound_events_n = 8,
			sound_events = {
				"ect_gameplay_summoning_skaven_01",
				"ect_gameplay_summoning_skaven_02",
				"ect_gameplay_summoning_skaven_03",
				"ect_gameplay_summoning_skaven_04",
				"ect_gameplay_summoning_skaven_05",
				"ect_gameplay_summoning_skaven_06",
				"ect_gameplay_summoning_skaven_07",
				"ect_gameplay_summoning_skaven_08",
			},
			dialogue_animations_n = 8,
			dialogue_animations = {
				"dialogue_shout",
				"dialogue_shout",
				"dialogue_shout",
				"dialogue_shout",
				"dialogue_shout",
				"dialogue_shout",
				"dialogue_shout",
				"dialogue_shout",
			},
			face_animations_n = 8,
			face_animations = {
				"face_angry",
				"face_angry",
				"face_angry",
				"face_angry",
				"face_angry",
				"face_angry",
				"face_angry",
				"face_angry",
			},
			localization_strings_n = 8,
			localization_strings = {
				"ect_gameplay_summoning_skaven_01",
				"ect_gameplay_summoning_skaven_02",
				"ect_gameplay_summoning_skaven_03",
				"ect_gameplay_summoning_skaven_04",
				"ect_gameplay_summoning_skaven_05",
				"ect_gameplay_summoning_skaven_06",
				"ect_gameplay_summoning_skaven_07",
				"ect_gameplay_summoning_skaven_08",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				2.1316,
				1.3793,
				2.9126,
				1.8765,
				2.6680,
				2.3985,
				2.2820,
				2.0666,
			},
		},
		ect_gameplay_bright_wizard_knocked_down = {
			category = "boss_reaction_talk",
			database = "enemy_champion_chieftain_stromdorf_town",
			sound_events_n = 4,
			sound_events = {
				"ect_gameplay_bright_wizard_knocked_down_01",
				"ect_gameplay_bright_wizard_knocked_down_02",
				"ect_gameplay_bright_wizard_knocked_down_03",
				"ect_gameplay_bright_wizard_knocked_down_04",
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
				"ect_gameplay_bright_wizard_knocked_down_01",
				"ect_gameplay_bright_wizard_knocked_down_02",
				"ect_gameplay_bright_wizard_knocked_down_03",
				"ect_gameplay_bright_wizard_knocked_down_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				1.5877,
				1.6007,
				2.2132,
				2.3452,
			},
		},
		ect_gameplay_introduction = {
			category = "boss_talk",
			database = "enemy_champion_chieftain_stromdorf_town",
			sound_events_n = 2,
			sound_events = {
				"ect_gameplay_introduction_02",
				"ect_gameplay_introduction_04",
			},
			dialogue_animations_n = 2,
			dialogue_animations = {
				"dialogue_shout",
				"dialogue_shout",
			},
			face_animations_n = 2,
			face_animations = {
				"face_angry",
				"face_angry",
			},
			localization_strings_n = 2,
			localization_strings = {
				"ect_gameplay_introduction_02",
				"ect_gameplay_introduction_04",
			},
			randomize_indexes_n = 0,
			randomize_indexes = {
			},
			sound_events_duration = {
				4.4727,
				6.1809,
			},
		},
	})
end
