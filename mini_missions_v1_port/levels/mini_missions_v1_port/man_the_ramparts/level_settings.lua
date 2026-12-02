-- Man the Ramparts' settings from Vermintide 1 (its level_settings.lua). The mod declares the level with them, and
-- editor test runs add them to the Content's LevelSettings.man_the_ramparts (level_settings_mod_tools.lua).

-- Vermintide 1 had a list of pickups for each of its difficulties (easy, normal, hard, nightmare, cataclysm), which
-- only differ in healing. Vermintide 2 looks them up by its difficulties' names, and takes default for the others.
-- Vermintide 1's lorebook pages are left out: Vermintide 2 has no such pickup.
local function pickups(healing)
	return {
		ammo = 8,
		grenades = 9,
		healing = healing,
		potions = 12,
	}
end

return {
	default_surface_material = "stone",
	-- The places the flow's location volumes name, which the game shows when a player enters one. The game makes its
	-- network list of locations from these.
	locations = {
		"location_city_wall_tower_1",
		"location_city_wall_tower_2",
		"location_city_wall_tower_3",
		"location_city_wall_tower_4",
	},
	pickup_settings = {
		default = pickups(10),
		normal = pickups(15),
		hard = pickups(10),
		harder = pickups(10),
		hardest = pickups(10),
	},
}
