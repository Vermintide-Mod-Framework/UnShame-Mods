-- Man the Ramparts' missions. Their names and texts come from Vermintide 1's missions.lua, and the mod's localization
-- has the texts in English. The flow also starts mission_city_walls_up, _find_bell, _destroy_bell and _escape,
-- which Vermintide 2 has.

local CONFIG = {
	chains = 4, -- chain supports to destroy
}

return {
	mission_objective_city_walls_destroy_chains = {
		collect_amount = CONFIG.chains,
		mission_template_name = "collect",
		text = "mission_objective_city_walls_destroy_chains",
	},
	-- Vermintide 1 counted its challenge of finishing in time with this hidden mission. The flow still starts it.
	city_wall_timed = {
		hidden = true,
		mission_template_name = "goal",
		text = "n/a",
	},
}
