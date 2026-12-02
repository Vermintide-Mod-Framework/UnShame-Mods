-- Well Watch's settings from Vermintide 1 (its level_settings.lua). The mod declares the level with them, and editor
-- test runs add them to the Content's LevelSettings.well_watch (level_settings_mod_tools.lua).

-- Vermintide 1 had a list of pickups for each of its difficulties (easy, normal, hard, nightmare, cataclysm), which
-- only differ in healing. Vermintide 2 looks them up by its difficulties' names, and takes default for the others.
-- Vermintide 1's lorebook pages are left out: Vermintide 2 has no such pickup.
local function pickups(healing)
	return {
		ammo = 4,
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
		"location_courtyard_leftwell",
		"location_courtyard_rightwell",
		"location_courtyard_courtyard",
	},
	pickup_settings = {
		default = pickups(6),
		normal = pickups(10),
		hard = pickups(8),
		harder = pickups(6),
		hardest = pickups(6),
	},
}
