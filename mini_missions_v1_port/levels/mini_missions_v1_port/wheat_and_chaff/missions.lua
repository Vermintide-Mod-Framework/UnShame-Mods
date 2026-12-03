-- Wheat and Chaff's missions. Their names are Vermintide 1's (its missions.lua), and so are their texts, which the mod's
-- localization has in English. The flow also starts escape_wagon, which Vermintide 2 has.

local CONFIG = {
	grain_sacks = 6, -- grain sacks to collect
}

return {
	farm_gathering_event = {
		collect_amount = CONFIG.grain_sacks,
		mission_template_name = "collect",
		text = "farm_gathering_event",
	},
	-- Counted Vermintide 1's challenge of not dropping the sacks. The flow still starts it.
	farm_dont_drop_sacks = {
		hidden = true,
		mission_template_name = "goal",
		text = "n/a",
	},
}
