-- Vermintide 1's ferry_lady lines in this level (dialogues/generated/npcs.lua), with each line's length in
-- seconds. tools/port_level_lines.py writes this file.
return function ()
	define_rule({
		response = "nfl_objective_getaway_bridge_orders",
		name = "nfl_objective_getaway_bridge_orders",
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
				"nfl_objective_getaway_bridge_orders"
			}
		}
	})
	define_rule({
		response = "nfl_objective_getaway_bridge_done",
		name = "nfl_objective_getaway_bridge_done",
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
				"nfl_objective_getaway_bridge_done"
			}
		}
	})
	add_dialogues({
		nfl_objective_getaway_bridge_orders = {
			sound_events_n = 4,
			randomize_indexes_n = 0,
			face_animations_n = 4,
			database = "npcs",
			category = "npc_talk",
			dialogue_animations_n = 4,
			sound_events = {
				"nfl_objective_getaway_bridge_orders_01",
				"nfl_objective_getaway_bridge_orders_02",
				"nfl_objective_getaway_bridge_orders_03",
				"nfl_objective_getaway_bridge_orders_04"
			},
			sound_events_duration = {
				[1] = 2.7960,
				[2] = 1.1152,
				[3] = 1.6854,
				[4] = 1.9925,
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
				"nfl_objective_getaway_bridge_orders_01",
				"nfl_objective_getaway_bridge_orders_02",
				"nfl_objective_getaway_bridge_orders_03",
				"nfl_objective_getaway_bridge_orders_04"
			},
			randomize_indexes = {}
		},
		nfl_objective_getaway_bridge_done = {
			sound_events_n = 3,
			randomize_indexes_n = 0,
			face_animations_n = 3,
			database = "npcs",
			category = "npc_talk",
			dialogue_animations_n = 3,
			sound_events = {
				"nfl_objective_getaway_bridge_done_01",
				"nfl_objective_getaway_bridge_done_02",
				"nfl_objective_getaway_bridge_done_03"
			},
			sound_events_duration = {
				[1] = 2.9573,
				[2] = 3.3975,
				[3] = 2.5093,
			},
			dialogue_animations = {
				"dialogue_talk",
				"dialogue_talk",
				"dialogue_talk"
			},
			face_animations = {
				"face_neutral",
				"face_neutral",
				"face_neutral"
			},
			localization_strings = {
				"nfl_objective_getaway_bridge_done_01",
				"nfl_objective_getaway_bridge_done_02",
				"nfl_objective_getaway_bridge_done_03"
			},
			randomize_indexes = {}
		}
	})
end
