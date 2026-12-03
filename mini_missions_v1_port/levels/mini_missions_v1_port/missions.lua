-- The mini-missions' missions, added to Missions. Their names are Vermintide 1's (its missions.lua), and so are their
-- texts, which the mod gives the game in English (mini_missions_v1_port.lua).
-- The game loads this file in editor test runs with the Content's terror events file for a mini-mission, after its own
-- missions. The mod loads it after the game's own missions, and gives each level its missions' names for the network
-- lists (network_names), from the table this file returns.

local MISSIONS_BY_LEVEL = {
	well_watch = {
		courtyard_defend = {
			mission_template_name = "goal",
			text = "courtyard_defend_mission_text",
		},
		courtyard_defend_well_a = {
			defend_amount = 1,
			mission_template_name = "defend",
			text = "courtyard_well_a_mission_text",
		},
		courtyard_defend_well_b = {
			defend_amount = 1,
			mission_template_name = "defend",
			text = "courtyard_well_b_mission_text",
		},
		-- Counted Vermintide 1's challenge of keeping both wells. The flow still starts it.
		well_watch_keep_wells_alive = {
			hidden = true,
			mission_template_name = "goal",
			text = "n/a",
		},
	},

	-- Its flow also starts forest_ambush_wait_for_boat, which Vermintide 2 has.
	waterfront = {
		docks_start_goal = {
			mission_template_name = "goal",
			text = "docks_start_goal_mission_text",
		},
		docks_next_warehouse = {
			mission_template_name = "goal",
			text = "docks_next_warehouse_mission_text",
		},
		docks_destroy_pillars = {
			collect_amount = 4,
			mission_template_name = "collect",
			text = "docks_destroy_pillars_mission_text",
		},
		docks_bomb_event = {
			collect_amount = 5,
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
	},

	-- Its flow also starts escape_wagon, which Vermintide 2 has.
	wheat_and_chaff = {
		farm_gathering_event = {
			collect_amount = 6,
			mission_template_name = "collect",
			text = "farm_gathering_event",
		},
		-- Counted Vermintide 1's challenge of not dropping the sacks. The flow still starts it.
		farm_dont_drop_sacks = {
			hidden = true,
			mission_template_name = "goal",
			text = "n/a",
		},
	},

	-- Its flow also starts bridge_reach_bridge and bridge_escape, which Vermintide 2 has.
	black_powder = {
		bridge_gathering_event = {
			collect_amount = 8,
			mission_template_name = "collect",
			text = "mission_objective_bridge_gathering_event",
		},
		-- Counted Vermintide 1's challenge of not killing the Rat Ogre. The flow still starts it.
		black_powder_dont_kill_rat_ogre = {
			hidden = true,
			mission_template_name = "goal",
			text = "n/a",
		},
	},
}

for _, missions in pairs(MISSIONS_BY_LEVEL) do
	for name, mission in pairs(missions) do
		mission.name = name
		Missions[name] = mission
	end
end

return MISSIONS_BY_LEVEL
