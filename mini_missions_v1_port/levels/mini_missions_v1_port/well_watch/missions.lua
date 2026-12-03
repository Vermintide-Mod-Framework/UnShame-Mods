-- Well Watch's missions. Their names are Vermintide 1's (its missions.lua), and so are their texts, which the mod's
-- localization has in English.

local CONFIG = {
	wells_to_defend = 1, -- each well objective defends one well
}

return {
	courtyard_defend = {
		mission_template_name = "goal",
		text = "courtyard_defend_mission_text",
	},
	courtyard_defend_well_a = {
		defend_amount = CONFIG.wells_to_defend,
		mission_template_name = "defend",
		text = "courtyard_well_a_mission_text",
	},
	courtyard_defend_well_b = {
		defend_amount = CONFIG.wells_to_defend,
		mission_template_name = "defend",
		text = "courtyard_well_b_mission_text",
	},
	-- Counted Vermintide 1's challenge of keeping both wells. The flow still starts it.
	well_watch_keep_wells_alive = {
		hidden = true,
		mission_template_name = "goal",
		text = "n/a",
	},
}
