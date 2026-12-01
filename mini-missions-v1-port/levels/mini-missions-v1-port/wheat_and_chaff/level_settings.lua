-- Wheat and Chaff's settings from Vermintide 1 (its level_settings.lua). The mod declares the level with them, and
-- editor test runs add them to the Content's LevelSettings.wheat_and_chaff (level_settings_mod_tools.lua).

-- Vermintide 1 had a list of pickups for each of its difficulties (easy, normal, hard, nightmare, cataclysm), which
-- only differ in healing. Vermintide 2 looks them up by its difficulties' names, and takes default for the others.
-- Vermintide 1's lorebook pages are left out: Vermintide 2 has no such pickup.
local function pickups(healing)
	return {
		ammo = 5,
		grenades = 6,
		healing = healing,
		potions = 4,
	}
end

return {
	default_surface_material = "stone",
	-- The places the flow's location volumes name, which the game shows when a player enters one. The game makes its
	-- network list of locations from these.
	locations = {
		"location_farm_left",
		"location_farm_middle",
		"location_farm_right",
	},
	pickup_settings = {
		default = pickups(7),
		normal = pickups(12),
		hard = pickups(9),
		harder = pickups(7),
		hardest = pickups(7),
	},
}
