-- The mini-missions' missions, added to Missions. Their names are Vermintide 1's (its missions.lua), and so are their
-- texts, which the mod gives the game in English (mini_missions_v1_port.lua).
-- The game loads this file in editor test runs with the Content's terror events file for a mini-mission, after its own
-- missions. The mod loads it after the game's own missions.

local MISSIONS = {
	-- Well Watch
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

	-- Waterfront. Its flow also starts forest_ambush_wait_for_boat, which Vermintide 2 has.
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

	-- Wheat and Chaff. Its flow also starts escape_wagon, which Vermintide 2 has.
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

	-- Black Powder. Its flow also starts bridge_reach_bridge and bridge_escape, which Vermintide 2 has.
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

	-- Man the Ramparts. Its flow also starts mission_city_walls_up, _find_bell, _destroy_bell and _escape, which
	-- Vermintide 2 has.
	mission_objective_city_walls_destroy_chains = {
		collect_amount = 4,
		mission_template_name = "collect",
		text = "mission_objective_city_walls_destroy_chains",
	},
	-- Counted Vermintide 1's challenge of finishing in time. The flow still starts it.
	city_wall_timed = {
		hidden = true,
		mission_template_name = "goal",
		text = "n/a",
	},
}

for name, mission in pairs(MISSIONS) do
	mission.name = name
	Missions[name] = mission
end

return MISSIONS
