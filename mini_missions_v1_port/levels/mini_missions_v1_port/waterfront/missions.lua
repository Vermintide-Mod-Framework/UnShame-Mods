-- Waterfront's missions. Their names are Vermintide 1's (its missions.lua), and so are their texts, which the mod's
-- localization has in English. The flow also starts forest_ambush_wait_for_boat, which Vermintide 2 has.

local CONFIG = {
	pillars = 4, -- support pillars to break
	barrels = 5, -- explosive barrels for Bomb The Skaven Tunnel
}

return {
	docks_start_goal = {
		mission_template_name = "goal",
		text = "docks_start_goal_mission_text",
	},
	docks_next_warehouse = {
		mission_template_name = "goal",
		text = "docks_next_warehouse_mission_text",
	},
	docks_destroy_pillars = {
		collect_amount = CONFIG.pillars,
		mission_template_name = "collect",
		text = "docks_destroy_pillars_mission_text",
	},
	docks_bomb_event = {
		collect_amount = CONFIG.barrels,
		mission_template_name = "collect",
		text = "docks_bomb_event_mission_text",
	},
	docks_escape_house = {
		mission_template_name = "goal",
		text = "docks_escape_house_mission_text",
	},
	docks_back_to_boat = {
		mission_template_name = "goal",
		text = "docks_back_to_boat_mission_text",
	},
	-- Counted Vermintide 1's challenge of finishing quickly. The flow still starts it.
	waterfront_speed_run = {
		hidden = true,
		mission_template_name = "goal",
		text = "n/a",
	},
}
