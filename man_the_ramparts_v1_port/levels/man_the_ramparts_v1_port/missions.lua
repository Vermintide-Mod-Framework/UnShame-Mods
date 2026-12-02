-- Man the Ramparts' missions, added to Missions. Their names are Vermintide 1's (its missions.lua), and so are their
-- texts, which the mod gives the game in English (man_the_ramparts_v1_port.lua). The level's flow also starts
-- mission_city_walls_up, _find_bell, _destroy_bell and _escape, which Vermintide 2 has.
-- The game loads this file in editor test runs with the Content's terror_events_man_the_ramparts.lua, after its own
-- missions. The mod loads it after the game's own missions.

local MISSIONS = {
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
