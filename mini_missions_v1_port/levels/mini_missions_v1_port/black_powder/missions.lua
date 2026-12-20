-- Black Powder's missions. Their names and texts come from Vermintide 1's missions.lua, and the mod's localization has
-- the texts in English. The flow also starts bridge_reach_bridge and bridge_escape, which Vermintide 2 has.

return {
	bridge_gathering_event = {
		collect_amount = 8,
		mission_template_name = "collect",
		text = "mission_objective_bridge_gathering_event",
	},
	-- Vermintide 1 counted its challenge of not killing the Rat Ogre with this hidden mission. The flow still starts it.
	black_powder_dont_kill_rat_ogre = {
		hidden = true,
		mission_template_name = "goal",
		text = "n/a",
	},
}
