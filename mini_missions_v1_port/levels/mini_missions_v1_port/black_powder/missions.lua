-- Black Powder's missions. Their names are Vermintide 1's (its missions.lua), and so are their texts, which the mod's
-- localization has in English. The flow also starts bridge_reach_bridge and bridge_escape, which Vermintide 2 has.

local CONFIG = {
	powder_kegs = 8, -- black powder kegs to collect
}

return {
	bridge_gathering_event = {
		collect_amount = CONFIG.powder_kegs,
		mission_template_name = "collect",
		text = "mission_objective_bridge_gathering_event",
	},
	-- Counted Vermintide 1's challenge of not killing the Rat Ogre. The flow still starts it.
	black_powder_dont_kill_rat_ogre = {
		hidden = true,
		mission_template_name = "goal",
		text = "n/a",
	},
}
