-- Waterfront's settings from Vermintide 1 (its level_settings.lua). The mod declares the level with them, and editor
-- test runs add them to the Content's LevelSettings.waterfront (level_settings_mod_tools.lua).

-- Vermintide 1 had a list of pickups for each of its difficulties (easy, normal, hard, nightmare, cataclysm), which
-- only differ in healing. Vermintide 2 looks them up by its difficulties' names, and takes default for the others.
-- Vermintide 1's lorebook pages are left out: Vermintide 2 has no such pickup.
local function pickups(healing)
	return {
		ammo = 4,
		grenades = 4,
		healing = healing,
		potions = 3,
	}
end

return {
	default_surface_material = "stone_wet",
	-- The places the flow's location volumes name, which the game shows when a player enters one. The game makes its
	-- network list of locations from these.
	locations = {
		"location_docks_back_streets",
		"location_docks_backyard",
		"location_docks_docks",
		"location_docks_lumberyard",
		"location_docks_shipyard",
		"location_docks_warehouse",
	},
	pickup_settings = {
		default = pickups(6),
		normal = pickups(11),
		hard = pickups(7),
		harder = pickups(6),
		hardest = pickups(6),
	},
}
