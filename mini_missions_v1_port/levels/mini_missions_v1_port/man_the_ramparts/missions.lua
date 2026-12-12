-- Man the Ramparts' missions. Their names are Vermintide 1's (its missions.lua), and so are their texts, which the mod's
-- localization has in English. The flow also starts mission_city_walls_up, _find_bell, _destroy_bell and _escape,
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
	-- Counted Vermintide 1's challenge of finishing in time. The flow still starts it.
	city_wall_timed = {
		hidden = true,
		mission_template_name = "goal",
		text = "n/a",
	},
}
