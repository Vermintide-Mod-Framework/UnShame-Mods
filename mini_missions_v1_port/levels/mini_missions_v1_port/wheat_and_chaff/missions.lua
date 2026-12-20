-- Wheat and Chaff's missions. Their names and texts come from Vermintide 1's missions.lua, and the mod's localization
-- has the texts in English. The flow also starts escape_wagon, which Vermintide 2 has.

return {
	farm_gathering_event = {
		collect_amount = 6,
		mission_template_name = "collect",
		text = "farm_gathering_event",
	},
	-- Vermintide 1 counted its challenge of not dropping the sacks with this hidden mission. The flow still starts it.
	farm_dont_drop_sacks = {
		hidden = true,
		mission_template_name = "goal",
		text = "n/a",
	},
}
